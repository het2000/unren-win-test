"""Live Windows regression suite; run with Python 3.11, also exercises 2.7.18.

Game fixtures provide interpreter directory junctions and a translation launcher
contract. Embedded extractors and both CAB decompilers run without substitutions.
All generated fixtures, harnesses, and logs stay under C:\\test_e2e.
"""

import base64
import concurrent.futures
import hashlib
import os
from pathlib import Path
import pickle
import re
import shutil
import subprocess
import sys
import tempfile
import time
import traceback
import zlib


ROOT = Path(__file__).resolve().parents[1]
BATCH = ROOT / "UnRen-forall.bat"
HOME = Path(r"C:\test_e2e")
ASSETS = HOME / "assets"
RESULTS = []
SOURCE = ""
# These sources deliberately retain Python 2 syntax compatibility. They execute
# in separate processes using each installed Windows interpreter.
HELPER_CHECKS = r'''
from __future__ import print_function

import errno
import hashlib
import os
import pickle
import struct
import subprocess
import sys
import tempfile
import threading
import types
import zlib


def check(condition, message):
    if not condition:
        raise AssertionError(message)


def write_bytes(path, data):
    with open(path, 'wb') as stream:
        stream.write(data)


def read_bytes(path):
    with open(path, 'rb') as stream:
        return stream.read()


def load_helper(name, directory):
    path = os.path.join(directory, name + '.py')
    module = types.ModuleType(name)
    module.__file__ = path
    sys.modules[name] = module
    # eval accepts an exec-mode code object on both supported interpreters.
    eval(compile(read_bytes(path), path, 'exec'), module.__dict__)
    return module


def expect_unsafe(rpa, action, label):
    try:
        action()
    except rpa.UnsafeArchiveError:
        return
    raise AssertionError(label + ': did not raise UnsafeArchiveError')


def archive_header(version, offset, key):
    if version == 2:
        return ('RPA-2.0 %016x\n' % offset).encode('ascii')
    return ('RPA-3.0 %016x %08x\n' % (offset, key)).encode('ascii')


def make_archive(path, version, members=None, compressed=None):
    key = 0 if version == 2 else 0x13579bdf
    with open(path, 'wb') as stream:
        stream.write(archive_header(version, 0, key))
        index = {}
        for name, segments in (members or []):
            entries = []
            for prefix, body in segments:
                offset = stream.tell()
                stream.write(body)
                length = len(prefix) + len(body)
                if version == 2 and not prefix:
                    entries.append((offset, length))
                else:
                    entries.append((offset ^ key, length ^ key, prefix))
            index[name] = entries
        offset = stream.tell()
        stream.write(compressed if compressed is not None else
                     zlib.compress(pickle.dumps(index, protocol=2)))
        stream.seek(0)
        stream.write(archive_header(version, offset, key))


def extract(rpa, archive, output):
    return rpa.extract_single_archive(archive, output, 'auto', 2, set(),
                                      threading.Lock(), set(), None)


class BoundedReader(object):
    def __init__(self, stream):
        self.stream = stream
        self.calls = 0

    def seek(self, *args):
        return self.stream.seek(*args)

    def read(self, size=-1):
        check(0 <= size <= 1024 * 1024,
              'large archive extraction requested an unbounded read: %r' % size)
        self.calls += 1
        return self.stream.read(size)


def archive_checks(rpa, root):
    # A forbidden real callable with harmless arguments; no shell, file writes,
    # or custom __reduce__ is involved even if the restriction regresses.
    callable_pickle = b'\x80\x02c__builtin__\nlen\n)\x85R.'
    expect_unsafe(rpa, lambda: rpa._load_index(callable_pickle), 'callable pickle')
    malicious = os.path.join(root, 'callable.rpa')
    make_archive(malicious, 2, compressed=zlib.compress(callable_pickle))
    expect_unsafe(rpa, lambda: rpa.DirectRPAHandler(malicious), 'callable archive')

    limit = 64 * 1024 * 1024
    check(rpa._MAX_INDEX_BYTES == limit, 'unexpected archive index safety limit')
    compressor = zlib.compressobj()
    chunks = [compressor.compress(b'x' * (1024 * 1024)) for unused in range(64)]
    chunks.append(compressor.compress(b'x'))
    chunks.append(compressor.flush())
    bomb = os.path.join(root, 'expanded-index.rpa')
    make_archive(bomb, 3, compressed=b''.join(chunks))
    expect_unsafe(rpa, lambda: rpa.DirectRPAHandler(bomb), 'expanded index >64 MiB')
    oversized = os.path.join(root, 'compressed-index.rpa')
    make_archive(oversized, 2)
    with open(oversized, 'r+b') as stream:
        stream.seek(len(archive_header(2, 0, 0)) + limit)
        stream.write(b'\0')
    expect_unsafe(rpa, lambda: rpa.DirectRPAHandler(oversized),
                  'compressed index region >64 MiB')

    output = os.path.join(root, 'unsafe-output')
    os.mkdir(output)
    outside = os.path.join(root, 'outside.txt')
    write_bytes(outside, b'outside sentinel')
    names = [u'../outside.txt', u'CON.txt', u'CONIN$', u'COM\u00b9.txt']
    for name in names:
        check(rpa._safe_join(output, name) is None, 'accepted unsafe path %r' % name)
    unsafe = os.path.join(root, 'unsafe-paths.rpa')
    make_archive(unsafe, 3, [(name, [(b'', b'replacement')]) for name in names])
    result = extract(rpa, unsafe, output)
    check(result[:4] == (0, 0, 0, len(names)), 'unsafe extraction stats: %r' % (result,))
    check(read_bytes(outside) == b'outside sentinel', 'parent path was overwritten')
    check(os.listdir(output) == [], 'unsafe extraction left output files')

    payload = (b'0123456789abcdef' * ((9 * 1024 * 1024) // 16)) + b'end'
    for version in (2, 3):
        segments = [(b'', payload)] if version == 2 else [
            (b'prefix-one:', payload[:5 * 1024 * 1024]),
            (b'prefix-two:', payload[5 * 1024 * 1024:])]
        expected = b''.join(prefix + body for prefix, body in segments)
        archive = os.path.join(root, 'stream-%d.rpa' % version)
        make_archive(archive, version, [(u'nested/payload.bin', segments)])
        handler = rpa.DirectRPAHandler(archive)
        check(len(handler.entries) == 1, 'valid archive entry count')
        name, offset, length, prefix = handler.entries[0]
        direct = os.path.join(root, 'direct-%d.bin' % version)
        with open(archive, 'rb') as stream:
            bounded = BoundedReader(stream)
            hits = rpa._extract_direct_entry(bounded, name, offset, length, prefix,
                                             direct, os.path.getsize(archive))
            check(bounded.calls >= 9, 'large member did not use chunked reads')
        check(hits == 0 and read_bytes(direct) == expected,
              'direct streaming bytes differ for RPA%d' % version)
        output = os.path.join(root, 'stream-output-%d' % version)
        result = extract(rpa, archive, output)
        check(result[:4] == (1, 0, 0, 0), 'valid extraction stats: %r' % (result,))
        check(read_bytes(os.path.join(output, 'nested', 'payload.bin')) == expected,
              'full extraction bytes differ for RPA%d' % version)
        check(not any(n.startswith('.unren_') for n in os.listdir(root)),
              'archive extraction leaked staged files')
    print('PASS archive: callable, index limits, unsafe names, RPA2/RPA3 streaming')


def wos_checks(directory, root):
    # The game supplies these constants. Target decryption/transaction functions
    # are loaded unchanged from the decoded helper.
    renpy = types.ModuleType('renpy')
    renpy.__path__ = []
    loader = types.ModuleType('renpy.wos_rpyc_loader')
    loader.MAGIC_RPYC = b'WOS-UNIT-RPYC\0'
    loader.SECRET_KEY = b'unit-fixture-secret'
    renpy.wos_rpyc_loader = loader
    saved_modules = dict((key, sys.modules.get(key)) for key in
                         ('renpy', 'renpy.wos_rpyc_loader'))
    sys.modules['renpy'] = renpy
    sys.modules['renpy.wos_rpyc_loader'] = loader
    stdout, stderr = sys.stdout, sys.stderr
    try:
        wos = load_helper('wos_decrypt_all', directory)
    finally:
        sys.stdout, sys.stderr = stdout, stderr
        for key, previous in saved_modules.items():
            if previous is None:
                del sys.modules[key]
            else:
                sys.modules[key] = previous
    game = os.path.join(root, 'game')
    os.mkdir(game)
    wos.GAME_DIR = wos.INPUT_DIR = game
    wos.DRY_RUN = False
    plain = b'RENPY RPC2\0' + bytes(bytearray(range(256))) * 17
    nonce = b'unit-check-nonce'

    def encrypted(relative):
        key = hashlib.sha256(loader.SECRET_KEY + b'_rpyc').digest()
        key = hashlib.sha256(key + relative.encode('utf-8')).digest() + nonce
        # Independently construct ciphertext, rather than round-tripping the
        # target's own encrypt/decrypt primitive.
        stream = b''.join(hashlib.sha256(key + struct.pack('<I', i)).digest()
                          for i in range((len(plain) + 31) // 32))
        data = bytes(bytearray(a ^ b for a, b in zip(bytearray(plain), bytearray(stream))))
        return (loader.MAGIC_RPYC + struct.pack('<H', len(nonce)) + nonce +
                struct.pack('<I', len(plain)) + hashlib.sha256(plain).digest() + data)

    for nobackup in (False, True):
        wos.NOBACKUP = nobackup
        relative = 'normal-%d.rpyc' % nobackup
        path = os.path.join(game, relative)
        original = encrypted(relative)
        write_bytes(path, original)
        check(wos.wos_decrypt_rpyc(path) == plain, 'WOS direct decryption differs')
        result = wos.process_one(path)
        check(result[0] == 'ok', 'WOS normal result: %r' % (result,))
        check(read_bytes(path) == plain, 'WOS normal plaintext differs')
        check(os.path.exists(path + '.org') == (not nobackup), 'WOS backup presence')
        if not nobackup:
            check(read_bytes(path + '.org') == original, 'WOS backup bytes differ')
        check(not os.path.exists(path + '.replace'), 'WOS replacement file leaked')
        check(wos.process_one(path)[0] == 'skip', 'plaintext should be skipped')

    wos.NOBACKUP = True
    path = os.path.join(game, 'rollback.rpyc')
    original = encrypted('rollback.rpyc')
    write_bytes(path, original)
    real_rename = wos.os.rename
    attempts = []

    def fail_install_once(src, dst):
        attempts.append((src, dst))
        if os.path.basename(src).startswith('.unren_wos_') and dst == path:
            raise OSError(errno.EACCES, 'injected staged-file rename failure')
        return real_rename(src, dst)

    wos.os.rename = fail_install_once
    try:
        result = wos.process_one(path)
    finally:
        wos.os.rename = real_rename
    check(result[0] == 'nok' and 'injected staged-file rename failure' in result[2],
          'WOS did not report the injected rename failure: %r' % (result,))
    check(len(attempts) == 3 and attempts[0] == (path, path + '.replace') and
          attempts[2] == (path + '.replace', path), 'WOS rollback rename sequence')
    check(read_bytes(path) == original, 'WOS rollback lost encrypted original')
    check(not os.path.exists(path + '.replace'), 'WOS rollback recovery file leaked')
    check(not os.path.exists(path + '.org'), 'nobackup rollback created a backup')
    check(not any(n.startswith('.unren_wos_') for n in os.listdir(game)),
          'WOS staged plaintext leaked')
    print('PASS WOS: real decryption, backups, nobackup, failed-rename rollback')


def choice_checks(directory, root):
    if os.name != 'nt':
        print('SKIP choiceEx: requires real Windows msvcrt')
        return
    script = os.path.join(directory, 'choiceEx.py')
    cases = [
        (['Prompt', 'YN', 'N', '0'], 2, b'Prompt (Y/[N], timeout 0s) : N'),
        (['Prompt', 'yn', 'y', '0'], 1, b'Prompt ([Y]/N, timeout 0s) : Y'),
        (['Prompt', 'YN', 'invalid', '0'], 1, b'Prompt ([Y]/N, timeout 0s) : Y'),
        (['Prompt', '', 'N', '0'], 2, b'Prompt (Y/[N], timeout 0s) : N'),
        (['Prompt', 'YN', 'N', '-3'], 2, b'timeout 0s) : N'),
        (['Prompt', 'YN', 'N', 'invalid'], 2, b'timeout 0s) : N'),
        (['Prompt', 'YN', 'N', '0', '-rawMsg'], 2, b'PromptN'),
    ]
    for number, (arguments, expected, display) in enumerate(cases):
        result_file = os.path.join(root, 'choice-%d.result' % number)
        env = os.environ.copy()
        env['UNREN_CHOICE_FILE'] = result_file
        env['UNREN_CHOICE_NONCE'] = 'nonce-%d' % number
        if sys.version_info[0] < 3:
            env = dict((key.encode('mbcs') if isinstance(key, unicode) else key,
                        value.encode('mbcs') if isinstance(value, unicode) else value)
                       for key, value in env.items())
        proc = subprocess.Popen([sys.executable, script] + arguments, cwd=root,
                                env=env, stdin=subprocess.PIPE,
                                stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        # Redirected stdin cannot change a zero-timeout default.
        stdout, stderr = proc.communicate(b'Y\r\n')
        check(proc.returncode == 0, 'choiceEx failed: %r' % stderr)
        check(display in stdout, 'choiceEx display mismatch: %r' % stdout)
        check(read_bytes(result_file) == ('nonce-%d:%d' % (number, expected)).encode('ascii'),
              'choiceEx result nonce/index mismatch')
    # O_EXCL prevents overwriting an existing per-invocation result.
    sentinel = b'existing choice result'
    write_bytes(result_file, sentinel)
    proc = subprocess.Popen([sys.executable, script, 'Prompt', 'YN', 'N', '0'],
                            cwd=root, env=env, stdin=subprocess.PIPE,
                            stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    stdout, stderr = proc.communicate(b'')
    check(proc.returncode != 0, 'choiceEx accepted an existing result file')
    check(read_bytes(result_file) == sentinel, 'choiceEx overwrote an existing result')
    print('PASS choiceEx: redirected defaults, argument normalization, nonce, exclusive result')


def main():
    check(len(sys.argv) == 3, 'usage: helper_checks.py HELPER_DIR FIXTURE_DIR')
    directory = os.path.abspath(sys.argv[1])
    fixture = os.path.abspath(sys.argv[2])
    if sys.version_info[0] < 3:
        encoding = sys.getfilesystemencoding() or 'mbcs'
        directory = directory.decode(encoding)
        fixture = fixture.decode(encoding)
    if not os.path.isdir(fixture):
        os.makedirs(fixture)
    root = tempfile.mkdtemp(prefix='helper-checks-', dir=fixture)
    rpa = load_helper('unren_rpa', directory)
    archive_checks(rpa, root)
    wos_checks(directory, root)
    choice_checks(directory, root)
    print('PASS helper checks on Python %s; fixtures: %s' % (sys.version.split()[0], root))


if __name__ == '__main__':
    main()
'''
DECOMPILE_CHECKS = r'''
from __future__ import print_function

"""Standalone stdlib-only Python 2.7/3.x checks for the real UnRen CABs.

fixture GAME_DIR: generate eight RPC2 files, using this interpreter's generation.
verify GAME_DIR: check every generated label, dialogue line and return.
check FIXTURE_ROOT ASSET_DIR CAB_ROOT: fresh natural Tier 2, then Tier 3 runs.
fallback FIXTURE_ROOT ASSET_DIR CAB_ROOT: fresh stripped-extension Tier 3 run.

ASSET_DIR contains unren_rpyc_runner.py. CAB_ROOT contains unrpyc.py,
deobfuscate.py and decompiler/__init__.py, matching the batch's installed layout.
Use the actual Python 2.7 executable with legacy CAB, Python 3.11 with modern.
The script never imports or substitutes the target's decompiler implementation.
"""

import binascii
import codecs
import hashlib
import json
import os
import pickle
import re
import struct
import subprocess
import sys
import tempfile
import types
import zlib


PY2 = sys.version_info[0] == 2
COUNT = 8
LINES = 96
MANIFEST = 'unren-fixture.json'


def require(condition, message):
    if not condition:
        raise AssertionError(message)


def mkdir(path):
    if not os.path.isdir(path):
        os.makedirs(path)


def dialogue(index, line):
    # Deterministic varied dialogue keeps compressed fixtures above Tier 1's
    # 24 KiB aggregate threshold; every byte belongs to a real AST statement.
    seed = ('fixture-%d-line-%d' % (index, line)).encode('ascii')
    digest = hashlib.sha512(seed).hexdigest()
    return 'UnRen fixture %02d dialogue %03d token %s' % (index, line, digest)


def fixture(game_dir):
    game_dir = os.path.abspath(game_dir)
    mkdir(game_dir)
    require(not os.path.exists(os.path.join(game_dir, MANIFEST)),
            'Fixture manifest already exists; use a fresh game directory')
    paths = ['unren_fixture_%02d.rpyc' % i for i in range(COUNT)]
    for relative in paths:
        path = os.path.join(game_dir, relative)
        require(not any(os.path.exists(p) for p in (path, path[:-1], path + '.org')),
                'Refusing to overwrite existing fixture: ' + path)

    # Only the pickle producer has synthetic renpy modules. The runner is an
    # independent interpreter and uses the CAB's actual safe unpickler.
    old_modules = dict((name, sys.modules.get(name)) for name in ('renpy', 'renpy.ast'))
    renpy = types.ModuleType('renpy')
    ast = types.ModuleType('renpy.ast')
    renpy.ast = ast
    sys.modules['renpy'] = renpy
    sys.modules['renpy.ast'] = ast
    for name in ('Label', 'Say', 'Return'):
        setattr(ast, name, type(name, (object,), {'__module__': 'renpy.ast'}))

    def node(kind, number, **attributes):
        value = getattr(ast, kind)()
        value.__dict__.update(attributes)
        value.linenumber = number
        value.filename = 'unren_fixture.rpy'
        return value

    total = 0
    try:
        for index, relative in enumerate(paths):
            statements = [node('Say', line + 2, who=None, what=dialogue(index, line),
                               interact=True, with_=None, attributes=None,
                               temporary_attributes=None, arguments=None,
                               identifier=None, explicit_identifier=False)
                          for line in range(LINES)]
            statements.append(node('Return', LINES + 2, expression=None))
            label = node('Label', 1, name='unren_fixture_%02d' % index,
                         block=statements, parameters=None, hide=False)
            # Native Py2 strings produce SHORT_BINSTRING/BINSTRING opcodes;
            # Py3 protocol 2 uses unicode opcodes. Runner detection sees this
            # distinction even though both generations can use protocol 2.
            payload = pickle.dumps(({'version': 5003000}, [label]), protocol=2)
            compressed = zlib.compress(payload, 9)
            data = (b'RENPY RPC2' + struct.pack('<III', 1, 34, len(compressed)) +
                    struct.pack('<III', 0, 0, 0) + compressed)
            with open(os.path.join(game_dir, relative), 'wb') as output:
                output.write(data)
            total += len(data)
    finally:
        for name, old in old_modules.items():
            if old is None:
                sys.modules.pop(name, None)
            else:
                sys.modules[name] = old
    require(total >= 24576, 'Fixtures would select Tier 1: %d bytes' % total)
    manifest = {'files': paths, 'generation': 'legacy' if PY2 else 'modern',
                'count': COUNT, 'lines': LINES, 'bytes': total}
    with open(os.path.join(game_dir, MANIFEST), 'w') as output:
        json.dump(manifest, output, sort_keys=True)
    print('PASS fixture %s files=%d bytes=%d' % (manifest['generation'], COUNT, total))
    return manifest


def verify(game_dir):
    with open(os.path.join(game_dir, MANIFEST), 'r') as source:
        manifest = json.load(source)
    require(manifest['count'] == COUNT and manifest['lines'] == LINES, 'Unexpected manifest')
    for index, relative in enumerate(manifest['files']):
        path = os.path.join(game_dir, relative[:-1])
        require(os.path.isfile(path), 'Missing decompiled output: ' + path)
        with codecs.open(path, 'r', 'utf-8-sig') as source:
            text = source.read()
        # Ignore only blank lines and the CAB's version/footer comments.
        actual = [line.rstrip() for line in text.splitlines()
                  if line.strip() and not line.lstrip().startswith('#')]
        expected = ['label unren_fixture_%02d:' % index]
        expected.extend('    "%s"' % dialogue(index, line) for line in range(LINES))
        expected.append('    return')
        require(actual == expected, 'Incorrect decompiled source: ' + path)
    print('PASS verify %d labels, %d dialogue lines, %d returns' %
          (COUNT, COUNT * LINES, COUNT))


HOOK = r"""from __future__ import print_function
import os
import sys
try:
    import builtins
except ImportError:
    import __builtin__ as builtins
_original_import = builtins.__import__
_trace = os.environ['UNREN_MP_HOOK_TRACE']
_trace_file = os.path.join(_trace, 'hook_%d.txt' % os.getpid())
with open(_trace_file, 'a') as _out:
    _out.write('loaded\n')
def _without_multiprocessing(name, *args, **kwargs):
    if name == '_multiprocessing' or name.startswith('_multiprocessing.'):
        with open(_trace_file, 'a') as _out:
            _out.write('blocked\n')
        raise ImportError("No module named '_multiprocessing'")
    return _original_import(name, *args, **kwargs)
builtins.__import__ = _without_multiprocessing
"""


def run(args, env, destination):
    # No PIPE deadlock and no Python3-only timeout/encoding subprocess features.
    # Parent stress harness supplies its outer process timeout.
    with open(destination, 'wb') as output:
        status = subprocess.call(args, stdout=output, stderr=subprocess.STDOUT, env=env)
    with open(destination, 'rb') as source:
        text = source.read().decode('utf-8', 'replace')
    return status, re.sub(r'\x1b\[[0-9;]*m', '', text)


def check(fixture_root, asset_dir, cab_root, tier):
    asset_dir, cab_root = os.path.abspath(asset_dir), os.path.abspath(cab_root)
    runner = os.path.join(asset_dir, 'unren_rpyc_runner.py')
    for path in (runner, os.path.join(cab_root, 'unrpyc.py'),
                 os.path.join(cab_root, 'deobfuscate.py'),
                 os.path.join(cab_root, 'decompiler', '__init__.py')):
        require(os.path.isfile(path), 'Required decoded CAB asset missing: ' + path)
    mkdir(fixture_root)
    work = tempfile.mkdtemp(prefix='decompile-tier%d-' % tier, dir=os.path.abspath(fixture_root))
    game = os.path.join(work, 'game')
    fixture(game)
    env = os.environ.copy()
    env.pop('PYTHONHOME', None)
    # A clean dependency search path; Tier 3 puts its hook here for inheritance
    # by the runner's subprocess shard workers. Do not launch with -E/-I/-S.
    env['PYTHONPATH'] = cab_root
    env['PYTHONIOENCODING'] = 'utf-8'
    env['NUMBER_OF_PROCESSORS'] = '2'
    env['UNREN_PROCESSES'] = '2'
    status, output = run([sys.executable, runner, '--detect-version', game], env,
                         os.path.join(work, 'detect.log'))
    require(status == (0 if PY2 else 1), 'Wrong detected generation; see ' + work)
    require(('Py2' if PY2 else 'Py3') in output, 'Missing generation evidence; see ' + work)
    trace = os.path.join(work, 'hook-trace')
    if tier == 3:
        hook = os.path.join(work, 'hook')
        mkdir(hook)
        mkdir(trace)
        with open(os.path.join(hook, 'sitecustomize.py'), 'w') as target:
            target.write(HOOK)
        env['PYTHONPATH'] = hook + os.pathsep + cab_root
        env['UNREN_MP_HOOK_TRACE'] = trace
    logfile = os.path.join(work, 'runner.log')
    command = [sys.executable, runner, '--decompile', '--gamedir', game,
               '--unrpyc-dir', cab_root, '--processes', '2', '--nobackup', '--logfile', logfile]
    status, output = run(command, env, os.path.join(work, 'console.log'))
    require(status == 0, 'Runner failed (rc=%d); inspect %s' % (status, work))
    expected_mode = ('multiprocessing' if tier == 2 else 'subproc-pool') + ' (2 workers)'
    require(expected_mode in output, 'Wrong execution tier; inspect ' + work)
    with codecs.open(logfile, 'r', 'utf-8') as source:
        log = source.read()
    summary = ('RPYC summary (%s): total=%d, ok=%d, skip=0, bad_header=0, error=0' %
               (expected_mode, COUNT, COUNT))
    require(summary in log, 'Wrong success counts; inspect ' + work)
    require('Traceback (most recent call last)' not in output + log,
            'Unexpected traceback leaked; inspect ' + work)
    require('The multiprocessing module is not available or broken!' not in output + log,
            'Known stripped-extension banner leaked; inspect ' + work)
    if tier == 3:
        records = []
        for filename in os.listdir(trace):
            if filename.startswith('hook_'):
                with open(os.path.join(trace, filename), 'r') as source:
                    records.append(source.read())
        require(len(records) == 3 and all('blocked\n' in record for record in records),
                'Hook must block imports in runner and both workers; inspect ' + work)
    verify(game)
    print('PASS Tier%d %s: %s' % (tier, 'legacy' if PY2 else 'modern', work))


def main():
    args = sys.argv[1:]
    if len(args) == 2 and args[0] == 'fixture':
        fixture(args[1])
    elif len(args) == 2 and args[0] == 'verify':
        verify(args[1])
    elif len(args) == 4 and args[0] in ('check', 'fallback'):
        if args[0] == 'check':
            check(args[1], args[2], args[3], 2)
        check(args[1], args[2], args[3], 3)
    else:
        raise SystemExit('Usage: decompile_checks.py fixture|verify GAME_DIR; '
                         'check|fallback FIXTURE_ROOT ASSET_DIR CAB_ROOT')


if __name__ == '__main__':
    main()
'''


def check(condition, message):
    if not condition:
        raise AssertionError(message)


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(text.replace("\r\n", "\n").replace("\n", "\r\n").encode("utf-8"))


def run(args, cwd=None, env=None, data=None, timeout=45, expected=0):
    with tempfile.TemporaryFile() as inp, tempfile.TemporaryFile() as out:
        inp.write((data or "").encode("utf-8"))
        inp.seek(0)
        proc = subprocess.Popen(args, cwd=cwd, env=env, stdin=inp,
                                stdout=out, stderr=subprocess.STDOUT)
        try:
            proc.wait(timeout=timeout)
        except subprocess.TimeoutExpired:
            subprocess.run(["taskkill", "/PID", str(proc.pid), "/T", "/F"],
                           capture_output=True)
            out.seek(0)
            raise AssertionError("Timeout: %s\n%s" % (str(args)[:180],
                                 out.read().decode("utf-8", "replace")[-4500:]))
        out.seek(0)
        text = out.read().decode("utf-8", "replace")
    if expected is not None:
        check(proc.returncode == expected,
              "Exit %s, expected %s: %s\n%s" %
              (proc.returncode, expected, str(args)[:180], text[-4500:]))
    return text


def cmd(command, **kwargs):
    return run('"%s" /d /v:off /s /c "%s"' %
               (os.environ["COMSPEC"], command), **kwargs)


def py_script(python, script, *args, **kwargs):
    boot = re.search(r'(?m)^set "UNREN_PYBOOT=(.*)"\r?$', SOURCE).group(1)
    return run([python, "-c", boot, str(script)] + [str(a) for a in args], **kwargs)


def report(name, fn):
    started = time.monotonic()
    try:
        fn()
    except Exception:
        RESULTS.append((name, False))
        print("FAIL %s (%.1fs)\n%s" %
              (name, time.monotonic() - started, traceback.format_exc()), flush=True)
    else:
        RESULTS.append((name, True))
        print("PASS %s (%.1fs)" % (name, time.monotonic() - started), flush=True)


def payloads():
    global SOURCE
    raw = BATCH.read_bytes()
    check(not raw.startswith(b"\xef\xbb\xbf"), "Batch UTF-8 BOM")
    SOURCE = raw.decode("utf-8")
    check(b"\n" not in raw.replace(b"\r\n", b""), "Batch has bare LF")
    check(b"\r" not in raw.replace(b"\r\n", b""), "Batch has bare CR")
    check(b"\x1b[" in raw, "ANSI escapes missing")
    cab = 0
    for name, body in re.findall(r'>"([^\n]+?\.b64)" \(\r?\n(.*?)\r?\n\s*\)',
                                 SOURCE, re.S):
        chunks = re.findall(r'set /p="([A-Za-z0-9+/=]+)"', body)
        check(chunks, "Missing payload: " + name)
        check(all(len(line.encode("utf-8")) <= 7622 for line in body.splitlines()),
              "Base64 command exceeds 7,622 bytes: " + name)
        data = base64.b64decode("".join(chunks), validate=True)
        stem = name.split("!")[1]
        if stem == "decompcab":
            stem = ("legacy" if cab == 0 else "modern")
            cab += 1
            path = ASSETS / (stem + ".cab")
        else:
            path = ASSETS / (stem + (".rpy" if stem.startswith(("unren-", "unr-")) else ".py"))
        path.write_bytes(data)
    check(cab == 2, "Expected both legacy and modern CAB archives")
    for name in ("unren_rpa.py", "unren_rpyc_runner.py", "wos_decrypt_all.py", "choiceEx.py"):
        check((ASSETS / name).is_file(), "Missing " + name)
    print("PASS embedded CAB payloads: legacy 2413 + modern 2466", flush=True)


def make_rpa(path, version, entries):
    header_len = 34 if version == 3 else 25
    body = bytearray(b" " * header_len)
    index = {}
    key = 0xA5B6C7D8
    for name, data in entries.items():
        offset = len(body)
        body.extend(data)
        index[name] = [(offset ^ key, len(data) ^ key, b"")] if version == 3 else [(offset, len(data))]
    offset = len(body)
    body.extend(zlib.compress(pickle.dumps(index, protocol=2)))
    header = ("RPA-3.0 %016x %08x\n" % (offset, key) if version == 3
              else "RPA-2.0 %016x\n" % offset).encode("ascii")
    check(len(header) == header_len, "Invalid fixture header")
    body[:header_len] = header
    path.write_bytes(body)


def config(path):
    write(path, 'set "LNG=en"\nset "CTIME=1"\nset "PROCESSALL=1"\n'
          'set "OVERWRITE=1"\nset "UNREN_PROCESSES=2"\n'
          'set "UNREN_EXTRACT_THREADS=2"\n')


TRANSLATION_LAUNCHER = r'''
from __future__ import print_function
import codecs, json, os, re, sys
game, action, language = sys.argv[1:]
assert action == 'translate' and language == 'ukrainian', sys.argv
with codecs.open(os.path.join(game, 'translation_args.json'), 'w', 'utf-8') as f:
    json.dump(sys.argv[1:], f)
target = os.path.join(game, 'tl', language)
if not os.path.isdir(target): os.makedirs(target)
with codecs.open(os.path.join(game, 'dialogue.rpy'), 'r', 'utf-8') as f:
    dialogue = re.findall(r'"([^"]+)"', f.read())
with codecs.open(os.path.join(target, 'strings.rpy'), 'w', 'utf-8') as f:
    f.write('translate ukrainian strings:\n')
    for line in dialogue:
        f.write('    old ' + json.dumps(line) + '\n    new ""\n')
'''


def fixture(tag, python):
    folder = HOME / ("\u0406\u0433\u0440\u0438" if tag == "Py3.11" else "\u0406\u0433\u0440\u0438-27") / "My Game (0.77) & Test!"
    for name in ("game", "lib", "renpy"):
        (folder / name).mkdir(parents=True)
    engine = folder / "lib" / ("py3-windows-x86_64" if tag == "Py3.11" else "windows-i686")
    cmd('mklink /J "%s" "%s"' % (engine, Path(python).parent))
    write(folder / "renpy" / "__init__.py", "version_tuple = %s\n" %
          ("(8, 3, 0, 2466)" if tag == "Py3.11" else "(7, 4, 11, 2266)"))
    script = folder / "UnRen-forall (1) & \u0442\u0435\u0441\u0442!.bat"
    shutil.copyfile(BATCH, script)
    config(folder / "UnRen-cfg.txt")
    write(folder / "Fixture.py", TRANSLATION_LAUNCHER)
    (folder / "Fixture.exe").touch()
    write(folder / "game" / "dialogue.rpy", 'label start:\n    "Regression dialogue"\n    return\n')
    for n in range(3):
        write(folder / "game" / ("extra%d.rpy" % n), "# Translation discovery fixture\n")
    return folder, script


def batch(folder, script, inputs, outside=False, norestart=False):
    env = os.environ.copy()
    env.pop("WT_SESSION", None)
    for key in ("UNREN_PROCESSES", "UNREN_EXTRACT_THREADS", "PYTHONHOME", "PYTHONPATH"):
        env.pop(key, None)
    env.update(DATE="\u0441\u0431 12.12.2026", TIME=" 9:08:07,45", PYTHONIOENCODING="utf-8")
    args = '"%s"' % script
    if norestart:
        line = next(line for line in SOURCE.splitlines()
                    if line.startswith('start ') and ' --norestart ' in line)
        harness = folder / "relaunch-test.cmd"
        write(harness, '@echo off\nsetlocal EnableDelayedExpansion\n' +
              line.replace('start ', 'start /wait /b ', 1) + '\nexit /b %errorlevel%\n')
        env.update(UNREN_SELF=str(script), UNREN_REL_DIR=str(folder),
                   LNG="en", UNREN_START_ARG3="-d", SCRIPTNAME=script.name)
        args = '"%s"' % harness
    elif not outside:
        args += ' "%s" en -d' % folder
    else:
        inputs = '"%s"\r\n' % folder + inputs
    text = cmd(args, cwd=HOME if outside else folder, env=env, data=inputs, timeout=55)
    logs = list(folder.glob("*.log"))
    check(logs, "No game log; stdout:\n" + text[-3000:])
    log = max(logs, key=lambda p: p.stat().st_mtime).read_text(encoding="utf-8", errors="replace")
    write(HOME / "logs" / (folder.parent.name + "-" + str(time.time_ns()) + ".txt"), text + "\n" + log)
    for forbidden in ("Traceback (most recent call last)", "No module named '_multiprocessing'",
                      "No module named _multiprocessing", "was unexpected at this time",
                      "is not recognized as an internal", "Fatal error. UnRen"):
        combined = text + log
        index = combined.find(forbidden)
        check(index == -1, forbidden + "\n" + combined[max(0, index - 200):index + 1800])
    check(str(folder) in log, "WORKDIR did not reach log")
    check("\u0441\u0431 12.12.2026 at 09:08:07" in log, "Localized date/time logging failed")
    return text, log


SYNTAX_CHECK = r'''
from __future__ import print_function
import codecs, os, re, sys, textwrap
for name in sys.argv[1:]:
    with codecs.open(name, 'r', 'utf-8') as f: text = f.read().replace('\r\n', '\n')
    compile_name = name.encode('utf-8') if sys.version_info[0] < 3 else name
    lines = text.splitlines(True)
    count = 0
    for i, line in enumerate(lines):
        define = re.match(r'^define(?:\s+-?\d+)?\s+(.+)$', line)
        if define:
            compile(define.group(1), compile_name, 'exec')
            count += 1
        if re.match(r'^\s*(?:init(?:\s+-?\d+)?\s+)?python(?:\s+hide)?:\s*$', line):
            indent = len(line) - len(line.lstrip())
            block = []
            for child in lines[i+1:]:
                if child.strip() and len(child) - len(child.lstrip()) <= indent: break
                block.append(child)
            compile(textwrap.dedent(''.join(block)), compile_name, 'exec')
            count += 1
    assert count, 'No Python block in ' + name
    print('SYNTAX PASS ' + os.path.basename(name))
'''


def menu_checks(tag, python):
    folder, script = fixture(tag, python)
    game = folder / "game"
    large = bytes(range(256)) * (9 * 4096 + 17)
    make_rpa(game / "legacy.rpa", 2, {"rpa2/hello.txt": b"RPA2 complete\n"})
    make_rpa(game / "modern.rpa", 3, {"rpa3/large.bin": large})
    originals = {p.name: hashlib.sha256(p.read_bytes()).digest() for p in game.glob("*.rpa")}
    text, log = batch(folder, script, "1abcdefgltx\r\nunkonwn\r\nO'Brien & Hero!\r\nukrainian\r\nx\r\n",
                      outside=True)
    check("(2 threads)" in text, "UNREN_EXTRACT_THREADS config did not reach extractor")
    check((game / "rpa2/hello.txt").read_bytes() == b"RPA2 complete\n", "RPA2 data mismatch")
    check(hashlib.sha256((game / "rpa3/large.bin").read_bytes()).digest() == hashlib.sha256(large).digest(),
          "RPA3 large stream mismatch")
    for name, digest in originals.items():
        check(not (game / name).exists(), "Archive not renamed")
        check(hashlib.sha256((game / (name + ".org")).read_bytes()).digest() == digest, "Backup corruption")
    print("PASS %s startup/outside WORKDIR + RPA2/RPA3 9MiB + backup creation" % tag, flush=True)
    generated = [game / ("unren-" + n + ".rpy") for n in
                 ("console", "debug", "skip", "skipall", "rollback", "quick", "qmenu")]
    generated.append(game / "unr-unkonwn.rpy")
    check(all(p.is_file() for p in generated), "Menu did not create all a-g/l files")
    check("O'Brien & Hero!" in generated[-1].read_text(), "Name replacement failed")
    syntax = ASSETS / "syntax.py"
    py_script(python, syntax, *generated)
    import json
    argv = json.loads((game / "translation_args.json").read_text())
    check(argv == [str(game), "translate", "ukrainian"], "Translation WORKDIR/argv mismatch")
    check("Regression dialogue" in (game / "tl/ukrainian/strings.rpy").read_text(), "Translation fixture output missing")
    print("PASS %s menus a-g/l Python syntax and t launcher contract" % tag, flush=True)
    py_script(python, ASSETS / "decompile_checks.py", "fixture", game)
    original_rpy = game / "unren_fixture_00.rpy"
    original_rpy.write_bytes(b"# Preserve existing source before decompilation\r\n")
    text, log = batch(folder, script, "2x\r\nx\r\n", norestart=True)
    check('"--processes" "2"' in log, "UNREN_PROCESSES config did not reach decompiler")
    check("multiprocessing (2 workers)" in text + log, "Tier 2 was not used")
    check("total=8, ok=8, skip=0, bad_header=0, error=0" in log,
          "Missing successful decompilation counts")
    check((game / "unren_fixture_00.rpy.org").read_bytes() ==
          b"# Preserve existing source before decompilation\r\n", "RPY source backup damaged")
    py_script(python, ASSETS / "decompile_checks.py", "verify", game)
    print("PASS %s --norestart + option 2 CAB + Tier 2 decompile counts" % tag, flush=True)
    batch(folder, script, "rx\r\nx\r\n")
    check(original_rpy.read_bytes() == b"# Preserve existing source before decompilation\r\n",
          "Original RPY source not restored")
    for name, digest in originals.items():
        check(hashlib.sha256((game / name).read_bytes()).digest() == digest, "Restore corruption")
        check(not (game / (name + ".org")).exists(), "Restore left backup")
    for ext in ("rpy", "rpyc"):
        write(game / ("backup & test!." + ext + ".org"), "backup bytes\n")
    batch(folder, script, "1sx\r\nx\r\n")
    check(not list(game.rglob("*.org")), "Delete backups left .org files")
    check((game / "rpa3/large.bin").read_bytes() == large, "Delete backups damaged extracted output")
    print("PASS %s menus r/s restore/delete" % tag, flush=True)


def label_body(label):
    start = SOURCE.index("\n:" + label + "\r\n") + 1
    match = re.search(r"(?m)^:[^:]", SOURCE[start + len(label) + 2:])
    end = start + len(label) + 2 + match.start() if match else len(SOURCE)
    return SOURCE[start:end]


def config_metadata():
    folder = HOME / "contracts"
    folder.mkdir()
    cfg = folder / "UnRen-cfg.txt"
    config(cfg)
    harness = folder / "config.bat"
    labels = "".join(label_body(n) for n in
                     ("unren_load_config", "unren_config_entry", "unren_config_parsed"))
    write(harness, '@echo off\nsetlocal EnableDelayedExpansion\n'
          'set "UNREN_CFG=%~1"\ncall :unren_load_config\n'
          'echo RESULT=!CTIME!,!UNREN_PROCESSES!,!UNREN_EXTRACT_THREADS!\nexit /b\n' + labels)
    result = cmd('"%s" "%s"' % (harness, cfg))
    check("RESULT=1,2,2" in result, "Numeric config parsing failed: " + result)
    write(cfg, 'set "CTIME=invalid"\nset "UNREN_PROCESSES=2&echo INJECTED"\n'
          'set "UNREN_EXTRACT_THREADS=-1"\n')
    env = os.environ.copy()
    env.update(CTIME="7", UNREN_PROCESSES="3", UNREN_EXTRACT_THREADS="4")
    result = cmd('"%s" "%s"' % (harness, cfg), env=env)
    check("RESULT=7,3,4" in result and "INJECTED" not in result, "Invalid config accepted")
    harness = folder / "metadata.bat"
    write(harness, '@echo off\nsetlocal EnableDelayedExpansion\n'
          'set "PWRSHELL=%SystemRoot%\\System32\\WindowsPowerShell\\v1.0\\powershell.exe"\n'
          'set "UNREN_TMP=%~dp0"\nset "UNRENLOG=%~dp0metadata.log"\n'
          'set "UNREN_UPDATE_META=%~1"\ncall :unren_update_metadata\n'
          'echo RESULT=!forall_url!\nexit /b\n' + label_body("unren_update_metadata"))
    url = "https://github.com/Lurmel/UnRen-forall/releases/download/v9.4/UnRen.zip"
    valid = 'set "forall_url=%s"\n' % url
    cases = [(valid, url), ("# comment\n\n" + valid, url), ("", ""),
             (valid * 2, ""), (valid.replace("https:", "http:"), ""),
             (valid.replace("Lurmel", "attacker"), ""),
             (valid.replace("v9.4", ".."), ""),
             (valid.rstrip() + " & echo BAD\n", ""),
             (valid + "#" * (65536 - len(valid)), url),
             (valid + "#" * (65537 - len(valid)), "")]
    for i, (body, expected) in enumerate(cases):
        meta = folder / ("meta%d.txt" % i)
        meta.write_bytes(body.encode("ascii"))
        output = cmd('"%s" "%s"' % (harness, meta))
        match = re.search(r"(?m)^RESULT=(.*)\r?$", output)
        check(match is not None and match.group(1).strip() == expected,
              "Metadata schema/size case %d failed: %s" % (i, output))
    check(not (folder / "UnRen-link.url").exists(), "Metadata temp URL leaked")


def helpers(tag, python):
    output = run([python, str(ASSETS / "helper_checks.py"), str(ASSETS), str(HOME / ("helpers-" + tag))], timeout=70)
    print(output.strip(), flush=True)


def cab_fallback(tag, python):
    kind = "modern" if tag == "Py3.11" else "legacy"
    target = ASSETS / kind
    target.mkdir()
    package = target / "decompiler"
    package.mkdir()
    text = run([str(Path(os.environ["SystemRoot"]) / "System32/expand.exe"), "-F:*",
                str(ASSETS / (kind + ".cab")), str(package)])
    for name in ("unrpyc.py", "deobfuscate.py"):
        shutil.move(str(package / name), str(target / name))
    check((target / "unrpyc.py").is_file(), "CAB missing unrpyc.py: " + text)
    check((target / "decompiler").is_dir(), "CAB missing decompiler package")
    output = run([python, str(ASSETS / "decompile_checks.py"), "fallback",
                  str(HOME / ("fallback-" + tag)), str(ASSETS), str(target)], timeout=65)
    print(output.strip(), flush=True)


def main():
    sys.stdout.reconfigure(encoding="utf-8", errors="backslashreplace")
    sys.stderr.reconfigure(encoding="utf-8", errors="backslashreplace")
    check(os.name == "nt", "This suite must execute live on Windows")
    check(sys.version_info[:2] == (3, 11), "Suite orchestrator must use Python 3.11")
    py2 = r"C:\Python27\python.exe"
    check(Path(py2).is_file(), "Python 2.7.18 missing")
    check("2.7.18" in run([py2, "-V"]), "Expected Python 2.7.18")
    check(not HOME.exists(), "Fixture root already exists; refusing to delete unrelated data")
    ASSETS.mkdir(parents=True)
    run(["reg", "add", r"HKCU\Software\UnRen", "/v", "Thanks", "/t", "REG_DWORD", "/d", "1", "/f"])
    report("payload UTF-8/CRLF/ANSI/Base64 invariants", payloads)
    if not RESULTS[-1][1]:
        return 1
    write(ASSETS / "helper_checks.py", HELPER_CHECKS)
    write(ASSETS / "decompile_checks.py", DECOMPILE_CHECKS)
    write(ASSETS / "syntax.py", SYNTAX_CHECK)
    with concurrent.futures.ThreadPoolExecutor(max_workers=5) as pool:
        tasks = [pool.submit(report, "config + metadata schema/64KiB bounds", config_metadata)]
        for tag, python in (("Py3.11", sys.executable), ("Py2.7", py2)):
            tasks.append(pool.submit(report, tag + " live menu regression", lambda t=tag, p=python: menu_checks(t, p)))
            tasks.append(pool.submit(report, tag + " RPA/WOS/choiceEx boundaries", lambda t=tag, p=python: helpers(t, p)))
            tasks.append(pool.submit(report, tag + " CAB + Tier 3", lambda t=tag, p=python: cab_fallback(t, p)))
        for task in tasks:
            task.result()
    report("TEMP cleanup", lambda: check(not list(Path(tempfile.gettempdir()).glob("UnRen_*")),
                                         "Leftover UnRen_* directories: " + str(list(Path(tempfile.gettempdir()).glob("UnRen_*")))))
    print("\nWINDOWS REGRESSION RESULTS", flush=True)
    for name, passed in RESULTS:
        print(("PASS " if passed else "FAIL ") + name, flush=True)
    return 0 if all(passed for _, passed in RESULTS) else 1


if __name__ == "__main__":
    sys.exit(main())
