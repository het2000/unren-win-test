@echo off

:: Original Author:
:: UnRen.bat by Sam - https://f95zone.com/members/sam.7899/ ^& Gideon - https://f95zone.to/members/gideon.21585/
:: https://f95zone.to/threads/unren-bat-v1-0-11d-rpa-extractor-rpyc-decompiler-console-developer-menu-enabler.3083/

:: Modified by VepsrP - https://f95zone.to/members/vepsrp.329951/
:: https://f95zone.to/threads/unrengui-unren-forall-v9-4-unren-powershell-forall-v9-4-unren-old.92717/

:: UnRen-forall.bat - Unified High-Speed UnRen Script for Ren'Py <= 7 & >= 8
:: Based on UnRen-forall/legacy/current by JoeLurmel @ f95zone.to, https://f95zone.to/threads/92717/post-17110063/
:: This script is licensed under GNU GPL v3 — see LICENSE for details

:: Purpose:
:: Unified single-file toolkit to extract RPA/SVAC/JAS archives and decompile RPYC files at multi-core speed.

:: Using:
:: unren_rpa - Unified multi-threaded RPA/SVAC/JAS/IL/renpy.loader extractor (Py 2.7 + 3.x)
:: unren_rpyc_runner - Multi-core RPYC version detector & parallel decompiler driver (Py 2.7 + 3.x)
:: unrpyc - https://github.com/CensoredUsername/unrpyc (v1.3.2 & v2.0.4)


python -E -c "import os;print('UNREN_EARLY setlocal DisableDelayedExpansi',os.lseek(0,0,1))"
setlocal DisableDelayedExpansion
set "UNREN_SELF=%~f0"
set "SCRIPTDIR=%~dp0"
set "SCRIPTNAME=%~nx0"
set "BASENAME=%~n0"
set "UNREN_CWD=%CD%"
set "UNREN_START_ARG1=%~1"
set "UNREN_START_ARG2=%~2"
set "UNREN_START_ARG3=%~3"
set "TEMPDIR=%~1"
if "%~1" == "--norestart" (
    set "TEMPDIR=%~2"
    set "UNREN_START_ARG2=%~3"
    set "UNREN_START_ARG3=%~4"
)
if "%~1" == "--norelaunch" (
    set "TEMPDIR=%~2"
    set "UNREN_START_ARG2=%~3"
    set "UNREN_START_ARG3=%~4"
)
set "UNREN_EMPTY="
set "UNREN_PYBOOT=import sys,os,ctypes,runpy;from ctypes import wintypes;c=ctypes.windll.kernel32.GetCommandLineW;c.restype=wintypes.LPWSTR;p=ctypes.windll.shell32.CommandLineToArgvW;p.argtypes=[wintypes.LPCWSTR,ctypes.POINTER(ctypes.c_int)];p.restype=ctypes.POINTER(wintypes.LPWSTR);n=ctypes.c_int();v=p(c(),ctypes.byref(n));a=[v[i] for i in range(n.value)];sys.argv=a[a.index('-c')+2:];sys.stdout=__import__('codecs').getwriter('utf-8')(sys.stdout) if sys.version_info[0]==2 else sys.stdout;sys.stderr=__import__('codecs').getwriter('utf-8')(sys.stderr) if sys.version_info[0]==2 else sys.stderr;sys.path.insert(0,os.path.dirname(sys.argv[0]));runpy.run_path(sys.argv[0],run_name='__main__')"
setlocal EnableDelayedExpansion
python -E -c "import os;print('UNREN_STAGE before-chcp',os.lseek(0,0,1))"
:: Get the current code page
for /f "tokens=2 delims=:" %%a in ('""!SystemRoot!\System32\chcp.com""') do set "OLD_CP=%%a"
:: Switch to code page 65001 for UTF-8
"!SystemRoot!\System32\chcp.com" 65001 >nul
python -E -c "import os;print('UNREN_STAGE after-chcp',os.lseek(0,0,1))"
if not defined TEMP (
    echo(Fatal: TEMP environment variable is not defined.>&2
    endlocal & endlocal & exit /b 1
)
if not exist "!TEMP!\." (
    echo(Fatal: TEMP directory does not exist: "!TEMP!".>&2
    endlocal & endlocal & exit /b 1
)
set "unren_tmp_base=!TEMP!"
if "!unren_tmp_base:~-1!" == "\" set "unren_tmp_base=!unren_tmp_base:~0,-1!"
set "UNREN_TMP="
for /l %%T in (1,1,8) do (
    if not defined UNREN_TMP (
        set "unren_try_tmp=!unren_tmp_base!\UnRen_!RANDOM!!RANDOM!_!RANDOM!!RANDOM!"
        mkdir "!unren_try_tmp!" 2>nul && set "UNREN_TMP=!unren_try_tmp!"
    )
)
set "unren_tmp_base="
set "unren_try_tmp="
if not defined UNREN_TMP (
    echo(Fatal: Failed to create private temp directory.>&2
    endlocal & endlocal & exit /b 1
)
if not exist "!UNREN_TMP!\." (
    echo(Fatal: Private temp directory does not exist: "!UNREN_TMP!".>&2
    endlocal & endlocal & exit /b 1
)


:: DO NOT MODIFY BELOW THIS LINE unless you know what you're doing
:: Define various global names
set "NAME=forall"
set "VERSION=v9.9.0-turbo"
title UnRen-!NAME!.bat - !VERSION!
set "URL_REF=https://f95zone.to/threads/92717/post-17110063/"
set "UPD_TDIR=!UNREN_TMP!\UnRenUpdate"
set "UNRENLOG=!UNREN_TMP!\!BASENAME!.log"
set "REGEXE=!SystemRoot!\System32\reg.exe"


:: Initializing debug mode
set "DEBUG_STDOUT=nul"
set "DEBUGLEVEL=0"
set "NOCLS=0"
if exist "!UNRENLOG!" del /f /q "!UNRENLOG!" >nul

:: Definition of reusable texts not language dependent
set "GRY=[90m"
set "RED=[91m"
set "ORG=[38;5;208m"
set "GRE=[92m"
set "YEL=[93m"
set "MAG=[95m"
set "CYA=[96m"
set "RES=[0m"

set "EMPTY=[      ]"
set "NOK=[  !RED!NOK!RES! ]"
set "OK=[  !GRE!OK!RES!  ]"
set "SKIP=[ !CYA!SKIP!RES! ]"
set "WARN=[ !ORG!WARN!RES! ]"
set "INFO=[ !CYA!INFO!RES! ]"


:: Set default values
set "MDEFS=acefg"
set "MDEFS2=12acefg"
set "_7ZIPLOC=!ProgramFiles!\7-Zip\7z.exe"
set "CTIME=5"
set "PROCESSALL=0"
set "OVERWRITE=0"
set "NOBACKUP=0"
:: External configuration file for LNG, MDEFS, MDEFS2 and CTIME.
set "UNREN_CFG=!SCRIPTDIR!UnRen-cfg.txt"
set "OLD_UNREN_CFG=!SCRIPTDIR!UnRen-cfg.bat"
if exist "!OLD_UNREN_CFG!" if not exist "!UNREN_CFG!" (
    move /y "!OLD_UNREN_CFG!" "!UNREN_CFG!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
)
:: Load external configuration without executing path data through CALL.
if exist "!UNREN_CFG!" call :unren_load_config

:: Defined from external configuration file
if defined LNG call :lngtest

python -E -c "import os;print('UNREN_STAGE before-language',os.lseek(0,0,1))"
if not defined LNG call :CheckLanguage

python -E -c "import os;print('UNREN_EARLY call CheckPowershell',os.lseek(0,0,1))"
call :CheckPowershell

python -E -c "import os;print('UNREN_EARLY  Instant timestamp',os.lseek(0,0,1))"
:: Instant timestamp without spawning wmic.exe or powershell.exe
set "formatted_date=!DATE!"
set "formatted_time=!TIME: =0!"
set "formatted_time=!formatted_time:~0,8!"


:: Start the Log
>> "!UNRENLOG!" echo.
echo(UnRen-!NAME!.bat !VERSION!, started on !formatted_date! at !formatted_time! >> "!UNRENLOG!"
>> "!UNRENLOG!" echo.


set "ANYKEY.en=Press any key to exit"
set "ANYKEY.fr=Appuyez sur une touche pour quitter"
set "ANYKEY.es=Presione cualquier tecla para salir"
set "ANYKEY.it=Premere un tasto per uscire"
set "ANYKEY.de=Drücken Sie eine beliebige Taste, um zu beenden"
set "ANYKEY.ru=Нажмите любую клавишу для выхода"
set "ANYKEY.zh=按任意键退出"

:: Specific check for Windows 7, as it does not support ANSI colors by default.
::If Ansicon is not installed, display a warning message and exit the script.
for /f "tokens=4-5 delims=. " %%i in ('ver') do set "OSVERS=%%i.%%j"
if "!OSVERS!" == "6.1" (
    if exist "!SystemRoot!\ansicon.exe" (
        "!SystemRoot!\ansicon.exe" -i 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    ) else (
        set "ansmsg1.en=Warning: ANSI colors not supported on Windows 7 without Ansicon."
        set "ansmsg1.fr=Attention : les couleurs ANSI ne sont pas prises en charge sur Windows 7 sans Ansicon."
        set "ansmsg1.es=Advertencia: Colores ANSI no soportados en Windows 7 sin Ansicon."
        set "ansmsg1.it=Attenzione: colori ANSI non supportati su Windows 7 senza Ansicon."
        set "ansmsg1.de=Warnung: ANSI Farben nicht unterstuetzt auf Windows 7 ohne Ansicon."
        set "ansmsg1.ru=Предупреждение: ANSI-цвета не поддерживаются на Windows 7 без Ansicon."
        set "ansmsg1.zh=注意：Windows 7 无 Ansicon 不支持 ANSI 颜色。"

        set "ansmsg2.en=Please download Ansicon from https://github.com/adoxa/ansicon/releases"
        set "ansmsg2.fr=Veuillez télécharger Ansicon depuis https://github.com/adoxa/ansicon/releases"
        set "ansmsg2.es=Por favor, descargue Ansicon desde https://github.com/adoxa/ansicon/releases"
        set "ansmsg2.it=Per favore, scarica Ansicon da https://github.com/adoxa/ansicon/releases"
        set "ansmsg2.de=Bitte laden Sie Ansicon von https://github.com/adoxa/ansicon/releases herunter"
        set "ansmsg2.ru=Пожалуйста, загрузите Ansicon с https://github.com/adoxa/ansicon/releases"
        set "ansmsg2.zh=请从 https://github.com/adoxa/ansicon/releases 下载 Ansicon"

        set "ansmsg3.en=Extract x86/x64 directory content to !SystemRoot! and it will be used automatically."
        set "ansmsg3.fr=Extrayez le contenu du répertoire x86/x64 dans !SystemRoot! et il sera utilisé automatiquement."
        set "ansmsg3.es=Extraiga el contenido del directorio x86/x64 a !SystemRoot! y se usara automaticamente."
        set "ansmsg3.it=Estrae il contenuto del cartella x86/x64 in !SystemRoot! e verra' usato automaticamente."
        set "ansmsg3.de=Extrahieren Sie den Inhalt des Verzeichnisses x86/x64 in !SystemRoot! und es wird automatisch verwendet."
        set "ansmsg3.ru=Извлеките содержимое каталога x86/x64 в !SystemRoot! и он будет использоваться автоматически."
        set "ansmsg3.zh=将 x86/x64 目录内容提取到 !SystemRoot! 并且它将自动使用。"

        echo.
        echo(!ansmsg1.%LNG%!
        echo.
        echo(!ansmsg2.%LNG%!
        echo(!ansmsg3.%LNG%!
        echo.
        pause>nul|set /p=".      !ANYKEY.%LNG%!..."

        set "UNREN_A1=3"
        call :exitn
    )
)


:: Definition of reusable texts
:: language dependent here, defined for each supported language.
:: The script will use the appropriate one based on the detected or selected language.
set "ARIGHT.en=Please run this script as an administrator to add the entry."
set "ARIGHT.fr=Veuillez exécuter ce script en tant qu'administrateur pour ajouter l'entrée."
set "ARIGHT.es=Por favor, ejecute este script como administrador para agregar la entrada."
set "ARIGHT.it=Per favore, esegui questo script come amministratore per aggiungere la voce."
set "ARIGHT.de=Bitte führen Sie dieses Skript als Administrator aus, um den Eintrag hinzuzufügen."
set "ARIGHT.ru=Пожалуйста, запустите этот скрипт от имени администратора, чтобы добавить элемент."
set "ARIGHT.zh=请以管理员身份运行此脚本以添加条目。"

set "FDELETE.en=Failed to delete:"
set "FDELETE.fr=Échec de la suppression :"
set "FDELETE.es=No se pudo eliminar:"
set "FDELETE.it=Impossibile eliminare:"
set "FDELETE.de=Fehler beim Löschen von:"
set "FDELETE.ru=Не удалось удалить:"
set "FDELETE.zh=无法删除："

set "FCREATE.en=Failed to create:"
set "FCREATE.fr=Impossible de créer :"
set "FCREATE.es=No se pudo crear:"
set "FCREATE.it=Impossibile creare:"
set "FCREATE.de=Die Erstellung von ist fehlgeschlagen:"
set "FCREATE.ru=Не удалось создать:"
set "FCREATE.zh=创建失败："

set "FMOVE.en=Failed to move:"
set "FMOVE.fr=Impossible de déplacer :"
set "FMOVE.es=No se pudo mover:"
set "FMOVE.it=Impossibile spostare:"
set "FMOVE.de=Fehler beim Verschieben von:"
set "FMOVE.ru=Не удалось переместить:"
set "FMOVE.zh=移动失败："

set "APRESENT.en=Option already installed."
set "APRESENT.fr=Option déjà installée."
set "APRESENT.it=Opzione già installata."
set "APRESENT.es=Opci&oacute;n ya instalada."
set "APRESENT.de=Option bereits installiert."
set "APRESENT.ru=Опция уже установлена."
set "APRESENT.zh=选项已安装。"

set "TWRM.en=This will remove:"
set "TWRM.fr=Cela supprimera :"
set "TWRM.it=Questo rimuoverà:"
set "TWRM.es=Esto eliminará:"
set "TWRM.de=Dies wird entfernen:"
set "TWRM.ru=Это удалит:"
set "TWRM.zh=这将移除："

set "TWADD.en=This will add:"
set "TWADD.fr=Cela ajoutera:"
set "TWADD.it=Questo aggiungerà:"
set "TWADD.es=Esto añadirá:"
set "TWADD.de=Dies wird hinzufügen:"
set "TWADD.ru=Это добавит:"
set "TWADD.zh=这将添加："

set "INCASEOF.en=In case of problem, please refer to:"
set "INCASEOF.fr=En cas de problème, veuillez vous référer à :"
set "INCASEOF.it=In caso di problemi, si prega di fare riferimento a:"
set "INCASEOF.es=En caso de problemas, consulte:"
set "INCASEOF.de=Im Falle von Problemen wenden Sie sich bitte an:"
set "INCASEOF.ru=В случае проблемы обратитесь к:"
set "INCASEOF.zh=如果出现问题，请参考："

set "INCASEDEL.en=In case of problem, delete the following files/dirs:"
set "INCASEDEL.fr=En cas de problème, supprimez le(s) fichier(s)/répertoire(s) suivants :"
set "INCASEDEL.it=In caso di problemi, eliminare i seguenti file/directory:"
set "INCASEDEL.es=En caso de problemas, elimine los siguientes archivos/directorios:"
set "INCASEDEL.de=Im Falle von Problemen löschen Sie die folgenden Dateien/Verzeichnisse:"
set "INCASEDEL.ru=В случае проблемы удалите следующие файлы/каталоги:"
set "INCASEDEL.zh=如果出现问题，请删除以下文件/目录："

set "UNDWNLD.en=Unable to download:"
set "UNDWNLD.fr=Impossible de télécharger :"
set "UNDWNLD.es=No se puede descargar:"
set "UNDWNLD.it=Impossibile scaricare:"
set "UNDWNLD.de=Download nicht möglich:"
set "UNDWNLD.ru=Не удалось загрузить:"
set "UNDWNLD.zh=无法下载："

set "UNINSTALL.en=Unable to install:"
set "UNINSTALL.fr=Impossible d'installer :"
set "UNINSTALL.es=No se puede instalar:"
set "UNINSTALL.it=Impossibile installare:"
set "UNINSTALL.de=Installation nicht möglich:"
set "UNINSTALL.ru=Не удалось установить:"
set "UNINSTALL.zh=无法安装："

set "UNEXTRACT.en=Unable to extract:"
set "UNEXTRACT.fr=Impossible d'extraire :"
set "UNEXTRACT.es=No se puede extraer:"
set "UNEXTRACT.it=Impossibile estrarre:"
set "UNEXTRACT.de=Fehler beim Herunterladen von:"
set "UNEXTRACT.ru=Не удалось извлечь:"
set "UNEXTRACT.zh=无法提取："

set "FNOTFOUND.en=File not found:"
set "FNOTFOUND.fr=Fichier introuvable :"
set "FNOTFOUND.es=Archivo no encontrado:"
set "FNOTFOUND.it=File non trovato:"
set "FNOTFOUND.de=Datei nicht gefunden:"
set "FNOTFOUND.ru=Файл не найден:"
set "FNOTFOUND.zh=找不到文件："

set "ENTERYN.en=Enter [Y/N] (default N):"
set "ENTERYN.fr=Entrez [O/N] (par défaut N) :"
set "ENTERYN.es=Ingrese [S/N] (predeterminado N):"
set "ENTERYN.it=Inserisci [S/N] (predefinito N):"
set "ENTERYN.de=Geben Sie [J/N] ein (Standard N):"
set "ENTERYN.ru=Введите [Y/N] (по умолчанию N):"
set "ENTERYN.zh=输入 [Y/N]（默认 N）："

set "CLEANUP.en=Cleaning up temporary files"
set "CLEANUP.fr=Nettoyage des fichiers temporaires"
set "CLEANUP.es=Limpiando archivos temporales"
set "CLEANUP.it=Pulizia dei file temporanei"
set "CLEANUP.de=Bereinigen temporärer Dateien"
set "CLEANUP.ru=Очистка временных файлов"
set "CLEANUP.zh=清理临时文件"

set "UNACONT.en=Unable to continue."
set "UNACONT.fr=Impossible de continuer."
set "UNACONT.es=No se puede continuar."
set "UNACONT.it=Impossibile continuare."
set "UNACONT.de=Kann nicht fortgesetzt werden."
set "UNACONT.ru=Не удалось продолжить."
set "UNACONT.zh=无法继续。"

set "NOTFOUND.en=No file(s) found"
set "NOTFOUND.fr=Pas de fichier(s) trouvé(s)"
set "NOTFOUND.es=No se han encontrado archivos(s)"
set "NOTFOUND.it=Nessun file trovato"
set "NOTFOUND.de=Keine Datei(en) gefunden"
set "NOTFOUND.ru=Файл(ы) не найден(ы)"
set "NOTFOUND.zh=找不到檔案"

set "LOGCHK.en=Please check the "!UNRENLOG!" for details."
set "LOGCHK.fr=Veuillez consulter le "!UNRENLOG!" pour plus de détails."
set "LOGCHK.es=Por favor, consulte el "!UNRENLOG!" para más detalles."
set "LOGCHK.it=Controlla il "!UNRENLOG!" per ulteriori dettagli."
set "LOGCHK.de=Bitte überprüfen Sie das "!UNRENLOG!" auf Einzelheiten."
set "LOGCHK.ru=Пожалуйста, проверьте "!UNRENLOG!" для получения дополнительных сведений."
set "LOGCHK.zh=请查看 "!UNRENLOG!" 以了解详情。"

set "UNIT.en=bytes"
set "UNIT.fr=octets"
set "UNIT.es=bytes"
set "UNIT.it=byte"
set "UNIT.de=Bytes"
set "UNIT.ru=байт"
set "UNIT.zh=字节"
:: End of reusable texts


:: Check if it's launched with Windows Terminal, and relaunch with correct size if not
set "NEW_COLS=110"
set "NEW_LINES=60"
set /a "NEW_LINES_UP=!NEW_LINES!+5"
if defined WT_SESSION if not "!UNREN_START_ARG1!" == "--norelaunch" if not "!UNREN_START_ARG1!" == "--norestart" (
    REM To avoid infinite loop in case of wrong relaunch argument, we check if the second argument is --norelaunch and skip the relaunch if it's the case.
    set "UNREN_REL_DIR="
    if defined TEMPDIR set "UNREN_REL_DIR=!TEMPDIR:"=!"
    if defined UNREN_REL_DIR if "!UNREN_REL_DIR:~-1!" == "\" set "UNREN_REL_DIR=!UNREN_REL_DIR!."
    if defined UNREN_TMP if exist "!UNREN_TMP!\." rd /s /q "!UNREN_TMP!" >nul 2>&1
    wt.exe --size !NEW_COLS!,!NEW_LINES! "!SystemRoot!\System32\cmd.exe" /d /v:off /s /c ""%%UNREN_SELF%%" --norelaunch "%%UNREN_REL_DIR%%" "%%UNREN_START_ARG2%%" "%%UNREN_START_ARG3%%""
    REM start "%SCRIPTNAME%" "%SystemRoot%\System32\cmd.exe" /c ""!UNREN_SELF!" --norelaunch""
    endlocal & endlocal & exit /b
)

python -E -c "import os;print('UNREN_EARLY if not defined WT_SESSION (',os.lseek(0,0,1))"
if not defined WT_SESSION (
    REM Set the cmd screen size with backup of old settings
    set "count=0"
    for /f "tokens=*" %%A in ('""!SystemRoot!\System32\mode.com" con"') do (
        REM Split the line into tokens
        for %%B in (%%A) do (
            set "val=%%B"
            REM Check if it's a number
            echo(!val! |  "!SystemRoot!\System32\findstr.exe" /r "[0-9][0-9]" >nul
            if !errorlevel! EQU 0 (
                set /a count+=1
                if !count! EQU 1 (
                    set "ORIG_LINES=!val!"
                )
                if !count! EQU 2 (
                    set "ORIG_COLS=!val!"
                )
            )
        )
    )
    "!SystemRoot!\System32\mode.com" con: cols=!NEW_COLS! lines=!NEW_LINES_UP! 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    "!SystemRoot!\System32\mode.com" con: cols=!NEW_COLS! lines=!NEW_LINES! 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
)

:: Run only one time
python -E -c "import os;print('UNREN_EARLY thanks',os.lseek(0,0,1))"
:thanks
set "thanks1.en=A font must be installed to display the script correctly."
set "thanks1.fr=Une police doit être installée pour afficher correctement le script."
set "thanks1.es=Se debe instalar una fuente para mostrar correctamente el script."
set "thanks1.it=È necessario installare un font per visualizzare correttamente lo script."
set "thanks1.de=Eine Schriftart muss installiert werden, um das Skript korrekt anzuzeigen."
set "thanks1.ru=Для правильного отображения скрипта необходимо установить шрифт."
set "thanks1.zh=必须安装字体才能正确显示脚本。"

set "thanks2.en=Please click Yes on the administrator prompt that will follow."
set "thanks2.fr=Veuillez cliquer sur Oui à l'invite d'administrateur qui suivra."
set "thanks2.es=Haga clic en Sí en el aviso de administrador que seguirá."
set "thanks2.it=Fare clic su Sì al prompt dell'amministratore che seguirà."
set "thanks2.de=Bitte klicken Sie auf Ja in der Administratoraufforderung, die folgen wird."
set "thanks2.ru=Пожалуйста, нажмите Да в появившемся запросе администратора."
set "thanks2.zh=请在随后的管理员提示中单击“是”。"

set "thanks3.en=Font installed, please restart the script."
set "thanks3.fr=Police installée, veuillez relancer le script."
set "thanks3.es=Fuente instalada, por favor reinicie el script."
set "thanks3.it=Font installato, si prega di riavviare lo script."
set "thanks3.de=Schriftart installiert, bitte starten Sie das Skript neu."
set "thanks3.ru=Шрифт установлен, пожалуйста, перезапустите скрипт."
set "thanks3.zh=字体已安装，请重新启动脚本。"

::Force the Thanks dsplay for debug.
::%REGEXE% delete "HKCU\Software\UnRen" /va /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"

:: Install the fonts if it's not already done, and add registry entry for console to be able to use it.
:: Delete the previous entry of UnRen, to force the Thanks display at the first launch after the installation, and not on every launch.
if exist "!SCRIPTDIR!\fonts\unifont-16.0.04.ttf" if not exist "!SystemRoot!\Fonts\unifont-16.0.04.ttf" (
    "!REGEXE!" query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Console\TrueTypeFont" /f "Unifont Moyen" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    if !errorlevel! neq 0 (
        "!SystemRoot!\System32\net.exe" session 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
        if !errorlevel! neq 0 (
            echo("!thanks1.%LNG%!"
            echo("!thanks2.%LNG%!"
            pause
            set "UNREN_CMD_EXE=!SystemRoot!\System32\cmd.exe"
            set "UNREN_ELEV_DIR="
            if defined TEMPDIR set "UNREN_ELEV_DIR=!TEMPDIR:"=!"
            if defined UNREN_ELEV_DIR if "!UNREN_ELEV_DIR:~-1!" == "\" set "UNREN_ELEV_DIR=!UNREN_ELEV_DIR!."
            "!PWRSHELL!" -NoProfile -Command "$q=[char]34; $pct=[char]37; $enc=[Text.Encoding]::Unicode; $names=@('UNREN_SELF','UNREN_ELEV_DIR','UNREN_START_ARG2','UNREN_START_ARG3'); $s=''; foreach($n in $names){$v=[Environment]::GetEnvironmentVariable($n); $b=[Convert]::ToBase64String($enc.GetBytes([string]$v)); $s+='$env:'+$n+'=[Text.Encoding]::Unicode.GetString([Convert]::FromBase64String('''+$b+'''));'}; $s+='& ($env:SystemRoot+''\System32\cmd.exe'') /d /v:off /s /c '+[char]39+$q+$q+$pct+'UNREN_SELF'+$pct+$q+' '+$q+$pct+'UNREN_ELEV_DIR'+$pct+$q+' '+$q+$pct+'UNREN_START_ARG2'+$pct+$q+' '+$q+$pct+'UNREN_START_ARG3'+$pct+$q+$q+[char]39; $b=[Convert]::ToBase64String($enc.GetBytes($s)); Start-Process -FilePath (Get-Process -Id $PID).Path -ArgumentList ('-NoProfile -EncodedCommand '+$b) -WorkingDirectory $env:UNREN_CWD -Verb RunAs -ErrorAction Stop"
            if errorlevel 1 (
                echo(Could not restart UnRen with administrator rights.
                pause
            )
            set "UNREN_CMD_EXE="
            set "UNREN_ELEV_DIR="
            if defined UNREN_TMP if exist "!UNREN_TMP!\." rd /s /q "!UNREN_TMP!" >nul 2>&1
            endlocal & endlocal & exit /b
        )
        copy /y "!SCRIPTDIR!\fonts\unifont-16.0.04.ttf" "!SystemRoot!\Fonts" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
        "!REGEXE!" add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Console\TrueTypeFont" /v "000" /t REG_SZ /d "Unifont Moyen" /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
        set "UNREN_FONT_PATH=!SystemRoot!\Fonts\unifont-16.0.04.ttf"
        "!PWRSHELL!" -NoProfile -Command "Add-Type -TypeDefinition 'using System; using System.Runtime.InteropServices; public class FontInstaller {[DllImport(\"gdi32.dll\")]public static extern int AddFontResource(string lpFileName);[DllImport(\"user32.dll\")]public static extern int SendMessage(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);}';[FontInstaller]::AddFontResource($env:UNREN_FONT_PATH);[FontInstaller]::SendMessage([IntPtr]0xFFFF, 0x001D, [IntPtr]0, [IntPtr]0);"
        set "UNREN_FONT_PATH="
        echo("!thanks3.%LNG%!"
        pause>nul|set /p=".      !ANYKEY.%LNG%!..."
        if defined UNREN_TMP if exist "!UNREN_TMP!\." rd /s /q "!UNREN_TMP!" >nul 2>&1
        endlocal & endlocal & exit /b
    ) else (
        REM %REGEXE% delete "HKCU\Software\UnRen" /va /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    )
)
"!REGEXE!" query "HKCU\Software\UnRen" /v Thanks 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if !errorlevel! EQU 0 (
    goto :nothanks
)

:: Check if already restarted
if "!UNREN_START_ARG1!" == "--norestart" (
    shift
    goto :already_restarted
)

:: Save cmd.exe parameters for later use
for /f "tokens=2*" %%A in ('""!REGEXE!" query "HKCU\Console" /v FaceName 2^>nul"') do set "OLD_FACE=%%B"
for /f "tokens=2*" %%A in ('""!REGEXE!" query "HKCU\Console" /v FontSize 2^>nul"') do set "OLD_SIZE=%%B"
for /f "tokens=2*" %%A in ('""!REGEXE!" query "HKCU\Console" /v FontFamily 2^>nul"') do set "OLD_FAMILY=%%B"
for /f "tokens=2*" %%A in ('""!REGEXE!" query "HKCU\Console" /v FontWeight 2^>nul"') do set "OLD_WEIGHT=%%B"

:: Set "DejaVu Sans Mono" font for better display of the message.
:: This is done by adding registry entries. The script will be relaunched with the new settings,
:: and the old settings will be restored at the end of the script.
"!REGEXE!" add "HKCU\Console" /v FaceName /t REG_SZ /d "Unifont Moyen" /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
"!REGEXE!" add "HKCU\Console" /v FontSize /t REG_DWORD /d 0x000E0010 /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
"!REGEXE!" add "HKCU\Console" /v FontFamily /t REG_DWORD /d 0x00000040 /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
"!REGEXE!" add "HKCU\Console" /v FontWeight /t REG_DWORD /d 0x00000190 /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"

:: Not relaunched yet → relaunch
set "UNREN_REL_DIR="
if defined TEMPDIR set "UNREN_REL_DIR=!TEMPDIR:"=!"
if defined UNREN_REL_DIR if "!UNREN_REL_DIR:~-1!" == "\" set "UNREN_REL_DIR=!UNREN_REL_DIR!."
if defined UNREN_TMP if exist "!UNREN_TMP!\." rd /s /q "!UNREN_TMP!" >nul 2>&1
start "!SCRIPTNAME!" "!SystemRoot!\System32\cmd.exe" /d /v:off /s /c ""%%UNREN_SELF%%" --norestart "%%UNREN_REL_DIR%%" "%%LNG%%" "%%UNREN_START_ARG3%%""
endlocal & endlocal & exit /b

:already_restarted
set "thanks4.en=May the Force be with those who support me:"
set "thanks4.fr=Que la Force soit avec celles et ceux qui me soutiennent :"
set "thanks4.es=Que la Fuerza esté con quienes me apoyan:"
set "thanks4.it=Che la Forza sia con chi mi supporta:"
set "thanks4.de=Möge die Macht mit denen sein, die mich unterstützen:"
set "thanks4.ru=Пусть Сила будет с теми, кто поддерживает меня:"
set "thanks4.zh=愿原力与你们这些支持我的人同在："

set "thanks5.en=Like the Force, I'm grateful to all who support me on f95zone. Thank you"
set "thanks5.fr=Comme la Force, je remercie tous ceux qui me soutiennent sur f95zone. Merci"
set "thanks5.es=Como la Fuerza, estoy agradecido a todos los que me apoyan en f95zone. Gracias"
set "thanks5.it=Come la Forza, sono grato a tutti quelli che mi supportano su f95zone. Grazie"
set "thanks5.de=Wie die Macht, bin ich dankbar zu allen, die mich auf f95zone unterstutzen. Danke"
set "thanks5.ru=Как Сила, я благодарен всем, кто поддерживает меня на f95zone. Спасибо"
set "thanks5.zh=就如原力,我深感所有支持我的人。 谢谢"

color 0f
echo.
echo(                         ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠿⠟⣛⣉⣉⣁⣀⡨⣭⣙⠿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⢛⣡⣴⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⣜⢿⡿⠿⠿⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡟⠋⣁⣈⣉⡙⠛⠋⠉⠉⠉⣉⣩⣭⣭⣭⣭⣿⣿⣿⣿⣿⣿⣶⣶⣬⣭⣭⣛⠿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⢋⡴⠿⣻⣿⣷⣶⣶⣶⣾⣿⣿⣿⣿⣿⣛⣻⠿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣶⣝⢻⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠟⠁⢀⣤⠾⠟⠛⠛⠛⠛⠻⠿⢿⣿⣟⠿⠿⠿⠿⠷⠀⠈⠻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⢿⣿⣷⢻⣿⣿⣿⣿⣿⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡏⣠⡾⠋⠀⠠⠶⠶⣶⣶⣶⣶⣿⣿⣿⣿⣷⣤⣤⣤⣤⡤⠄⠀⠙⠿⠿⠿⠿⣿⣿⣿⣿⣿⣷⡻⣿⣆⢿⣿⣿⣿⣿⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡟⣵⣿⣴⠶⠛⠁⣀⣀⣀⣉⠛⠿⠿⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣄⣤⣦⡘⢿⣶⣿⣿⣿⣿⣿⣿⣮⢻⡘⣿⣿⣿⣿⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡟⣼⠟⢋⣤⣶⠾⠿⠿⠿⠿⠿⡿⠦⠀⠀⠀⠀⠠⠴⠒⠲⠿⣿⡀⠀⠁⠀⠀⣙⢿⣿⣿⠻⣷⣍⡛⠿⠻⣷⣷⡘⣿⣿⣿⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡏⣼⠃⣴⣿⣯⠔⣀⣤⣤⡤⠄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠷⠀⠀⠀⠤⣌⠻⣿⣿⡶⣶⣍⡻⣷⣄⠈⢿⣧⠸⣿⣿⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠏⣼⠃⣼⣿⣿⡿⣾⡿⠛⠁⣠⣴⣾⣿⠿⠛⠁⠀⣀⣀⣠⣤⣤⣤⣤⣤⣀⠀⣠⣄⠈⢧⠘⣏⠇⢻⣏⠻⣿⣿⣆⠀⢿⣇⢻⣿⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⣿⣿⣿⡟⢠⠃⠠⠟⣩⡟⠀⠟⢀⣴⣿⣿⣿⢏⣡⡄⢀⣴⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⡈⠃⠀⠀⠀⠙⢷⡀⠙⠿⠀⠸⣿⢸⣿⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⣿⣿⡟⠀⠈⠀⢀⣼⣿⠇⡰⢀⣾⣿⣿⣿⣿⣿⣿⢠⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣧⠀⢰⡀⠀⠀⠀⠃⠀⠀⠀⠀⢿⢸⣿⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⣿⡿⢰⠀⠀⠀⠾⠟⢻⣿⠃⣼⣿⣿⣿⣿⣿⣿⣿⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡆⣿⣷⡀⠀⠀⠀⠀⠀⠀⠀⢸⢀⣿⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⣿⢡⡇⢠⠀⠀⠀⢀⡟⠁⢰⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⣿⣿⡇⠀⠀⠀⠀⠀⠀⠀⠸⢸⣿⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⢃⣿⡓⠛⠀⠀⠀⠀⡄⠀⣼⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡇⠀⠀⠀⠀⠀⠀⠀⠀⣸⣿⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⢸⠛⠋⠀⠀⠀⠀⢰⠁⢠⣿⣿⣯⣴⣶⣤⡉⠙⠛⠛⠛⠿⣿⣿⣿⡿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠃⠀⠀⠀⠀⠀⠀⠀⠀⣿⣿⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⡸⣆⠀⠀⠀⠀⠀⢸⠀⣾⣿⣿⣿⣿⣉⣴⡖⠐⠀⣤⡘⢷⣿⣿⣿⣷⣿⠿⠿⠛⠉⠉⠁⠀⠀⠈⠛⢿⡿⠉⠀⠀⠀⠀⠀⠀⠀⠀⢸⣿⣿⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⢱⡯⠴⠒⠀⢀⣇⠀⢰⣿⣿⣿⣿⣿⣿⣿⣝⣷⣿⣿⣭⣿⣿⣿⣿⣿⡟⠀⣠⠠⢤⣄⠢⢀⣄⡀⠀⠀⣀⣤⡄⠀⠀⠀⠀⠀⠀⠀⣸⣿⣿⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⡄⣀⡀⠀⠀⣿⣿⣆⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⣿⣿⣿⣧⣿⣿⣿⣿⣟⡿⠿⢟⣡⣶⣾⣿⣿⡇⠀⠀⠀⠀⠀⠀⠀⣿⣿⣿⣿⣿⣿
echo(                         ⣿⣿⣿⠿⣋⣵⠞⠉⠀⠀⠀⠘⢿⡟⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡇⠀⠀⠀⠀⠀⣤⢄⣿⣿⣿⣿⣿⣿
echo(                         ⡿⢛⣵⠾⠋⠀⠀⠀⠀⠀⢠⡞⠀⣰⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⣿⣿⣿⣿⣿⣿⣧⣿⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡇⠀⢀⣀⢀⣾⡟⣼⣿⣿⣿⣿⣿⣿
echo(                         ⡴⠟⠁⠀⠀⠀⠀⠀⠀⣰⡟⠀⢠⣿⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⢟⣵⣿⣿⣿⣿⣿⣿⣿⣦⡌⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡇⢠⡿⠿⡿⢋⣼⣿⣿⣿⣿⣿⣿⣿
echo(                         ⠀⠀⠀⠀⠀⠀⠀⠀⢀⣿⡇⠀⣼⣿⢸⣿⣿⣿⣿⣿⣿⣿⣿⣡⣾⣿⡛⣻⣿⣿⣿⠿⢿⣿⣷⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠁⠀⢠⣴⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo(                         ⠀⠀⠀⠀⠀⠀⠀⠀⢸⣿⡇⢀⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣦⣀⣠⣴⣦⣴⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠏⣠⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo(                         ⠀⠀⠀⠀⠀⠀⠀⠀⣾⣿⡇⢸⣿⣿⣿⡻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡏⢻⣿⣿⣿⣿⣿⣿⣧⢻⣿⣿⣿⣿⣿⣿⠏⣼⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo(                         ⠀⠀⠀⠀⠀⠀⠀⠀⣿⣿⣧⠘⣿⣿⣿⣷⠹⣿⣿⣿⣿⣟⣥⣬⣍⣉⣉⡙⠛⠿⠛⠿⢿⣿⣿⣿⣿⣷⣿⣿⣿⣿⡿⢫⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo(                         ⠀⠀⠀⠀⠀⠀⠀⠀⢹⣿⣿⡄⢻⣿⣿⣿⣧⡹⣿⣿⣿⣿⣿⣿⣿⣻⢿⣿⣷⣶⣶⣶⣶⣴⢶⣬⡟⣿⣿⣿⡿⢋⢴⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo(                         ⠀⠀⠀⠀⠀⠀⠀⠀⢸⣿⣿⣷⡈⢿⣿⣿⣿⣷⡘⢿⣿⣿⣿⣿⣿⣿⣷⣶⣭⣭⣭⣭⣭⣶⣿⣿⣷⣿⣿⠟⠁⠹⣷⡙⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo(                         ⠀⠀⠀⠀⠀⠀⠀⡄⠀⢿⣿⣿⣷⡈⢿⣿⣿⣿⣷⣄⠻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⣿⣿⣿⡿⠟⠁⠀⠢⡱⠌⠻⣮⠻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo(                         ⠀⠀⠀⠀⠀⠀⢸⡇⠀⠈⢿⣿⣿⣿⡌⢿⣿⣿⣿⣿⣧⡈⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⠋⢰⡆⢧⠀⠀⠀⠀⢰⣝⢷⣜⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo(                         ⠀⠀⠀⠀⠀⣰⠟⠁⠀⠀⠈⣿⡟⣿⣿⣆⠻⣿⣿⣿⣿⣷⡀⣭⣛⡛⠛⠛⠙⠛⠛⠛⠛⠋⠀⠀⢸⣿⠸⠀⠀⠀⠀⠀⢻⣦⡹⣦⡻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo(                         ⠀⠀⢀⣤⣾⣥⣶⠀⠀⠀⠀⠘⢿⣞⣿⣿⣦⠙⣿⣿⣿⣿⣿⣿⣿⣿⣦⡀⠀⣀⡀⠀⠀⠀⠀⠀⢸⡏⠀⡇⢀⣀⣀⣀⣠⣿⣿⣌⢳⡙⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿
echo(                         ⢸⣷⣿⣿⣿⣿⣿⠀⣾⡆⠀⠀⠈⢻⣎⢿⣿⣷⡌⢿⣿⣿⣿⣿⣿⣿⣿⡿⠿⢟⡁⠀⠀⠀⢀⣴⡟⢀⡀⠁⢸⣿⣿⣿⣿⣿⣿⣿⣷⡙⣄⢪⣝⡻⢿⣿⣿⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⣿⠀⣿⣿⠀⠀⠀⠀⠙⣷⣿⣿⣿⣦⠙⣿⣿⣿⣿⣿⣶⣾⣿⣿⠟⠁⢀⣴⣿⡟⢠⣿⣿⡄⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⡌⣦⠹⣿⣷⡝⢿⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⣿⠀⣿⣿⡄⠀⠀⠀⠀⠈⠻⣿⣿⣿⣷⣌⠻⣿⣿⣿⣿⣿⠟⠁⠀⢠⣿⡿⠋⠀⣾⣿⣿⣷⠀⣿⣿⣿⣿⣿⣿⣿⣿⣿⣶⠟⣰⣿⣿⣿⡌⣿⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⣿⣦⣿⣿⣇⠀⠀⠀⠀⠀⠀⠀⠙⠻⢿⡿⢃⣿⣿⣿⠟⣠⣾⣿⠂⣼⡿⠁⠀⢸⣿⣿⣿⣿⣷⣿⣿⣿⣿⣿⣿⣿⡿⢟⣥⣾⣿⣿⣿⣿⣿⡘⣿⣿
echo(                         ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠙⣿⣿⣿⣿⣿⣿⡟⢀⣿⡇⠀⠀⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⢋⣴⣿⣿⣿⣿⣿⣿⡟⢻⣷⢹⣿
echo(                         ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣿⣿⣿⣿⣿⣿⢃⣾⣿⠀⠀⠀⢸⣿⣿⣿⣿⣿⣿⣿⣿⡿⢋⣴⣿⣿⣿⣿⣿⣿⣿⣿⡇⢤⣿⡇⢿
echo(                         ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣿⣿⣿⣿⣿⢃⣾⣿⣿⣆⠀⠀⢸⣿⣿⣿⣿⣿⣿⣿⣷⣄⡻⢿⣿⣿⣿⣿⣿⣿⣿⣿⠠⣤⣹⣿⢸
echo(                         ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣿⣿⣿⣿⢃⣾⣿⣿⣿⣿⣆⠀⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣶⣍⡛⢿⣿⣿⣿⣿⣿⢠⣈⢿⣿⡾
echo(                         ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣿⣿⣿⢃⣾⣿⣿⣿⣿⣿⣿⣧⡈⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣶⣌⣻⣿⣿⣿⠀⣿⣷⢹⡇
echo(                         ⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡆⠀⠀⠀⠀⠀⠀⠀⠀⣸⣿⣿⢃⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣶⣽⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠇⣿⣿⣿⣿⠀⣿⣇⣾⡇
echo.
echo.
set "UNREN_A1=!YEL!!thanks4.%LNG%!!RES!"
call :center
echo.
set "UNREN_A1=!MAG!https://ko-fi.com/Y8Y21X6CZD!RES!"
call :center
echo.
set "UNREN_A1=!thanks5.%LNG%!"
call :center
echo.
set "UNREN_A1=!CYA!Gen Urobuchi!RES!."
call :center

timeout /T 5 >nul
color

:: Restore cmd.exe parameters
if defined OLD_FACE (
   "!REGEXE!" add "HKCU\Console" /v FaceName /t REG_SZ /d "!OLD_FACE!" /f >nul
) else (
   "!REGEXE!" delete "HKCU\Console" /v FaceName /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
)

if defined OLD_SIZE (
   "!REGEXE!" add "HKCU\Console" /v FontSize /t REG_DWORD /d !OLD_SIZE! /f >nul
) else (
   "!REGEXE!" delete "HKCU\Console" /v FontSize /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
)

if defined OLD_FAMILY (
   "!REGEXE!" add "HKCU\Console" /v FontFamily /t REG_DWORD /d !OLD_FAMILY! /f >nul
) else (
   "!REGEXE!" delete "HKCU\Console" /v FontFamily /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
)

if defined OLD_WEIGHT (
   "!REGEXE!" add "HKCU\Console" /v FontWeight /t REG_DWORD /d !OLD_WEIGHT! /f >nul
) else (
   "!REGEXE!" delete "HKCU\Console" /v FontWeight /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
)

"!REGEXE!" add "HKCU\Software\UnRen" /v Thanks /t REG_DWORD /d 1 /f >nul

python -E -c "import os;print('UNREN_EARLY nothanks',os.lseek(0,0,1))"
:nothanks
cls


:: Set the working directory
set "wdir1.en=Error The specified directory does not exist."
set "wdir1.fr=Erreur Le répertoire spécifié n'existe pas."
set "wdir1.es=Error El directorio especificado no existe."
set "wdir1.it=Errore la directory specificata non esiste."
set "wdir1.de=Fehler Das angegebene Verzeichnis existiert nicht."
set "wdir1.ru=Ошибка Указанный каталог не существует."
set "wdir1.zh=错误：指定的目录不存在。"

set "wdir2.en=Are you sure we're in the game's root directory?"
set "wdir2.fr=Êtes-vous sûr que nous sommes dans le répertoire racine du jeu ?"
set "wdir2.es=¿Está seguro de que estamos en el directorio raíz del juego?"
set "wdir2.it=Sei sicuro che siamo nella directory principale del gioco?"
set "wdir2.de=Sind Sie sicher, dass wir uns im Stammverzeichnis des Spiels befinden?"
set "wdir2.ru=Вы уверены, что находимся в корневом каталоге игры?"
set "wdir2.zh=确定我们在游戏根目录中吗？"

set "wdir3.en=Testing write access to game directory"
set "wdir3.fr=Test de l'accès en écriture au répertoire du jeu"
set "wdir3.es=Prueba de acceso de escritura al directorio del juego"
set "wdir3.it=Verifica l'accesso in scrittura alla directory di gioco"
set "wdir3.de=Testen des Schreibzugriffs auf das Spieledirectory"
set "wdir3.ru=Проверка доступа на запись в каталог игры"
set "wdir3.zh=测试对游戏目录的写入权限"

:: Check if game path is provided and set it
set "LAUNCHED_WDIR=0"
set "WORKDIR="
:: Remove surrounding quotes if any
if not "!TEMPDIR!" == "" set "TEMPDIR=!TEMPDIR:"=!"
if "!TEMPDIR!" == "" (
    set "setpath1.en=Enter the path to the game, drag'n'drop it here,"
    set "setpath1.fr=Entrez le chemin vers le jeu, faites-le glisser ici,"
    set "setpath1.es=Introduzca la ruta al juego, arrástrelo aquí,"
    set "setpath1.it=Inserisci il percorso del gioco, trascinalo qui,"
    set "setpath1.de=Geben Sie den Pfad zum Spiel ein, ziehen Sie es hierher,"
    set "setpath1.ru=Введите путь к игре, перетащите его сюда,"
    set "setpath1.zh=输入游戏路径，将其拖放到此处，"

    set "setpath2.en=or press Enter if this tool is already in the desired folder."
    set "setpath2.fr=ou appuyez sur Entrée si cet outil se trouve déjà dans le dossier souhaité."
    set "setpath2.es=o presione Entrar si esta herramienta ya se encuentra en la carpeta deseada."
    set "setpath2.it=oppure premi Invio se questo strumento si trova già nella cartella desiderata."
    set "setpath2.de=oder drücken Sie die Eingabetaste, wenn sich dieses Tool bereits im gewünschten Ordner befindet."
    set "setpath2.ru=или нажмите Enter, если этот инструмент уже находится в нужной папке."
    set "setpath2.zh=或者如果此工具已在所需文件夹中，请按 Enter 键。"

    set "setpath3.en=If drag'n'drop does not work, please copy/paste the path instead: "
    set "setpath3.fr=Si le glisser-déposer ne fonctionne pas, veuillez copier/coller le chemin à la place : "
    set "setpath3.es=Si arrastrar y soltar no funciona, copie/pegue la ruta en su lugar: "
    set "setpath3.it=Se il trascinamento della selezione non funziona, copia/incolla il percorso invece: "
    set "setpath3.de=Wenn das Ziehen und Ablegen nicht funktioniert, kopieren Sie den Pfad bitte stattdessen hierher: "
    set "setpath3.ru=Если перетаскивание не работает, пожалуйста, скопируйте/вставьте путь вместо этого: "
    set "setpath3.zh=如果拖放不起作用，请复制/粘贴路径："

    echo.
    echo(!setpath1.%LNG%!
    echo(!setpath2.%LNG%!
    echo.
    python -E -c "import os;print('UNREN_PATH_INPUT_POSITION',os.lseek(0,0,1))"
    set /p "WORKDIR=!setpath3.%LNG%!"
    python -E -c "import os;print('UNREN_PATH_INPUT_POSITION',os.lseek(0,0,1))"
    if defined WORKDIR set "WORKDIR=!WORKDIR:"=!"
    if not defined WORKDIR set "WORKDIR=!UNREN_CWD!"
) else (
    set "WORKDIR=!TEMPDIR!"
    if defined WORKDIR set "WORKDIR=!WORKDIR:"=!"
    if "!WORKDIR!" == "." set "WORKDIR=!UNREN_CWD!"
    if not defined WORKDIR set "WORKDIR=!UNREN_CWD!"
    set "LAUNCHED_WDIR=1"
)

if defined WORKDIR set "WORKDIR=!WORKDIR:"=!"
:: CD resolves the quoted path; embedded engines receive the same path.
:: Windows-valid path characters are accepted without a character blacklist.

cd /d "!WORKDIR!"
if errorlevel 1 (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!wdir1.%LNG%!!RES!"
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=    !wdir2.%LNG%!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        pause>nul|set /p=".      !ANYKEY.%LNG%!..."

        set "UNREN_A1=3"
        call :exitn
)

setlocal DisableDelayedExpansion
set "UNREN_ABSOLUTE=%CD%"
set "unren_export="
if defined UNREN_ABSOLUTE set "unren_export=%UNREN_ABSOLUTE:^=^^%"
if defined unren_export set "unren_export=%unren_export:!=^!%"
endlocal & set "WORKDIR=%unren_export%"!UNREN_EMPTY!
set "WORKDIR_ARG=!WORKDIR!"
if "!WORKDIR_ARG:~-1!" == "\" set "WORKDIR_ARG=!WORKDIR_ARG!."
if "!WORKDIR:~-1!" == "\" (
    set "UNREN_PREFIX=!WORKDIR!game\"
    set "UNREN_GAMEDIR=!WORKDIR!game"
    set "EXTRACTDIR=!WORKDIR!game"
) else (
    set "UNREN_PREFIX=!WORKDIR!\game\"
    set "UNREN_GAMEDIR=!WORKDIR!\game"
    set "EXTRACTDIR=!WORKDIR!\game"
)
set "UNREN_PREFIX_LEN=0"
for /l %%N in (0,1,1024) do if not "!UNREN_PREFIX:~%%N,1!" == "" set /a UNREN_PREFIX_LEN=%%N+1
:: Analysis of debug arguments
if /i "!UNREN_START_ARG3!" == "-d" (
    set "DEBUG_STDOUT=!UNRENLOG!"
    set "DEBUGLEVEL=1"
    set "NOCLS=1"
    echo("!PWRSHELL!" -NoProfile -Command "$h = Get-Host; $h.UI.RawUI.BufferSize = New-Object Management.Automation.Host.Size(!NEW_COLS!,5000)" >> "!UNRENLOG!"
    "!PWRSHELL!" -NoProfile -Command "$h = Get-Host; $h.UI.RawUI.BufferSize = New-Object Management.Automation.Host.Size(!NEW_COLS!,5000)" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
)
if /i "!UNREN_START_ARG3!" == "-dd" (
    echo(on
    set "DEBUG_STDOUT=!UNRENLOG!"
    set "DEBUGLEVEL=2"
    set "NOCLS=1"
    echo("!PWRSHELL!" -NoProfile -Command "$h = Get-Host; $h.UI.RawUI.BufferSize = New-Object Management.Automation.Host.Size(!NEW_COLS!,9000)" >> "!UNRENLOG!"
    "!PWRSHELL!" -NoProfile -Command "$h = Get-Host; $h.UI.RawUI.BufferSize = New-Object Management.Automation.Host.Size(!NEW_COLS!,9000)" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
)


:: Check that you are in the root directory of the game.
set "reqdir1.en=Checking if game, lib, renpy directories exist"
set "reqdir1.fr=Vérification de l'existence des répertoires game, lib et renpy"
set "reqdir1.es=Comprobando si existen los directorios game, lib, renpy"
set "reqdir1.it=Controllo dell'esistenza delle directory game, lib, renpy"
set "reqdir1.de=Überprüfung der Existenz der Verzeichnisse game, lib, renpy"
set "reqdir1.ru=Проверка наличия каталогов game, lib, renpy"
set "reqdir1.zh=检查 game、lib、renpy 目录是否存在"

cd /d "!WORKDIR!"
set "missing="
set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!reqdir1.%LNG%!..."
call :elog
set "missing="
if not exist ".\game" (
    set "missing=!YEL!.\game!RES!"
)
if not exist ".\lib" (
    if defined missing (
        set "missing=!missing!, !YEL!.\lib!RES!"
    ) else (
        set "missing=!YEL!.\lib!RES!"
    )
)
if not exist ".\renpy" (
    if defined missing (
        set "missing=!missing!, !YEL!.\renpy!RES!"
    ) else (
        set "missing=!YEL!.\renpy!RES!"
    )
)

set "reqdir2.en=Cannot locate !missing! directories."
set "reqdir2.fr=Erreur Impossible de localiser les répertoires !missing!."
set "reqdir2.es=Error No se pueden localizar los directorios !missing!."
set "reqdir2.it=Errore Impossibile localizzare le directory !missing!."
set "reqdir2.de=Fehler Unmöglich, die Verzeichnisse !missing! zu finden."
set "reqdir2.ru=Ошибка Не удалось найти каталоги !missing!."
set "reqdir2.zh=找不到 !missing! 目录。"
if defined missing (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=    !reqdir2.%LNG%!. !UNACONT.%LNG%!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=    !wdir2.%LNG%!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    set "UNREN_A1=3"
    call :exitn
) else (
    set "UNREN_A1=!OK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)

:: Check if .\game is writable
set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!wdir3.%LNG%!..."
call :elog
set "UNREN_WRITE_TEST=.\game\.unren_write_test_!RANDOM!_!RANDOM!.tmp"
set "UNREN_WRITE_RC=1"
if not exist "!UNREN_WRITE_TEST!" (
    echo(type nul ^> "!UNREN_WRITE_TEST!" >> "!UNRENLOG!"
    type nul > "!UNREN_WRITE_TEST!" 2>>"!UNRENLOG!"
    set "UNREN_WRITE_RC=!errorlevel!"
)
if !UNREN_WRITE_RC! NEQ 0 (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=    !wdir2.%LNG%!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    set "UNREN_A1=3"
    call :exitn
) else (
    echo(del /f /q "!UNREN_WRITE_TEST!" >> "!UNRENLOG!"
    del /f /q "!UNREN_WRITE_TEST!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set "UNREN_A1=!OK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)


set "decm10a.en=to"
set "decm10a.fr=vers"
set "decm10a.es=a"
set "decm10a.it=a"
set "decm10a.de=nach"
set "decm10a.ru=в"
set "decm10a.zh=到"

:: Set UNRENLOG for debugging purpose
if "!WORKDIR:~-1!" == "\" (
    set "UNREN_FINAL_LOG=!WORKDIR!!BASENAME!.log"
) else (
    set "UNREN_FINAL_LOG=!WORKDIR!\!BASENAME!.log"
)
If exist "!UNREN_TMP!\!BASENAME!.log" (
    echo(move /y "!UNREN_TMP!\!BASENAME!.log" "!UNREN_FINAL_LOG!" >> "!UNRENLOG!"
    move /y "!UNREN_TMP!\!BASENAME!.log" "!UNREN_FINAL_LOG!" >nul
    if !errorlevel! NEQ 0 (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!FMOVE.%LNG%! !YEL!!UNREN_TMP!\!BASENAME!.log!RES! !decm10a.%LNG%! !YEL!!UNREN_FINAL_LOG!!RES!"
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        pause>nul|set /p=".      !ANYKEY.%LNG%!..."

        set "UNREN_A1=3"
        call :exitn
    )
)
set "UNRENLOG=!UNREN_FINAL_LOG!"
set "UNREN_FINAL_LOG="
if not "!DEBUG_STDOUT!" == "nul" set "DEBUG_STDOUT=!UNRENLOG!"
set "UNRENLOG=!UNRENLOG:"=!"
set "LOGCHK.en=Please check the "!UNRENLOG!" for details."
set "LOGCHK.fr=Veuillez consulter le "!UNRENLOG!" pour plus de détails."
set "LOGCHK.es=Por favor, consulte el "!UNRENLOG!" para más detalles."
set "LOGCHK.it=Controlla il "!UNRENLOG!" per ulteriori dettagli."
set "LOGCHK.de=Bitte überprüfen Sie das "!UNRENLOG!" auf Einzelheiten."
set "LOGCHK.ru=Пожалуйста, проверьте "!UNRENLOG!" для получения дополнительных сведений."
set "LOGCHK.zh=请查看 "!UNRENLOG!" 以了解详情。"

set "UNREN_A1=Startup phase"
call :DisplayVars

:: Used later for base64 decoding
>"!UNREN_TMP!\b64decode.py" (
    echo(import base64, sys, os
    echo.
    echo(if len^(sys.argv^) ^< 3:
    echo(    sys.stderr.write^("Usage: script.py <src> <dst>\n"^)
    echo(    sys.exit^(1^)
    echo.
    echo(src, dst = sys.argv[1], sys.argv[2]
    echo.
    echo(try:
    echo(   with open^(src, 'rb'^) as f:
    echo(       raw = f.read^(^)
    echo(except IOError as e:
    echo(   sys.stderr.write^("Failed to read source file '%%s': %%s\n" %% ^(src, e^)^)
    echo(   sys.exit^(1^)
    echo.
    echo(try:
    echo(   raw = raw.replace^(b'\r', b''^).replace^(b'\n', b''^)
    echo(   missing = len^(raw^) %% 4
    echo(   if missing:
    echo(       raw += b'=' * ^(4 - missing^)
    echo(   data = base64.b64decode^(raw^)
    echo(except Exception as e:
    echo(   sys.stderr.write^("Failed to decode base64 from '%%s': %%s\n" %% ^(src, e^)^)
    echo(   sys.exit^(1^)
    echo.
    echo(try:
    echo(   with open^(dst, 'wb'^) as f:
    echo(       f.write^(data^)
    echo(except IOError as e:
    echo(   sys.stderr.write^("Failed to write destination file '%%s': %%s\n" %% ^(dst, e^)^)
    echo(   if os.path.exists^(dst^):
    echo(       try:
    echo(           os.remove^(dst^)
    echo(           sys.stderr.write^("Cleaned up partial file '%%s'\n" %% dst^)
    echo(       except OSError as e2:
    echo(           sys.stderr.write^("Failed to clean up '%%s': %%s\n" %% ^(dst, e2^)^)
    echo(   sys.exit^(1^)
)


::Check different Python available the system and select the best one and Ren'Py version
call :CheckPythonGame
set "PYTHONV2="
set "PYTHONV3="
set "PYTHONV2OPTS="
set "PYTHONV3OPTS="
if "!PYTHONMAJOR!.!PYTHONMINOR!" == "2.7" (
    set "PYTHONV2=!PYTHONGAME!"
    set "PYTHONV2OPTS=!PYNOASSERT!"
)
if "!PYTHONMAJOR!" == "3" (
    for /f "tokens=1 delims=abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ+-_ " %%X in ("!PYTHONMINOR!") do set "unren_pymin=%%X"
    set "unren_pymin_ok=1"
    if not defined unren_pymin set "unren_pymin_ok=0"
    if defined unren_pymin for /f "delims=0123456789" %%D in ("!unren_pymin!") do set "unren_pymin_ok=0"
    if "!unren_pymin_ok!" == "1" if !unren_pymin! GEQ 9 (
        set "PYTHONV3=!PYTHONGAME!"
        set "PYTHONV3OPTS=!PYNOASSERT!"
    )
    set "unren_pymin="
    set "unren_pymin_ok="
)
"!PYTHONGAME!" -E -c "import os;print('UNREN_INPUT_POSITION',os.lseek(0,0,1))"
call :CheckRenPyVersion


:: Use the correct Python system version based on the detected Ren'Py version
:: or use the default Python game version
set "PYTHONSYST="
set "PYOPTS="
if !RENPYVERSION! GEQ 8 if defined PYTHONV3 (
    set "PYTHONSYST=!PYTHONV3!"
    set "PYOPTS=!PYTHONV3OPTS!"
)
if !RENPYVERSION! LEQ 7 if defined PYTHONV2 (
    set "PYTHONSYST=!PYTHONV2!"
    set "PYOPTS=!PYTHONV2OPTS!"
)
if not defined PYTHONSYST (
    set "PYTHONSYST=!PYTHONGAME!"
    set "PYOPTS=!PYNOASSERT!"
)


:: Display all the variables in the log for debugging purpose
set "UNREN_A1=Init phase"
call :DisplayVars


:: Splash screen
:menu
set "sscreen.en=Made with !RED!<3!RES! for the fans - by JoeLurmel @ f95zone.to"
set "sscreen.fr=Fait avec !RED!<3!RES! pour les fans - par JoeLurmel @ f95zone.to"
set "sscreen.es=Hecho con !RED!<3!RES! para los fans - por JoeLurmel @ f95zone.to"
set "sscreen.it=Fatto con !RED!<3!RES! per i fan - di JoeLurmel @ f95zone.to"
set "sscreen.de=Hergestellt mit !RED!<3!RES! für die Fans - von JoeLurmel @ f95zone.to"
set "sscreen.ru=Сделано с !RED!<3!RES! для фанатов - JoeLurmel @ f95zone.to"
set "sscreen.zh=由 JoeLurmel @ f95zone.to 为粉丝制作 - !RED!<3!RES!"

if "!NOCLS!" == "0" cls
:: call :center "%ORG%__________________________________________________________________________________%RES%"
set "UNREN_A1=!ORG!╔═══════════════════════════════════════════════════════════════════════════════════╗!RES!"
call :center
echo(              !ORG!    __  __      ____                  __          __!RES!
echo(              !ORG!   / / / /___  / __ \___  ____       / /_  ____ _/ /_!RES!
echo(              !ORG!  / / / / __ \/ /_/ / _ \/ __ \     / __ \/ __ ^`/ __/!RES!
echo(              !ORG! / /_/ / / / / __  /  __/ / / / _  / /_/ / /_/ / /_!RES!
echo(              !ORG! \____/_/ /_/_/  \_\___/_/ /_/ (_) \_.__/\__^,_/\__/ - !NAME! !CYA!!VERSION!!RES!
echo.
set "UNREN_A1=Sam @ www.f95zone.to & Gideon"
call :center
set "UNREN_A1=Modified by VepsrP @ www.f95zone.to"
call :center
set "UNREN_A1=!sscreen.%LNG%!"
call :center
echo.
set "UNREN_A1=!YEL!!INCASEOF.%LNG%!!RES!"
call :center
set "UNREN_A1=!MAG!!URL_REF!!RES!"
call :center
echo.
set /a rand=!random! %%17
if !rand! == 0 (
    set "UNREN_A1=“ Hack the planet! ” – Dade Murphy"
    call :center
)
if !rand! == 1 (
    set "UNREN_A1=“ Resistance is futile. ” – Borg"
    call :center
)
if !rand! == 2 (
    set "UNREN_A1=“ There is no spoon. ” – Neo"
    call :center
)
if !rand! == 3 (
    set "UNREN_A1=“ I'm in. ” – Mr. Robot"
    call :center
)
if !rand! == 4 (
    set "UNREN_A1=“ All your base are belong to us. ” – CATS"
    call :center
)
if !rand! == 5 (
    set "UNREN_A1=“ Would you like to know more? ” – Various"
    call :center
)
if !rand! == 6 (
    set "UNREN_A1=“ This message will self-destruct in 5... 4... 3... ” – Impossible Mission"
    call :center
)
if !rand! == 7 (
    set "UNREN_A1=“ If you're reading this, you're already better than 90% of users... ”"
    call :center
)
if !rand! == 8 (
    set "UNREN_A1=“ I'm not a hacker. I'm a code poet. ” – Various"
    call :center
)
if !rand! == 9 (
    set "UNREN_A1=“ Welcome to the command line. Abandon all GUIs, ye who enter here. ”"
    call :center
)
if !rand! == 10 (
    set "UNREN_A1=“ rm -rf / — because chaos is an art form. ”"
    call :center
)
if !rand! == 11 (
    set "UNREN_A1=“ This script runs faster than your Wi-Fi on a Monday. ”"
    call :center
)
if !rand! == 12 (
    set "UNREN_A1=“ The cake is a lie. ” – Portal"
    call :center
)
if !rand! == 13 (
    set "UNREN_A1=“ I am Groot. ” – Groot"
    call :center
)
if !rand! == 14 (
    set "UNREN_A1=“ Do or do not. There is no try. ” – Yoda"
    call :center
)
if !rand! == 15 (
    set "UNREN_A1=“ I know kung fu. ” – Neo"
    call :center
)
if !rand! == 16 (
    set "UNREN_A1=“ You have been recruited by the Star League to defend the frontier. ” – The Last Starfighter"
    call :center
)
REM call :center "%ORG%__________________________________________________________________________________%RES%"
set "UNREN_A1=!ORG!╚═══════════════════════════════════════════════════════════════════════════════════╝!RES!"
call :center

set "MTITLE1.en=Working directory: "
set "MTITLE1.fr=Répertoire de travail : "
set "MTITLE1.es=Directorio de trabajo: "
set "MTITLE1.it=Directory di lavoro: "
set "MTITLE1.de=Aktuelles Verzeichnis: "
set "MTITLE1.ru=Рабочий каталог: "
set "MTITLE1.zh=工作目录："

set "MTITLE2.en=Extract directory: "
set "MTITLE2.fr=Répertoire d'extraction : "
set "MTITLE2.es=Directorio de extracción: "
set "MTITLE2.it=Directory di estrazione: "
set "MTITLE2.de=Extraktionsverzeichnis: "
set "MTITLE2.ru=Каталог извлечения: "
set "MTITLE2.zh=提取目录："

set "choice1.en=Unpack RPA packages."
set "choice1.fr=Décompresser les archives RPA."
set "choice1.es=Descomprimir paquetes RPA."
set "choice1.it=Decomprimere pacchetti RPA."
set "choice1.de=RPA-Pakete entpacken."
set "choice1.ru=Распаковать пакеты RPA."
set "choice1.zh=解包 RPA 包。"

set "choice2.en=Decompile RPYC files."
set "choice2.fr=Décompiler les fichiers RPYC."
set "choice2.es=Descompilar archivos RPYC."
set "choice2.it=Decompilare i file RPYC."
set "choice2.de=RPYC-Dateien dekompilieren."
set "choice2.ru=Декомпилировать файлы RPYC."
set "choice2.zh=反编译 RPYC 文件。"

set "choice3.en=Unpack RPA packages, even if it's crypted."
set "choice3.fr=Décompresser les paquets RPA, même s'ils sont cryptés."
set "choice3.es=Descomprimir paquetes RPA, incluso si están cifrados."
set "choice3.it=Decomprimere i pacchetti RPA, anche se sono crittografati."
set "choice3.de=RPA-Pakete entpacken, auch wenn sie verschlüsselt sind."
set "choice3.ru=Распаковать пакеты RPA, даже если они зашифрованы."
set "choice3.zh=解包 RPA 包，即使它是加密的。"

set "choice4.en=Deobfuscate when decompile RPYC files !YEL!(basic code used)."
set "choice4.fr=Déobfusquer lors de la décompilation des fichiers RPYC !YEL!(code de base utilisé)."
set "choice4.es=Desofuscar al descompilar archivos RPYC !YEL!(código básico utilizado)."
set "choice4.it=Deoffuscare durante la decompilazione dei file RPYC !YEL!(codice di base utilizzato)."
set "choice4.de=Deobfuscate beim Dekompilieren von RPYC-Dateien !YEL!(Basiscode verwendet)."
set "choice4.ru=Деобфусцировать при декомпиляции файлов RPYC !YEL!(Использовать базовый код)."
set "choice4.zh=反编译 RPYC 文件时进行反混淆 !YEL!（使用基础代码）"

set "choice5.en=Unpack and decompile (RPA and RPYC)."
set "choice5.fr=Décompresser et décompiler (RPA et RPYC)."
set "choice5.es=Descomprimir y descompilar (RPA y RPYC)."
set "choice5.it=Decomprimere e decompilare (RPA e RPYC)."
set "choice5.de=RPA- und RPYC-Dateien entpacken und dekompilieren.."
set "choice5.ru=Распаковать и декомпилировать (RPA и RPYC)."
set "choice5.zh=解包并反编译（RPA 和 RPYC）"

set "choice6.en=Deobfuscate, unpack and decompile for both RPA and RPYC files !YEL!(basic code used)."
set "choice6.fr=Déobfusquer, décompresser et décompiler les fichiers RPA et RPYC !YEL!(code de base utilisé)."
set "choice6.es=Desofuscar, descomprimir y descompilar archivos RPA y RPYC. !YEL!(código básico utilizado)."
set "choice6.it=Deoffuscare, decomprimere e decompilare sia i file RPA che RPYC !YEL!(codice di base utilizzato)."
set "choice6.de=Entschlüsseln, entpacken und dekompilieren Sie sowohl RPA- als auch RPYC-Dateien. !YEL!(Basiscode verwendet)."
set "choice6.ru=Деобфускация, распаковка и декомпиляция файлов RPA и RPYC !YEL!(Использовать базовый код)."
set "choice6.zh=对 RPA 和 RPYC 文件进行反混淆、解包和反编译 !YEL!（使用基础代码）"

set "choice7.en=Unpack RPA packages using alternative method."
set "choice7.fr=Décompresser les paquets RPA en utilisant une méthode alternative."
set "choice7.es=Descomprimir paquetes RPA utilizando un método alternativo."
set "choice7.it=Decomprimere i pacchetti RPA utilizzando un metodo alternativo."
set "choice7.de=RPA-Pakete mit alternativer Methode entpacken."
set "choice7.ru=Распаковать пакеты RPA с использованием альтернативного метода."
set "choice7.zh=使用替代方法解包 RPA 包。"

set "minfo1.en=The following options are independent of the Ren'Py version."
set "minfo1.fr=Les options suivantes sont indépendantes de la version de Ren'Py."
set "minfo1.es=Las siguientes opciones son independientes de la versión de Ren'Py."
set "minfo1.it=Le seguenti opzioni sono indipendenti dalla versione di Ren'Py."
set "minfo1.de=Die folgenden Optionen sind unabhängig von der Ren'Py-Version."
set "minfo1.ru=Следующие параметры независимы от версии Ren'Py."
set "minfo1.zh=以下选项与 Ren'Py 版本无关。"

set "choicea.en=Enable Console (Shift+O) and Developer menu (Shift+D)."
set "choicea.fr=Activer la Console (Maj+O) et le menu Développeur (Maj+D)."
set "choicea.es=Activar la Consola (Mayús+O) y el menú de desarrollador (Mayús+D)."
set "choicea.it=Attiva la Console (Maiusc+O) e il menu sviluppatore (Maiusc+D)."
set "choicea.de=Aktiviert die Konsole (Umschalt+O) und das Entwicklermenü (Umschalt+D)."
set "choicea.ru=Активируйте консоль (Shift+O) и меню «Разработчик» (Shift+D)."
set "choicea.zh=启用控制台（Shift+O）和开发者菜单（Shift+D）"

set "choiceb.en=Enable debug mode !RED!(Can break your game)!RES!."
set "choiceb.fr=Activer le mode debug !RED!(peut casser le jeu)!RES!."
set "choiceb.es=Activar el modo debug !RED!(puede romper el juego)!RES!."
set "choiceb.it=Attiva la modalità debug !RED!(può rompere il gioco)!RES!."
set "choiceb.de=Aktiviert Sie den Debug-Modus !RED!(kann Ihr Spiel beschädigen)!RES!."
set "choiceb.ru=Включить режим отладки !RED!(может сломать игру)!RES!."
set "choiceb.zh=启用调试模式 !RED!（可能会破坏游戏）!RES!"

set "choicec.en=Force Skip (Unseen Text, After Choices)."
set "choicec.fr=Forcer Skip (Unseen Text, After Choices)."
set "choicec.es=Forzar Skip (Unseen Text, After Choices)."
set "choicec.it=Forza Skip (Unseen Text, After Choices)."
set "choicec.de=Zwangsweise überspringen (Unseen Text, After Choices)."
set "choicec.ru=Принудить Skip (Unseen Text, After Choices)."
set "choicec.zh=强制跳过（未读文本、选择后）"

set "choiced.en=Force all Skip (Unseen Text, After Choices, Transitions)."
set "choiced.fr=Forcer tous les Skip (Unseen Text, After Choices, Transitions)."
set "choiced.es=Forzar todos los Skip (Unseen Text, After Choices, Transitions)."
set "choiced.it=Forza tutti gli Skip (Unseen Text, After Choices, Transitions)."
set "choiced.de=Zwangsweise überspringen (Unseen Text, After Choices, Transitions)."
set "choiced.ru=Принудить все пропуски (Unseen Text, After Choices, Transitions)."
set "choiced.zh=强制全部跳过（未读文本、选择后、过渡）"

set "choicee.en=Force enable rollback (scroll wheel)."
set "choicee.fr=Activer le 'Rollback' (molette de défilement)."
set "choicee.es=Forzar la activación del 'Rollback' (rueda de desplazamiento)."
set "choicee.it=Forza l'attivazione del 'Rollback' (rotella di scorrimento)."
set "choicee.de=Aktivieren Sie 'Rollback' (Scrollrad)."
set "choicee.ru=Принудить активацию 'Rollback' (колесо прокрутки)."
set "choicee.zh=强制启用 'Rollback'（滚轮）"

set "choicef.en=Enable 'Quick Save' (Shift+S, F5) and 'Quick Load' (Shift+L, F9)."
set "choicef.fr=Activer 'Quick Save' (Shift+S, F5) et 'Quick Load' (Shift+L, F9)."
set "choicef.es=Activar 'Quick Save' (Shift+S, F5) y 'Quick Load' (Shift+L, F9)."
set "choicef.it=Attiva 'Quick Save' (Shift+S, F5) e 'Quick Load' (Shift+L, F9)."
set "choicef.de=Aktivieren Sie 'Quick Save' (Shift+S, F5) und 'Quick Load' (Shift+L, F9)."
set "choicef.ru=Включить 'Quick Save' (Shift+S, F5) и 'Quick Load' (Shift+L, F9)."
set "choicef.zh=启用 'Quick Save' (Shift+S, F5) 和 'Quick Load' (Shift+L, F9)。"

set "choiceg.en=Try forcing the 'Quick Menu' to display."
set "choiceg.fr=Essayer de forcer l'affichage du 'Quick Menu'."
set "choiceg.es=Intenta forzar la visualización del 'Quick Menu'."
set "choiceg.it=Prova a forzare la visualizzazione del 'Quick Menu'."
set "choiceg.de=Versuche, die Anzeige des 'Quick Menu' zu erzwingen."
set "choiceg.ru=Попробуй заставить отобразиться 'Quick Menu'."
set "choiceg.zh=尝试强制显示 'Quick Menu'。"

set "choiceh.en=Download and add Universal Gallery Unlocker ZLZK."
set "choiceh.fr=Télécharger et ajouter le Universal Gallery Unlocker ZLZK."
set "choiceh.es=Descargar y agregar el Universal Gallery Unlocker ZLZK."
set "choiceh.it=Scarica e aggiungi il Universal Gallery Unlocker ZLZK."
set "choiceh.de=Universal Gallery Unlocker ZLZK herunterladen und hinzufügen."
set "choiceh.ru=Скачать и добавить Universal Gallery Unlocker ZLZK."
set "choiceh.zh=下载并添加 ZLZK 的通用画廊解锁器"

set "choicei.en=Download and add Universal Choice Descriptor ZLZK."
set "choicei.fr=Télécharger et ajouter le Universal Choice Descriptor ZLZK."
set "choicei.es=Descargar y agregar el Universal Choice Descriptor ZLZK."
set "choicei.it=Scarica e aggiungi il Universal Choice Descriptor ZLZK."
set "choicei.de=Universal Choice Descriptor ZLZK herunterladen und hinzufügen."
set "choicei.ru=Скачать и добавить Universal Choice Descriptor ZLZK."
set "choicei.zh=下载并添加 ZLZK 的通用选择描述器"

set "choicej.en=Download and add Universal Transparent Text Box Mod by Penfold Mole."
set "choicej.fr=Télécharger et ajouter le Universal Transparent Text Box Mod par Penfold Mole."
set "choicej.es=Descargar y agregar el Universal Transparent Text Box Mod de Penfold Mole."
set "choicej.it=Scarica e aggiungi il Universal Transparent Text Box Mod di Penfold Mole."
set "choicej.de=Universal Transparent Text Box Mod von Penfold Mole herunterladen und hinzufügen."
set "choicej.ru=Скачать и добавить Universal Transparent Text Box Mod от Penfold Mole."
set "choicej.zh=下载并添加 Penfold Mole 的通用透明文本框 Mod"

set "choicek.en=Download and add 0x52_URM by 0x52."
set "choicek.fr=Télécharger et ajouter 0x52_URM de 0x52."
set "choicek.es=Descargar y agregar 0x52_URM de 0x52."
set "choicek.it=Scarica e aggiungi 0x52_URM di 0x52."
set "choicek.de=Lade 0x52_URM von 0x52 herunterladen und hinzufügen."
set "choicek.ru=Скачать и добавить 0x52_URM от 0x52."
set "choicek.zh=下載並加入 0x52_URM by 0x52。"

set "choicel.en=Replace the name of any character name."
set "choicel.fr=Remplacer le nom de n'importe quel personnage."
set "choicel.es=Reemplazar el nombre de cualquier personaje."
set "choicel.it=Sostituire il nome di qualsiasi personaggio."
set "choicel.de=Ersetze den Namen eines beliebigen Charakters."
set "choicel.ru=Заменить имя любого персонажа."
set "choicel.zh=替换任何角色的名字。"

set "choicen.en=Remove the nasty sync folder in the !YEL!AppData subfolder!RES!."
set "choicen.fr=Supprimer le dossier de synchronisation nuisible dans le !YEL!sous dossier AppData!RES!."
set "choicen.es=Eliminar el carpeta de sincronización peligrosa en el !YEL!subcarpeta AppData!RES!."
set "choicen.it=Rimuovi la cartella di sincronizzazione pericolosa nel !YEL!sotto cartella AppData!RES!."
set "choicen.de=Entferne das schmutzige Synchronisationsverzeichnis im !YEL!Unterverzeichnis AppData!RES!."
set "choicen.ru=Удалить нежелательную папку синхронизации в подпапке !YEL!AppData!RES!."
set "choicen.zh=在 !YEL!AppData!RES! 子文件夹中删除那个不好的同步文件夹。"

set "choiceo.en=Change the game dirrctory or extract directory."
set "choiceo.fr=Changer le répertoire du jeu ou le répertoire d'extraction."
set "choiceo.es=Cambiar el directorio del juego o el directorio de extracción."
set "choiceo.it=Cambia la directory del gioco o la directory di estrazione."
set "choiceo.de=Ändern Sie das Spielverzeichnis oder das Extraktionsverzeichnis."
set "choiceo.ru=Изменить каталог игры или каталог извлечения."
set "choiceo.zh=更改游戏目录或提取目录。"

set "choicep.en=Add a custom add-on."
set "choicep.fr=Ajouter un add-on personnalisé."
set "choicep.es=Agregar un add-on personalizado."
set "choicep.it=Aggiungi un add-on personalizzato."
set "choicep.de=Eigenes Add-on hinzufügen."
set "choicep.ru=Добавить пользовательский аддон."
set "choicep.zh=添加自定义插件。"

set "choicer.en=Restoration of the original files."
set "choicer.fr=Restauration des fichiers originaux."
set "choicer.es=Recuperación de los archivos originales."
set "choicer.it=Ripristino dei file originali."
set "choicer.de=Wiederherstellung der Originaldateien."
set "choicer.ru=Восстановление исходных файлов."
set "choicer.zh=還原原始檔案。"

set "choices.en=Deleting backups."
set "choices.fr=Suppresion des sauvegardes."
set "choices.es=Eliminación de las copias de seguridad."
set "choices.it=Eliminazione dei backup."
set "choices.de=Löschen der Sicherungskopien."
set "choices.ru=Удаление резервных копий."
set "choices.zh=刪除備份。"

set "choicet.en=Extract text for translation purposes"
set "choicet.fr=Extraire le texte à des fins de traduction"
set "choicet.es=Extraer texto con fines de traducción"
set "choicet.it=Estrai il testo a scopo di traduzione"
set "choicet.de=Text zum Übersetzen extrahieren"
set "choicet.ru=Извлечь текст для перевода"
set "choicet.zh=提取文本用于翻译目的"

set "choiceu.en=Start update check for UnRen and its components."
set "choiceu.fr=Lancer la vérification des mises à jour pour UnRen et ses composants."
set "choiceu.es=Iniciar la verificación de actualizaciones para UnRen y sus componentes."
set "choiceu.it=Avvia il controllo degli aggiornamenti per UnRen e i suoi componenti."
set "choiceu.de=Starten Sie die Update-Prüfung für UnRen und seine Komponenten."
set "choiceu.ru=Начать проверку обновлений для UnRen и его компонентов."
set "choiceu.zh=开始检查 UnRen 及其组件的更新"

set "minfo2.en=The following choices require administrative privileges."
set "minfo2.fr=Les choix suivants nécessitent des privilèges administrateurs."
set "minfo2.es=Las siguientes opciones requieren privilegios administrativos."
set "minfo2.it=Le seguenti opzioni richiedono privilegi amministrativi."
set "minfo2.de=Die folgenden Optionen erfordern administrative Berechtigungen."
set "minfo2.ru=Следующие варианты требуют административных прав."
set "minfo2.zh=以下选项需要管理员权限。"

set "minfo2a.en=The following choices no longer require administrative privileges."
set "minfo2a.fr=Les choix suivants ne nécessitent plus de privilèges administrateurs."
set "minfo2a.es=Las siguientes opciones ya no requieren privilegios administrativos."
set "minfo2a.it=Le seguenti opzioni non richiedono più privilegi amministrativi."
set "minfo2a.de=Die folgenden Optionen erfordern keine administrativen Berechtigungen mehr."
set "minfo2a.ru=Следующие варианты больше не требуют административных прав."
set "minfo2a.zh=以下选项不再需要管理员权限。"

set "choice+.en=Add a right-click menu entry to run the script."
set "choice+.fr=Ajouter une entrée de menu contextuel pour exécuter le script."
set "choice+.es=Agregar una entrada de menú contextual para ejecutar el script."
set "choice+.it=Aggiungi una voce al menu contestuale per eseguire lo script."
set "choice+.de=Fügen Sie einen Eintrag im Kontextmenü hinzu, um das Skript auszuführen."
set "choice+.ru=Добавить элемент контекстного меню для запуска скрипта."
set "choice+.zh=添加右键菜单项以运行脚本。"

set "choice-.en=Remove the right-click menu entry from the registry."
set "choice-.fr=Supprimer l'entrée de menu contextuel du registre."
set "choice-.es=Eliminar la entrada de menú contextual del registro."
set "choice-.it=Rimuovi la voce del menu contestuale dal registro."
set "choice-.de=Einträge im Kontextmenü aus der Registrierung entfernen."
set "choice-.ru=Удалить элемент контекстного меню из реестра."
set "choice-.zh=从注册表中移除右键菜单项。"

set "mquest.en=Your choice (1-7,a-l,n,o,p,r,s,t,u,+,-,x,z by default [!YEL!!MDEFS2!!RES!]): "
set "mquest.fr=Votre choix (1-7, a-l, n, o, p, r, s, t, u, +, -, x, z par défaut [!YEL!!MDEFS2!!RES!]) : "
set "mquest.es=Su elección (1-7,a-l,n,o,p,r,s,t,u,+,-,x,z por defecto [!YEL!!MDEFS2!!RES!]): "
set "mquest.it=La tua scelta (1-7,a-l,n,o,p,r,s,t,u,+,-,x,z predefinito [!YEL!!MDEFS2!!RES!]): "
set "mquest.de=Ihre Wahl (1-7,a-l,n,o,p,r,s,t,u,+,-,x,z für Standard [!YEL!!MDEFS2!!RES!]): "
set "mquest.ru=Ваш выбор (1-7,a-l,n,o,p,r,s,t,u,+,-,x,z по умолчанию [!YEL!!MDEFS2!!RES!]): "
set "mquest.zh=您的选择（1-7, a-l, n, o, p, r, s, t, u, +, -，x, z 默认 [!YEL!!MDEFS2!!RES!]）："

set "choicex.en=Exit"
set "choicex.fr=Quitter"
set "choicex.es=Salir"
set "choicex.it=Esci"
set "choicex.de=Beenden"
set "choicex.ru=Выход"
set "choicex.zh=退出"

set "choicez.en=Suppress all your usernamme from logfile."
set "choicez.fr=Supprimer tous vos noms d'utilisateur du fichier journal."
set "choicez.es=Suprimir todos sus nombres de usuario del archivo de registro."
set "choicez.it=Eliminare tutti i tuoi nomi utente dal file di log."
set "choicez.de=Alle Benutzernamen aus dem Protokoll entfernen."
set "choicez.ru=Удалить все имена пользователей из журнала."
set "choicez.zh=从日志文件中删除所有用户名。"

set "uchoice.en=Unknown choice:"
set "uchoice.fr=Choix inconnu :"
set "uchoice.es=Opción desconocida:"
set "uchoice.it=Scelta sconosciuta:"
set "uchoice.de=Unbekannte Wahl:"
set "uchoice.ru=Неизвестный выбор:"
set "uchoice.zh=未知选择："

:: Menu display
echo.
set "UNREN_A1=!MTITLE1.%LNG%!!YEL!!WORKDIR!!RES!"
call :center
if not defined EXTRACTDIR set "EXTRACTDIR=!UNREN_GAMEDIR!"
set "UNREN_A1=!MTITLE2.%LNG%!!YEL!!EXTRACTDIR!!RES!"
call :center
echo.
echo(       1) !GRE!!choice1.%LNG%!!RES!
echo(       2) !GRE!!choice2.%LNG%!!RES!
echo(       3) !GRE!!choice3.%LNG%!!RES!
echo(       4) !GRE!!choice4.%LNG%!!RES!
echo(       5) !GRE!!choice5.%LNG%!!RES!
echo(       6) !GRE!!choice6.%LNG%!!RES!
echo(       7) !GRE!!choice7.%LNG%!!RES!
echo.
echo(       !YEL!!minfo1.%LNG%!!RES!
echo(       a) !CYA!!choicea.%LNG%!!RES!
echo(       b) !CYA!!choiceb.%LNG%!!RES!
echo(       c) !CYA!!choicec.%LNG%!!RES!
echo(       d) !CYA!!choiced.%LNG%!!RES!
echo(       e) !CYA!!choicee.%LNG%!!RES!
echo(       f) !CYA!!choicef.%LNG%!!RES!
echo(       g) !CYA!!choiceg.%LNG%!!RES!
echo(       h) !CYA!!choiceh.%LNG%!!RES!
echo(       i) !CYA!!choicei.%LNG%!!RES!
echo(       j) !CYA!!choicej.%LNG%!!RES!
echo(       k) !CYA!!choicek.%LNG%!!RES!
echo(       l) !CYA!!choicel.%LNG%!!RES!
echo(       n) !CYA!!choicen.%LNG%!!RES!
echo(       o) !GRY!!choiceo.%LNG%!!RES!
echo(       p) !CYA!!choicep.%LNG%!!RES!
echo(       r) !YEL!!choicer.%LNG%!!RES!
echo(       s) !YEL!!choices.%LNG%!!RES!
echo(       t) !CYA!!choicet.%LNG%!!RES!
echo(       u) !CYA!!choiceu.%LNG%!!RES!
echo(       z) !ORG!!choicez.%LNG%!!RES!
echo.
set "OLDREG=0"
call :check_old_reg
if !OLDREG! EQU 1 (
    echo(       !YEL!!minfo2.%LNG%!!RES!
) else (
    echo(       !YEL!!minfo2a.%LNG%!!RES!
)
echo(       +) !CYA!!choice+.%LNG%!!RES!
echo(       -) !CYA!!choice-.%LNG%!!RES!
echo.
echo(       x) !YEL!!choicex.%LNG%!!RES!

"!PYTHONGAME!" -E -c "import os;print('UNREN_INPUT_POSITION',os.lseek(0,0,1))"
:: Reading the selection
echo.
echo.
set "OPTIONS="
set /p "OPTIONS=!mquest.%LNG%!"
echo(UNREN_MENU_READ=[!OPTIONS!]
"!PYTHONGAME!" -E -c "import os;print('UNREN_INPUT_POSITION',os.lseek(0,0,1))"
if not defined OPTIONS set "OPTIONS=!MDEFS2!"
set "OPTIONS=!OPTIONS: =!"

:: Dispatch table: OPTION → LABEL
set "ACT.1=extract_rpa"
set "ACT.2=decompile"
set "ACT.3=extract_rpa"
set "ACT.4=decompile"
set "ACT.5=extract_rpa"
set "ACT.6=extract_rpa"
set "ACT.7=extract_rpa"

set "ACT.a=console"
set "ACT.b=debug"
set "ACT.c=skip"
set "ACT.d=skipall"
set "ACT.e=rollback"
set "ACT.f=quick"
set "ACT.g=qmenu"
set "ACT.h=add_ugu"
set "ACT.i=add_ucd"
set "ACT.j=add_utbox"
set "ACT.k=add_urm"
set "ACT.l=replace_anyname"
set "ACT.n=nasty_sync"
set "ACT.o=unavailable"
set "ACT.p=add_custom_addon"
set "ACT.r=restore_files"
set "ACT.s=delete_backups"
set "ACT.t=extract_text"
set "ACT.u=check_update"
set "ACT.z=remove_username"

set "ACT.+=add_reg"
set "ACT.-=remove_reg"
set "ACT.x=exitn"

:: Loop through each character in the input
:: First, check for invalid characters in-process before executing any action
if not defined OPTIONS goto :end_process
if not "!OPTIONS:~16,1!" == "" (
    echo.
    echo(!RED!!uchoice.%LNG%! !YEL!!OPTIONS:~16,1!!RES!
    timeout /T 2 >nul
    goto :end_process
)
for /L %%I in (0,1,15) do (
    set "OPTION=!OPTIONS:~%%I,1!"
    if not "!OPTION!" == "" (
        set "UNREN_OPT_OK=0"
        for %%V in (1 2 3 4 5 6 7 a b c d e f g h i j k l n o p r s t u z + - x) do (
            if /i "!OPTION!" == "%%V" set "UNREN_OPT_OK=1"
        )
        if "!UNREN_OPT_OK!" == "0" (
            echo.
            echo(!RED!!uchoice.%LNG%! !YEL!!OPTION!!RES!
            timeout /T 2 >nul
            goto :end_process
        )
    )
)
:: Process each character in input, in order
for /L %%I in (0,1,15) do (
    set "OPTION=!OPTIONS:~%%I,1!"
    if "!OPTION!"=="" goto :end_process

    set "LABEL="
    REM Indirection: building ACT.<OPTION> properly
    for %%# in (!OPTION!) do set "LABEL=!ACT.%%#!"

    if defined LABEL (
        if /i "!LABEL!"=="exitn" (
            set "UNREN_A1=0"
            goto :exitn
        )
        call :!LABEL!
        set "MDEFS2=x"
    )
)

:end_process
timeout /T 2 >nul
goto :menu


:extract_rpa
set "extm1.en=Remove RPA archives after extraction? Enter [Y/N] (default N): "
set "extm1.fr=Supprimer les archives RPA après extraction ? Entrer [O/N] (par défaut N) : "
set "extm1.es=¿Eliminar los archivos RPA después de la extracción? Ingrese [S/N] (predeterminado N): "
set "extm1.it=Rimuovere gli archivi RPA dopo l'estrazione? Inserisci [S/N] (predefinito N): "
set "extm1.de=RPA-Archive nach der Extraktion entfernen? Geben Sie [Y/N] ein (Standard N): "
set "extm1.ru=Удалить архивы RPA после извлечения? Введите [Y/N] (по умолчанию N): "
set "extm1.zh=提取后是否删除 RPA 存档？输入 [Y/N]（默认 N）："

set "extm2.en=RPA archives will be renamed with .org extension."
set "extm2.fr=Les archives RPA seront renommées avec l'extension .org."
set "extm2.es=Los archivos RPA se renombrarán con la extensión .org."
set "extm2.it=Gli archivi RPA verranno rinominati con estensione .org."
set "extm2.de=RPA-Archive werden mit der Erweiterung .org umbenannt."
set "extm2.ru=Архивы RPA будут переименованы с расширением .org."
set "extm2.zh=RPA 存档将被重命名为 .org 扩展名。"

set "extm3.en=RPA archives will be deleted after extraction."
set "extm3.fr=Les archives RPA seront supprimées après extraction."
set "extm3.es=Los archivos RPA se eliminarán después de la extracción."
set "extm3.it=Gli archivi RPA verranno eliminati dopo l'estrazione."
set "extm3.de=RPA-Archive werden nach der Extraktion gelöscht."
set "extm3.ru=Архивы RPA будут удалены после извлечения."
set "extm3.zh=RPA 存档将在提取后被删除。"

set "extm4.en=Unpack all or select RPA archives? Enter [A/S] (default A): "
set "extm4.fr=Décompresser toutes les archives RPA ou sélectionner ? Entrer [T/S] (par défaut T) : "
set "extm4.es=¿Descomprimir todos o seleccionar archivos RPA? Ingrese [T/S] (predeterminado T): "
set "extm4.it=Decomprimere tutti o selezionare gli archivi RPA? Inserisci [T/S] (predefinito T): "
set "extm4.de=Alle oder ausgewählte RPA-Archive entpacken? Geben Sie [A/S] ein (Standard A): "
set "extm4.ru=Извлечь все или выбрать архивы RPA? Введите [A/S] (по умолчанию A): "
set "extm4.zh=解包全部还是选择 RPA 存档？输入 [A/S]（默认 A）："

set "extm5.en=You will select the RPA archives to unpack."
set "extm5.fr=Vous allez sélectionner les archives RPA à décompresser."
set "extm5.es=Seleccionará los archivos RPA para descomprimir."
set "extm5.it=Selezionerai gli archivi RPA da decomprimere."
set "extm5.de=Sie werden die RPA-Archive zum Entpacken auswählen."
set "extm5.ru=Вы выберете архивы RPA для распаковки."
set "extm5.zh=您将选择要解包的 RPA 存档。"

set "extm6.en=All RPA archives will be unpacked."
set "extm6.fr=Toutes les archives RPA seront décompressées."
set "extm6.es=Se descomprimirán todos los archivos RPA."
set "extm6.it=Verranno decompressi tutti gli archivi RPA."
set "extm6.de=Alle RPA-Archive werden entpackt."
set "extm6.ru=Все архивы RPA будут распакованы."
set "extm6.zh=所有 RPA 存档将被解包。"

set "extm7.en=Creating RPA version detection script"
set "extm7.fr=Création du script de détection de la version RPA"
set "extm7.es=Creando script de detección de versión RPA"
set "extm7.it=Creazione dello script di rilevamento della versione RPA"
set "extm7.de=Erstellen des Skripts zur Erkennung der RPA-Version"
set "extm7.ru=Создание скрипта для определения версии RPA"
set "extm7.zh=正在创建 RPA 版本检测脚本"

set "extm8.en=Searching for RPA files in the game directory"
set "extm8.fr=Recherche de fichiers RPA dans le répertoire du jeu"
set "extm8.es=Buscando archivos RPA en el directorio del juego"
set "extm8.it=Cercando file RPA nella directory di gioco"
set "extm8.de=Suche nach RPA-Dateien im Spieledirectory"
set "extm8.ru=Поиск файлов RPA в каталоге игры"
set "extm8.zh=在游戏目录中搜索 RPA 文件"

set "extm9.en=Creating rpatool script"
set "extm9.fr=Création du script rpatool"
set "extm9.es=Creando rpatool script"
set "extm9.it=Creazione di rpatool script"
set "extm9.de=Erstellen des rpatool Skripts"
set "extm9.ru=Создание rpatool скрипта"
set "extm9.zh=正在创建 rpatool 脚本"

set "extm9a.en=Creating altrpatool script"
set "extm9a.fr=Création du script altrpatool"
set "extm9a.es=Creando altrpatool script"
set "extm9a.it=Creazione di altrpatool script"
set "extm9a.de=Erstellen von altrpatool Skript"
set "extm9a.ru=Создание altrpatool скрипта"
set "extm9a.zh=正在创建 altrpatool 脚本"

set "extm10.en=RPA extension renamed to:"
set "extm10.fr=Extension RPA renommée en :"
set "extm10.es=Extensión RPA renombrada a:"
set "extm10.it=Estensione RPA rinominata in:"
set "extm10.de=RPA-Erweiterung umbenannt in:"
set "extm10.ru=Расширение RPA переименовано в:"
set "extm10.zh=RPA 扩展名已重命名为："

set "extm11.en=No RPA archive detected."
set "extm11.fr=Aucune archive RPA détectée."
set "extm11.es=No se detectó ningún archivo RPA."
set "extm11.it=Nessun archivio RPA rilevato."
set "extm11.de=Kein RPA-Archiv erkannt."
set "extm11.ru=Архив RPA не обнаружен."
set "extm11.zh=未检测到 RPA 存档。"

set "extm12.en=Error processing RPA files in"
set "extm12.fr=Erreur lors du traitement des fichiers RPA dans"
set "extm12.es=Error al procesar archivos RPA en"
set "extm12.it=Errore durante l'elaborazione dei file RPA in"
set "extm12.de=Fehler beim Verarbeiten von RPA-Dateien in"
set "extm12.ru=Ошибка при обработке файлов RPA в"
set "extm12.zh=处理 RPA 文件时出错："

:: set extm13 to extm15 are set later in the code because of the dynamic variables.

set "extm16.en=Unpacking file"
set "extm16.fr=Décompression du fichier"
set "extm16.es=Descomprimiendo archivo"
set "extm16.it=Decompressione del file"
set "extm16.de=Entpacken der Datei"
set "extm16.ru=Распаковка файла"
set "extm16.zh=正在解包文件"

set "extm17.en=Do you want to unpack the RPA archive:"
set "extm17.fr=Voulez-vous décompresser l'archive RPA :"
set "extm17.es=¿Quieres descomprimir el archivo RPA:"
set "extm17.it=Vuoi decomprimere l'archivio RPA:"
set "extm17.de=Möchten Sie das RPA-Archiv entpacken:"
set "extm17.ru=Вы хотите распаковать архив RPA:"
set "extm17.zh=是否要解包 RPA 存档："

:: set extm18 to extm22 are set later in the code because of the dynamic variables.

set "extm23.en=Extension found:"
set "extm23.fr=Extension trouvée :"
set "extm23.es=Extensión encontrada:"
set "extm23.it=Estensione trovata:"
set "extm23.de=Erweiterung gefunden:"
set "extm23.ru=Найдено расширение:"
set "extm23.zh=找到扩展名："

:: set extm26 are set later in the code because of the dynamic variables.

set "extm27.en=Creating RPA archive detection script"
set "extm27.fr=Création du script de détection des archives RPA"
set "extm27.es=Creando script de detección de archivos RPA"
set "extm27.it=Creazione dello script di rilevamento degli archivi RPA"
set "extm27.de=Erstellen des Skripts zur Erkennung von RPA-Archiven"
set "extm27.ru=Создание скрипта для определения архивов RPA"
set "extm27.zh=正在创建 RPA 存档检测脚本"

cd /d "!WORKDIR!"

set "UNREN_A1=RPA extract phase"
call :DisplayVars

set "rpaExt=rpa"
set "unren_rpa=!UNREN_TMP!\unren_rpa.py"
set "rpa_listfile=!UNREN_TMP!\rpa_list.txt"
set "rpa_manifest=!UNREN_TMP!\rpa_manifest.json"
set "rpa_pathsfile=!UNREN_TMP!\rpa_paths.txt"
if exist "!rpa_manifest!" del /f /q "!rpa_manifest!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if exist "!rpa_pathsfile!" del /f /q "!rpa_pathsfile!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if exist "!rpa_listfile!" del /f /q "!rpa_listfile!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"

>"!unren_rpa!.b64" (
    <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uCiMgLSotIGNvZGluZzogdXRmLTggLSotCgojIFVuaWZpZWQgSGlnaC1TcGVlZCBSZW4nUHkgQXJjaGl2ZSBFbmdpbmUgKFB5dGhvbiAyLjcgKyBQeXRob24gMy54KQojIFN1cHBvcnRzOiBSUEEtMS4wICgucnBpKSwgUlBBLTIuMCwgUlBBLTMuMCwgUlBBLTMuMiwgUldBLTMuMCwgU1ZBQy0xLjAsCiMgICAgICAgICAgIEpBUyAoLmphcyksIElMLWVuY3J5cHRlZCBmaWxlcywgYW5kIGN1c3RvbSByZW5weS5sb2FkZXIgYXJjaGl2ZXMuCgpmcm9tIF9fZnV0dXJlX18gaW1wb3J0IHByaW50X2Z1bmN0aW9uCmltcG9ydCBzeXMKaW1wb3J0IG9zCmltcG9ydCB6bGliCmltcG9ydCBzdHJ1Y3QKaW1wb3J0IGhhc2hsaWIKaW1wb3J0IGJpbmFzY2lpCmltcG9ydCBjb2RlY3MKaW1wb3J0IHVuaWNvZGVkYXRhCmltcG9ydCBqc29uCmltcG9ydCBhcmdwYXJzZQppbXBvcnQgdGltZQppbXBvcnQgdGhyZWFkaW5nCmltcG9ydCB0ZW1wZmlsZQoKdHJ5OgogICAgaW1wb3J0IHF1ZXVlCmV4Y2VwdCBJbXBvcnRFcnJvcjoKICAgIGltcG9ydCBRdWV1ZSBhcyBxdWV1ZQoKaW1wb3J0IGlvCmltcG9ydCBwaWNrbGUKaW1wb3J0IHBpY2tsZXRvb2xzCgp0cnk6CiAgICBmcm9tIG11bHRpcHJvY2Vzc2luZyBpbXBvcnQgY3B1X2NvdW50CmV4Y2VwdCBFeGNlcHRpb246CiAgICBkZWYgY3B1X2NvdW50KCk6CiAgICAgICAgcmV0dXJuIDQKCgpQWTMgPSBzeXMudmVyc2lvbl9pbmZvWzBdID49IDMKaWYgUFkzOgogICAgX1RFWFQgPSBzdHIKICAgIF9JTlRfVFlQRVMgPSAoaW50LCkKICAgIGRlZiBfdG9fYnl0ZXMocyk6CiAgICAgICAgaWYgaXNpbnN0YW5jZShzLCBieXRlcyk6CiAgICAgICAgICAgIHJldHVybiBzCiAgICAgICAgcmV0dXJuIHMuZW5jb2RlKCd1dGYtOCcpCiAgICBkZWYgX25vcm1fbmFtZShuYW1lKToKICAgICAgICBpZiBpc2luc3RhbmNlKG5hbWUsIGJ5dGVzKToKICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgcmV0dXJuIG5hbWUuZGVjb2RlKCd1dGYtOCcpCiAgICAgICAgICAgIGV4Y2VwdCBVbmljb2RlRGVjb2RlRXJyb3I6CiAgICAgICAgICAgICAgICByZXR1cm4gbmFtZS5kZWNvZGUoJ2xhdGluLTEnKQogICAgICAgIHJldHVybiBuYW1lCiAgICBkZWYgX25vcm1fcHJlZml4KHByZWZpeCk6CiAgICAgICAgaWYgcHJlZml4IGlzIE5vbmU6CiAgICAgICAgICAgIHJldHVybiBiJycKICAgICAgICBpZiBpc2luc3RhbmNlKHByZWZpeCwgYnl0ZXMpOgogICAgICAgICAgICByZXR1cm4gcHJlZml4CiAgICAgICAgcmV0dXJuIHByZWZpeC5lbmNvZGUoJ2xhdGluLTEnKQogICAgZGVmIF9waWNrbGVfbG9hZHNfYnl0ZXMocmF3KToKICAgICAgICByZXR1cm4gX2xvYWRfaW5kZXgocmF3LCBlbmNvZGluZz0nYnl0ZXMnKQogICAgZGVmIF9waWNrbGVfbG9hZHNfYXV0byhyYXcpOgogICAgICAgIHRyeToKICAgICAgICAgICAgcmV0dXJuIF9sb2FkX2luZGV4KHJhdywgZW5jb2Rpbmc9J3V0Zi04JykKICAgICAgICBleGNlcHQgVW5pY29kZURlY29kZUVycm9yOgogICAgICAgICAgICByZXR1cm4gX2xvYWRfaW5kZXgocmF3LCBlbmNvZGluZz0nbGF0aW4xJykKICAgIGRlZiBfeG9yKGEsIGIpOgogICAgICAgIG4gPSBsZW4oYSkKICAgICAgICBpZiBuID09IDA6CiAgICAgICAgICAgIHJldHVybiBiJycKICAgICAgICByZXR1cm4gKGludC5mcm9tX2J5dGVzKGEsICdsaXR0bGUnKSBeIGludC5mcm9tX2J5dGVzKGIsICdsaXR0bGUnKSkudG9fYnl0ZXMobiwgJ2xpdHRsZScpCmVsc2U6CiAgICBfVEVYVCA9IHVuaWNvZGUKICAgIF9JTlRfVFlQRVMgPSAoaW50LCBsb25nKQogICAgZGVmIF90b19ieXRlcyhzKToKICAgICAgICBpZiBpc2luc3RhbmNlKHMsIHN0cik6CiAgICAgICAgICAgIHJldHVybiBzCiAgICAgICAgcmV0dXJuIHMuZW5jb2RlKCd1dGYtOCcpCiAgICBkZWYgX25vcm1fbmFtZShuYW1lKToKICAgICAgICBpZiBpc2luc3RhbmNlKG5hbWUsIHVuaWNvZGUpOgogICAgICAgICAgICByZXR1cm4gbmFtZQogICAgICAgIHRyeToKICAgICAgICAgICAgcmV0dXJuIG5hbWUuZGVjb2RlKCd1dGYtOCcpCiAgICAgICAgZXhjZXB0IFVuaWNvZGVEZWNvZGVFcnJvcjoKICAgICAgICAgICAgcmV0dXJuIG5hbWUuZGVjb2RlKCdsYXRpbi0xJykKICAgIGRlZiBfbm9ybV9wcmVmaXgocHJlZml4KToKICAgICAgICBpZiBwcmVmaXggaXMgTm9uZToKICAgICAgICAgICAgcmV0dXJuIGInJwogICAgICAgIGlmIGlzaW5zdGFuY2UocHJlZml4LCB1bmljb2RlKToKICAgICAgICAgICAgcmV0dXJuIHByZWZpeC5lbmNvZGUoJ2xhdGluLTEnKQogICAgICAgIHJldHVybiBwcmVmaXgKICAgIGRlZiBfcGlja2xlX2xvYWRzX2J5dGVzKHJhdyk6CiAgICAgICAgcmV0dXJuIF9sb2FkX2luZGV4KHJhdykKICAgIGRlZiBfcGlja2xlX2xvYWRzX2F1dG8ocmF3KToKICAgICAgICByZXR1cm4gX2xvYWRfaW5kZXgocmF3KQogICAgZGVmIF94b3IoYSwgYik6CiAgICAgICAgbiA9IGxlbihhKQogICAgICAgIGlmIG4gPT0gMDoKICAgICAgICAgICAgcmV0dXJuIGInJwogICAgICAgIHZhbCA9IGludChiaW5hc2NpaS5oZXhsaWZ5KGEpLCAxNikgXiBpbnQoYmluYXNjaWkuaGV4bGlmeShiKSwgMTYpCiAgICAgICAgcmV0dXJuIGJpbmFzY2lpLnVuaGV4bGlmeSgnJTAqeCcgJSAoMiAqIG4sIHZhbCkpCgoKY2xhc3MgVW5zYWZlQXJjaGl2ZUVycm9yKHBpY2tsZS5VbnBpY2tsaW5nRXJyb3IpOgogICAgcGFzcwoKCmRlZiBfbGVnYWN5X2J5dGVzKHRleHQsIGVuY29kaW5nKToKICAgIGlmIGlzaW5zdGFuY2UoZW5jb2RpbmcsIGJ5dGVzKToKICAgICAgICBpZiBlbmNvZGluZyBub3QgaW4gKGInbGF0aW4xJywgYidsYXRpbi0xJyk6CiAgICAgICAgICAgIHJhaXNlIFVuc2FmZUFyY2hpdmVFcnJvcignaW52YWxpZCBsZWdhY3kgYnl0ZSBlbmNvZGluZycpCiAgICBlbGlmIGlzaW5zdGFuY2UoZW5jb2RpbmcsIF9URVhUKToKICAgICAgICBpZiBlbmNvZGluZyBub3QgaW4gKCdsYXRpbjEnLCAnbGF0aW4tMScpOgogICAgICAgICAgICByYWlzZSBVbnNhZmVBcmNoaXZlRXJyb3IoJ2ludmFsaWQgbGVnYWN5IGJ5dGUgZW5jb2RpbmcnKQogICAgZWxzZToKICAgICAgICByYWlzZSBVbnNhZmVBcmNoaXZlRXJyb3IoJ2ludmFsaWQgbGVnYWN5IGJ5dGUgZW5jb2RpbmcnKQogICAgaWYgaXNpbnN0YW5jZSh0ZXh0LCBieXRlcyk6CiAgICAgICAgcmV0dXJuIHRleHQKICAgIGlmIGlzaW5zdGFuY2UodGV4dCwgX1RFWFQpOgogICAgICAgIHJldHVybiB0ZXh0LmVuY29kZSgnbGF0aW4xJykKICAgIHJhaXNlIFVuc2FmZUFyY2hpdmVFcnJvcignaW52YWxpZCBsZWdhY3kgYnl0ZSBzdHJpbmcnKQoKCmRlZiBfZW1wdHlfYnl0ZXMoKToKICAgIHJldHVybiBiJycKCgpjbGFzcyBSZXN0cmljdGVkVW5waWNrbGVyKHBpY2tsZS5VbnBpY2tsZXIpOgogICAgZGVmIGZpbmRfY2xhc3Moc2VsZiwgbW9kdWxlLCBuYW1lKToKICAgICAgICBpZiAobW9kdWxlLCBuYW1lKSA9PSAoJ19jb2RlY3MnLCAnZW5jb2RlJyk6CiAgICAgICAgICAgIHJldHVybiBfbGVnYWN5X2J5dGVzCiAgICAgICAgaWYgbW9kdWxlIGluICgnX19idWlsdGluX18nLCAnYnVpbHRpbnMnKSBhbmQgbmFtZSA9PSAnYnl0ZXMnOgogICAgICAgICAgICByZXR1cm4gX2VtcHR5X2J5dGVzCiAgICAgICAgcmFpc2UgVW5zYWZlQXJjaGl2ZUVycm9yKCdmb3JiaWRkZW4gYXJjaGl2ZSBpbmRleCBnbG9iYWw6ICVzLiVzJyAlIChtb2R1bGUsIG5hbWUpKQoKCl9BTExPV0VEX09QQ09ERVMgPSBmcm96ZW5zZXQoKAogICAgJ1BST1RPJywgJ0ZSQU1FJywgJ1NUT1AnLAogICAgJ05PTkUnLCAnTkVXVFJVRScsICdORVdGQUxTRScsCiAgICAnSU5UJywgJ0JJTklOVCcsICdCSU5JTlQxJywgJ0JJTklOVDInLCAnTE9ORycsICdMT05HMScsICdMT05HNCcsCiAgICAnRkxPQVQnLCAnQklORkxPQVQnLAogICAgJ1NUUklORycsICdCSU5TVFJJTkcnLCAnU0hPUlRfQklOU1RSSU5HJywKICAgICdCSU5CWVRFUycsICdTSE9SVF9CSU5CWVRFUycsICdCSU5CWVRFUzgnLAogICAgJ1VOSUNPREUnLCAnU0hPUlRfQklOVU5JQ09ERScsICdCSU5VTklDT0RFJywgJ0JJTlVOSUNPREU4JywKICAgICdFTVBUWV9MSVNUJywgJ0FQUEVORCcsICdBUFBFTkRTJywgJ0xJU1QnLAogICAgJ0VNUFRZX1RVUExFJywgJ1RVUExFJywgJ1RVUExFMScsICdUVVBMRTInLCAnVFVQTEUzJywKICAgICdFTVBUWV9ESUNUJywgJ0RJQ1QnLCAnU0VUSVRFTScsICdTRVRJVEVNUycsCiAgICAnRU1QVFlfU0VUJywgJ0FERElURU1TJywgJ0ZST1pFTlNFVCcsCiAgICAnUE9QJywgJ0RVUCcsICdNQVJLJywgJ1BPUF9NQVJLJywKICAgICdHRVQnLCAnQklOR0VUJywgJ0xPTkdfQklOR0VUJywKICAgICdQVVQnLCAnQklOUFVUJywgJ0xPTkdfQklOUFVUJywgJ01FTU9JWkUnLAogICAgJ0dMT0JBTCcsICdTVEFDS19HTE9CQUwnLCAnUkVEVUNFJywKKSkKCl9BTExPV0VEX0dMT0JBTF9TVFJTID0gZnJvemVuc2V0KCgKICAgICdfY29kZWNzIGVuY29kZScsCiAgICAnYnVpbHRpbnMgYnl0ZXMnLAogICAgJ19fYnVpbHRpbl9fIGJ5dGVzJywKKSkKX0FMTE9XRURfR0xPQkFMX1BBSVJTID0gZnJvemVuc2V0KCgKICAgICgnX2NvZGVjcycsICdlbmNvZGUnKSwKICAgICgnYnVpbHRpbnMnLCAnYnl0ZXMnKSwKICAgICgnX19idWlsdGluX18nLCAnYnl0ZXMnKSwKKSkKX0NPREUyT1BfS0VZX0lTX0JZVEVTID0gaXNpbnN0YW5jZShuZXh0KGl0ZXIocGlja2xldG9vbHMuY29kZTJvcCkpLCBieXRlcykKX01BWF9JTkRFWF9CWVRFUyA9IDY0ICogMTAyNCAqIDEwMjQKCgpkZWYgX3JlYWRfZ2xvYmFsX2FyZyhvcCwgc3RyZWFtKToKICAgIHRyeToKICAgICAgICBhcmcgPSBvcC5hcmcucmVhZGVyKHN0cmVhbSkKICAgIGV4Y2VwdCBFeGNlcHRpb24gYXMgZToKICAgICAgICByYWlzZSBVbnNhZmVBcmNoaXZlRXJyb3IoJ2ludmFsaWQgR0xPQkFMIG9wY29kZTogJXMnICUgZSkKICAgIGlmIG5vdCBpc2luc3RhbmNlKGFyZywgX1RFWFQpOgogICAgICAgIGFyZyA9IGFyZy5kZWNvZGUoJ2xhdGluLTEnLCAncmVwbGFjZScpCiAgICByZXR1cm4gYXJnCgoKZGVmIF92YWxpZGF0ZV9waWNrbGVfc3RyZWFtKHJhdyk6CiAgICBzdHJlYW0gPSBpby5CeXRlc0lPKHJhdykKICAgIHN0YWNrID0gW10KICAgIG1lbW8gPSB7fQogICAgbWFyayA9IG9iamVjdCgpCiAgICBuZXh0X21lbW8gPSAwCiAgICBzYXdfc3RvcCA9IEZhbHNlCgogICAgZGVmIF9wb3BfdG9fbWFyaygpOgogICAgICAgIGl0ZW1zID0gW10KICAgICAgICB3aGlsZSBzdGFjazoKICAgICAgICAgICAgdiA9IHN0YWNrLnBvcCgpCiAgICAgICAgICAgIGlmIHYgaXMgbWFyazoKICAgICAgICAgICAgICAgIGl0ZW1zLnJldmVyc2UoKQogICAgICAgICAgICAgICAgcmV0dXJuIGl0ZW1zCiAgICAgICAgcmFpc2UgVW5zYWZlQXJjaGl2ZUVycm9yKCdjb3JydXB0IHBpY2tsZSBNQVJLIHN0YWNrJykKCiAgICBkZWYgX3BvcF9pdGVtc190b19tYXJrKCk6CiAgICAgICAgaXRlbXMgPSBbXQogICAgICAgIHdoaWxlIHN0YWNrOgogICAgICAgICAgICB2ID0gc3RhY2sucG9wKCkKICAgICAgICAgICAgaWYgdiBpcyBtYXJrOgogICAgICAgICAgICAgICAgaXRlbXMucmV2ZXJzZSgpCiAgICAgICAgICAgICAgICByZXR1cm4gaXRlbXMKICAgICAgICAgICAgaXRlbXMuYXBwZW5kKHYpCiAgICAgICAgcmFpc2UgVW5zYWZlQXJjaGl2ZUVy"
    <nul set /p="cm9yKCdjb3JydXB0IHBpY2tsZSBNQVJLIHN0YWNrJykKCiAgICB3aGlsZSBUcnVlOgogICAgICAgIHJhd19jb2RlID0gc3RyZWFtLnJlYWQoMSkKICAgICAgICBpZiBub3QgcmF3X2NvZGU6CiAgICAgICAgICAgIHJhaXNlIFVuc2FmZUFyY2hpdmVFcnJvcigndHJ1bmNhdGVkIGFyY2hpdmUgaW5kZXggcGlja2xlJykKICAgICAgICBrZXkgPSByYXdfY29kZSBpZiBfQ09ERTJPUF9LRVlfSVNfQllURVMgZWxzZSByYXdfY29kZS5kZWNvZGUoJ2xhdGluMScpCiAgICAgICAgb3AgPSBwaWNrbGV0b29scy5jb2RlMm9wLmdldChrZXkpCiAgICAgICAgaWYgb3AgaXMgTm9uZSBvciBvcC5uYW1lIG5vdCBpbiBfQUxMT1dFRF9PUENPREVTOgogICAgICAgICAgICByYWlzZSBVbnNhZmVBcmNoaXZlRXJyb3IoJ2ZvcmJpZGRlbiBhcmNoaXZlIGluZGV4IG9wY29kZTogJXInICUgKHJhd19jb2RlLCkpCiAgICAgICAgbmFtZSA9IG9wLm5hbWUKCiAgICAgICAgaWYgbmFtZSA9PSAnU1RPUCc6CiAgICAgICAgICAgIHNhd19zdG9wID0gVHJ1ZQogICAgICAgICAgICBicmVhawoKICAgICAgICBpZiBuYW1lID09ICdTVFJJTkcnOgogICAgICAgICAgICBsbiA9IHN0cmVhbS5yZWFkbGluZSgpCiAgICAgICAgICAgIGlmIG5vdCBsbi5lbmRzd2l0aChiJ1xuJyk6CiAgICAgICAgICAgICAgICByYWlzZSBVbnNhZmVBcmNoaXZlRXJyb3IoJ3VudGVybWluYXRlZCBTVFJJTkcgb3Bjb2RlJykKICAgICAgICAgICAgc3RhY2suYXBwZW5kKCgnb3RoZXInLCBOb25lKSkKICAgICAgICAgICAgY29udGludWUKCiAgICAgICAgaWYgbmFtZSA9PSAnR0xPQkFMJzoKICAgICAgICAgICAgZ3N0ciA9IF9yZWFkX2dsb2JhbF9hcmcob3AsIHN0cmVhbSkKICAgICAgICAgICAgaWYgZ3N0ciBub3QgaW4gX0FMTE9XRURfR0xPQkFMX1NUUlM6CiAgICAgICAgICAgICAgICByYWlzZSBVbnNhZmVBcmNoaXZlRXJyb3IoJ2ZvcmJpZGRlbiBhcmNoaXZlIGluZGV4IGdsb2JhbDogJXMnICUgZ3N0cikKICAgICAgICAgICAgc3RhY2suYXBwZW5kKCgnZm4nLCB0dXBsZShnc3RyLnNwbGl0KCcgJywgMSkpKSkKICAgICAgICAgICAgY29udGludWUKCiAgICAgICAgYXJnID0gTm9uZQogICAgICAgIGlmIG9wLmFyZyBpcyBub3QgTm9uZToKICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgYXJnID0gb3AuYXJnLnJlYWRlcihzdHJlYW0pCiAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb24gYXMgZToKICAgICAgICAgICAgICAgIHJhaXNlIFVuc2FmZUFyY2hpdmVFcnJvcignbWFsZm9ybWVkIG9wY29kZSAlczogJXMnICUgKG5hbWUsIGUpKQoKICAgICAgICBpZiBuYW1lID09ICdQUk9UTyc6CiAgICAgICAgICAgIGlmIGFyZyA+IDQ6CiAgICAgICAgICAgICAgICByYWlzZSBVbnNhZmVBcmNoaXZlRXJyb3IoJ3Vuc3VwcG9ydGVkIHBpY2tsZSBwcm90b2NvbCAlcycgJSBhcmcpCiAgICAgICAgZWxpZiBuYW1lID09ICdGUkFNRSc6CiAgICAgICAgICAgICMgRlJBTUUgb25seSBjYXJyaWVzIGFuIDgtYnl0ZSBmcmFtZSBzaXplIHByZWZpeDsgYm9keSBvcGNvZGVzIGZvbGxvdyBpbW1lZGlhdGVseS4KICAgICAgICAgICAgcGFzcwogICAgICAgIGVsaWYgbmFtZSA9PSAnTUFSSyc6CiAgICAgICAgICAgIHN0YWNrLmFwcGVuZChtYXJrKQogICAgICAgIGVsaWYgbmFtZSA9PSAnUE9QJzoKICAgICAgICAgICAgaWYgbm90IHN0YWNrIG9yIHN0YWNrLnBvcCgpIGlzIG1hcms6CiAgICAgICAgICAgICAgICByYWlzZSBVbnNhZmVBcmNoaXZlRXJyb3IoJ2ludmFsaWQgUE9QIGluIGFyY2hpdmUgcGlja2xlJykKICAgICAgICBlbGlmIG5hbWUgPT0gJ1BPUF9NQVJLJzoKICAgICAgICAgICAgX3BvcF90b19tYXJrKCkKICAgICAgICBlbGlmIG5hbWUgPT0gJ0RVUCc6CiAgICAgICAgICAgIGlmIG5vdCBzdGFjayBvciBzdGFja1stMV0gaXMgbWFyazoKICAgICAgICAgICAgICAgIHJhaXNlIFVuc2FmZUFyY2hpdmVFcnJvcignaW52YWxpZCBEVVAgaW4gYXJjaGl2ZSBwaWNrbGUnKQogICAgICAgICAgICBzdGFjay5hcHBlbmQoc3RhY2tbLTFdKQogICAgICAgIGVsaWYgbmFtZSBpbiAoJ1BVVCcsICdCSU5QVVQnLCAnTE9OR19CSU5QVVQnKToKICAgICAgICAgICAgaWYgbm90IHN0YWNrIG9yIHN0YWNrWy0xXSBpcyBtYXJrOgogICAgICAgICAgICAgICAgcmFpc2UgVW5zYWZlQXJjaGl2ZUVycm9yKCdpbnZhbGlkIFBVVCBpbiBhcmNoaXZlIHBpY2tsZScpCiAgICAgICAgICAgIGlmIGFyZyA8IDAgb3IgYXJnID49IGxlbihyYXcpOgogICAgICAgICAgICAgICAgcmFpc2UgVW5zYWZlQXJjaGl2ZUVycm9yKCdhcmNoaXZlIHBpY2tsZSBtZW1vIGluZGV4IGV4Y2VlZHMgc3RyZWFtIHNpemUnKQogICAgICAgICAgICBtZW1vW2FyZ10gPSBzdGFja1stMV0KICAgICAgICBlbGlmIG5hbWUgPT0gJ01FTU9JWkUnOgogICAgICAgICAgICBpZiBub3Qgc3RhY2sgb3Igc3RhY2tbLTFdIGlzIG1hcms6CiAgICAgICAgICAgICAgICByYWlzZSBVbnNhZmVBcmNoaXZlRXJyb3IoJ2ludmFsaWQgTUVNT0laRSBpbiBhcmNoaXZlIHBpY2tsZScpCiAgICAgICAgICAgIG1lbW9bbmV4dF9tZW1vXSA9IHN0YWNrWy0xXQogICAgICAgICAgICBuZXh0X21lbW8gKz0gMQogICAgICAgIGVsaWYgbmFtZSBpbiAoJ0dFVCcsICdCSU5HRVQnLCAnTE9OR19CSU5HRVQnKToKICAgICAgICAgICAgaWYgYXJnIG5vdCBpbiBtZW1vOgogICAgICAgICAgICAgICAgcmFpc2UgVW5zYWZlQXJjaGl2ZUVycm9yKCdpbnZhbGlkIEdFVCBpbiBhcmNoaXZlIHBpY2tsZScpCiAgICAgICAgICAgIHN0YWNrLmFwcGVuZChtZW1vW2FyZ10pCiAgICAgICAgZWxpZiBuYW1lIGluICgnVU5JQ09ERScsICdTSE9SVF9CSU5VTklDT0RFJywgJ0JJTlVOSUNPREUnLCAnQklOVU5JQ09ERTgnLAogICAgICAgICAgICAgICAgICAgICAgJ0JJTlNUUklORycsICdTSE9SVF9CSU5TVFJJTkcnKToKICAgICAgICAgICAgc3ZhbCA9IGFyZyBpZiBpc2luc3RhbmNlKGFyZywgX1RFWFQpIGVsc2UgYXJnLmRlY29kZSgnbGF0aW4tMScsICdyZXBsYWNlJykKICAgICAgICAgICAgc3RhY2suYXBwZW5kKCgnc3RyJywgc3ZhbCkpCiAgICAgICAgZWxpZiBuYW1lIGluICgnTk9ORScsICdORVdUUlVFJywgJ05FV0ZBTFNFJywKICAgICAgICAgICAgICAgICAgICAgICdJTlQnLCAnQklOSU5UJywgJ0JJTklOVDEnLCAnQklOSU5UMicsICdMT05HJywgJ0xPTkcxJywgJ0xPTkc0JywKICAgICAgICAgICAgICAgICAgICAgICdGTE9BVCcsICdCSU5GTE9BVCcsICdCSU5CWVRFUycsICdTSE9SVF9CSU5CWVRFUycsICdCSU5CWVRFUzgnKToKICAgICAgICAgICAgc3RhY2suYXBwZW5kKCgnb3RoZXInLCBOb25lKSkKICAgICAgICBlbGlmIG5hbWUgaW4gKCdFTVBUWV9MSVNUJywgJ0VNUFRZX1RVUExFJywgJ0VNUFRZX0RJQ1QnLCAnRU1QVFlfU0VUJyk6CiAgICAgICAgICAgIHN0YWNrLmFwcGVuZCgoJ290aGVyJywgTm9uZSkpCiAgICAgICAgZWxpZiBuYW1lIGluICgnTElTVCcsICdESUNUJywgJ0ZST1pFTlNFVCcsICdUVVBMRScpOgogICAgICAgICAgICBfcG9wX3RvX21hcmsoKQogICAgICAgICAgICBzdGFjay5hcHBlbmQoKCdvdGhlcicsIE5vbmUpKQogICAgICAgIGVsaWYgbmFtZSA9PSAnVFVQTEUxJzoKICAgICAgICAgICAgaWYgbGVuKHN0YWNrKSA8IDEgb3Igc3RhY2tbLTFdIGlzIG1hcms6CiAgICAgICAgICAgICAgICByYWlzZSBVbnNhZmVBcmNoaXZlRXJyb3IoJ2ludmFsaWQgVFVQTEUxJykKICAgICAgICAgICAgc3RhY2sucG9wKCkKICAgICAgICAgICAgc3RhY2suYXBwZW5kKCgnb3RoZXInLCBOb25lKSkKICAgICAgICBlbGlmIG5hbWUgPT0gJ1RVUExFMic6CiAgICAgICAgICAgIGlmIGxlbihzdGFjaykgPCAyIG9yIHN0YWNrWy0xXSBpcyBtYXJrIG9yIHN0YWNrWy0yXSBpcyBtYXJrOgogICAgICAgICAgICAgICAgcmFpc2UgVW5zYWZlQXJjaGl2ZUVycm9yKCdpbnZhbGlkIFRVUExFMicpCiAgICAgICAgICAgIHN0YWNrLnBvcCgpCiAgICAgICAgICAgIHN0YWNrLnBvcCgpCiAgICAgICAgICAgIHN0YWNrLmFwcGVuZCgoJ290aGVyJywgTm9uZSkpCiAgICAgICAgZWxpZiBuYW1lID09ICdUVVBMRTMnOgogICAgICAgICAgICBpZiBsZW4oc3RhY2spIDwgMyBvciBzdGFja1stMV0gaXMgbWFyayBvciBzdGFja1stMl0gaXMgbWFyayBvciBzdGFja1stM10gaXMgbWFyazoKICAgICAgICAgICAgICAgIHJhaXNlIFVuc2FmZUFyY2hpdmVFcnJvcignaW52YWxpZCBUVVBMRTMnKQogICAgICAgICAgICBzdGFjay5wb3AoKQogICAgICAgICAgICBzdGFjay5wb3AoKQogICAgICAgICAgICBzdGFjay5wb3AoKQogICAgICAgICAgICBzdGFjay5hcHBlbmQoKCdvdGhlcicsIE5vbmUpKQogICAgICAgIGVsaWYgbmFtZSA9PSAnQVBQRU5EJzoKICAgICAgICAgICAgaWYgbGVuKHN0YWNrKSA8IDIgb3Igc3RhY2tbLTFdIGlzIG1hcmsgb3Igc3RhY2tbLTJdIGlzIG1hcms6CiAgICAgICAgICAgICAgICByYWlzZSBVbnNhZmVBcmNoaXZlRXJyb3IoJ2ludmFsaWQgQVBQRU5EJykKICAgICAgICAgICAgc3RhY2sucG9wKCkKICAgICAgICBlbGlmIG5hbWUgPT0gJ1NFVElURU0nOgogICAgICAgICAgICBpZiBsZW4oc3RhY2spIDwgMyBvciBzdGFja1stMV0gaXMgbWFyayBvciBzdGFja1stMl0gaXMgbWFyayBvciBzdGFja1stM10gaXMgbWFyazoKICAgICAgICAgICAgICAgIHJhaXNlIFVuc2FmZUFyY2hpdmVFcnJvcignaW52YWxpZCBTRVRJVEVNJykKICAgICAgICAgICAgc3RhY2sucG9wKCkKICAgICAgICAgICAgc3RhY2sucG9wKCkKICAgICAgICBlbGlmIG5hbWUgaW4gKCdBUFBFTkRTJywgJ1NFVElURU1TJywgJ0FERElURU1TJyk6CiAgICAgICAgICAgIF9wb3BfaXRlbXNfdG9fbWFyaygpCiAgICAgICAgICAgIGlmIG5vdCBzdGFjayBvciBzdGFja1stMV0gaXMgbWFyazoKICAgICAgICAgICAgICAgIHJhaXNlIFVuc2FmZUFyY2hpdmVFcnJvcignaW52YWxpZCAlcycgJSBuYW1lKQogICAgICAgIGVsaWYgbmFtZSA9PSAnU1RBQ0tfR0xPQkFMJzoKICAgICAgICAgICAgaWYgbGVuKHN0YWNrKSA8IDI6CiAgICAgICAgICAgICAgICByYWlzZSBVbnNhZmVBcmNoaXZlRXJyb3IoJ2ludmFsaWQgU1RBQ0tfR0xPQkFMIHN0YWNrJykKICAgICAgICAgICAgYXR0cl9pdGVtID0gc3RhY2sucG9wKCkKICAgICAgICAgICAgbW9kX2l0ZW0gPSBzdGFjay5wb3AoKQogICAgICAgICAgICBpZiAoYXR0cl9pdGVtWzBdICE9ICdzdHInIG9yIG1vZF9pdGVtWzBdICE9ICdzdHInCiAgICAgICAgICAgICAgICAgICAgb3IgKG1vZF9pdGVtWzFdLCBhdHRyX2l0ZW1bMV0pIG5vdCBpbiBfQUxMT1dFRF9HTE9CQUxfUEFJUlMpOgogICAgICAgICAgICAgICAgcmFpc2UgVW5zYWZlQXJjaGl2ZUVycm9yKCdmb3JiaWRkZW4gU1RBQ0tfR0xPQkFMIHRhcmdldCcpCiAgICAgICAgICAgIHN0YWNrLmFwcGVuZCgoJ2ZuJywgKG1vZF9pdGVtWzFdLCBhdHRyX2l0ZW1bMV0pKSkKICAgICAgICBlbGlmIG5hbWUgPT0gJ1JFRFVDRSc6CiAgICAgICAgICAgIGlmIGxlbihzdGFjaykgPCAyOgogICAgICAgICAgICAgICAgcmFpc2UgVW5zYWZlQXJjaGl2ZUVycm9yKCdpbnZhbGlkIFJFRFVDRSBzdGFjaycpCiAgICAgICAgICAgIF9hcmdfaXRlbSA9IHN0YWNrLnBvcCgpCiAgICAgICAgICAgIGZuX2l0ZW0gPSBzdGFjay5wb3AoKQogICAgICAgICAgICBpZiBmbl9pdGVtWzBdICE9ICdmbicgb3IgZm5faXRlbVsxXSBu"
    <nul set /p="b3QgaW4gX0FMTE9XRURfR0xPQkFMX1BBSVJTOgogICAgICAgICAgICAgICAgcmFpc2UgVW5zYWZlQXJjaGl2ZUVycm9yKCdmb3JiaWRkZW4gUkVEVUNFIGNhbGxhYmxlJykKICAgICAgICAgICAgc3RhY2suYXBwZW5kKCgnb3RoZXInLCBOb25lKSkKCiAgICBpZiBub3Qgc2F3X3N0b3A6CiAgICAgICAgcmFpc2UgVW5zYWZlQXJjaGl2ZUVycm9yKCdtaXNzaW5nIFNUT1Agb3Bjb2RlIGluIGFyY2hpdmUgcGlja2xlJykKCgpkZWYgX3ZhbGlkYXRlX2luZGV4X29iaihvYmopOgogICAgaWYgbm90IGlzaW5zdGFuY2Uob2JqLCBkaWN0KToKICAgICAgICByYWlzZSBVbnNhZmVBcmNoaXZlRXJyb3IoJ2FyY2hpdmUgaW5kZXggcm9vdCBtdXN0IGJlIGEgZGljdCcpCiAgICBmb3IgaywgaXRlbXMgaW4gb2JqLml0ZW1zKCk6CiAgICAgICAgaWYgbm90IGlzaW5zdGFuY2UoaywgKGJ5dGVzLCBfVEVYVCkpOgogICAgICAgICAgICByYWlzZSBVbnNhZmVBcmNoaXZlRXJyb3IoJ2ludmFsaWQgYXJjaGl2ZSBpbmRleCBrZXkgdHlwZScpCiAgICAgICAgaWYgbm90IGlzaW5zdGFuY2UoaXRlbXMsIChsaXN0LCB0dXBsZSkpIG9yIG5vdCBpdGVtczoKICAgICAgICAgICAgcmFpc2UgVW5zYWZlQXJjaGl2ZUVycm9yKCdpbnZhbGlkIGFyY2hpdmUgaW5kZXggZW50cnkgbGlzdCcpCiAgICAgICAgZm9yIGUgaW4gaXRlbXM6CiAgICAgICAgICAgIGlmIG5vdCBpc2luc3RhbmNlKGUsIChsaXN0LCB0dXBsZSkpIG9yIGxlbihlKSBub3QgaW4gKDIsIDMpOgogICAgICAgICAgICAgICAgcmFpc2UgVW5zYWZlQXJjaGl2ZUVycm9yKCdpbnZhbGlkIGFyY2hpdmUgaW5kZXggZW50cnkgdHVwbGUnKQogICAgICAgICAgICBvZmYsIGxlbmd0aCA9IGVbMF0sIGVbMV0KICAgICAgICAgICAgaWYgKGlzaW5zdGFuY2Uob2ZmLCBib29sKSBvciBpc2luc3RhbmNlKGxlbmd0aCwgYm9vbCkKICAgICAgICAgICAgICAgICAgICBvciBub3QgaXNpbnN0YW5jZShvZmYsIF9JTlRfVFlQRVMpIG9yIG5vdCBpc2luc3RhbmNlKGxlbmd0aCwgX0lOVF9UWVBFUykpOgogICAgICAgICAgICAgICAgcmFpc2UgVW5zYWZlQXJjaGl2ZUVycm9yKCdpbnZhbGlkIGFyY2hpdmUgZW50cnkgb2Zmc2V0L2xlbmd0aCcpCiAgICAgICAgICAgIGlmIG9mZiA8IDAgb3IgbGVuZ3RoIDwgMDoKICAgICAgICAgICAgICAgIHJhaXNlIFVuc2FmZUFyY2hpdmVFcnJvcignbmVnYXRpdmUgYXJjaGl2ZSBlbnRyeSBvZmZzZXQvbGVuZ3RoJykKICAgICAgICAgICAgaWYgbGVuKGUpID09IDMgYW5kIGVbMl0gaXMgbm90IE5vbmUgYW5kIG5vdCBpc2luc3RhbmNlKGVbMl0sIChieXRlcywgX1RFWFQpKToKICAgICAgICAgICAgICAgIHJhaXNlIFVuc2FmZUFyY2hpdmVFcnJvcignaW52YWxpZCBhcmNoaXZlIGVudHJ5IHByZWZpeCcpCiAgICByZXR1cm4gb2JqCgoKZGVmIF9sb2FkX2luZGV4KHJhdywgKipvcHRzKToKICAgIGlmIGxlbihyYXcpID4gX01BWF9JTkRFWF9CWVRFUzoKICAgICAgICByYWlzZSBVbnNhZmVBcmNoaXZlRXJyb3IoJ2FyY2hpdmUgaW5kZXggZXhjZWVkcyBzYWZldHkgbGltaXQnKQogICAgX3ZhbGlkYXRlX3BpY2tsZV9zdHJlYW0ocmF3KQogICAgc3RyZWFtID0gaW8uQnl0ZXNJTyhyYXcpCiAgICBvYmogPSBSZXN0cmljdGVkVW5waWNrbGVyKHN0cmVhbSwgKipvcHRzKS5sb2FkKCkKICAgIHJldHVybiBfdmFsaWRhdGVfaW5kZXhfb2JqKG9iaikKCgpkZWYgX2RlY29tcHJlc3NfaW5kZXgoY29tcHJlc3NlZCwgbWF4X2J5dGVzPV9NQVhfSU5ERVhfQllURVMpOgogICAgaWYgbGVuKGNvbXByZXNzZWQpID4gbWF4X2J5dGVzOgogICAgICAgIHJhaXNlIFVuc2FmZUFyY2hpdmVFcnJvcignQ29tcHJlc3NlZCBhcmNoaXZlIGluZGV4IGV4Y2VlZHMgJWQgYnl0ZSBzYWZldHkgbGltaXQnICUgbWF4X2J5dGVzKQogICAgZCA9IHpsaWIuZGVjb21wcmVzc29iaigpCiAgICBvdXQgPSBkLmRlY29tcHJlc3MoY29tcHJlc3NlZCwgbWF4X2J5dGVzKQogICAgaWYgZC51bmNvbnN1bWVkX3RhaWw6CiAgICAgICAgcmFpc2UgVW5zYWZlQXJjaGl2ZUVycm9yKCdBcmNoaXZlIGluZGV4IGV4Y2VlZHMgJWQgYnl0ZSBzYWZldHkgbGltaXQnICUgbWF4X2J5dGVzKQogICAgIyB1bnVzZWRfZGF0YSBpcyBhdmFpbGFibGUgb24gUHl0aG9uIDIuNzsgYSBzZW50aW5lbCBwcm92ZXMgc3RyZWFtIGNvbXBsZXRpb24uCiAgICBzZW50aW5lbCA9IGInVU5SRU5fWkxJQl9FTkQnCiAgICBleHRyYSA9IGQuZGVjb21wcmVzcyhzZW50aW5lbCwgMSkKICAgIGlmIGV4dHJhIG9yIG5vdCBkLnVudXNlZF9kYXRhLmVuZHN3aXRoKHNlbnRpbmVsKToKICAgICAgICByYWlzZSBVbnNhZmVBcmNoaXZlRXJyb3IoJ2luY29tcGxldGUgb3IgdHJ1bmNhdGVkIHpsaWIgYXJjaGl2ZSBpbmRleCcpCiAgICByZXR1cm4gb3V0CgoKZGVmIF9lbmFibGVfdnRfd2luZG93cygpOgogICAgaWYgc3lzLnBsYXRmb3JtICE9ICd3aW4zMic6CiAgICAgICAgcmV0dXJuCiAgICB0cnk6CiAgICAgICAgaW1wb3J0IGN0eXBlcwogICAgICAgIGszMiA9IGN0eXBlcy53aW5kbGwua2VybmVsMzIKICAgICAgICBoID0gazMyLkdldFN0ZEhhbmRsZSgtMTEpCiAgICAgICAgbSA9IGN0eXBlcy5jX3Vsb25nKDApCiAgICAgICAgazMyLkdldENvbnNvbGVNb2RlKGgsIGN0eXBlcy5ieXJlZihtKSkKICAgICAgICBrMzIuU2V0Q29uc29sZU1vZGUoaCwgbS52YWx1ZSB8IDB4MDAwNCkKICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgcGFzcwoKCl9lbmFibGVfdnRfd2luZG93cygpCkNZQSA9ICdcMDMzWzk2bScKR1JFID0gJ1wwMzNbOTJtJwpSRUQgPSAnXDAzM1s5MW0nCllFTCA9ICdcMDMzWzkzbScKUkVTID0gJ1wwMzNbMG0nCgoKIyAtLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0KIyBQdXJlLVB5dGhvbiBTSEFLRS0yNTYgZmFsbGJhY2sgKGZvciBQeXRob24gMi43IC8gb2xkIE9wZW5TU0wpCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tCl9NNjQgPSAweEZGRkZGRkZGRkZGRkZGRkYKX0tFQ0NBS19SQyA9IFsKICAgIDB4MDAwMDAwMDAwMDAwMDAwMSwgMHgwMDAwMDAwMDAwMDA4MDgyLCAweDgwMDAwMDAwMDAwMDgwOEEsCiAgICAweDgwMDAwMDAwODAwMDgwMDAsIDB4MDAwMDAwMDAwMDAwODA4QiwgMHgwMDAwMDAwMDgwMDAwMDAxLAogICAgMHg4MDAwMDAwMDgwMDA4MDgxLCAweDgwMDAwMDAwMDAwMDgwMDksIDB4MDAwMDAwMDAwMDAwMDA4QSwKICAgIDB4MDAwMDAwMDAwMDAwMDA4OCwgMHgwMDAwMDAwMDgwMDA4MDA5LCAweDAwMDAwMDAwODAwMDAwMEEsCiAgICAweDAwMDAwMDAwODAwMDgwOEIsIDB4ODAwMDAwMDAwMDAwMDA4QiwgMHg4MDAwMDAwMDAwMDA4MDg5LAogICAgMHg4MDAwMDAwMDAwMDA4MDAzLCAweDgwMDAwMDAwMDAwMDgwMDIsIDB4ODAwMDAwMDAwMDAwMDA4MCwKICAgIDB4MDAwMDAwMDAwMDAwODAwQSwgMHg4MDAwMDAwMDgwMDAwMDBBLCAweDgwMDAwMDAwODAwMDgwODEsCiAgICAweDgwMDAwMDAwMDAwMDgwODAsIDB4MDAwMDAwMDA4MDAwMDAwMSwgMHg4MDAwMDAwMDgwMDA4MDA4LApdCl9LRUNDQUtfUk9UID0gWwogICAgWzAsIDM2LCAzLCA0MSwgMThdLAogICAgWzEsIDQ0LCAxMCwgNDUsIDJdLAogICAgWzYyLCA2LCA0MywgMTUsIDYxXSwKICAgIFsyOCwgNTUsIDI1LCAyMSwgNTZdLAogICAgWzI3LCAyMCwgMzksIDgsIDE0XSwKXQoKCmRlZiBfcm9sNjQoYSwgbik6CiAgICBuICU9IDY0CiAgICBpZiBuID09IDA6CiAgICAgICAgcmV0dXJuIGEKICAgIHJldHVybiAoKGEgPDwgbikgfCAoYSA+PiAoNjQgLSBuKSkpICYgX002NAoKCmRlZiBfa2VjY2FrX2YobGFuZXMpOgogICAgZm9yIHJuZCBpbiByYW5nZSgyNCk6CiAgICAgICAgYyA9IFtsYW5lc1t4XSBeIGxhbmVzW3ggKyA1XSBeIGxhbmVzW3ggKyAxMF0gXiBsYW5lc1t4ICsgMTVdIF4gbGFuZXNbeCArIDIwXQogICAgICAgICAgICAgZm9yIHggaW4gcmFuZ2UoNSldCiAgICAgICAgZCA9IFtjWyh4IC0gMSkgJSA1XSBeIF9yb2w2NChjWyh4ICsgMSkgJSA1XSwgMSkgZm9yIHggaW4gcmFuZ2UoNSldCiAgICAgICAgbGFuZXMgPSBbbGFuZXNbaV0gXiBkW2kgJSA1XSBmb3IgaSBpbiByYW5nZSgyNSldCiAgICAgICAgYiA9IFswXSAqIDI1CiAgICAgICAgZm9yIHggaW4gcmFuZ2UoNSk6CiAgICAgICAgICAgIGZvciB5IGluIHJhbmdlKDUpOgogICAgICAgICAgICAgICAgYlt5ICsgNSAqICgoMiAqIHggKyAzICogeSkgJSA1KV0gPSBfcm9sNjQobGFuZXNbeCArIDUgKiB5XSwgX0tFQ0NBS19ST1RbeF1beV0pCiAgICAgICAgbGFuZXMgPSBbYlt4ICsgNSAqIHldIF4gKCh+YlsoeCArIDEpICUgNSArIDUgKiB5XSkgJiBiWyh4ICsgMikgJSA1ICsgNSAqIHldKQogICAgICAgICAgICAgICAgIGZvciB5IGluIHJhbmdlKDUpIGZvciB4IGluIHJhbmdlKDUpXQogICAgICAgIGxhbmVzWzBdIF49IF9LRUNDQUtfUkNbcm5kXQogICAgcmV0dXJuIGxhbmVzCgoKZGVmIF9zaGFrZTI1Nl9wdXJlKGRhdGEsIG4pOgogICAgcmF0ZSA9IDEzNgogICAgYnVmID0gYnl0ZWFycmF5KGRhdGEpCiAgICBidWYuYXBwZW5kKDB4MUYpCiAgICB3aGlsZSBsZW4oYnVmKSAlIHJhdGU6CiAgICAgICAgYnVmLmFwcGVuZCgwKQogICAgYnVmWy0xXSB8PSAweDgwCiAgICBsYW5lcyA9IFswXSAqIDI1CiAgICBmb3Igb2ZmIGluIHJhbmdlKDAsIGxlbihidWYpLCByYXRlKToKICAgICAgICBibG9jayA9IHN0cnVjdC51bnBhY2soJzwxN1EnLCBieXRlcyhidWZbb2ZmOm9mZiArIHJhdGVdKSkKICAgICAgICBmb3IgaSBpbiByYW5nZSgxNyk6CiAgICAgICAgICAgIGxhbmVzW2ldIF49IGJsb2NrW2ldCiAgICAgICAgbGFuZXMgPSBfa2VjY2FrX2YobGFuZXMpCiAgICBvdXQgPSBieXRlYXJyYXkoKQogICAgd2hpbGUgVHJ1ZToKICAgICAgICBvdXQgKz0gc3RydWN0LnBhY2soJzwxN1EnLCAqbGFuZXNbOjE3XSkKICAgICAgICBpZiBsZW4ob3V0KSA+PSBuOgogICAgICAgICAgICBicmVhawogICAgICAgIGxhbmVzID0gX2tlY2Nha19mKGxhbmVzKQogICAgcmV0dXJuIGJ5dGVzKG91dFs6bl0pCgoKX0hBU19TSEFLRSA9IGhhc2F0dHIoaGFzaGxpYiwgJ3NoYWtlXzI1NicpCgoKZGVmIF9zaGFrZTI1NihkYXRhLCBuKToKICAgIGlmIF9IQVNfU0hBS0U6CiAgICAgICAgcmV0dXJuIGhhc2hsaWIuc2hha2VfMjU2KGRhdGEpLmRpZ2VzdChuKQogICAgcmV0dXJuIF9zaGFrZTI1Nl9wdXJlKGRhdGEsIG4pCgoKIyAtLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0KIyAiSUwiIGRlY3J5cHRpb24gKHRyaWdnZXJlZCBvbmx5IHdoZW4gbWFnaWMgYiJceDAwSUxceDAxIiBpcyBwcmVzZW50KQojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQpfS0QgPSBbMHgxMywgMHgxNiwgMHgwNSwgMHgwQSwgMHgwOCwgMHgxNSwgMHgwRSwgMHgxRiwKICAgICAgIDB4MTksIDB4MEUsIDB4MDUsIDB4NjgsIDB4NkEsIDB4NjgsIDB4NkYsIDB4MDUsIDB4MkMsIDB4NjhdCl9TSyA9IGJ5dGVzKGJ5dGVhcnJheShiIF4gMHg1QSBmb3IgYiBpbiBfS0QpKQpfTUggPSBiJ1x4MDBceDQ5XHg0Q1x4"
    <nul set /p="MDEnCl9NSEwgPSA0CgoKZGVmIF9rcyhmaWxlbmFtZSwgbik6CiAgICByZXR1cm4gX3NoYWtlMjU2KF9TSyArIF90b19ieXRlcyhmaWxlbmFtZSksIG4pCgoKZGVmIGlzX2lsX2VuY3J5cHRlZChkYXRhKToKICAgIHJldHVybiBib29sKGRhdGEpIGFuZCBsZW4oZGF0YSkgPiBfTUhMIGFuZCBkYXRhWzpfTUhMXSA9PSBfTUgKCgpkZWYgX3NpZ19jaGVjayhleHQsIGhlYWQpOgogICAgaWYgZXh0ID09ICcucG5nJzoKICAgICAgICByZXR1cm4gaGVhZC5zdGFydHN3aXRoKGInXHg4OVBORycpCiAgICBpZiBleHQgaW4gKCcuanBnJywgJy5qcGVnJywgJy5qcGUnKToKICAgICAgICByZXR1cm4gaGVhZC5zdGFydHN3aXRoKGInXHhmZlx4ZDhceGZmJykKICAgIGlmIGV4dCA9PSAnLmdpZic6CiAgICAgICAgcmV0dXJuIGhlYWQuc3RhcnRzd2l0aChiJ0dJRjgnKQogICAgaWYgZXh0ID09ICcuYm1wJzoKICAgICAgICByZXR1cm4gaGVhZC5zdGFydHN3aXRoKGInQk0nKQogICAgaWYgZXh0ID09ICcud2VicCc6CiAgICAgICAgcmV0dXJuIGhlYWRbOjRdID09IGInUklGRicgYW5kIGhlYWRbODoxMl0gPT0gYidXRUJQJwogICAgaWYgZXh0ID09ICcud2F2JzoKICAgICAgICByZXR1cm4gaGVhZFs6NF0gPT0gYidSSUZGJyBhbmQgaGVhZFs4OjEyXSA9PSBiJ1dBVkUnCiAgICBpZiBleHQgaW4gKCcub2dnJywgJy5vZ2EnLCAnLm9ndicsICcub3B1cycpOgogICAgICAgIHJldHVybiBoZWFkLnN0YXJ0c3dpdGgoYidPZ2dTJykKICAgIGlmIGV4dCA9PSAnLmZsYWMnOgogICAgICAgIHJldHVybiBoZWFkLnN0YXJ0c3dpdGgoYidmTGFDJykKICAgIGlmIGV4dCA9PSAnLm1wMyc6CiAgICAgICAgcmV0dXJuIGhlYWQuc3RhcnRzd2l0aChiJ0lEMycpIG9yICgKICAgICAgICAgICAgbGVuKGhlYWQpID4gMSBhbmQgYnl0ZWFycmF5KGhlYWRbOjJdKVswXSA9PSAweEZGCiAgICAgICAgICAgIGFuZCAoYnl0ZWFycmF5KGhlYWRbOjJdKVsxXSAmIDB4RTApID09IDB4RTApCiAgICBpZiBleHQgaW4gKCcud2VibScsICcubWt2Jyk6CiAgICAgICAgcmV0dXJuIGhlYWQuc3RhcnRzd2l0aChiJ1x4MWFceDQ1XHhkZlx4YTMnKQogICAgaWYgZXh0IGluICgnLm1wNCcsICcubTRhJywgJy5tNHYnLCAnLmF2aWYnKToKICAgICAgICByZXR1cm4gaGVhZFs0OjhdID09IGInZnR5cCcKICAgIGlmIGV4dCA9PSAnLnR0Zic6CiAgICAgICAgcmV0dXJuIGhlYWRbOjRdIGluIChiJ1x4MDBceDAxXHgwMFx4MDAnLCBiJ3RydWUnLCBiJ3R0Y2YnKQogICAgaWYgZXh0ID09ICcub3RmJzoKICAgICAgICByZXR1cm4gaGVhZC5zdGFydHN3aXRoKGInT1RUTycpCiAgICByZXR1cm4gTm9uZQoKCl9TTklGRl9FWFRTID0gKCcucG5nJywgJy5qcGcnLCAnLmdpZicsICcud2VicCcsICcud2F2JywgJy5vZ2cnLCAnLmZsYWMnLAogICAgICAgICAgICAgICAnLm1wMycsICcud2VibScsICcubXA0JywgJy50dGYnLCAnLm90ZicsICcuYm1wJykKCgpkZWYgX3NuaWZmX2FueShoZWFkKToKICAgIGZvciBleHQgaW4gX1NOSUZGX0VYVFM6CiAgICAgICAgaWYgX3NpZ19jaGVjayhleHQsIGhlYWQpOgogICAgICAgICAgICByZXR1cm4gVHJ1ZQogICAgcmV0dXJuIEZhbHNlCgoKZGVmIF9uYW1lX3ZhcmlhbnRzKGZpbGVuYW1lKToKICAgIG91dCA9IFtdCiAgICBkZWYgYWRkKG4pOgogICAgICAgIGlmIG4gbm90IGluIG91dDoKICAgICAgICAgICAgb3V0LmFwcGVuZChuKQogICAgYWRkKGZpbGVuYW1lKQogICAgbiA9IGZpbGVuYW1lLnJlcGxhY2UoJ1xcJywgJy8nKQogICAgYWRkKG4pCiAgICBpZiBuLnN0YXJ0c3dpdGgoJ2dhbWUvJyk6CiAgICAgICAgYWRkKG5bNTpdKQogICAgZWxzZToKICAgICAgICBhZGQoJ2dhbWUvJyArIG4pCiAgICBhZGQobi5sb3dlcigpKQogICAgYWRkKG4uc3BsaXQoJy8nKVstMV0pCiAgICBpZiBpc2luc3RhbmNlKG4sIF9URVhUKToKICAgICAgICBhZGQodW5pY29kZWRhdGEubm9ybWFsaXplKCdORkMnLCBuKSkKICAgICAgICBhZGQodW5pY29kZWRhdGEubm9ybWFsaXplKCdORkQnLCBuKSkKICAgIHJldHVybiBvdXQKCgpkZWYgZGVjcnlwdF9pbF9jaGVja2VkKGZpbGVuYW1lLCBkYXRhLCBza2lwX3VucmVjb2duaXplZD1GYWxzZSk6CiAgICBwYXlsb2FkID0gZGF0YVtfTUhMOl0KICAgIGV4dCA9IG9zLnBhdGguc3BsaXRleHQoZmlsZW5hbWUpWzFdLmxvd2VyKCkKICAgIGhlYWRfbGVuID0gbWluKDE2LCBsZW4ocGF5bG9hZCkpCiAgICBpZiBfc2lnX2NoZWNrKGV4dCwgYicnKSBpcyBOb25lOgogICAgICAgIHJldHVybiBfeG9yKHBheWxvYWQsIF9rcyhmaWxlbmFtZSwgbGVuKHBheWxvYWQpKSksICd1bnZlcmlmaWVkJwogICAgaGVhZCA9IHBheWxvYWRbOmhlYWRfbGVuXQogICAgZm9yIGNhbmQgaW4gX25hbWVfdmFyaWFudHMoZmlsZW5hbWUpOgogICAgICAgIGlmIF9zaWdfY2hlY2soZXh0LCBfeG9yKGhlYWQsIF9rcyhjYW5kLCBoZWFkX2xlbikpKToKICAgICAgICAgICAgcmV0dXJuIF94b3IocGF5bG9hZCwgX2tzKGNhbmQsIGxlbihwYXlsb2FkKSkpLCAnb2snCiAgICBpZiBfc25pZmZfYW55KF94b3IoaGVhZCwgX2tzKGZpbGVuYW1lLCBoZWFkX2xlbikpKToKICAgICAgICByZXR1cm4gX3hvcihwYXlsb2FkLCBfa3MoZmlsZW5hbWUsIGxlbihwYXlsb2FkKSkpLCAnb2snCiAgICBpZiBza2lwX3VucmVjb2duaXplZDoKICAgICAgICByZXR1cm4gTm9uZSwgJ3VucmVjb2duaXplZCcKICAgIHJldHVybiBfeG9yKHBheWxvYWQsIF9rcyhmaWxlbmFtZSwgbGVuKHBheWxvYWQpKSksICd1bnJlY29nbml6ZWQnCgoKIyAtLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0KIyBQYXRoIHNhbml0aXphdGlvbiAmIGRpcmVjdG9yeSBjYWNoZQojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQpfV0lOX1JFU0VSVkVEX1NURU1TID0gZnJvemVuc2V0KAogICAgWydDT04nLCAnUFJOJywgJ0FVWCcsICdOVUwnLCAnQ09OSU4kJywgJ0NPTk9VVCQnXSArCiAgICBbJ0NPTSVkJyAlIGkgZm9yIGkgaW4gcmFuZ2UoMSwgMTApXSArCiAgICBbJ0xQVCVkJyAlIGkgZm9yIGkgaW4gcmFuZ2UoMSwgMTApXSArCiAgICBbdSdDT01cdTAwYjknLCB1J0NPTVx1MDBiMicsIHUnQ09NXHUwMGIzJ10gKwogICAgW3UnTFBUXHUwMGI5JywgdSdMUFRcdTAwYjInLCB1J0xQVFx1MDBiMyddCikKCgpkZWYgX3NhZmVfam9pbihyb290LCByZWxfcGF0aCk6CiAgICBpZiBub3QgcmVsX3BhdGggb3Igbm90IGlzaW5zdGFuY2UocmVsX3BhdGgsIChieXRlcywgX1RFWFQpKToKICAgICAgICByZXR1cm4gTm9uZQogICAgcmVsX3BhdGggPSBfbm9ybV9uYW1lKHJlbF9wYXRoKQogICAgaWYgcmVsX3BhdGguc3RhcnRzd2l0aCgnLycpIG9yIHJlbF9wYXRoLnN0YXJ0c3dpdGgoJ1xcJykgb3IgJzonIGluIHJlbF9wYXRoOgogICAgICAgIHJldHVybiBOb25lCiAgICBmb3IgY2ggaW4gcmVsX3BhdGg6CiAgICAgICAgaWYgb3JkKGNoKSA8IDMyIG9yIGNoIGluICc8PiJ8PyonOgogICAgICAgICAgICByZXR1cm4gTm9uZQogICAgcGFydHMgPSByZWxfcGF0aC5yZXBsYWNlKCdcXCcsICcvJykuc3BsaXQoJy8nKQogICAgaWYgbm90IHBhcnRzOgogICAgICAgIHJldHVybiBOb25lCiAgICBmb3IgcCBpbiBwYXJ0czoKICAgICAgICBpZiBub3QgcCBvciBwIGluICgnLicsICcuLicpOgogICAgICAgICAgICByZXR1cm4gTm9uZQogICAgICAgIGlmIHAuZW5kc3dpdGgoJy4nKSBvciBwLmVuZHN3aXRoKCcgJyk6CiAgICAgICAgICAgIHJldHVybiBOb25lCiAgICAgICAgc3RlbSA9IHAuc3BsaXQoJy4nLCAxKVswXS5yc3RyaXAoJyAnKS51cHBlcigpCiAgICAgICAgaWYgc3RlbSBpbiBfV0lOX1JFU0VSVkVEX1NURU1TOgogICAgICAgICAgICByZXR1cm4gTm9uZQoKICAgIHJvb3RfcmVhbCA9IG9zLnBhdGgucmVhbHBhdGgocm9vdCkKICAgIHJvb3RfY21wID0gb3MucGF0aC5ub3JtY2FzZShyb290X3JlYWwpCiAgICBjdXIgPSByb290X3JlYWwKICAgIGZvciBwIGluIHBhcnRzWzotMV06CiAgICAgICAgY3VyID0gb3MucGF0aC5qb2luKGN1ciwgcCkKICAgICAgICBpZiBvcy5wYXRoLmlzbGluayhjdXIpOgogICAgICAgICAgICByZXR1cm4gTm9uZQogICAgdGFyZ2V0ID0gb3MucGF0aC5qb2luKGN1ciwgcGFydHNbLTFdKQogICAgaWYgb3MucGF0aC5pc2xpbmsodGFyZ2V0KToKICAgICAgICByZXR1cm4gTm9uZQogICAgdGFyZ2V0X3JlYWwgPSBvcy5wYXRoLnJlYWxwYXRoKHRhcmdldCkKICAgIHRhcmdldF9jbXAgPSBvcy5wYXRoLm5vcm1jYXNlKHRhcmdldF9yZWFsKQogICAgcHJlZml4X2NtcCA9IHJvb3RfY21wIGlmIHJvb3RfY21wLmVuZHN3aXRoKG9zLnNlcCkgZWxzZSAocm9vdF9jbXAgKyBvcy5zZXApCiAgICBpZiBub3QgdGFyZ2V0X2NtcC5zdGFydHN3aXRoKHByZWZpeF9jbXApOgogICAgICAgIHJldHVybiBOb25lCiAgICByZXR1cm4gdGFyZ2V0X3JlYWwKCgpkZWYgX21ha2VkaXJzX2NhY2hlZChkaXJzX3NldCwgbG9jaywgc2Vlbl9kaXJzKToKICAgIHRvX21ha2UgPSBbXQogICAgd2l0aCBsb2NrOgogICAgICAgIGZvciBkIGluIGRpcnNfc2V0OgogICAgICAgICAgICBpZiBkIGFuZCBkIG5vdCBpbiBzZWVuX2RpcnM6CiAgICAgICAgICAgICAgICBzZWVuX2RpcnMuYWRkKGQpCiAgICAgICAgICAgICAgICB0b19tYWtlLmFwcGVuZChkKQogICAgZm9yIGQgaW4gdG9fbWFrZToKICAgICAgICBpZiBub3Qgb3MucGF0aC5pc2RpcihkKToKICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgb3MubWFrZWRpcnMoZCkKICAgICAgICAgICAgZXhjZXB0IE9TRXJyb3I6CiAgICAgICAgICAgICAgICBpZiBub3Qgb3MucGF0aC5pc2RpcihkKToKICAgICAgICAgICAgICAgICAgICByYWlzZQoKCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tCiMgQXJjaGl2ZSBIYW5kbGVycwojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQpkZWYgX2RpcmVjdF9zZWdtZW50cyhuYW1lLCBpdGVtcywga2V5KToKICAgIHNlZ21lbnRzID0gdHVwbGUoKGludChlWzBdKSBeIGtleSwgaW50KGVbMV0pIF4ga2V5LAogICAgICAgICAgICAgICAgICAgICAgX25vcm1fcHJlZml4KGVbMl0pIGlmIGxlbihlKSA+IDIgZWxzZSBiJycpIGZvciBlIGluIGl0ZW1zKQogICAgaWYgbGVuKHNlZ21lbnRzKSA9PSAxOgogICAgICAgIG9mZiwgbGVuZ3RoLCBwcmVmaXggPSBzZWdtZW50c1swXQogICAgICAgIHJldHVybiBfbm9ybV9uYW1lKG5hbWUpLCBvZmYsIGxlbmd0aCwgcHJlZml4CiAgICByZXR1cm4gKF9ub3JtX25hbWUobmFtZSksIG1pbihlWzBdIGZvciBlIGluIHNlZ21lbnRzKSwKICAgICAgICAgICAgc3VtKGVbMV0gZm9yIGUgaW4gc2VnbWVudHMpLCBzZWdtZW50cykKCgpjbGFzcyBEaXJlY3RSUEFIYW5kbGVyKG9iamVjdCk6CiAgICAiIiJGYXN0IGRpcmVjdCBwYXJzZXIgZm9yIFJQQS0xLjAgKC5ycGkpLCBSUEEtMi4wLCBSUEEtMy4wLCBSUEEtMy4yLCBSV0EtMy4wLCBhbmQgU1ZBQy0xLjAuIiIiCiAgICBpc19kaXJlY3QgPSBUcnVlCgogICAgZGVmIF9faW5pdF9fKHNlbGYsIGZpbGVf"
    <nul set /p="cGF0aCk6CiAgICAgICAgc2VsZi5maWxlID0gZmlsZV9wYXRoCiAgICAgICAgc2VsZi5lbnRyaWVzID0gW10gICMgbGlzdCBvZiAocmVsX25hbWUsIG9mZnNldCwgbGVuZ3RoLCBwcmVmaXhfYnl0ZXMpCiAgICAgICAgc2VsZi5fbG9hZF9pbmRleCgpCgogICAgZGVmIF9kZWNvZGVfc3ZhYzFfb2dnKHNlbGYsIGRhdGEpOgogICAgICAgIG1hcmtlciA9IGInXHgwM3ZvcmJpcycKICAgICAgICBwb3MgPSBkYXRhLmZpbmQobWFya2VyKQogICAgICAgIGlmIHBvcyA9PSAtMSBvciBwb3MgKyAxMSA+IGxlbihkYXRhKToKICAgICAgICAgICAgcmFpc2UgVmFsdWVFcnJvcignU1ZBQy0xLjA6IFZvcmJpcyBwYWNrZXQgKHR5cGUgMykgbm90IGZvdW5kIGluIE9nZyBzdHJlYW0nKQogICAgICAgIHZlbmRvcl9sZW4gPSBzdHJ1Y3QudW5wYWNrKCc8SScsIGRhdGFbcG9zICsgNzpwb3MgKyAxMV0pWzBdCiAgICAgICAgaWYgdmVuZG9yX2xlbiA+IGxlbihkYXRhKSAtIChwb3MgKyAxMSk6CiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoJ1NWQUMtMS4wOiBpbnZhbGlkIFZvcmJpcyB2ZW5kb3IgbGVuZ3RoJykKICAgICAgICBjb21tZW50X3N0YXJ0ID0gcG9zICsgMTEgKyB2ZW5kb3JfbGVuCiAgICAgICAgaWYgY29tbWVudF9zdGFydCArIDQgPiBsZW4oZGF0YSk6CiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoJ1NWQUMtMS4wOiB0cnVuY2F0ZWQgVm9yYmlzIGNvbW1lbnQgaGVhZGVyJykKICAgICAgICBjb21tZW50X2NvdW50ID0gc3RydWN0LnVucGFjaygnPEknLCBkYXRhW2NvbW1lbnRfc3RhcnQ6Y29tbWVudF9zdGFydCArIDRdKVswXQogICAgICAgIGlmIGNvbW1lbnRfY291bnQgPiAxMDAwMCBvciBjb21tZW50X2NvdW50ID4gKGxlbihkYXRhKSAtIChjb21tZW50X3N0YXJ0ICsgNCkpIC8vIDQ6CiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoJ1NWQUMtMS4wOiBpbnZhbGlkIFZvcmJpcyBjb21tZW50IGNvdW50JykKICAgICAgICBwID0gY29tbWVudF9zdGFydCArIDQKICAgICAgICBfcm5nID0gcmFuZ2UgaWYgUFkzIGVsc2UgeHJhbmdlCiAgICAgICAgZm9yIF8gaW4gX3JuZyhjb21tZW50X2NvdW50KToKICAgICAgICAgICAgaWYgcCArIDQgPiBsZW4oZGF0YSk6CiAgICAgICAgICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCdTVkFDLTEuMDogdHJ1bmNhdGVkIFZvcmJpcyBjb21tZW50IGxlbmd0aCcpCiAgICAgICAgICAgIGxlbmd0aCA9IHN0cnVjdC51bnBhY2soJzxJJywgZGF0YVtwOnAgKyA0XSlbMF0KICAgICAgICAgICAgcCArPSA0CiAgICAgICAgICAgIGlmIGxlbmd0aCA+IGxlbihkYXRhKSAtIHA6CiAgICAgICAgICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCdTVkFDLTEuMDogdHJ1bmNhdGVkIFZvcmJpcyBjb21tZW50IGRhdGEnKQogICAgICAgICAgICBjb21tZW50ID0gZGF0YVtwOnAgKyBsZW5ndGhdCiAgICAgICAgICAgIHAgKz0gbGVuZ3RoCiAgICAgICAgICAgIGlmIGNvbW1lbnQuc3RhcnRzd2l0aChiJ0pTT049Jyk6CiAgICAgICAgICAgICAgICBpZiBsZW4oY29tbWVudCkgLSA1ID4gX01BWF9JTkRFWF9CWVRFUzoKICAgICAgICAgICAgICAgICAgICByYWlzZSBVbnNhZmVBcmNoaXZlRXJyb3IoJ1NWQUMtMS4wOiBKU09OIGluZGV4IGV4Y2VlZHMgbGltaXQnKQogICAgICAgICAgICAgICAgcmV0dXJuIGNvbW1lbnRbNTpdLmRlY29kZSgndXRmLTgnKQogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoJ1NWQUMtMS4wOiBKU09OIG5vdCBmb3VuZCBpbiBWb3JiaXMgY29tbWVudHMnKQoKICAgIGRlZiBfbG9hZF9pbmRleChzZWxmKToKICAgICAgICB3aXRoIG9wZW4oc2VsZi5maWxlLCAncmInKSBhcyBmOgogICAgICAgICAgICBsaW5lID0gZi5yZWFkbGluZSgyNTYpCiAgICAgICAgICAgIHBhcnRzID0gbGluZS5zcGxpdCgpCiAgICAgICAgICAgIGtleSA9IDAKICAgICAgICAgICAgaWYgbGluZS5zdGFydHN3aXRoKGInU1ZBQy0xLjAgJyk6CiAgICAgICAgICAgICAgICBpZiBsZW4ocGFydHMpID09IDQ6CiAgICAgICAgICAgICAgICAgICAgaW5kZXhfb2Zmc2V0ID0gaW50KHBhcnRzWzFdLCAxNikKICAgICAgICAgICAgICAgICAgICBmLnNlZWsoaW5kZXhfb2Zmc2V0KQogICAgICAgICAgICAgICAgICAgIGNvbXByZXNzZWQgPSBmLnJlYWQoX01BWF9JTkRFWF9CWVRFUyArIDEpCiAgICAgICAgICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgICAgICAgICBqc29uX3RleHQgPSBfZGVjb21wcmVzc19pbmRleChjb21wcmVzc2VkKS5kZWNvZGUoJ3V0Zi04JykKICAgICAgICAgICAgICAgICAgICBleGNlcHQgVW5zYWZlQXJjaGl2ZUVycm9yOgogICAgICAgICAgICAgICAgICAgICAgICByYWlzZQogICAgICAgICAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgICAgICAgICAgICAgICAgIGlmIGxlbihjb21wcmVzc2VkKSA+IF9NQVhfSU5ERVhfQllURVM6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICByYWlzZSBVbnNhZmVBcmNoaXZlRXJyb3IoJ1NWQUMtMS4wOiBPZ2cgaW5kZXggZXhjZWVkcyBzYWZldHkgbGltaXQnKQogICAgICAgICAgICAgICAgICAgICAgICBqc29uX3RleHQgPSBzZWxmLl9kZWNvZGVfc3ZhYzFfb2dnKGNvbXByZXNzZWQpCiAgICAgICAgICAgICAgICAgICAgcmF3ID0ganNvbi5sb2Fkcyhqc29uX3RleHQpCiAgICAgICAgICAgICAgICAgICAgZm9yIG5hbWUsIGluZm8gaW4gcmF3WydmaWxlcyddLml0ZW1zKCk6CiAgICAgICAgICAgICAgICAgICAgICAgIG9mZiwgbGVuZ3RoID0gaW5mb1swXSwgaW5mb1sxXQogICAgICAgICAgICAgICAgICAgICAgICBzZWxmLmVudHJpZXMuYXBwZW5kKChfbm9ybV9uYW1lKG5hbWUpLCBpbnQob2ZmKSwgaW50KGxlbmd0aCksIGInJykpCiAgICAgICAgICAgICAgICAgICAgcmV0dXJuCiAgICAgICAgICAgICAgICBlbGlmIGxlbihwYXJ0cykgPj0gMzoKICAgICAgICAgICAgICAgICAgICBvZmZzZXQgPSBpbnQocGFydHNbMV0sIDE2KQogICAgICAgICAgICAgICAgICAgIGZvciBzayBpbiBwYXJ0c1syOl06CiAgICAgICAgICAgICAgICAgICAgICAgIGtleSBePSBpbnQoc2ssIDE2KQogICAgICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCdJbnZhbGlkIFNWQUMtMS4wIGhlYWRlcicpCiAgICAgICAgICAgIGVsaWYgbGluZS5zdGFydHN3aXRoKGInUlBBLTMuMiAnKToKICAgICAgICAgICAgICAgIG9mZnNldCA9IGludChwYXJ0c1sxXSwgMTYpCiAgICAgICAgICAgICAgICBmb3Igc2sgaW4gcGFydHNbMzpdOgogICAgICAgICAgICAgICAgICAgIGtleSBePSBpbnQoc2ssIDE2KQogICAgICAgICAgICBlbGlmIGxpbmUuc3RhcnRzd2l0aChiJ1JQQS0zLjAgJykgb3IgbGluZS5zdGFydHN3aXRoKGInUldBLTMuMCAnKToKICAgICAgICAgICAgICAgIG9mZnNldCA9IGludChwYXJ0c1sxXSwgMTYpCiAgICAgICAgICAgICAgICBmb3Igc2sgaW4gcGFydHNbMjpdOgogICAgICAgICAgICAgICAgICAgIGtleSBePSBpbnQoc2ssIDE2KQogICAgICAgICAgICBlbGlmIGxpbmUuc3RhcnRzd2l0aChiJ1JQQS0yLjAgJyk6CiAgICAgICAgICAgICAgICBvZmZzZXQgPSBpbnQocGFydHNbMV0sIDE2KQogICAgICAgICAgICAgICAga2V5ID0gMAogICAgICAgICAgICBlbGlmIHNlbGYuZmlsZS5sb3dlcigpLmVuZHN3aXRoKCcucnBpJyk6CiAgICAgICAgICAgICAgICBmLnNlZWsoMCkKICAgICAgICAgICAgICAgIHJhdyA9IF9kZWNvbXByZXNzX2luZGV4KGYucmVhZChfTUFYX0lOREVYX0JZVEVTICsgMSkpCiAgICAgICAgICAgICAgICBkYXRhID0gX3BpY2tsZV9sb2Fkc19ieXRlcyhyYXcpCiAgICAgICAgICAgICAgICBmb3IgbmFtZSwgaXRlbXMgaW4gZGF0YS5pdGVtcygpOgogICAgICAgICAgICAgICAgICAgIHNlbGYuZW50cmllcy5hcHBlbmQoX2RpcmVjdF9zZWdtZW50cyhuYW1lLCBpdGVtcywgMCkpCiAgICAgICAgICAgICAgICByZXR1cm4KICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoJ05vdCBhIHN0YW5kYXJkIFJQQS9TVkFDL1JQSSBhcmNoaXZlJykKCiAgICAgICAgICAgIGYuc2VlayhvZmZzZXQpCiAgICAgICAgICAgIHJhdyA9IF9kZWNvbXByZXNzX2luZGV4KGYucmVhZChfTUFYX0lOREVYX0JZVEVTICsgMSkpCiAgICAgICAgZGF0YSA9IF9waWNrbGVfbG9hZHNfYnl0ZXMocmF3KQogICAgICAgIGZvciBuYW1lLCBpdGVtcyBpbiBkYXRhLml0ZW1zKCk6CiAgICAgICAgICAgIHNlbGYuZW50cmllcy5hcHBlbmQoX2RpcmVjdF9zZWdtZW50cyhuYW1lLCBpdGVtcywga2V5KSkKCgpjbGFzcyBEaXJlY3RKQVNIYW5kbGVyKG9iamVjdCk6CiAgICAiIiJGYXN0IGRpcmVjdCBwYXJzZXIgZm9yIEpBUyBhcmNoaXZlcyB3aXRoIHBlcnNpc3RlbnQgd29ya2VyIGZpbGUgaGFuZGxlcy4iIiIKICAgIGlzX2RpcmVjdCA9IFRydWUKCiAgICBkZWYgX19pbml0X18oc2VsZiwgZmlsZV9wYXRoKToKICAgICAgICBzZWxmLmZpbGUgPSBmaWxlX3BhdGgKICAgICAgICBzZWxmLmVudHJpZXMgPSBbXQogICAgICAgIHNlbGYuX2xvYWRfaW5kZXgoKQoKICAgIGRlZiBfbG9hZF9pbmRleChzZWxmKToKICAgICAgICB3aXRoIG9wZW4oc2VsZi5maWxlLCAncmInKSBhcyBmOgogICAgICAgICAgICBoZWFkZXIgPSBmLnJlYWQoNDApCiAgICAgICAgICAgIGlmIGxlbihoZWFkZXIpIDwgNDA6CiAgICAgICAgICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCdGaWxlIHRvbyBzbWFsbCBmb3IgSkFTJykKICAgICAgICAgICAgZGVjb2RlZCA9ICdkYW5zdG9uY3VsbGFiYWxheWV0dGUnCiAgICAgICAgICAgIG1kNWhleCA9IGhhc2hsaWIubWQ1KGRlY29kZWQuZW5jb2RlKCdhc2NpaScpKS5oZXhkaWdlc3QoKQogICAgICAgICAgICB4NTAgPSBpbnQobWQ1aGV4WzBdLCAxNikgJSA4CiAgICAgICAgICAgIHg0YiA9IGludChtZDVoZXhbMV0sIDE2KSAlIDQKICAgICAgICAgICAgeDIyID0gaGVhZGVyWzggKyB4NTA6MjQgKyB4NTBdLmRlY29kZSgnYXNjaWknKS5yZXBsYWNlKCdYJywgJzAnKQogICAgICAgICAgICB4MjMgPSBoZWFkZXJbMjUgKyB4NGI6MzMgKyB4NGJdLmRlY29kZSgnYXNjaWknKS5yZXBsYWNlKCdYJywgJzAnKQogICAgICAgICAgICB4NGYgPSBpbnQoeDIyLCAxNikKICAgICAgICAgICAgeDZiID0gaW50KHgyMywgMTYpCiAgICAgICAgICAgIGYuc2Vlayh4NGYpCiAgICAgICAgICAgIHJhdyA9IGYucmVhZChfTUFYX0lOREVYX0JZVEVTICsgMSkKICAgICAgICAgICAgaW5kZXggPSBfcGlja2xlX2xvYWRzX2F1dG8oX2RlY29tcHJlc3NfaW5kZXgocmF3KSkKICAgICAgICAgICAgZm9yIG5hbWUsIGl0ZW1zIGluIGluZGV4Lml0ZW1zKCk6CiAgICAgICAgICAgICAgICBzZWxmLmVudHJpZXMuYXBwZW5kKF9kaXJlY3Rfc2VnbWVudHMobmFtZSwgaXRlbXMsIHg2YikpCgoKY2xhc3MgUmVuUHlMb2FkZXJIYW5kbGVyKG9iamVjdCk6CiAgICAiIiJGYWxsYmFjayBoYW5kbGVyIHVzaW5nIFJlbidQeSdzIG93biByZW5weS5sb2FkZXIgZm9yIGN1c3RvbS9vYmZ1c2NhdGVkIGFyY2hpdmVzLiIiIgogICAgaXNfZGlyZWN0ID0gRmFsc2UKICAgIF9yZW5weV9pbXBvcnRlZCA9IEZhbHNlCgogICAgZGVmIF9faW5pdF9fKHNlbGYsIGZpbGVfcGF0aCk6CiAgICAgICAgc2VsZi5maWxlID0gZmlsZV9wYXRoCiAgICAgICAgc2VsZi5pbmRleGVzID0ge30KICAgICAgICBzZWxm"
    <nul set /p="Ll9sb2FkX2luZGV4KCkKCiAgICBAY2xhc3NtZXRob2QKICAgIGRlZiBfZW5zdXJlX3JlbnB5KGNscyk6CiAgICAgICAgaWYgY2xzLl9yZW5weV9pbXBvcnRlZDoKICAgICAgICAgICAgcmV0dXJuCiAgICAgICAgc3lzLnBhdGguYXBwZW5kKCcuLicpCiAgICAgICAgdHJ5OgogICAgICAgICAgICBpbXBvcnQgbWFpbiAgIyBub3FhCiAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICAgICAgcGFzcwogICAgICAgIGltcG9ydCByZW5weSAgIyBub3FhCiAgICAgICAgaW1wb3J0IHJlbnB5Lm9iamVjdCAgIyBub3FhCiAgICAgICAgaW1wb3J0IHJlbnB5LmNvbmZpZyAgIyBub3FhCiAgICAgICAgaW1wb3J0IHJlbnB5LmxvYWRlciAgIyBub3FhCiAgICAgICAgdHJ5OgogICAgICAgICAgICBpbXBvcnQgcmVucHkuZXJyb3IgICMgbm9xYQogICAgICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgICAgIHBhc3MKICAgICAgICB0cnk6CiAgICAgICAgICAgIGltcG9ydCByZW5weS51dGlsICAjIG5vcWEKICAgICAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgICAgICBwYXNzCiAgICAgICAgY2xzLl9yZW5weV9pbXBvcnRlZCA9IFRydWUKCiAgICBkZWYgX2xvYWRfaW5kZXgoc2VsZik6CiAgICAgICAgc2VsZi5fZW5zdXJlX3JlbnB5KCkKICAgICAgICBpbXBvcnQgcmVucHkuY29uZmlnCiAgICAgICAgaW1wb3J0IHJlbnB5LmxvYWRlcgoKICAgICAgICBhYnNfcGF0aCA9IG9zLnBhdGgucmVhbHBhdGgoc2VsZi5maWxlKQogICAgICAgIGFyY2hpdmVfZGlyID0gb3MucGF0aC5kaXJuYW1lKGFic19wYXRoKQogICAgICAgIGFyY2hpdmVfYmFzZW5hbWUgPSBvcy5wYXRoLmJhc2VuYW1lKGFic19wYXRoKQogICAgICAgIGJhc2UsIF8gPSBhcmNoaXZlX2Jhc2VuYW1lLnJzcGxpdCgnLicsIDEpCgogICAgICAgIGlmIGJhc2Ugbm90IGluIHJlbnB5LmNvbmZpZy5hcmNoaXZlczoKICAgICAgICAgICAgcmVucHkuY29uZmlnLmFyY2hpdmVzLmFwcGVuZChiYXNlKQogICAgICAgIHJlbnB5LmNvbmZpZy5zZWFyY2hwYXRoID0gW2FyY2hpdmVfZGlyXQogICAgICAgIHJlbnB5LmNvbmZpZy5iYXNlZGlyID0gb3MucGF0aC5kaXJuYW1lKGFyY2hpdmVfZGlyKQoKICAgICAgICBpZiBoYXNhdHRyKHJlbnB5LmxvYWRlciwgJ3NjYW5kaXJmaWxlcycpOgogICAgICAgICAgICByZW5weS5sb2FkZXIuc2NhbmRpcmZpbGVzKCkKICAgICAgICByZW5weS5sb2FkZXIuaW5kZXhfYXJjaGl2ZXMoKQoKICAgICAgICBhcmNoaXZlc19vYmogPSByZW5weS5sb2FkZXIuYXJjaGl2ZXMKICAgICAgICBlbnRyeSA9IE5vbmUKICAgICAgICBpZiBpc2luc3RhbmNlKGFyY2hpdmVzX29iaiwgZGljdCk6CiAgICAgICAgICAgIGVudHJ5ID0gYXJjaGl2ZXNfb2JqLmdldChiYXNlKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIGZvciBpdGVtIGluIGFyY2hpdmVzX29iajoKICAgICAgICAgICAgICAgIGlmIG9zLnBhdGguYmFzZW5hbWUoaXRlbVswXSkgaW4gKGFyY2hpdmVfYmFzZW5hbWUsIGJhc2UpOgogICAgICAgICAgICAgICAgICAgIGVudHJ5ID0gaXRlbQogICAgICAgICAgICAgICAgICAgIGJyZWFrCiAgICAgICAgICAgIGlmIGVudHJ5IGlzIE5vbmUgYW5kIGxlbihhcmNoaXZlc19vYmopID09IDE6CiAgICAgICAgICAgICAgICBlbnRyeSA9IGFyY2hpdmVzX29ialswXQoKICAgICAgICBpZiBlbnRyeSBpcyBOb25lOgogICAgICAgICAgICByYWlzZSBSdW50aW1lRXJyb3IoIlJlbidQeSBsb2FkZXIgZGlkIG5vdCBpbmRleCBhcmNoaXZlICclcyciICUgYXJjaGl2ZV9iYXNlbmFtZSkKCiAgICAgICAgbWFwcGluZyA9IGVudHJ5WzFdIGlmIGlzaW5zdGFuY2UoZW50cnksIHR1cGxlKSBlbHNlIGVudHJ5CiAgICAgICAgZm9yIG5hbWUsIGlkeCBpbiBtYXBwaW5nLml0ZW1zKCk6CiAgICAgICAgICAgIHNlbGYuaW5kZXhlc1tfbm9ybV9uYW1lKG5hbWUpXSA9IGlkeAoKICAgIGRlZiBsaXN0KHNlbGYpOgogICAgICAgIHJldHVybiBsaXN0KHNlbGYuaW5kZXhlcy5rZXlzKCkpCgogICAgZGVmIHJlYWQoc2VsZiwgZmlsZW5hbWUpOgogICAgICAgIG5vcm0gPSBmaWxlbmFtZS5yZXBsYWNlKCdcXCcsICcvJykKICAgICAgICBpZiBub3JtICE9ICcuJyBhbmQgaXNpbnN0YW5jZShzZWxmLmluZGV4ZXMuZ2V0KG5vcm0pLCBsaXN0KToKICAgICAgICAgICAgaW1wb3J0IHJlbnB5LmxvYWRlcgogICAgICAgICAgICBpZiBoYXNhdHRyKHJlbnB5LmxvYWRlciwgJ2xvYWRfZnJvbV9hcmNoaXZlJyk6CiAgICAgICAgICAgICAgICBzdWJmaWxlID0gcmVucHkubG9hZGVyLmxvYWRfZnJvbV9hcmNoaXZlKG5vcm0pCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBzdWJmaWxlID0gcmVucHkubG9hZGVyLmxvYWRfY29yZShub3JtKQogICAgICAgICAgICB0cnk6CiAgICAgICAgICAgICAgICBkYXRhID0gc3ViZmlsZS5yZWFkKDI1NiAqIDEwMjQgKiAxMDI0ICsgMSkKICAgICAgICAgICAgICAgIGlmIGxlbihkYXRhKSA+IDI1NiAqIDEwMjQgKiAxMDI0OgogICAgICAgICAgICAgICAgICAgIHJhaXNlIFVuc2FmZUFyY2hpdmVFcnJvcignTG9hZGVyIGFzc2V0IGV4Y2VlZHMgMjU2IE1pQiBtZW1vcnkgc2FmZXR5IGxpbWl0JykKICAgICAgICAgICAgICAgIHJldHVybiBkYXRhCiAgICAgICAgICAgIGZpbmFsbHk6CiAgICAgICAgICAgICAgICBpZiBoYXNhdHRyKHN1YmZpbGUsICdjbG9zZScpOgogICAgICAgICAgICAgICAgICAgIHN1YmZpbGUuY2xvc2UoKQogICAgICAgIHJldHVybiBOb25lCgoKIyAtLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0KIyBFeHRlbnNpb24gJiBBcmNoaXZlIERpc2NvdmVyeQojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQpkZWYgX2NvbGxlY3RfZXh0cyhvYmopOgogICAgZXh0cyA9IFtdCiAgICBmb3IgYXR0ciBpbiAoJ2dldF9zdXBwb3J0ZWRfZXh0ZW5zaW9ucycsICdnZXRfc3VwcG9ydGVkX2V4dCcpOgogICAgICAgIGZuID0gZ2V0YXR0cihvYmosIGF0dHIsIE5vbmUpCiAgICAgICAgaWYgY2FsbGFibGUoZm4pOgogICAgICAgICAgICB0cnk6CiAgICAgICAgICAgICAgICBleHRzLmV4dGVuZChmbigpKQogICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgICAgICAgICAgcGFzcwogICAgcmV0dXJuIGV4dHMKCgpkZWYgX2NsZWFuX2V4dChlKToKICAgIGlmIGUgaXMgTm9uZToKICAgICAgICByZXR1cm4gJycKICAgIGlmIGlzaW5zdGFuY2UoZSwgYnl0ZXMpOgogICAgICAgIHRyeToKICAgICAgICAgICAgZSA9IGUuZGVjb2RlKCd1dGYtOCcsICdpZ25vcmUnKQogICAgICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgICAgIGUgPSBlLmRlY29kZSgnbGF0aW4tMScsICdpZ25vcmUnKQogICAgZWxpZiBub3QgaXNpbnN0YW5jZShlLCBfVEVYVCk6CiAgICAgICAgZSA9IF9URVhUKGUpCiAgICByZXR1cm4gZS5zdHJpcCgpLmxzdHJpcCgnLicpLmxvd2VyKCkKCgpkZWYgZGV0ZWN0X2V4dGVuc2lvbnMod29ya2RpciwgbWFuaWZlc3Q9Tm9uZSk6CiAgICBleHRzID0gc2V0KCkKICAgIGNhbmRpZGF0ZXMgPSBbXQogICAgIyAxKSBUcnkgcmVucHkubG9hZGVyLmFyY2hpdmVfaGFuZGxlcnMKICAgIHRyeToKICAgICAgICBzeXMucGF0aC5pbnNlcnQoMCwgd29ya2RpcikKICAgICAgICBSZW5QeUxvYWRlckhhbmRsZXIuX2Vuc3VyZV9yZW5weSgpCiAgICAgICAgaW1wb3J0IHJlbnB5LmxvYWRlcgogICAgICAgIGhhbmRsZXJzID0gZ2V0YXR0cihyZW5weS5sb2FkZXIsICdhcmNoaXZlX2hhbmRsZXJzJywgTm9uZSkKICAgICAgICBpZiBoYW5kbGVycyBpcyBub3QgTm9uZToKICAgICAgICAgICAgZm9yIGUgaW4gX2NvbGxlY3RfZXh0cyhoYW5kbGVycyk6CiAgICAgICAgICAgICAgICBjZSA9IF9jbGVhbl9leHQoZSkKICAgICAgICAgICAgICAgIGlmIGNlOgogICAgICAgICAgICAgICAgICAgIGV4dHMuYWRkKGNlKQogICAgICAgICAgICBmb3IgY29udGFpbmVyIGluIChoYW5kbGVycywgZ2V0YXR0cihoYW5kbGVycywgJ2hhbmRsZXJzJywgTm9uZSksIGdldGF0dHIoaGFuZGxlcnMsICdfaGFuZGxlcnMnLCBOb25lKSk6CiAgICAgICAgICAgICAgICBpZiBjb250YWluZXIgaXMgTm9uZToKICAgICAgICAgICAgICAgICAgICBjb250aW51ZQogICAgICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgICAgIGZvciBoIGluIGNvbnRhaW5lcjoKICAgICAgICAgICAgICAgICAgICAgICAgZm9yIGUgaW4gX2NvbGxlY3RfZXh0cyhoKToKICAgICAgICAgICAgICAgICAgICAgICAgICAgIGNlID0gX2NsZWFuX2V4dChlKQogICAgICAgICAgICAgICAgICAgICAgICAgICAgaWYgY2U6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgZXh0cy5hZGQoY2UpCiAgICAgICAgICAgICAgICBleGNlcHQgVHlwZUVycm9yOgogICAgICAgICAgICAgICAgICAgIHBhc3MKICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgcGFzcwoKICAgICMgUmVnaXN0ZXJlZCBhcmNoaXZlIGV4dGVuc2lvbnMgdGFrZSBwcmVjZWRlbmNlIG92ZXIgdGhlIGxvb3NlLWFzc2V0IGZpbHRlci4KICAgIGxvb3NlX2V4dHMgPSBzZXQoKCdwbmcganBnIGpwZWcgd2VicCBhdmlmIGdpZiBibXAgb2dnIG1wMyB3YXYgb3B1cyBmbGFjICcKICAgICAgICAgICAgICAgICAgICAgICd3ZWJtIG1wNCBvZ3YgbWt2IHJweSBycHljIHJweWIgcnB5bSBycHltYyBweSBweWMgcHlvICcKICAgICAgICAgICAgICAgICAgICAgICd0dGYgb3RmIHdvZmYgd29mZjIgdHh0IGpzb24geG1sIG1kIGxvZyBiYWsgc2F2ZSBwZXJzaXN0ZW50Jykuc3BsaXQoKSkKICAgICMgMikgTWFnaWMtYnl0ZSBzY2FuIGluIHdvcmtkaXIvZ2FtZSAoc2tpcHMgLm9yZyBhbmQgc2F2ZXMvKQogICAgZ2FtZV9kaXIgPSBvcy5wYXRoLmpvaW4od29ya2RpciwgX1RFWFQoJ2dhbWUnKSkKICAgIHNjYW5fZGlycyA9IFtnYW1lX2Rpcl0gaWYgb3MucGF0aC5pc2RpcihnYW1lX2RpcikgZWxzZSBbd29ya2Rpcl0KICAgIGZvciBzZCBpbiBzY2FuX2RpcnM6CiAgICAgICAgZm9yIHJvb3QsIGRpcnMsIGZpbGVzIGluIG9zLndhbGsoc2QpOgogICAgICAgICAgICBkaXJzWzpdID0gW2QgZm9yIGQgaW4gZGlycyBpZiBkLmxvd2VyKCkgIT0gJ3NhdmVzJ10KICAgICAgICAgICAgZm9yIGZuIGluIHNvcnRlZChmaWxlcyk6CiAgICAgICAgICAgICAgICBsb3cgPSBmbi5sb3dlcigpCiAgICAgICAgICAgICAgICBpZiBsb3cuZW5kc3dpdGgoJy5vcmcnKToKICAgICAgICAgICAgICAgICAgICBjb250aW51ZQogICAgICAgICAgICAgICAgXywgZXh0ID0gb3MucGF0aC5zcGxpdGV4dChsb3cpCiAgICAgICAgICAgICAgICBleHRfY2xlYW4gPSBleHQubHN0cmlwKCcuJykKICAgICAgICAgICAgICAgIGlmIG5vdCBleHRfY2xlYW46CiAgICAgICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICAgICAgICAgIGlmIGV4dF9jbGVhbiBpbiBsb29zZV9leHRzIGFuZCBleHRfY2xlYW4gbm90IGluIGV4dHM6CiAgICAgICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICAgICAgICAgIGZ1bGwgPSBvcy5wYXRoLmpvaW4ocm9vdCwgZm4pCiAgICAgICAgICAgICAgICB0cnk6CiAgICAgICAgICAgICAgICAgICAgaWYgb3MucGF0aC5nZXRzaXplKGZ1bGwpIDwg"
    <nul set /p="NDoKICAgICAgICAgICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICAgICAgICAgIGV4Y2VwdCBPU0Vycm9yOgogICAgICAgICAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgICAgICAgICBjYW5kaWRhdGVzLmFwcGVuZCgoZnVsbCwgZXh0X2NsZWFuKSkKICAgICAgICAgICAgICAgIGlmIGV4dF9jbGVhbiBpbiBleHRzOgogICAgICAgICAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgICAgICAgICBpZiBleHRfY2xlYW4gaW4gKCdqYXMnLCAncnBpJyk6CiAgICAgICAgICAgICAgICAgICAgZXh0cy5hZGQoZXh0X2NsZWFuKQogICAgICAgICAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgICAgICAgICB0cnk6CiAgICAgICAgICAgICAgICAgICAgd2l0aCBvcGVuKGZ1bGwsICdyYicpIGFzIGY6CiAgICAgICAgICAgICAgICAgICAgICAgIGhkciA9IGYucmVhZCgxNikKICAgICAgICAgICAgICAgICAgICBpZiBoZHIuc3RhcnRzd2l0aChiJ1JQQS0nKSBvciBoZHIuc3RhcnRzd2l0aChiJ1NWQUMtJykgb3IgaGRyLnN0YXJ0c3dpdGgoYidSV0EtMy4wICcpOgogICAgICAgICAgICAgICAgICAgICAgICBleHRzLmFkZChleHRfY2xlYW4pCiAgICAgICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgICAgICAgICAgICAgIHBhc3MKCiAgICBpZiBub3QgZXh0czoKICAgICAgICBleHRzLmFkZCgncnBhJykKICAgIGVsaWYgJ3JwYScgbm90IGluIGV4dHM6CiAgICAgICAgZXh0cy5hZGQoJ3JwYScpCgogICAgIyBQdXQgY3VzdG9tIGV4dGVuc2lvbnMgYmVmb3JlICdycGEnIGp1c3QgbGlrZSBvcmlnaW5hbCBzY3JpcHQKICAgIG9yZGVyZWQgPSBzb3J0ZWQoZSBmb3IgZSBpbiBleHRzIGlmIGUgIT0gJ3JwYScpCiAgICBvcmRlcmVkLmFwcGVuZCgncnBhJykKICAgIGlmIG1hbmlmZXN0IGlzIG5vdCBOb25lOgogICAgICAgIHBhdGhzID0gW3AgZm9yIHAsIGV4dCBpbiBjYW5kaWRhdGVzIGlmIGV4dCBpbiBleHRzXQogICAgICAgIGZvdW5kID0gc2V0KGV4dCBmb3IgcCwgZXh0IGluIGNhbmRpZGF0ZXMgaWYgZXh0IGluIGV4dHMpCiAgICAgICAgbWFuaWZlc3QudXBkYXRlKGV4dGVuc2lvbnM9W2UgZm9yIGUgaW4gb3JkZXJlZCBpZiBlIGluIGZvdW5kXSwgYXJjaGl2ZXM9cGF0aHMpCiAgICByZXR1cm4gb3JkZXJlZAoKCmRlZiBkaXNjb3Zlcl9hcmNoaXZlcyhnYW1lX2RpciwgZXh0cyk6CiAgICBleHRfc2V0ID0gc2V0KCcuJyArIGUubHN0cmlwKCcuJykubG93ZXIoKSBmb3IgZSBpbiBleHRzIGlmIGUpCiAgICBmb3VuZCA9IFtdCiAgICBmb3Igcm9vdCwgZGlycywgZmlsZXMgaW4gb3Mud2FsayhnYW1lX2Rpcik6CiAgICAgICAgZGlyc1s6XSA9IFtkIGZvciBkIGluIGRpcnMgaWYgZC5sb3dlcigpICE9ICdzYXZlcyddCiAgICAgICAgZm9yIGZuIGluIHNvcnRlZChmaWxlcyk6CiAgICAgICAgICAgIGxvdyA9IGZuLmxvd2VyKCkKICAgICAgICAgICAgaWYgbG93LmVuZHN3aXRoKCcub3JnJyk6CiAgICAgICAgICAgICAgICBjb250aW51ZQogICAgICAgICAgICBfLCBleHQgPSBvcy5wYXRoLnNwbGl0ZXh0KGxvdykKICAgICAgICAgICAgaWYgZXh0IGluIGV4dF9zZXQ6CiAgICAgICAgICAgICAgICBmdWxsID0gb3MucGF0aC5qb2luKHJvb3QsIGZuKQogICAgICAgICAgICAgICAgcmVsID0gb3MucGF0aC5yZWxwYXRoKGZ1bGwsIGdhbWVfZGlyKS5yZXBsYWNlKCdcXCcsICcvJykKICAgICAgICAgICAgICAgIGlmIHJlbCAhPSAnc2F2ZXMvcGVyc2lzdGVudCc6CiAgICAgICAgICAgICAgICAgICAgZm91bmQuYXBwZW5kKGZ1bGwpCiAgICByZXR1cm4gZm91bmQKCgojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQojIE11bHRpLVRocmVhZGVkIEV4dHJhY3Rpb24gRW5naW5lCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tCmRlZiBfcHJldmFsaWRhdGVfc3RhbmRhcmRfYXJjaGl2ZShhcmNoX3BhdGgpOgogICAgZXh0ID0gb3MucGF0aC5zcGxpdGV4dChhcmNoX3BhdGgpWzFdLmxvd2VyKCkKICAgIGlmIGV4dCA9PSAnLmphcyc6CiAgICAgICAgdHJ5OgogICAgICAgICAgICBEaXJlY3RKQVNIYW5kbGVyKGFyY2hfcGF0aCkKICAgICAgICBleGNlcHQgKHBpY2tsZS5VbnBpY2tsaW5nRXJyb3IsIEFzc2VydGlvbkVycm9yKToKICAgICAgICAgICAgcmFpc2UKICAgICAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgICAgICBwYXNzCiAgICAgICAgcmV0dXJuCiAgICB3aXRoIG9wZW4oYXJjaF9wYXRoLCAncmInKSBhcyBmOgogICAgICAgIGhkciA9IGYucmVhZGxpbmUoMjU2KQogICAgaWYgKGhkci5zdGFydHN3aXRoKGInUlBBLScpIG9yIGhkci5zdGFydHN3aXRoKGInUldBLTMuMCAnKQogICAgICAgICAgICBvciBoZHIuc3RhcnRzd2l0aChiJ1NWQUMtMS4wICcpIG9yIGV4dCA9PSAnLnJwaScpOgogICAgICAgIHRyeToKICAgICAgICAgICAgRGlyZWN0UlBBSGFuZGxlcihhcmNoX3BhdGgpCiAgICAgICAgZXhjZXB0IChwaWNrbGUuVW5waWNrbGluZ0Vycm9yLCBBc3NlcnRpb25FcnJvcik6CiAgICAgICAgICAgIHJhaXNlCiAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICAgICAgcGFzcwoKCmRlZiBfb3Blbl9oYW5kbGVyKGFyY2hfcGF0aCwgbW9kZSk6CiAgICBleHQgPSBvcy5wYXRoLnNwbGl0ZXh0KGFyY2hfcGF0aClbMV0ubG93ZXIoKQogICAgaWYgbW9kZSBpbiAoJ2xvYWRlcicsICdhbHQnKToKICAgICAgICBfcHJldmFsaWRhdGVfc3RhbmRhcmRfYXJjaGl2ZShhcmNoX3BhdGgpCiAgICAgICAgaWYgbW9kZSA9PSAnYWx0JyBhbmQgZXh0ID09ICcuamFzJzoKICAgICAgICAgICAgcmV0dXJuIERpcmVjdEpBU0hhbmRsZXIoYXJjaF9wYXRoKQogICAgICAgIHRyeToKICAgICAgICAgICAgcmV0dXJuIFJlblB5TG9hZGVySGFuZGxlcihhcmNoX3BhdGgpCiAgICAgICAgZXhjZXB0IChwaWNrbGUuVW5waWNrbGluZ0Vycm9yLCBBc3NlcnRpb25FcnJvcik6CiAgICAgICAgICAgIHJhaXNlCiAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgcmV0dXJuIERpcmVjdFJQQUhhbmRsZXIoYXJjaF9wYXRoKQogICAgICAgICAgICBleGNlcHQgKHBpY2tsZS5VbnBpY2tsaW5nRXJyb3IsIEFzc2VydGlvbkVycm9yKToKICAgICAgICAgICAgICAgIHJhaXNlCiAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgICAgICAgICByZXR1cm4gRGlyZWN0SkFTSGFuZGxlcihhcmNoX3BhdGgpCgogICAgIyBtb2RlID09ICdhdXRvJzogUHJlZmVyIGRpcmVjdCBDLXNwZWVkIG9mZnNldCBleHRyYWN0aW9uIGZpcnN0IQogICAgaWYgZXh0ID09ICcuamFzJzoKICAgICAgICB0cnk6CiAgICAgICAgICAgIHJldHVybiBEaXJlY3RKQVNIYW5kbGVyKGFyY2hfcGF0aCkKICAgICAgICBleGNlcHQgKHBpY2tsZS5VbnBpY2tsaW5nRXJyb3IsIEFzc2VydGlvbkVycm9yKToKICAgICAgICAgICAgcmFpc2UKICAgICAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgICAgICBwYXNzCiAgICB0cnk6CiAgICAgICAgcmV0dXJuIERpcmVjdFJQQUhhbmRsZXIoYXJjaF9wYXRoKQogICAgZXhjZXB0IChwaWNrbGUuVW5waWNrbGluZ0Vycm9yLCBBc3NlcnRpb25FcnJvcik6CiAgICAgICAgcmFpc2UKICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgcGFzcwogICAgX3ByZXZhbGlkYXRlX3N0YW5kYXJkX2FyY2hpdmUoYXJjaF9wYXRoKQogICAgdHJ5OgogICAgICAgIHJldHVybiBSZW5QeUxvYWRlckhhbmRsZXIoYXJjaF9wYXRoKQogICAgZXhjZXB0IChwaWNrbGUuVW5waWNrbGluZ0Vycm9yLCBBc3NlcnRpb25FcnJvcik6CiAgICAgICAgcmFpc2UKICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgcGFzcwogICAgcmV0dXJuIERpcmVjdEpBU0hhbmRsZXIoYXJjaF9wYXRoKQoKCmRlZiBfbWFrZV9iYXRjaGVzKGl0ZW1zLCBtYXhfY291bnQ9MzIsIG1heF9ieXRlcz0xNiAqIDEwMjQgKiAxMDI0KToKICAgIGJhdGNoZXMgPSBbXQogICAgY3VyID0gW10KICAgIGN1cl9ieXRlcyA9IDAKICAgIGZvciBpdGVtIGluIGl0ZW1zOgogICAgICAgIGxlbmd0aCA9IGl0ZW1bMl0KICAgICAgICBjdXIuYXBwZW5kKGl0ZW0pCiAgICAgICAgY3VyX2J5dGVzICs9IGxlbmd0aAogICAgICAgIGlmIGxlbihjdXIpID49IG1heF9jb3VudCBvciBjdXJfYnl0ZXMgPj0gbWF4X2J5dGVzOgogICAgICAgICAgICBiYXRjaGVzLmFwcGVuZChjdXIpCiAgICAgICAgICAgIGN1ciA9IFtdCiAgICAgICAgICAgIGN1cl9ieXRlcyA9IDAKICAgIGlmIGN1cjoKICAgICAgICBiYXRjaGVzLmFwcGVuZChjdXIpCiAgICByZXR1cm4gYmF0Y2hlcwoKCmRlZiBfdW5saW5rX3F1aWV0KHBhdGgpOgogICAgaWYgcGF0aCBhbmQgb3MucGF0aC5leGlzdHMocGF0aCk6CiAgICAgICAgdHJ5OgogICAgICAgICAgICBvcy5yZW1vdmUocGF0aCkKICAgICAgICBleGNlcHQgT1NFcnJvcjoKICAgICAgICAgICAgcGFzcwoKCmRlZiBfcmVwbGFjZV9vdXRwdXQoc3JjLCBkc3QpOgogICAgaWYgaGFzYXR0cihvcywgJ3JlcGxhY2UnKToKICAgICAgICBvcy5yZXBsYWNlKHNyYywgZHN0KQogICAgZWxpZiBvcy5uYW1lID09ICdudCc6CiAgICAgICAgaW1wb3J0IGN0eXBlcwogICAgICAgIGZzZW5jID0gc3lzLmdldGZpbGVzeXN0ZW1lbmNvZGluZygpIG9yICdtYmNzJwogICAgICAgIHNyY191ID0gc3JjIGlmIGlzaW5zdGFuY2Uoc3JjLCBfVEVYVCkgZWxzZSBzcmMuZGVjb2RlKGZzZW5jKQogICAgICAgIGRzdF91ID0gZHN0IGlmIGlzaW5zdGFuY2UoZHN0LCBfVEVYVCkgZWxzZSBkc3QuZGVjb2RlKGZzZW5jKQogICAgICAgIGlmIG5vdCBjdHlwZXMud2luZGxsLmtlcm5lbDMyLk1vdmVGaWxlRXhXKHNyY191LCBkc3RfdSwgMSk6CiAgICAgICAgICAgIHJhaXNlIGN0eXBlcy5XaW5FcnJvcigpCiAgICBlbHNlOgogICAgICAgIG9zLnJlbmFtZShzcmMsIGRzdCkKCgpkZWYgX2V4dHJhY3RfZGlyZWN0X2VudHJ5KGZoLCByZWxfbmFtZSwgb2ZmLCBsZW5ndGgsIHByZWZpeCwgb3V0ZmlsZSwgYXJjaF9zaXplKToKICAgICMgV3JpdGUgYW4gb3duZWQgc2libGluZyBmaXJzdCBzbyBhIGZhaWxlZCByZWFkIG5ldmVyIGRlc3Ryb3lzIGV4aXN0aW5nIG91dHB1dC4KICAgIGZkLCBzdGFnZWQgPSB0ZW1wZmlsZS5ta3N0ZW1wKHByZWZpeD0nLnVucmVuXycsIGRpcj1vcy5wYXRoLmRpcm5hbWUob3V0ZmlsZSkpCiAgICBvcy5jbG9zZShmZCkKICAgIHRyeToKICAgICAgICByZXN1bHQgPSBfZXh0cmFjdF9kaXJlY3RfZGF0YShmaCwgcmVsX25hbWUsIG9mZiwgbGVuZ3RoLCBwcmVmaXgsIHN0YWdlZCwgYXJjaF9zaXplKQogICAgICAgIGlmIG9zLnBhdGguaXNsaW5rKG91dGZpbGUpOgogICAgICAgICAgICByYWlzZSBJT0Vycm9yKCdVbnNhZmUgYXJjaGl2ZSBvdXRwdXQgc3ltbGluaycpCiAgICAgICAgX3JlcGxhY2Vfb3V0cHV0KHN0YWdlZCwgb3V0ZmlsZSkKICAgICAgICByZXR1cm4gcmVzdWx0CiAgICBmaW5hbGx5OgogICAgICAgIF91bmxpbmtfcXVpZXQoc3RhZ2VkKQoKCmRlZiBfZXh0cmFjdF9kaXJlY3RfZGF0YShmaCwgcmVsX25hbWUsIG9mZiwgbGVuZ3RoLCBwcmVmaXgsIG91dGZpbGUsIGFyY2hfc2l6ZSk6CiAgICBpZiBpc2luc3RhbmNlKHByZWZpeCwg"
    <nul set /p="dHVwbGUpOgogICAgICAgICMgVmFsaWRhdGUgZXZlcnkgc2VnbWVudCBiZWZvcmUgY3JlYXRpbmcgb3V0cHV0OyBzcG9vbCBrZWVwcyBtZW1vcnkgYm91bmRlZC4KICAgICAgICBmb3Igc2VnX29mZiwgc2VnX2xlbiwgc2VnX3ByZWZpeCBpbiBwcmVmaXg6CiAgICAgICAgICAgIHJlbWFpbmluZyA9IHNlZ19sZW4gLSBsZW4oc2VnX3ByZWZpeCkKICAgICAgICAgICAgaWYgKHNlZ19vZmYgPCAwIG9yIHJlbWFpbmluZyA8IDAgb3Igc2VnX29mZiA+IGFyY2hfc2l6ZSBvcgogICAgICAgICAgICAgICAgICAgIHJlbWFpbmluZyA+IGFyY2hfc2l6ZSAtIHNlZ19vZmYpOgogICAgICAgICAgICAgICAgcmFpc2UgSU9FcnJvcignQXJjaGl2ZSBzZWdtZW50IG91dCBvZiBib3VuZHM6ICVzJyAlIHJlbF9uYW1lKQogICAgICAgIGlmIGxlbmd0aCA+IG1heChhcmNoX3NpemUgKiA0LCAyNTYgKiAxMDI0ICogMTAyNCk6CiAgICAgICAgICAgIHJhaXNlIFVuc2FmZUFyY2hpdmVFcnJvcignU2VnbWVudCBleHBhbnNpb24gZXhjZWVkcyBhcmNoaXZlIHJlc291cmNlIGxpbWl0JykKICAgICAgICB3aXRoIHRlbXBmaWxlLlNwb29sZWRUZW1wb3JhcnlGaWxlKG1heF9zaXplPTggKiAxMDI0ICogMTAyNCkgYXMgc3Bvb2w6CiAgICAgICAgICAgIGZvciBzZWdfb2ZmLCBzZWdfbGVuLCBzZWdfcHJlZml4IGluIHByZWZpeDoKICAgICAgICAgICAgICAgIHNwb29sLndyaXRlKHNlZ19wcmVmaXgpCiAgICAgICAgICAgICAgICBmaC5zZWVrKHNlZ19vZmYpCiAgICAgICAgICAgICAgICByZW1haW5pbmcgPSBzZWdfbGVuIC0gbGVuKHNlZ19wcmVmaXgpCiAgICAgICAgICAgICAgICB3aGlsZSByZW1haW5pbmc6CiAgICAgICAgICAgICAgICAgICAgY2h1bmsgPSBmaC5yZWFkKG1pbihyZW1haW5pbmcsIDEwNDg1NzYpKQogICAgICAgICAgICAgICAgICAgIGlmIG5vdCBjaHVuazoKICAgICAgICAgICAgICAgICAgICAgICAgcmFpc2UgSU9FcnJvcignVHJ1bmNhdGVkIGFyY2hpdmUgc2VnbWVudDogJXMnICUgcmVsX25hbWUpCiAgICAgICAgICAgICAgICAgICAgc3Bvb2wud3JpdGUoY2h1bmspCiAgICAgICAgICAgICAgICAgICAgcmVtYWluaW5nIC09IGxlbihjaHVuaykKICAgICAgICAgICAgc3Bvb2wuc2VlaygwKQogICAgICAgICAgICByZXR1cm4gX2V4dHJhY3RfZGlyZWN0X2RhdGEoc3Bvb2wsIHJlbF9uYW1lLCAwLCBsZW5ndGgsIGInJywgb3V0ZmlsZSwgbGVuZ3RoKQogICAgaWYgb2ZmIDwgMCBvciBsZW5ndGggPCAwIG9yIGxlbihwcmVmaXgpID4gbGVuZ3RoOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoJ0ludmFsaWQgYXJjaGl2ZSBlbnRyeSBvZmZzZXQvbGVuZ3RoOiAlcycgJSByZWxfbmFtZSkKICAgIHJlbWFpbmluZyA9IGxlbmd0aCAtIGxlbihwcmVmaXgpCiAgICBpZiBvZmYgPiBhcmNoX3NpemUgb3IgcmVtYWluaW5nID4gYXJjaF9zaXplIC0gb2ZmOgogICAgICAgIHJhaXNlIElPRXJyb3IoJ0FyY2hpdmUgZW50cnkgb3V0IG9mIGJvdW5kczogJXMnICUgcmVsX25hbWUpCiAgICBmaC5zZWVrKG9mZikKICAgIGhlYWQgPSBiJycKICAgIGlmIGxlbmd0aCA+PSA4ICogMTAyNCAqIDEwMjQ6CiAgICAgICAgIyBUaGUgZW5jcnlwdGlvbiBtYXJrZXIgY2FuIHN0cmFkZGxlIHRoZSBpbmRleCBwcmVmaXggYW5kIGFyY2hpdmUgZGF0YS4KICAgICAgICBuZWVkX2hlYWQgPSBtaW4ocmVtYWluaW5nLCBtYXgoMCwgNCAtIGxlbihwcmVmaXgpKSkKICAgICAgICBoZWFkID0gZmgucmVhZChuZWVkX2hlYWQpIGlmIG5lZWRfaGVhZCBlbHNlIGInJwogICAgICAgIGlmIGxlbihoZWFkKSAhPSBuZWVkX2hlYWQ6CiAgICAgICAgICAgIHJhaXNlIElPRXJyb3IoJ1RydW5jYXRlZCBhcmNoaXZlIGVudHJ5OiAlcycgJSByZWxfbmFtZSkKICAgICAgICByZW1haW5pbmcgLT0gbGVuKGhlYWQpCiAgICAgICAgaWYgKHByZWZpeCArIGhlYWQpWzo0XSAhPSBfTUg6CiAgICAgICAgICAgIHRyeToKICAgICAgICAgICAgICAgIHdpdGggb3BlbihvdXRmaWxlLCAnd2InKSBhcyBvdXRfZmg6CiAgICAgICAgICAgICAgICAgICAgb3V0X2ZoLndyaXRlKHByZWZpeCkKICAgICAgICAgICAgICAgICAgICBvdXRfZmgud3JpdGUoaGVhZCkKICAgICAgICAgICAgICAgICAgICB3aGlsZSByZW1haW5pbmc6CiAgICAgICAgICAgICAgICAgICAgICAgIGNodW5rID0gZmgucmVhZChtaW4ocmVtYWluaW5nLCAxMDQ4NTc2KSkKICAgICAgICAgICAgICAgICAgICAgICAgaWYgbm90IGNodW5rOgogICAgICAgICAgICAgICAgICAgICAgICAgICAgcmFpc2UgSU9FcnJvcignVHJ1bmNhdGVkIGFyY2hpdmUgZW50cnk6ICVzJyAlIHJlbF9uYW1lKQogICAgICAgICAgICAgICAgICAgICAgICBvdXRfZmgud3JpdGUoY2h1bmspCiAgICAgICAgICAgICAgICAgICAgICAgIHJlbWFpbmluZyAtPSBsZW4oY2h1bmspCiAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgICAgICAgICBfdW5saW5rX3F1aWV0KG91dGZpbGUpCiAgICAgICAgICAgICAgICByYWlzZQogICAgICAgICAgICByZXR1cm4gMAogICAgaWYgbGVuZ3RoID4gMjU2ICogMTAyNCAqIDEwMjQ6CiAgICAgICAgcmFpc2UgVW5zYWZlQXJjaGl2ZUVycm9yKCdFbmNyeXB0ZWQgYXNzZXQgZXhjZWVkcyAyNTYgTWlCIG1lbW9yeSBzYWZldHkgbGltaXQnKQogICAgYm9keSA9IGZoLnJlYWQocmVtYWluaW5nKSBpZiByZW1haW5pbmcgZWxzZSBiJycKICAgIGlmIGxlbihib2R5KSAhPSByZW1haW5pbmc6CiAgICAgICAgcmFpc2UgSU9FcnJvcignVHJ1bmNhdGVkIGFyY2hpdmUgZW50cnk6ICVzJyAlIHJlbF9uYW1lKQogICAgZGF0YSA9IHByZWZpeCArIGhlYWQgKyBib2R5CiAgICBpbF9oaXQgPSAwCiAgICBpZiBkYXRhWzo0XSA9PSBfTUg6CiAgICAgICAgZGF0YSwgXyA9IGRlY3J5cHRfaWxfY2hlY2tlZChyZWxfbmFtZSwgZGF0YSkKICAgICAgICBpbF9oaXQgPSAxCiAgICB0cnk6CiAgICAgICAgd2l0aCBvcGVuKG91dGZpbGUsICd3YicpIGFzIG91dF9maDoKICAgICAgICAgICAgb3V0X2ZoLndyaXRlKGRhdGEpCiAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgIF91bmxpbmtfcXVpZXQob3V0ZmlsZSkKICAgICAgICByYWlzZQogICAgcmV0dXJuIGlsX2hpdAoKCmRlZiBleHRyYWN0X3NpbmdsZV9hcmNoaXZlKGFyY2hfcGF0aCwgb3V0ZGlyLCBtb2RlLCB0aHJlYWRzLCBzZWVuX2RpcnMsIGRpcl9sb2NrLCBleHRyYWN0ZWRfcGF0aHMsIGxvZ2YpOgogICAgdDAgPSB0aW1lLnRpbWUoKQogICAgYXJjaF9zaXplID0gb3MucGF0aC5nZXRzaXplKGFyY2hfcGF0aCkKICAgIGhhbmRsZXIgPSBfb3Blbl9oYW5kbGVyKGFyY2hfcGF0aCwgbW9kZSkKICAgIHdyaXR0ZW4gPSAwCiAgICBza2lwcGVkID0gMAogICAgaWxfaGl0cyA9IDAKICAgIGVycm9ycyA9IFtdCiAgICBzdGF0X2xvY2sgPSB0aHJlYWRpbmcuTG9jaygpCgogICAgZGVmIF9jaGVja19vdXRwdXQocmVsX25hbWUsIG91dGZpbGUpOgogICAgICAgIGlmIF9zYWZlX2pvaW4ob3V0ZGlyLCByZWxfbmFtZSkgIT0gb3V0ZmlsZToKICAgICAgICAgICAgcmFpc2UgSU9FcnJvcignQXJjaGl2ZSBvdXRwdXQgcGF0aCBjaGFuZ2VkOiAlcycgJSByZWxfbmFtZSkKCiAgICBpZiBnZXRhdHRyKGhhbmRsZXIsICdpc19kaXJlY3QnLCBGYWxzZSk6CiAgICAgICAgIyBTb3J0IGJ5IG9mZnNldCBmb3Igc2VxdWVudGlhbCBkaXNrIHJlYWRzICYgYnVpbGQgdGFyZ2V0IHBhdGhzCiAgICAgICAgcmF3X2VudHJpZXMgPSBzb3J0ZWQoaGFuZGxlci5lbnRyaWVzLCBrZXk9bGFtYmRhIHg6IHhbMV0pCiAgICAgICAgdG9kbyA9IFtdCiAgICAgICAgdW5pcXVlX2RpcnMgPSBzZXQoKQogICAgICAgIGZvciByZWxfbmFtZSwgb2ZmLCBsZW5ndGgsIHByZWZpeCBpbiByYXdfZW50cmllczoKICAgICAgICAgICAgb3V0ZmlsZSA9IF9zYWZlX2pvaW4ob3V0ZGlyLCByZWxfbmFtZSkKICAgICAgICAgICAgaWYgb3V0ZmlsZSBpcyBOb25lOgogICAgICAgICAgICAgICAgZXJyb3JzLmFwcGVuZCgnQmxvY2tlZCB1bnNhZmUgYXJjaGl2ZSBwYXRoOiAlcycgJSByZWxfbmFtZSkKICAgICAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgICAgIHVuaXF1ZV9kaXJzLmFkZChvcy5wYXRoLmRpcm5hbWUob3V0ZmlsZSkpCiAgICAgICAgICAgIGV4dHJhY3RlZF9wYXRocy5hZGQob3MucGF0aC5ub3JtY2FzZShvcy5wYXRoLnJlYWxwYXRoKG91dGZpbGUpKSkKICAgICAgICAgICAgdG9kby5hcHBlbmQoKHJlbF9uYW1lLCBvZmYsIGxlbmd0aCwgcHJlZml4LCBvdXRmaWxlKSkKCiAgICAgICAgX21ha2VkaXJzX2NhY2hlZCh1bmlxdWVfZGlycywgZGlyX2xvY2ssIHNlZW5fZGlycykKICAgICAgICBiYXRjaGVzID0gX21ha2VfYmF0Y2hlcyh0b2RvKQogICAgICAgIG5fd29ya2VycyA9IG1pbih0aHJlYWRzLCBsZW4oYmF0Y2hlcykpIGlmIGJhdGNoZXMgZWxzZSAwCgogICAgICAgIGlmIG5fd29ya2VycyA8PSAxOgogICAgICAgICAgICBpZiBiYXRjaGVzOgogICAgICAgICAgICAgICAgd2l0aCBvcGVuKGFyY2hfcGF0aCwgJ3JiJywgMTA0ODU3NikgYXMgZmg6CiAgICAgICAgICAgICAgICAgICAgZm9yIGJhdGNoIGluIGJhdGNoZXM6CiAgICAgICAgICAgICAgICAgICAgICAgIGZvciByZWxfbmFtZSwgb2ZmLCBsZW5ndGgsIHByZWZpeCwgb3V0ZmlsZSBpbiBiYXRjaDoKICAgICAgICAgICAgICAgICAgICAgICAgICAgIHRyeToKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBfY2hlY2tfb3V0cHV0KHJlbF9uYW1lLCBvdXRmaWxlKQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGlsX2hpdHMgKz0gX2V4dHJhY3RfZGlyZWN0X2VudHJ5KAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBmaCwgcmVsX25hbWUsIG9mZiwgbGVuZ3RoLCBwcmVmaXgsIG91dGZpbGUsIGFyY2hfc2l6ZSkKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICB3cml0dGVuICs9IDEKICAgICAgICAgICAgICAgICAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb24gYXMgZToKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBlcnJvcnMuYXBwZW5kKCclczogJXMnICUgKHJlbF9uYW1lLCBlKSkKICAgICAgICBlbHNlOgogICAgICAgICAgICBxID0gcXVldWUuUXVldWUoKQogICAgICAgICAgICBmb3IgYiBpbiBiYXRjaGVzOgogICAgICAgICAgICAgICAgcS5wdXQoYikKICAgICAgICAgICAgZm9yIF8gaW4gcmFuZ2Uobl93b3JrZXJzKToKICAgICAgICAgICAgICAgIHEucHV0KE5vbmUpCgogICAgICAgICAgICBkZWYgX2RpcmVjdF93b3JrZXIoKToKICAgICAgICAgICAgICAgIGxvY2FsX3dyaXR0ZW4gPSAwCiAgICAgICAgICAgICAgICBsb2NhbF9pbCA9IDAKICAgICAgICAgICAgICAgIGxvY2FsX2VycnMgPSBbXQogICAgICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgICAgIHdpdGggb3BlbihhcmNoX3BhdGgsICdyYicsIDEwNDg1NzYpIGFzIGZoOgogICAgICAgICAgICAgICAgICAgICAgICB3aGlsZSBUcnVlOgogICAgICAgICAgICAgICAgICAgICAgICAgICAgYmF0Y2ggPSBxLmdldCgpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICB0cnk6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgaWYgYmF0Y2ggaXMgTm9uZToKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgYnJlYWsKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBmb3IgcmVsX25hbWUs"
    <nul set /p="IG9mZiwgbGVuZ3RoLCBwcmVmaXgsIG91dGZpbGUgaW4gYmF0Y2g6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIHRyeToKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIF9jaGVja19vdXRwdXQocmVsX25hbWUsIG91dGZpbGUpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBsb2NhbF9pbCArPSBfZXh0cmFjdF9kaXJlY3RfZW50cnkoCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgZmgsIHJlbF9uYW1lLCBvZmYsIGxlbmd0aCwgcHJlZml4LCBvdXRmaWxlLCBhcmNoX3NpemUpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBsb2NhbF93cml0dGVuICs9IDEKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOgogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgbG9jYWxfZXJycy5hcHBlbmQoJyVzOiAlcycgJSAocmVsX25hbWUsIGUpKQogICAgICAgICAgICAgICAgICAgICAgICAgICAgZmluYWxseToKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBxLnRhc2tfZG9uZSgpCiAgICAgICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6CiAgICAgICAgICAgICAgICAgICAgbG9jYWxfZXJycy5hcHBlbmQoJyVzOiAlcycgJSAob3MucGF0aC5iYXNlbmFtZShhcmNoX3BhdGgpLCBlKSkKICAgICAgICAgICAgICAgIGZpbmFsbHk6CiAgICAgICAgICAgICAgICAgICAgd2l0aCBzdGF0X2xvY2s6CiAgICAgICAgICAgICAgICAgICAgICAgIGVycm9ycy5leHRlbmQobG9jYWxfZXJycykKICAgICAgICAgICAgICAgICAgICAgICAgY291bnRlcnNbMF0gKz0gbG9jYWxfd3JpdHRlbgogICAgICAgICAgICAgICAgICAgICAgICBjb3VudGVyc1sxXSArPSBsb2NhbF9pbAoKICAgICAgICAgICAgY291bnRlcnMgPSBbMCwgMF0KICAgICAgICAgICAgd29ya2VycyA9IFtdCiAgICAgICAgICAgIGZvciBfIGluIHJhbmdlKG5fd29ya2Vycyk6CiAgICAgICAgICAgICAgICB0ID0gdGhyZWFkaW5nLlRocmVhZCh0YXJnZXQ9X2RpcmVjdF93b3JrZXIpCiAgICAgICAgICAgICAgICB0LmRhZW1vbiA9IFRydWUKICAgICAgICAgICAgICAgIHQuc3RhcnQoKQogICAgICAgICAgICAgICAgd29ya2Vycy5hcHBlbmQodCkKICAgICAgICAgICAgZm9yIHQgaW4gd29ya2VyczoKICAgICAgICAgICAgICAgIHQuam9pbigpCiAgICAgICAgICAgIHdyaXR0ZW4gKz0gY291bnRlcnNbMF0KICAgICAgICAgICAgaWxfaGl0cyArPSBjb3VudGVyc1sxXQogICAgZWxzZToKICAgICAgICAjIFJlblB5TG9hZGVySGFuZGxlciBmYWxsYmFjazogbWFpbiB0aHJlYWQgcmVhZHMgdmlhIHJlbnB5LmxvYWRlciwgd29ya2VycyBkZWNyeXB0L3dyaXRlIGluIHBhcmFsbGVsCiAgICAgICAgZmlsZV9saXN0ID0gaGFuZGxlci5saXN0KCkKICAgICAgICB1bmlxdWVfZGlycyA9IHNldCgpCiAgICAgICAgdG9kb19uYW1lcyA9IFtdCiAgICAgICAgZm9yIHJlbF9uYW1lIGluIGZpbGVfbGlzdDoKICAgICAgICAgICAgb3V0ZmlsZSA9IF9zYWZlX2pvaW4ob3V0ZGlyLCByZWxfbmFtZSkKICAgICAgICAgICAgaWYgb3V0ZmlsZSBpcyBOb25lOgogICAgICAgICAgICAgICAgZXJyb3JzLmFwcGVuZCgnQmxvY2tlZCB1bnNhZmUgYXJjaGl2ZSBwYXRoOiAlcycgJSByZWxfbmFtZSkKICAgICAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgICAgIHVuaXF1ZV9kaXJzLmFkZChvcy5wYXRoLmRpcm5hbWUob3V0ZmlsZSkpCiAgICAgICAgICAgIGV4dHJhY3RlZF9wYXRocy5hZGQob3MucGF0aC5ub3JtY2FzZShvcy5wYXRoLnJlYWxwYXRoKG91dGZpbGUpKSkKICAgICAgICAgICAgdG9kb19uYW1lcy5hcHBlbmQoKHJlbF9uYW1lLCBvdXRmaWxlKSkKICAgICAgICBfbWFrZWRpcnNfY2FjaGVkKHVuaXF1ZV9kaXJzLCBkaXJfbG9jaywgc2Vlbl9kaXJzKQoKICAgICAgICBuX3dvcmtlcnMgPSBtaW4odGhyZWFkcywgbWF4KDEsIGxlbih0b2RvX25hbWVzKSkpCiAgICAgICAgcSA9IHF1ZXVlLlF1ZXVlKG1heHNpemU9bWF4KDEsIG5fd29ya2VycykpCiAgICAgICAgY291bnRlcnMgPSBbMCwgMF0KCiAgICAgICAgZGVmIF93cml0ZV93b3JrZXIoKToKICAgICAgICAgICAgbG9jYWxfd3JpdHRlbiA9IDAKICAgICAgICAgICAgbG9jYWxfaWwgPSAwCiAgICAgICAgICAgIGxvY2FsX2VycnMgPSBbXQogICAgICAgICAgICB0cnk6CiAgICAgICAgICAgICAgICB3aGlsZSBUcnVlOgogICAgICAgICAgICAgICAgICAgIGl0ZW0gPSBxLmdldCgpCiAgICAgICAgICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgICAgICAgICBpZiBpdGVtIGlzIE5vbmU6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICBicmVhawogICAgICAgICAgICAgICAgICAgICAgICByZWxfbmFtZSwgb3V0ZmlsZSwgZGF0YSA9IGl0ZW0KICAgICAgICAgICAgICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgICAgICAgICAgICAgaWYgZGF0YVs6NF0gPT0gX01IOgogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGRhdGEsIF8gPSBkZWNyeXB0X2lsX2NoZWNrZWQocmVsX25hbWUsIGRhdGEpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgbG9jYWxfaWwgKz0gMQogICAgICAgICAgICAgICAgICAgICAgICAgICAgX2NoZWNrX291dHB1dChyZWxfbmFtZSwgb3V0ZmlsZSkKICAgICAgICAgICAgICAgICAgICAgICAgICAgIGZkLCBzdGFnZWQgPSB0ZW1wZmlsZS5ta3N0ZW1wKHByZWZpeD0nLnVucmVuXycsIGRpcj1vcy5wYXRoLmRpcm5hbWUob3V0ZmlsZSkpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICB0cnk6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgd2l0aCBvcy5mZG9wZW4oZmQsICd3YicpIGFzIG91dF9maDoKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgb3V0X2ZoLndyaXRlKGRhdGEpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgX2NoZWNrX291dHB1dChyZWxfbmFtZSwgb3V0ZmlsZSkKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBfcmVwbGFjZV9vdXRwdXQoc3RhZ2VkLCBvdXRmaWxlKQogICAgICAgICAgICAgICAgICAgICAgICAgICAgZmluYWxseToKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBfdW5saW5rX3F1aWV0KHN0YWdlZCkKICAgICAgICAgICAgICAgICAgICAgICAgICAgIGxvY2FsX3dyaXR0ZW4gKz0gMQogICAgICAgICAgICAgICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICBsb2NhbF9lcnJzLmFwcGVuZCgnJXM6ICVzJyAlIChyZWxfbmFtZSwgZSkpCiAgICAgICAgICAgICAgICAgICAgZmluYWxseToKICAgICAgICAgICAgICAgICAgICAgICAgcS50YXNrX2RvbmUoKQogICAgICAgICAgICBmaW5hbGx5OgogICAgICAgICAgICAgICAgd2l0aCBzdGF0X2xvY2s6CiAgICAgICAgICAgICAgICAgICAgZXJyb3JzLmV4dGVuZChsb2NhbF9lcnJzKQogICAgICAgICAgICAgICAgICAgIGNvdW50ZXJzWzBdICs9IGxvY2FsX3dyaXR0ZW4KICAgICAgICAgICAgICAgICAgICBjb3VudGVyc1sxXSArPSBsb2NhbF9pbAoKICAgICAgICB3b3JrZXJzID0gW10KICAgICAgICBmb3IgXyBpbiByYW5nZShuX3dvcmtlcnMpOgogICAgICAgICAgICB0ID0gdGhyZWFkaW5nLlRocmVhZCh0YXJnZXQ9X3dyaXRlX3dvcmtlcikKICAgICAgICAgICAgdC5kYWVtb24gPSBUcnVlCiAgICAgICAgICAgIHQuc3RhcnQoKQogICAgICAgICAgICB3b3JrZXJzLmFwcGVuZCh0KQoKICAgICAgICBmb3IgcmVsX25hbWUsIG91dGZpbGUgaW4gdG9kb19uYW1lczoKICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgZGF0YSA9IGhhbmRsZXIucmVhZChyZWxfbmFtZSkKICAgICAgICAgICAgICAgIGlmIGRhdGEgaXMgTm9uZToKICAgICAgICAgICAgICAgICAgICBza2lwcGVkICs9IDEKICAgICAgICAgICAgICAgICAgICBjb250aW51ZQogICAgICAgICAgICAgICAgcS5wdXQoKHJlbF9uYW1lLCBvdXRmaWxlLCBkYXRhKSkKICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOgogICAgICAgICAgICAgICAgd2l0aCBzdGF0X2xvY2s6CiAgICAgICAgICAgICAgICAgICAgZXJyb3JzLmFwcGVuZCgnJXM6ICVzJyAlIChyZWxfbmFtZSwgZSkpCgogICAgICAgIGZvciBfIGluIHJhbmdlKG5fd29ya2Vycyk6CiAgICAgICAgICAgIHEucHV0KE5vbmUpCiAgICAgICAgZm9yIHQgaW4gd29ya2VyczoKICAgICAgICAgICAgdC5qb2luKCkKICAgICAgICB3cml0dGVuICs9IGNvdW50ZXJzWzBdCiAgICAgICAgaWxfaGl0cyArPSBjb3VudGVyc1sxXQoKICAgIGVsYXBzZWQgPSB0aW1lLnRpbWUoKSAtIHQwCiAgICBpZiBsb2dmIGFuZCBlcnJvcnM6CiAgICAgICAgZm9yIGVyciBpbiBlcnJvcnM6CiAgICAgICAgICAgIGxvZ2Yud3JpdGUoJyAgRVJST1IgaW4gJXM6ICVzXG4nICUgKGFyY2hfcGF0aCwgZXJyKSkKICAgIHJldHVybiB3cml0dGVuLCBza2lwcGVkLCBpbF9oaXRzLCBsZW4oZXJyb3JzKSwgZWxhcHNlZAoKCmRlZiBkZWNyeXB0X2xvb3NlX2ZpbGVzX29uY2Uob3V0ZGlyLCBleHRyYWN0ZWRfcGF0aHMsIGxvZ2YpOgogICAgIiIiU2luZ2xlLXBhc3MgY2hlY2sgb2YgcHJlLWV4aXN0aW5nIGxvb3NlIGZpbGVzIChza2lwcyBhbGwgZmlsZXMganVzdCBleHRyYWN0ZWQpLiIiIgogICAgb3V0ZGlyX3JlYWwgPSBvcy5wYXRoLnJlYWxwYXRoKG91dGRpcikKICAgIG91dGRpcl9jbXAgPSBvcy5wYXRoLm5vcm1jYXNlKG91dGRpcl9yZWFsKQogICAgcHJlZml4X2NtcCA9IG91dGRpcl9jbXAgaWYgb3V0ZGlyX2NtcC5lbmRzd2l0aChvcy5zZXApIGVsc2UgKG91dGRpcl9jbXAgKyBvcy5zZXApCiAgICBzdHJpcF9nYW1lID0gb3MucGF0aC5iYXNlbmFtZShvdXRkaXJfcmVhbCkubG93ZXIoKSAhPSAnZ2FtZScKICAgIGRlY3J5cHRlZCA9IDAKICAgIGZvciByb290LCBkaXJzLCBmaWxlcyBpbiBvcy53YWxrKG91dGRpcl9yZWFsKToKICAgICAgICBkaXJzWzpdID0gWwogICAgICAgICAgICBkIGZvciBkIGluIGRpcnMKICAgICAgICAgICAgaWYgZC5sb3dlcigpICE9ICdzYXZlcycgYW5kIG5vdCBvcy5wYXRoLmlzbGluayhvcy5wYXRoLmpvaW4ocm9vdCwgZCkpCiAgICAgICAgXQogICAgICAgIGZvciBmbiBpbiBmaWxlczoKICAgICAgICAgICAgaWYgZm4ubG93ZXIoKS5lbmRzd2l0aCgnLm9yZycpOgogICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICAgICAgZnVsbF9wYXRoID0gb3MucGF0aC5qb2luKHJvb3QsIGZuKQogICAgICAgICAgICBpZiBvcy5wYXRoLmlzbGluayhmdWxsX3BhdGgpOgogICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICAgICAgZnVsbF9yZWFsID0gb3MucGF0aC5yZWFscGF0aChmdWxsX3BhdGgpCiAgICAgICAgICAgIGZ1bGxfbm9ybSA9IG9zLnBhdGgubm9ybWNhc2UoZnVsbF9yZWFsKQogICAgICAgICAgICBpZiBub3QgZnVsbF9ub3JtLnN0YXJ0c3dpdGgocHJlZml4X2NtcCk6CiAgICAgICAgICAgICAgICBjb250aW51ZQogICAgICAgICAgICBpZiBmdWxsX25vcm0gaW4gZXh0cmFjdGVkX3BhdGhzOgogICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgd2l0aCBvcGVuKGZ1bGxfcmVh"
    <nul set /p="bCwgJ3JiJykgYXMgZjoKICAgICAgICAgICAgICAgICAgICBoZWFkID0gZi5yZWFkKF9NSEwgKyAxKQogICAgICAgICAgICAgICAgICAgIGlmIG5vdCBpc19pbF9lbmNyeXB0ZWQoaGVhZCk6CiAgICAgICAgICAgICAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgICAgICAgICAgICAgZGF0YSA9IGhlYWQgKyBmLnJlYWQoMjU2ICogMTAyNCAqIDEwMjQgKyAxKQogICAgICAgICAgICAgICAgICAgIGlmIGxlbihkYXRhKSA+IDI1NiAqIDEwMjQgKiAxMDI0OgogICAgICAgICAgICAgICAgICAgICAgICByYWlzZSBVbnNhZmVBcmNoaXZlRXJyb3IoJ0xvb3NlIGVuY3J5cHRlZCBhc3NldCBleGNlZWRzIG1lbW9yeSBzYWZldHkgbGltaXQnKQogICAgICAgICAgICAgICAgcmVsID0gb3MucGF0aC5yZWxwYXRoKGZ1bGxfcmVhbCwgb3V0ZGlyX3JlYWwpLnJlcGxhY2Uob3Muc2VwLCAnLycpCiAgICAgICAgICAgICAgICBpZiBzdHJpcF9nYW1lIGFuZCByZWwuc3RhcnRzd2l0aCgnZ2FtZS8nKToKICAgICAgICAgICAgICAgICAgICByZWwgPSByZWxbNTpdCiAgICAgICAgICAgICAgICBjb250ZW50cywgc3RhdHVzID0gZGVjcnlwdF9pbF9jaGVja2VkKHJlbCwgZGF0YSwgc2tpcF91bnJlY29nbml6ZWQ9VHJ1ZSkKICAgICAgICAgICAgICAgIGlmIHN0YXR1cyAhPSAndW5yZWNvZ25pemVkJyBhbmQgY29udGVudHMgaXMgbm90IE5vbmU6CiAgICAgICAgICAgICAgICAgICAgZmQsIHN0YWdlZCA9IHRlbXBmaWxlLm1rc3RlbXAocHJlZml4PScudW5yZW5fJywgZGlyPW9zLnBhdGguZGlybmFtZShmdWxsX3JlYWwpKQogICAgICAgICAgICAgICAgICAgIHRyeToKICAgICAgICAgICAgICAgICAgICAgICAgd2l0aCBvcy5mZG9wZW4oZmQsICd3YicpIGFzIGY6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICBmLndyaXRlKGNvbnRlbnRzKQogICAgICAgICAgICAgICAgICAgICAgICBpZiBvcy5wYXRoLmlzbGluayhmdWxsX3JlYWwpOgogICAgICAgICAgICAgICAgICAgICAgICAgICAgcmFpc2UgSU9FcnJvcignTG9vc2Ugb3V0cHV0IHBhdGggY2hhbmdlZCcpCiAgICAgICAgICAgICAgICAgICAgICAgIF9yZXBsYWNlX291dHB1dChzdGFnZWQsIGZ1bGxfcmVhbCkKICAgICAgICAgICAgICAgICAgICBmaW5hbGx5OgogICAgICAgICAgICAgICAgICAgICAgICBfdW5saW5rX3F1aWV0KHN0YWdlZCkKICAgICAgICAgICAgICAgICAgICBkZWNyeXB0ZWQgKz0gMQogICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6CiAgICAgICAgICAgICAgICBpZiBsb2dmOgogICAgICAgICAgICAgICAgICAgIGxvZ2Yud3JpdGUoJ0xvb3NlIElMIGNoZWNrIGVycm9yIG9uICVzOiAlc1xuJyAlIChmdWxsX3JlYWwsIGUpKQogICAgcmV0dXJuIGRlY3J5cHRlZAoKCmRlZiBtYWluKCk6CiAgICBwYXJzZXIgPSBhcmdwYXJzZS5Bcmd1bWVudFBhcnNlcihkZXNjcmlwdGlvbj0nVW5SZW4gdW5pZmllZCBmYXN0IGFyY2hpdmUgZW5naW5lJykKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy0tZGV0ZWN0LWV4dCcsIGRlc3Q9J2RldGVjdF9leHQnLAogICAgICAgICAgICAgICAgICAgICAgICBoZWxwPSdEZXRlY3QgYXJjaGl2ZSBleHRlbnNpb25zIGluIFdPUktESVIgYW5kIGV4aXQnKQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLS1leHRyYWN0JywgYWN0aW9uPSdzdG9yZV90cnVlJywKICAgICAgICAgICAgICAgICAgICAgICAgaGVscD0nRXh0cmFjdCBhcmNoaXZlcyBpbiBiYXRjaCcpCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctLXdvcmtkaXInLCBkZWZhdWx0PScuJywKICAgICAgICAgICAgICAgICAgICAgICAgaGVscD0nR2FtZSByb290IGRpcmVjdG9yeScpCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctLW91dGRpcicsIGRlZmF1bHQ9JycsCiAgICAgICAgICAgICAgICAgICAgICAgIGhlbHA9J0V4dHJhY3Rpb24gb3V0cHV0IGRpcmVjdG9yeSAoZGVmYXVsdDogV09SS0RJUi9nYW1lKScpCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctLW1vZGUnLCBjaG9pY2VzPVsnYXV0bycsICdsb2FkZXInLCAnYWx0J10sIGRlZmF1bHQ9J2F1dG8nLAogICAgICAgICAgICAgICAgICAgICAgICBoZWxwPSdFeHRyYWN0aW9uIGJhY2tlbmQgcHJlZmVyZW5jZScpCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctLXBvc3QnLCBjaG9pY2VzPVsna2VlcCcsICdkZWxldGUnLCAnYmFja3VwJ10sIGRlZmF1bHQ9J2JhY2t1cCcsCiAgICAgICAgICAgICAgICAgICAgICAgIGhlbHA9J0FjdGlvbiBvbiBhcmNoaXZlIGFmdGVyIHN1Y2Nlc3NmdWwgZXh0cmFjdGlvbicpCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctLWV4dHMnLCBkZWZhdWx0PScnLAogICAgICAgICAgICAgICAgICAgICAgICBoZWxwPSdDb21tYS9zcGFjZS1zZXBhcmF0ZWQgZXh0ZW5zaW9ucyB0byBkaXNjb3ZlcicpCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctLWxpc3RmaWxlJywgZGVmYXVsdD0nJywKICAgICAgICAgICAgICAgICAgICAgICAgaGVscD0nVVRGLTggZmlsZSBjb250YWluaW5nIGV4cGxpY2l0IGFyY2hpdmUgcGF0aHMgKG9uZSBwZXIgbGluZSknKQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLS1tYW5pZmVzdCcsIGRlZmF1bHQ9JycsCiAgICAgICAgICAgICAgICAgICAgICAgIGhlbHA9J0FyY2hpdmUgbWFuaWZlc3Qgd3JpdHRlbiBieSAtLWRldGVjdC1leHQgYW5kIHJldXNlZCBieSAtLWV4dHJhY3QnKQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLS1sb2dmaWxlJywgZGVmYXVsdD0nJywKICAgICAgICAgICAgICAgICAgICAgICAgaGVscD0nT3B0aW9uYWwgbG9nIGZpbGUgcGF0aCB0byBhcHBlbmQgZGV0YWlscycpCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctLXRocmVhZHMnLCBkZWZhdWx0PTAsCiAgICAgICAgICAgICAgICAgICAgICAgIGhlbHA9J1dvcmtlciB0aHJlYWQgY291bnQgKDA9YXV0byknKQoKICAgIGFyZ3MgPSBwYXJzZXIucGFyc2VfYXJncygpCgogICAgaWYgYXJncy5kZXRlY3RfZXh0OgogICAgICAgIHdvcmtkaXIgPSBvcy5wYXRoLmFic3BhdGgoYXJncy5kZXRlY3RfZXh0KQogICAgICAgIG1hbmlmZXN0ID0ge30gaWYgYXJncy5tYW5pZmVzdCBlbHNlIE5vbmUKICAgICAgICBleHRzID0gZGV0ZWN0X2V4dGVuc2lvbnMod29ya2RpciwgbWFuaWZlc3QpCiAgICAgICAgaWYgbWFuaWZlc3QgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHdpdGggY29kZWNzLm9wZW4oYXJncy5tYW5pZmVzdCwgJ3cnLCBlbmNvZGluZz0ndXRmLTgnKSBhcyBtZjoKICAgICAgICAgICAgICAgIGpzb24uZHVtcChtYW5pZmVzdCwgbWYsIGVuc3VyZV9hc2NpaT1UcnVlKQogICAgICAgICAgICBpZiBhcmdzLmxpc3RmaWxlOgogICAgICAgICAgICAgICAgd2l0aCBjb2RlY3Mub3BlbihhcmdzLmxpc3RmaWxlLCAndycsIGVuY29kaW5nPSd1dGYtOCcpIGFzIGxmOgogICAgICAgICAgICAgICAgICAgIGZvciBwYXRoIGluIG1hbmlmZXN0WydhcmNoaXZlcyddOgogICAgICAgICAgICAgICAgICAgICAgICBsZi53cml0ZShfbm9ybV9uYW1lKHBhdGgpICsgdSdcbicpCiAgICAgICAgICAgIGV4dHMgPSBtYW5pZmVzdFsnZXh0ZW5zaW9ucyddCiAgICAgICAgcHJpbnQoJyAnLmpvaW4oZXh0cykpCiAgICAgICAgcmV0dXJuCgogICAgaWYgbm90IGFyZ3MuZXh0cmFjdDoKICAgICAgICBwYXJzZXIucHJpbnRfaGVscCgpCiAgICAgICAgc3lzLmV4aXQoMSkKCiAgICB3b3JrZGlyID0gX25vcm1fbmFtZShvcy5wYXRoLmFic3BhdGgoYXJncy53b3JrZGlyKSkKICAgIGdhbWVfZGlyID0gb3MucGF0aC5qb2luKHdvcmtkaXIsIF9URVhUKCdnYW1lJykpCiAgICBvdXRkaXIgPSBfbm9ybV9uYW1lKG9zLnBhdGguYWJzcGF0aChhcmdzLm91dGRpcikpIGlmIGFyZ3Mub3V0ZGlyIGVsc2UgZ2FtZV9kaXIKICAgIGlmIG5vdCBvcy5wYXRoLmlzZGlyKG91dGRpcik6CiAgICAgICAgb3MubWFrZWRpcnMob3V0ZGlyKQoKICAgIGlmIHdvcmtkaXIgbm90IGluIHN5cy5wYXRoOgogICAgICAgIHN5cy5wYXRoLmluc2VydCgwLCB3b3JrZGlyKQoKICAgIGlmIGFyZ3MubGlzdGZpbGU6CiAgICAgICAgaW1wb3J0IGxvY2FsZQogICAgICAgIGFyY2hpdmVzID0gW10KICAgICAgICBlbmNzID0gWyd1dGYtOCddCiAgICAgICAgcHJlZiA9IGxvY2FsZS5nZXRwcmVmZXJyZWRlbmNvZGluZyhGYWxzZSkKICAgICAgICBpZiBwcmVmIGFuZCBwcmVmLmxvd2VyKCkgbm90IGluICgndXRmLTgnLCAndXRmOCcpOgogICAgICAgICAgICBlbmNzLmFwcGVuZChwcmVmKQogICAgICAgIGlmIHN5cy5wbGF0Zm9ybSA9PSAnd2luMzInOgogICAgICAgICAgICBlbmNzLmFwcGVuZCgnbWJjcycpCiAgICAgICAgZW5jcy5hcHBlbmQoJ2xhdGluLTEnKQogICAgICAgIHdpdGggb3BlbihhcmdzLmxpc3RmaWxlLCAncmInKSBhcyBsZjoKICAgICAgICAgICAgZm9yIHJhd19saW5lIGluIGxmOgogICAgICAgICAgICAgICAgbGluZSA9IE5vbmUKICAgICAgICAgICAgICAgIGZvciBlbmMgaW4gZW5jczoKICAgICAgICAgICAgICAgICAgICB0cnk6CiAgICAgICAgICAgICAgICAgICAgICAgIGxpbmUgPSByYXdfbGluZS5kZWNvZGUoZW5jKQogICAgICAgICAgICAgICAgICAgICAgICBicmVhawogICAgICAgICAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgICAgICAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgICAgICAgICBpZiBsaW5lIGlzIE5vbmU6CiAgICAgICAgICAgICAgICAgICAgbGluZSA9IHJhd19saW5lLmRlY29kZSgndXRmLTgnLCAncmVwbGFjZScpCiAgICAgICAgICAgICAgICBwID0gbGluZS5zdHJpcCgpCiAgICAgICAgICAgICAgICBpZiBwIGFuZCBvcy5wYXRoLmlzZmlsZShwKToKICAgICAgICAgICAgICAgICAgICBhcmNoaXZlcy5hcHBlbmQob3MucGF0aC5hYnNwYXRoKHApKQogICAgZWxpZiBhcmdzLm1hbmlmZXN0OgogICAgICAgIHdpdGggY29kZWNzLm9wZW4oYXJncy5tYW5pZmVzdCwgJ3InLCBlbmNvZGluZz0ndXRmLTgnKSBhcyBtZjoKICAgICAgICAgICAgYXJjaGl2ZXMgPSBqc29uLmxvYWQobWYpWydhcmNoaXZlcyddCiAgICBlbHNlOgogICAgICAgIGlmIGFyZ3MuZXh0czoKICAgICAgICAgICAgZXh0cyA9IFtfY2xlYW5fZXh0KHgpIGZvciB4IGluIGFyZ3MuZXh0cy5yZXBsYWNlKCcsJywgJyAnKS5zcGxpdCgpIGlmIF9jbGVhbl9leHQoeCldCiAgICAgICAgZWxzZToKICAgICAgICAgICAgZXh0cyA9IGRldGVjdF9leHRlbnNpb25zKHdvcmtkaXIpCiAgICAgICAgYXJjaGl2ZXMgPSBkaXNjb3Zlcl9hcmNoaXZlcyhnYW1lX2RpciBpZiBvcy5wYXRoLmlzZGlyKGdhbWVfZGlyKSBlbHNlIHdvcmtkaXIsIGV4dHMpCgogICAgaWYgbm90IGFyY2hpdmVzOgogICAgICAgIHByaW50KCdbICVzU0tJUCVzIF0gTm8gbWF0Y2hpbmcgYXJjaGl2ZXMgZm91bmQuJyAlIChDWUEsIFJFUykpCiAgICAgICAgcmV0dXJuCgogICAgdHJ5OgogICAgICAgIG5jcHUgPSBjcHVfY291bnQoKQogICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICBuY3B1ID0gNAogICAgdHJ5OgogICAgICAgIGFyZ190aHJlYWRzID0gaW50KGFyZ3MudGhyZWFkcyBvciAwKQogICAgZXhjZXB0IChUeXBlRXJyb3IsIFZhbHVlRXJyb3IpOgogICAgICAgIGFyZ190aHJlYWRzID0gMAogICAgdHJ5OgogICAgICAgIGVudl90aHJlYWRzID0gaW50KG9zLmVudmlyb24uZ2V0KCdVTlJFTl9FWFRSQUNUX1RIUkVBRFMnLCAnMCcpIG9yIDApCiAgICBleGNl"
    <nul set /p="cHQgKFR5cGVFcnJvciwgVmFsdWVFcnJvcik6CiAgICAgICAgZW52X3RocmVhZHMgPSAwCiAgICB0aHJlYWRzID0gYXJnX3RocmVhZHMgaWYgYXJnX3RocmVhZHMgPiAwIGVsc2UgZW52X3RocmVhZHMKICAgIGlmIHRocmVhZHMgPD0gMDoKICAgICAgICB0aHJlYWRzID0gbWF4KDEsIG1pbihuY3B1LCA0KSkKICAgIHRocmVhZHMgPSBtYXgoMSwgbWluKHRocmVhZHMsIDMyKSkKCiAgICBzZWVuX2RpcnMgPSBzZXQoKQogICAgZGlyX2xvY2sgPSB0aHJlYWRpbmcuTG9jaygpCiAgICBleHRyYWN0ZWRfcGF0aHMgPSBzZXQoKQogICAgYW55X2lsID0gRmFsc2UKICAgIHRvdGFsX2ZpbGVzID0gMAogICAgdG90YWxfZXJyb3JzID0gMAogICAgdF9hbGwgPSB0aW1lLnRpbWUoKQoKICAgIGxvZ2YgPSBOb25lCiAgICBpZiBhcmdzLmxvZ2ZpbGU6CiAgICAgICAgdHJ5OgogICAgICAgICAgICBsb2dmID0gY29kZWNzLm9wZW4oYXJncy5sb2dmaWxlLCAnYScsIGVuY29kaW5nPSd1dGYtOCcpCiAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICAgICAgbG9nZiA9IE5vbmUKCiAgICB0cnk6CiAgICAgICAgZm9yIGlkeCwgYXJjaCBpbiBlbnVtZXJhdGUoYXJjaGl2ZXMsIDEpOgogICAgICAgICAgICByZWxfYXJjaCA9IG9zLnBhdGgucmVscGF0aChhcmNoLCBnYW1lX2RpcikgaWYgYXJjaC5zdGFydHN3aXRoKGdhbWVfZGlyKSBlbHNlIG9zLnBhdGguYmFzZW5hbWUoYXJjaCkKICAgICAgICAgICAgc2l6ZV9tYiA9IG9zLnBhdGguZ2V0c2l6ZShhcmNoKSAvICgxMDI0LjAgKiAxMDI0LjApCiAgICAgICAgICAgIHN5cy5zdGRvdXQud3JpdGUoJ1sgICAgICBdIFslZC8lZF0gJXMgKCUuMmYgTUIpLi4uJyAlIChpZHgsIGxlbihhcmNoaXZlcyksIHJlbF9hcmNoLCBzaXplX21iKSkKICAgICAgICAgICAgc3lzLnN0ZG91dC5mbHVzaCgpCiAgICAgICAgICAgIHRyeToKICAgICAgICAgICAgICAgIHdyaXR0ZW4sIHNraXBwZWQsIGlsX2hpdHMsIGVycl9jbnQsIGVsYXBzZWQgPSBleHRyYWN0X3NpbmdsZV9hcmNoaXZlKAogICAgICAgICAgICAgICAgICAgIGFyY2gsIG91dGRpciwgYXJncy5tb2RlLCB0aHJlYWRzLCBzZWVuX2RpcnMsIGRpcl9sb2NrLCBleHRyYWN0ZWRfcGF0aHMsIGxvZ2YKICAgICAgICAgICAgICAgICkKICAgICAgICAgICAgICAgIHRvdGFsX2ZpbGVzICs9IHdyaXR0ZW4KICAgICAgICAgICAgICAgIHRvdGFsX2Vycm9ycyArPSBlcnJfY250CiAgICAgICAgICAgICAgICBpZiBpbF9oaXRzID4gMDoKICAgICAgICAgICAgICAgICAgICBhbnlfaWwgPSBUcnVlCgogICAgICAgICAgICAgICAgc3RhdHVzX3RhZyA9ICgnICAlc09LJXMgICcgJSAoR1JFLCBSRVMpKSBpZiBlcnJfY250ID09IDAgZWxzZSAoJyAlc1dBUk4lcyAnICUgKFlFTCwgUkVTKSkKICAgICAgICAgICAgICAgIHN5cy5zdGRvdXQud3JpdGUoJ1xyWyVzXSBbJWQvJWRdICVzIC0+ICVkIGZpbGVzICglLjJmcylcbicgJSAoCiAgICAgICAgICAgICAgICAgICAgc3RhdHVzX3RhZywgaWR4LCBsZW4oYXJjaGl2ZXMpLCByZWxfYXJjaCwgd3JpdHRlbiwgZWxhcHNlZCkpCiAgICAgICAgICAgICAgICBzeXMuc3Rkb3V0LmZsdXNoKCkKCiAgICAgICAgICAgICAgICBpZiBsb2dmOgogICAgICAgICAgICAgICAgICAgIGxvZ2Yud3JpdGUoJ1tPS10gJXM6ICVkIGZpbGVzIGluICUuMmZzIChza2lwcGVkPSVkLCBlcnJvcnM9JWQsIGlsPSVkKVxuJyAlICgKICAgICAgICAgICAgICAgICAgICAgICAgYXJjaCwgd3JpdHRlbiwgZWxhcHNlZCwgc2tpcHBlZCwgZXJyX2NudCwgaWxfaGl0cykpCgogICAgICAgICAgICAgICAgaWYgZXJyX2NudCA9PSAwOgogICAgICAgICAgICAgICAgICAgIGlmIGFyZ3MucG9zdCA9PSAnZGVsZXRlJzoKICAgICAgICAgICAgICAgICAgICAgICAgb3MucmVtb3ZlKGFyY2gpCiAgICAgICAgICAgICAgICAgICAgICAgIGlmIGxvZ2Y6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICBsb2dmLndyaXRlKCcgIERlbGV0ZWQgYXJjaGl2ZTogJXNcbicgJSBhcmNoKQogICAgICAgICAgICAgICAgICAgIGVsaWYgYXJncy5wb3N0ID09ICdiYWNrdXAnOgogICAgICAgICAgICAgICAgICAgICAgICBvcmcgPSBhcmNoICsgJy5vcmcnCiAgICAgICAgICAgICAgICAgICAgICAgIGlmIG5vdCBvcy5wYXRoLmV4aXN0cyhvcmcpOgogICAgICAgICAgICAgICAgICAgICAgICAgICAgb3MucmVuYW1lKGFyY2gsIG9yZykKICAgICAgICAgICAgICAgICAgICAgICAgICAgIGlmIGxvZ2Y6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgbG9nZi53cml0ZSgnICBSZW5hbWVkIGFyY2hpdmUgdG86ICVzXG4nICUgb3JnKQogICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6CiAgICAgICAgICAgICAgICB0b3RhbF9lcnJvcnMgKz0gMQogICAgICAgICAgICAgICAgc3lzLnN0ZG91dC53cml0ZSgnXHJbICAlc05PSyVzIF0gWyVkLyVkXSAlcyAoJXMpXG4nICUgKFJFRCwgUkVTLCBpZHgsIGxlbihhcmNoaXZlcyksIHJlbF9hcmNoLCBlKSkKICAgICAgICAgICAgICAgIHN5cy5zdGRvdXQuZmx1c2goKQogICAgICAgICAgICAgICAgaWYgbG9nZjoKICAgICAgICAgICAgICAgICAgICBsb2dmLndyaXRlKCdbTk9LXSAlczogJXNcbicgJSAoYXJjaCwgZSkpCgogICAgICAgIGlmIGFyZ3MubW9kZSA9PSAnYWx0JyBvciBhbnlfaWw6CiAgICAgICAgICAgIGxvb3NlX2RlYyA9IGRlY3J5cHRfbG9vc2VfZmlsZXNfb25jZShvdXRkaXIsIGV4dHJhY3RlZF9wYXRocywgbG9nZikKICAgICAgICAgICAgaWYgbG9vc2VfZGVjIGFuZCBsb2dmOgogICAgICAgICAgICAgICAgbG9nZi53cml0ZSgnRGVjcnlwdGVkICVkIGxvb3NlIElMLWVuY3J5cHRlZCBmaWxlKHMpLlxuJyAlIGxvb3NlX2RlYykKCiAgICAgICAgdG90YWxfZWxhcHNlZCA9IHRpbWUudGltZSgpIC0gdF9hbGwKICAgICAgICBwcmludCgnXG5bICVzSU5GTyVzIF0gRXh0cmFjdGVkICVkIGZpbGUocykgZnJvbSAlZCBhcmNoaXZlKHMpIGluICUuMmZzICglZCB0aHJlYWRzKS4nICUgKAogICAgICAgICAgICBDWUEsIFJFUywgdG90YWxfZmlsZXMsIGxlbihhcmNoaXZlcyksIHRvdGFsX2VsYXBzZWQsIHRocmVhZHMpKQogICAgZmluYWxseToKICAgICAgICBpZiBsb2dmOgogICAgICAgICAgICBsb2dmLmNsb3NlKCkKCiAgICBpZiB0b3RhbF9lcnJvcnMgPiAwOgogICAgICAgIHN5cy5leGl0KDEpCgoKaWYgX19uYW1lX18gPT0gJ19fbWFpbl9fJzoKICAgIG1haW4oKQo="
)

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!extm9.%LNG%!..."
set "UNREN_A2=!unren_rpa!"
call :pwsh_exp
if not exist "!unren_rpa!" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!FCREATE.%LNG%! !YEL!!unren_rpa!!RES!"
    set "UNREN_A3="
    call :elog
    goto :rpa_cleanup
) else (
    set "UNREN_A1=!OK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)

:: Detect RPA extensions via unified engine
echo("!PYTHONGAME!" !PYNOASSERT! -c "!UNREN_PYBOOT!" "!unren_rpa!" --detect-ext "!WORKDIR_ARG!" --manifest "!rpa_manifest!" --listfile "!rpa_pathsfile!" >> "!UNRENLOG!"
"!PYTHONGAME!" !PYNOASSERT! -c "!UNREN_PYBOOT!" "!unren_rpa!" --detect-ext "!WORKDIR_ARG!" --manifest "!rpa_manifest!" --listfile "!rpa_pathsfile!" > "!UNREN_TMP!\extlist.tmp" 2>>"!UNRENLOG!"
set "EXTLINE="
set /p "EXTLINE="<"!UNREN_TMP!\extlist.tmp"
del /f /q "!UNREN_TMP!\extlist.tmp" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"

if defined EXTLINE (
    set "rpaExt=!EXTLINE!"
) else (
    set "rpaExt=rpa"
)

echo.
set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!extm8.%LNG%!..."
call :elog
set "file_found="
set "found_ext_list="
if defined EXTLINE if exist "!rpa_manifest!" if exist "!rpa_pathsfile!" (
    set "file_found=1"
    set "found_ext_list=!EXTLINE!"
)

if not defined file_found (
    set "UNREN_A1=!SKIP!"
    set "UNREN_A2=!YEL!!extm11.%LNG%!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    goto :rpa_cleanup
)
if /I not "!found_ext_list!" == "rpa" (
    set "UNREN_A1=!OK!"
    set "UNREN_A2=!extm10.%LNG%! !YEL!!found_ext_list!!RES!"
    set "UNREN_A3="
    call :elog
) else (
    set "UNREN_A1=!OK!"
    set "UNREN_A2=!extm23.%LNG%! !YEL!!found_ext_list!!RES!"
    set "UNREN_A3="
    call :elog
)
set "rpaExt=!found_ext_list!"

:found_ext
if !NOBACKUP! EQU 0 (
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "extans="
    set "UNREN_A1=!extm1.%LNG%!"
    set "UNREN_A2=OSJYN"
    set "UNREN_A3=N"
    set "UNREN_A4=!CTIME!"
    set "UNREN_A5=-rawMsg"
    call :choiceEx
    if not defined UNREN_CHOICE_OK exit /b 1
    if errorlevel 5 (
        set "extans=n"
    ) else if errorlevel 4 (
        set "extans=y"
    ) else if errorlevel 3 (
        set "extans=y"
    ) else if errorlevel 2 (
        set "extans=y"
    ) else if errorlevel 1 (
        set "extans=y"
    )
) else if !NOBACKUP! EQU 1 (
    set "extans=y"
)
set "extans=!extans: =!"
set "delrpa="
set "POSTACTION=backup"
if /i "!extans!" == "n" (
    set "delrpa=n"
    set "UNREN_A1=    !YEL!!extm2.%LNG%!!RES!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    if !NOBACKUP! EQU 0 (
        set "POSTACTION=backup"
    ) else (
        set "POSTACTION=keep"
    )
) else (
    set "delrpa=y"
    set "POSTACTION=delete"
    set "UNREN_A1=    !YEL!!extm3.%LNG%!!RES!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)

:: Ask if we want to extract all RPA or select
if !PROCESSALL! EQU 0 (
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "extans="
    set "def=A"
    if /i "!LNG!" == "fr" set "def=T"
    if /i "!LNG!" == "es" set "def=T"
    if /i "!LNG!" == "it" set "def=T"
    set "UNREN_A1=!extm4.%LNG%! "
    set "UNREN_A2=ATS"
    set "UNREN_A3=!def!"
    set "UNREN_A4=!CTIME!"
    set "UNREN_A5=-rawMsg"
    call :choiceEx
    if not defined UNREN_CHOICE_OK exit /b 1
    if errorlevel 3 (
        set "extans=s"
    ) else if errorlevel 2 (
        set "extans=a"
    ) else if errorlevel 1 (
        set "extans=a"
    )
) else if !PROCESSALL! EQU 1 (
    set "extans=a"
)
set "extans=!extans: =!"
if /i "!extans!" == "s" (
    set "extract_all_rpa=n"
    set "UNREN_A1=    !YEL!!extm5.%LNG%!!RES!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
) else (
    set "extract_all_rpa=y"
    set "UNREN_A1=    !YEL!!extm6.%LNG%!!RES!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)

set "RPAMODE=auto"
if "!OPTION!" == "3" set "RPAMODE=loader"
if "!OPTION!" == "7" set "RPAMODE=alt"

cd /d "!WORKDIR!"

if "!extract_all_rpa!" == "n" (
    call :unren_select_archives
    if !selected_count! EQU 0 (
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        goto :rpa_cleanup
    )
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    echo("!PYTHONGAME!" !PYNOASSERT! -c "!UNREN_PYBOOT!" "!unren_rpa!" --extract --workdir "!WORKDIR_ARG!" --outdir "!EXTRACTDIR!" --mode !RPAMODE! --post !POSTACTION! --listfile "!rpa_listfile!" --logfile "!UNRENLOG!" >> "!UNRENLOG!"
    "!PYTHONGAME!" !PYNOASSERT! -c "!UNREN_PYBOOT!" "!unren_rpa!" --extract --workdir "!WORKDIR_ARG!" --outdir "!EXTRACTDIR!" --mode !RPAMODE! --post !POSTACTION! --listfile "!rpa_listfile!" --logfile "!UNRENLOG!"
    if !errorlevel! NEQ 0 (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!YEL!!LOGCHK.%LNG%!!RES!"
        set "UNREN_A3="
        call :elog
    )
) else (
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    echo("!PYTHONGAME!" !PYNOASSERT! -c "!UNREN_PYBOOT!" "!unren_rpa!" --extract --workdir "!WORKDIR_ARG!" --outdir "!EXTRACTDIR!" --mode !RPAMODE! --post !POSTACTION! --manifest "!rpa_manifest!" --logfile "!UNRENLOG!" >> "!UNRENLOG!"
    "!PYTHONGAME!" !PYNOASSERT! -c "!UNREN_PYBOOT!" "!unren_rpa!" --extract --workdir "!WORKDIR_ARG!" --outdir "!EXTRACTDIR!" --mode !RPAMODE! --post !POSTACTION! --manifest "!rpa_manifest!" --logfile "!UNRENLOG!"
    if !errorlevel! NEQ 0 (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!YEL!!LOGCHK.%LNG%!!RES!"
        set "UNREN_A3="
        call :elog
    )
)

:: Clean up
:rpa_cleanup
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!CLEANUP.%LNG%!..."
call :elog

set "error=0"
if not "!unren_rpa!" == "" if exist "!unren_rpa!" (
    echo(del /f /q "!unren_rpa!" >> "!UNRENLOG!"
    del /f /q "!unren_rpa!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set /a error=!error!+!errorlevel!
)
if not "!rpa_listfile!" == "" if exist "!rpa_listfile!" (
    del /f /q "!rpa_listfile!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set /a error=!error!+!errorlevel!
)
if exist "!rpa_manifest!" del /f /q "!rpa_manifest!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if exist "!rpa_pathsfile!" del /f /q "!rpa_pathsfile!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if exist "!WORKDIR!\__pycache__" (
    echo(rmdir /q /s "!WORKDIR!\__pycache__" >> "!UNRENLOG!"
    rmdir /q /s "!WORKDIR!\__pycache__" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set /a error=!error!+!errorlevel!
)

if !error! NEQ 0 (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!LOGCHK.%LNG%!"
    set "UNREN_A3="
    call :elog
) else (
    set "UNREN_A1=!OK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)

if "!OPTION!" == "5" call :decompile
if "!OPTION!" == "6" call :decompile
goto :eof

:: Decrypt all RPYC files with the WOS SHIELD
:wos_decrypt_all
set "wosmsg0.en=Creating WOS decrypt script"
set "wosmsg0.fr=Création du script de décryptage WOS"
set "wosmsg0.es=Creando el script de descifrado WOS"
set "wosmsg0.it=Creazione dello script di decriptazione WOS"
set "wosmsg0.de=Erstellung des WOS-Entschlussescripts"
set "wosmsg0.ru=Создание скрипта дешифрования WOS"
set "wosmsg0.zh=创建 WOS 解密脚本"

set "wosmsg1.en=Running wos_decrypt_all.py to decrypt RPYC files with WOS SHIELD."
set "wosmsg1.fr=Exécution de wos_decrypt_all.py pour décrypter les fichiers RPYC avec WOS SHIELD."
set "wosmsg1.es=Ejecutando wos_decrypt_all.py para descriptar los archivos RPYC con WOS SHIELD."
set "wosmsg1.it=Esecuzione di wos_decrypt_all.py per decriptare i file RPYC con WOS SHIELD."
set "wosmsg1.de=Ausführen von wos_decrypt_all.py zum Entschlüsseln von RPYC-Dateien mit WOS SHIELD."
set "wosmsg1.ru=Запуск wos_decrypt_all.py для дешифрования файлов RPYC с WOS SHIELD."
set "wosmsg1.zh=运行 wos_decrypt_all.py 以使用 WOS SHIELD 解密 RPYC 文件。"

set "wos_decrypt_all=!UNREN_TMP!\wos_decrypt_all.py"
>"!wos_decrypt_all!.b64" (
    <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uCiMgLSotIGNvZGluZzogdXRmLTggLSotCgojIEhpZ2gtc3BlZWQgcGFyYWxsZWwgd29zX2RlY3J5cHRfYWxsLnB5Cgpmcm9tIF9fZnV0dXJlX18gaW1wb3J0IHByaW50X2Z1bmN0aW9uCmltcG9ydCBvcwppbXBvcnQgaGFzaGxpYgppbXBvcnQgc3RydWN0CmltcG9ydCBzeXMKaW1wb3J0IHRyYWNlYmFjawppbXBvcnQgdGhyZWFkaW5nCmltcG9ydCBiaW5hc2NpaQppbXBvcnQgdGVtcGZpbGUKaW1wb3J0IGNvZGVjcwoKdHJ5OgogICAgZnJvbSBjb25jdXJyZW50LmZ1dHVyZXMgaW1wb3J0IFRocmVhZFBvb2xFeGVjdXRvciwgYXNfY29tcGxldGVkCiAgICBIQVNfRVhFQ1VUT1IgPSBUcnVlCmV4Y2VwdCBJbXBvcnRFcnJvcjoKICAgIEhBU19FWEVDVVRPUiA9IEZhbHNlCgpQWTMgPSBzeXMudmVyc2lvbl9pbmZvWzBdID49IDMKX1RFWFQgPSBzdHIgaWYgUFkzIGVsc2UgdW5pY29kZQoKZGVmIF9mc190ZXh0KHBhdGgpOgogICAgaWYgaXNpbnN0YW5jZShwYXRoLCBfVEVYVCk6CiAgICAgICAgcmV0dXJuIHBhdGgKICAgIHJldHVybiBwYXRoLmRlY29kZShzeXMuZ2V0ZmlsZXN5c3RlbWVuY29kaW5nKCkgb3IgJ21iY3MnKQoKCl9jd2QgPSBvcy5nZXRjd2QoKSBpZiBQWTMgZWxzZSBvcy5nZXRjd2R1KCkKX2hlcmUgPSBvcy5wYXRoLmRpcm5hbWUob3MucGF0aC5hYnNwYXRoKF9mc190ZXh0KF9fZmlsZV9fKSkpCmlmIG5vdCBQWTM6CiAgICBzeXMuc3Rkb3V0ID0gY29kZWNzLmdldHdyaXRlcihzeXMuc3Rkb3V0LmVuY29kaW5nIG9yICd1dGYtOCcpKHN5cy5zdGRvdXQsICdyZXBsYWNlJykKICAgIHN5cy5zdGRlcnIgPSBjb2RlY3MuZ2V0d3JpdGVyKHN5cy5zdGRlcnIuZW5jb2Rpbmcgb3IgJ3V0Zi04Jykoc3lzLnN0ZGVyciwgJ3JlcGxhY2UnKQpmb3IgX3AgaW4gKG9zLnBhdGguam9pbihfY3dkLCBfVEVYVCgicmVucHkiKSksIF9jd2QsIG9zLnBhdGguam9pbihfaGVyZSwgX1RFWFQoInJlbnB5IikpLCBfaGVyZSk6CiAgICBpZiBfcCBhbmQgX3Agbm90IGluIHN5cy5wYXRoOgogICAgICAgIHN5cy5wYXRoLmluc2VydCgwLCBfcCkKCmZyb20gcmVucHkud29zX3JweWNfbG9hZGVyIGltcG9ydCBNQUdJQ19SUFlDLCBTRUNSRVRfS0VZCgpSUFlDX0tFWSA9IGhhc2hsaWIuc2hhMjU2KFNFQ1JFVF9LRVkgKyBiIl9ycHljIikuZGlnZXN0KCkKSU5QVVRfRElSID0gX1RFWFQoImdhbWUiKQpHQU1FX0RJUiA9IG9zLnBhdGguam9pbihfY3dkLCBJTlBVVF9ESVIpCklOUFVUX0RJUiA9IEdBTUVfRElSCkRSWV9SVU4gPSBGYWxzZQpOT0JBQ0tVUCA9ICItLW5vYmFja3VwIiBpbiBzeXMuYXJndlsxOl0KCgpkZWYgX2VuYWJsZV92dF93aW5kb3dzKCk6CiAgICB0cnk6CiAgICAgICAgaW1wb3J0IGN0eXBlcwogICAgICAgIGtlcm5lbCA9IGN0eXBlcy53aW5kbGwua2VybmVsMzIKICAgICAgICBoYW5kbGUgPSBrZXJuZWwuR2V0U3RkSGFuZGxlKC0xMSkKICAgICAgICBtb2RlID0gY3R5cGVzLmNfdWxvbmcoMCkKICAgICAgICBrZXJuZWwuR2V0Q29uc29sZU1vZGUoaGFuZGxlLCBjdHlwZXMuYnlyZWYobW9kZSkpCiAgICAgICAga2VybmVsLlNldENvbnNvbGVNb2RlKGhhbmRsZSwgbW9kZS52YWx1ZSB8IDB4MDAwNCkKICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgcGFzcwoKCl9lbmFibGVfdnRfd2luZG93cygpCgpVU0VfQ09MT1JTID0gVHJ1ZQpDWUEgPSAiXDAzM1s5Nm0iIGlmIFVTRV9DT0xPUlMgZWxzZSAiIgpHUkUgPSAiXDAzM1s5Mm0iIGlmIFVTRV9DT0xPUlMgZWxzZSAiIgpSRUQgPSAiXDAzM1s5MW0iIGlmIFVTRV9DT0xPUlMgZWxzZSAiIgpZRUwgPSAiXDAzM1s5M20iIGlmIFVTRV9DT0xPUlMgZWxzZSAiIgpSRVMgPSAiXDAzM1swbSIgaWYgVVNFX0NPTE9SUyBlbHNlICIiCgoKZGVmIF93b3NfZGVyaXZlX2tleV9zdHJlYW0oa2V5X21hdGVyaWFsLCBsZW5ndGgpOgogICAgYmxvY2tzID0gKGxlbmd0aCArIDMxKSAvLyAzMgogICAgc2hhID0gaGFzaGxpYi5zaGEyNTYKICAgIHBhY2sgPSBzdHJ1Y3QucGFjawogICAgX3JuZyA9IHJhbmdlIGlmIFBZMyBlbHNlIHhyYW5nZQogICAgY2h1bmtzID0gW3NoYShrZXlfbWF0ZXJpYWwgKyBwYWNrKCI8SSIsIGMpKS5kaWdlc3QoKSBmb3IgYyBpbiBfcm5nKGJsb2NrcyldCiAgICByZXR1cm4gYiIiLmpvaW4oY2h1bmtzKVs6bGVuZ3RoXQoKCmlmIFBZMzoKICAgIGRlZiBfeG9yX2J5dGVzKGRhdGEsIGtleV9zdHJlYW0pOgogICAgICAgIG4gPSBsZW4oZGF0YSkKICAgICAgICBpZiBuID09IDA6CiAgICAgICAgICAgIHJldHVybiBiIiIKICAgICAgICByZXR1cm4gKGludC5mcm9tX2J5dGVzKGRhdGEsICJsaXR0bGUiKSBeIGludC5mcm9tX2J5dGVzKGtleV9zdHJlYW0sICJsaXR0bGUiKSkudG9fYnl0ZXMobiwgImxpdHRsZSIpCmVsc2U6CiAgICBkZWYgX3hvcl9ieXRlcyhkYXRhLCBrZXlfc3RyZWFtKToKICAgICAgICBuID0gbGVuKGRhdGEpCiAgICAgICAgaWYgbiA9PSAwOgogICAgICAgICAgICByZXR1cm4gYiIiCiAgICAgICAgdmFsID0gaW50KGJpbmFzY2lpLmhleGxpZnkoZGF0YSksIDE2KSBeIGludChiaW5hc2NpaS5oZXhsaWZ5KGtleV9zdHJlYW0pLCAxNikKICAgICAgICByZXR1cm4gYmluYXNjaWkudW5oZXhsaWZ5KCIlMCp4IiAlICgyICogbiwgdmFsKSkKCgpkZWYgX3dvc194b3JfY3J5cHQoZGF0YSwga2V5X21hdGVyaWFsKToKICAgIGtleV9zdHJlYW0gPSBfd29zX2Rlcml2ZV9rZXlfc3RyZWFtKGtleV9tYXRlcmlhbCwgbGVuKGRhdGEpKQogICAgcmV0dXJuIF94b3JfYnl0ZXMoZGF0YSwga2V5X3N0cmVhbSkKCgpkZWYgX3RvX3V0ZjhfYnl0ZXMocyk6CiAgICBpZiBpc2luc3RhbmNlKHMsIGJ5dGVzKToKICAgICAgICByZXR1cm4gcwogICAgcmV0dXJuIHMuZW5jb2RlKCJ1dGYtOCIpCgoKZGVmIHdvc19kZWNyeXB0X3JweWMoZmlsZXBhdGgsIG1hZ2ljX2xlbj1Ob25lKToKICAgIGlmIG1hZ2ljX2xlbiBpcyBOb25lOgogICAgICAgIG1hZ2ljX2xlbiA9IGxlbihNQUdJQ19SUFlDKQogICAgd2l0aCBvcGVuKGZpbGVwYXRoLCAicmIiKSBhcyBmOgogICAgICAgIG1hZ2ljID0gZi5yZWFkKG1hZ2ljX2xlbikKICAgICAgICBpZiBtYWdpYyAhPSBNQUdJQ19SUFlDOgogICAgICAgICAgICByZXR1cm4gTm9uZQogICAgICAgIHJhd19ubGVuID0gZi5yZWFkKDIpCiAgICAgICAgaWYgbGVuKHJhd19ubGVuKSA8IDI6CiAgICAgICAgICAgIHJldHVybiBOb25lCiAgICAgICAgbm9uY2VfbGVuID0gc3RydWN0LnVucGFjaygiPEgiLCByYXdfbmxlbilbMF0KICAgICAgICBub25jZSA9IGYucmVhZChub25jZV9sZW4pCiAgICAgICAgaWYgbGVuKG5vbmNlKSA8IG5vbmNlX2xlbjoKICAgICAgICAgICAgcmV0dXJuIE5vbmUKICAgICAgICByYXdfb2xlbiA9IGYucmVhZCg0KQogICAgICAgIGlmIGxlbihyYXdfb2xlbikgPCA0OgogICAgICAgICAgICByZXR1cm4gTm9uZQogICAgICAgIG9yaWdpbmFsX2xlbiA9IHN0cnVjdC51bnBhY2soIjxJIiwgcmF3X29sZW4pWzBdCiAgICAgICAgY2hlY2tzdW0gPSBmLnJlYWQoMzIpCiAgICAgICAgaWYgbGVuKGNoZWNrc3VtKSA8IDMyOgogICAgICAgICAgICByZXR1cm4gTm9uZQogICAgICAgIGlmIG9yaWdpbmFsX2xlbiA+IDI1NiAqIDEwMjQgKiAxMDI0OgogICAgICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCdXT1MgYXNzZXQgZXhjZWVkcyAyNTYgTWlCIG1lbW9yeSBzYWZldHkgbGltaXQnKQogICAgICAgIGVuY3J5cHRlZF9kYXRhID0gZi5yZWFkKG9yaWdpbmFsX2xlbikKICAgICAgICBpZiBsZW4oZW5jcnlwdGVkX2RhdGEpIDwgb3JpZ2luYWxfbGVuOgogICAgICAgICAgICByZXR1cm4gTm9uZQoKICAgIGNhbmRpZGF0ZXMgPSBbXQogICAgdHJ5OgogICAgICAgIHJlbCA9IG9zLnBhdGgucmVscGF0aChvcy5wYXRoLmFic3BhdGgoZmlsZXBhdGgpLCBHQU1FX0RJUikucmVwbGFjZSgiXFwiLCAiLyIpCiAgICAgICAgY2FuZGlkYXRlcy5hcHBlbmQocmVsKQogICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICBwYXNzCiAgICBjYW5kaWRhdGVzLmFwcGVuZChvcy5wYXRoLmJhc2VuYW1lKGZpbGVwYXRoKSkKCiAgICBzZWVuID0gc2V0KCkKICAgIGZvciBjIGluIGNhbmRpZGF0ZXM6CiAgICAgICAgaWYgYyBpbiBzZWVuOgogICAgICAgICAgICBjb250aW51ZQogICAgICAgIHNlZW4uYWRkKGMpCiAgICAgICAgZmlsZV9rZXkgPSBoYXNobGliLnNoYTI1NihSUFlDX0tFWSArIF90b191dGY4X2J5dGVzKGMpKS5kaWdlc3QoKQogICAgICAgIGNvbWJpbmVkX2tleSA9IGZpbGVfa2V5ICsgbm9uY2UKICAgICAgICBkZWNyeXB0ZWQgPSBfd29zX3hvcl9jcnlwdChlbmNyeXB0ZWRfZGF0YVs6b3JpZ2luYWxfbGVuXSwgY29tYmluZWRfa2V5KVs6b3JpZ2luYWxfbGVuXQogICAgICAgIGlmIGhhc2hsaWIuc2hhMjU2KGRlY3J5cHRlZCkuZGlnZXN0KCkgPT0gY2hlY2tzdW06CiAgICAgICAgICAgIHJldHVybiBkZWNyeXB0ZWQKICAgIHJldHVybiBOb25lCgoKZGVmIHNhZmVfcmVuYW1lKHNyYywgZHN0KToKICAgIGlmIG5vdCBEUllfUlVOOgogICAgICAgIG9zLnJlbmFtZShzcmMsIGRzdCkKCgpkZWYgc2FmZV93cml0ZShwYXRoLCBkYXRhKToKICAgIGlmIG5vdCBEUllfUlVOOgogICAgICAgIHdpdGggb3BlbihwYXRoLCAid2IiKSBhcyBmOgogICAgICAgICAgICBmLndyaXRlKGRhdGEpCgoKZGVmIF9jb25maW5lZChwYXRoKToKICAgIHJvb3QgPSBvcy5wYXRoLm5vcm1jYXNlKG9zLnBhdGgucmVhbHBhdGgoR0FNRV9ESVIpKQogICAgcmVhbCA9IG9zLnBhdGgubm9ybWNhc2Uob3MucGF0aC5yZWFscGF0aChwYXRoKSkKICAgIGlmIG5vdCByZWFsLnN0YXJ0c3dpdGgocm9vdCArIG9zLnNlcCk6CiAgICAgICAgcmV0dXJuIEZhbHNlCiAgICBjdXIgPSBvcy5wYXRoLmFic3BhdGgocGF0aCkKICAgIHdoaWxlIG9zLnBhdGgubm9ybWNhc2UoY3VyKSAhPSByb290OgogICAgICAgIGlmIG9zLnBhdGguaXNsaW5rKGN1cik6CiAgICAgICAgICAgIHJldHVybiBGYWxzZQogICAgICAgIHBhcmVudCA9IG9zLnBhdGguZGlybmFtZShjdXIpCiAgICAgICAgaWYgcGFyZW50ID09IGN1cjoKICAgICAgICAgICAgcmV0dXJuIEZhbHNlCiAgICAgICAgY3VyID0gcGFyZW50CiAgICByZXR1cm4gVHJ1ZQoKCmRlZiBwcm9jZXNzX29uZShwYXRoKToKICAgIHBhdGggPSBfZnNfdGV4dChwYXRoKQogICAgcmVsX25hbWUgPSBvcy5wYXRoLnJlbHBhdGgocGF0aCwgSU5QVVRfRElSKQogICAgaWYgbm90IF9jb25maW5lZChwYXRoKToKICAgICAgICByZXR1cm4gKCdub2snLCByZWxfbmFtZSwgJ0Jsb2NrZWQgdW5zYWZlIFdPUyBwYXRoJykKICAgIHRyeToKICAgICAgICB3aXRoIG9wZW4ocGF0aCwgInJiIikgYXMgZjoKICAgICAgICAgICAgbWFnaWMgPSBmLnJlYWQobGVuKE1BR0lDX1JQWUMpKQogICAgICAgIGlmIG1hZ2ljICE9IE1BR0lDX1JQWUM6CiAgICAgICAgICAgIHJldHVybiAoInNraXAiLCByZWxfbmFtZSwgTm9uZSkKICAgIGV4Y2VwdCBFeGNlcHRpb24gYXMgZToKICAgICAgICByZXR1cm4gKCJub2siLCByZWxfbmFtZSwgX1RFWFQoZSkgaWYgbm90IFBZMyBlbHNlIHN0cihlKSkKCiAgICBkZWNfcGF0aCA9IE5vbmUKICAgIHRyeToKICAgICAgICBkYXRhID0gd29zX2RlY3J5cHRfcnB5YyhwYXRoLCBsZW4oTUFHSUNfUlBZQykpCiAgICAgICAgaWYgZGF0YSBpcyBOb25lOgogICAgICAgICAgICByZXR1cm4gKCJub2siLCByZWxfbmFtZSwg"
    <nul set /p="ImNoZWNrc3VtIG1pc21hdGNoIikKCiAgICAgICAgaWYgbm90IERSWV9SVU46CiAgICAgICAgICAgIGZkLCBkZWNfcGF0aCA9IHRlbXBmaWxlLm1rc3RlbXAocHJlZml4PScudW5yZW5fd29zXycsIGRpcj1vcy5wYXRoLmRpcm5hbWUocGF0aCkpCiAgICAgICAgICAgIHdpdGggb3MuZmRvcGVuKGZkLCAnd2InKSBhcyBvdXQ6CiAgICAgICAgICAgICAgICBvdXQud3JpdGUoZGF0YSkKICAgICAgICBlbHNlOgogICAgICAgICAgICBkZWNfcGF0aCA9IHBhdGggKyBfVEVYVCgnLmRlYycpCiAgICAgICAgaWYgbm90IF9jb25maW5lZChwYXRoKToKICAgICAgICAgICAgcmFpc2UgSU9FcnJvcignV09TIHBhdGggY2hhbmdlZCBkdXJpbmcgZGVjcnlwdGlvbicpCgogICAgICAgIGlmIG5vdCBOT0JBQ0tVUDoKICAgICAgICAgICAgb3JnX3BhdGggPSBwYXRoICsgX1RFWFQoIi5vcmciKQogICAgICAgICAgICBpZiBvcy5wYXRoLmxleGlzdHMob3JnX3BhdGgpIGFuZCBub3QgX2NvbmZpbmVkKG9yZ19wYXRoKToKICAgICAgICAgICAgICAgIHJhaXNlIElPRXJyb3IoJ1Vuc2FmZSBXT1MgYmFja3VwIHBhdGgnKQogICAgICAgICAgICBpZiBub3Qgb3MucGF0aC5leGlzdHMob3JnX3BhdGgpOgogICAgICAgICAgICAgICAgc2FmZV9yZW5hbWUocGF0aCwgb3JnX3BhdGgpCgogICAgICAgIGlmIE5PQkFDS1VQIGFuZCBvcy5wYXRoLmV4aXN0cyhwYXRoKSBhbmQgbm90IERSWV9SVU46CiAgICAgICAgICAgIHJlcGxhY2VfcGF0aCA9IHBhdGggKyBfVEVYVCgnLnJlcGxhY2UnKQogICAgICAgICAgICBpZiBvcy5wYXRoLmxleGlzdHMocmVwbGFjZV9wYXRoKToKICAgICAgICAgICAgICAgIHJhaXNlIElPRXJyb3IoJ1JlcGxhY2VtZW50IHJlY292ZXJ5IGZpbGUgYWxyZWFkeSBleGlzdHM6ICVzJyAlIHJlcGxhY2VfcGF0aCkKICAgICAgICAgICAgc2FmZV9yZW5hbWUocGF0aCwgcmVwbGFjZV9wYXRoKQogICAgICAgICAgICB0cnk6CiAgICAgICAgICAgICAgICBzYWZlX3JlbmFtZShkZWNfcGF0aCwgcGF0aCkKICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICAgICAgICAgIGlmIG5vdCBvcy5wYXRoLmV4aXN0cyhwYXRoKToKICAgICAgICAgICAgICAgICAgICBzYWZlX3JlbmFtZShyZXBsYWNlX3BhdGgsIHBhdGgpCiAgICAgICAgICAgICAgICByYWlzZQogICAgICAgICAgICBvcy51bmxpbmsocmVwbGFjZV9wYXRoKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIGlmIG9zLnBhdGguZXhpc3RzKHBhdGgpIGFuZCBub3QgRFJZX1JVTjoKICAgICAgICAgICAgICAgIG9zLnVubGluayhwYXRoKQogICAgICAgICAgICBzYWZlX3JlbmFtZShkZWNfcGF0aCwgcGF0aCkKICAgICAgICByZXR1cm4gKCJvayIsIHJlbF9uYW1lLCBOb25lKQogICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICByZXR1cm4gKCJub2siLCByZWxfbmFtZSwgdHJhY2ViYWNrLmZvcm1hdF9leGMoKSkKICAgIGZpbmFsbHk6CiAgICAgICAgaWYgbm90IERSWV9SVU4gYW5kIGRlY19wYXRoIGFuZCBvcy5wYXRoLmV4aXN0cyhkZWNfcGF0aCk6CiAgICAgICAgICAgIHRyeToKICAgICAgICAgICAgICAgIG9zLnVubGluayhkZWNfcGF0aCkKICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICAgICAgICAgIHBhc3MKCgpkZWYgbWFpbigpOgogICAgcGF0aHMgPSBbb3MucGF0aC5qb2luKHJvb3QsIG5hbWUpIGZvciByb290LCBfLCBuYW1lcyBpbiBvcy53YWxrKElOUFVUX0RJUikKICAgICAgICAgICAgIGZvciBuYW1lIGluIG5hbWVzIGlmIG5hbWUuZW5kc3dpdGgoIi5ycHljIikgYW5kIG9zLnBhdGguaXNmaWxlKG9zLnBhdGguam9pbihyb290LCBuYW1lKSldCiAgICBzdGF0cyA9IHsicnB5YyI6IGxlbihwYXRocyksICJvayI6IDAsICJub2siOiAwLCAic2tpcCI6IDB9CiAgICBpZiBub3QgcGF0aHM6CiAgICAgICAgcHJpbnQoIlxuUlBZQyA9ICcwJywgT0sgPSAlcycwJyVzLCBOT0sgPSAlcycwJyVzLCBTS0lQID0gJXMnMCclc1xuIiAlIChHUkUsIFJFUywgUkVELCBSRVMsIENZQSwgUkVTKSkKICAgICAgICByZXR1cm4KCiAgICBwcmludF9sb2NrID0gdGhyZWFkaW5nLkxvY2soKQoKICAgIGRlZiBfcmVwb3J0KHN0YXR1cywgcmVsX25hbWUsIGVycik6CiAgICAgICAgc3RhdHNbc3RhdHVzXSArPSAxCiAgICAgICAgd2l0aCBwcmludF9sb2NrOgogICAgICAgICAgICBpZiBzdGF0dXMgPT0gIm9rIjoKICAgICAgICAgICAgICAgIHRhZyA9ICIlcyBPSyAlcyIgJSAoR1JFLCBSRVMpCiAgICAgICAgICAgIGVsaWYgc3RhdHVzID09ICJza2lwIjoKICAgICAgICAgICAgICAgIHRhZyA9ICIlc1NLSVAlcyIgJSAoQ1lBLCBSRVMpCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICB0YWcgPSAiJXNOT0sgJXMiICUgKFJFRCwgUkVTKQogICAgICAgICAgICBwcmludCgiWyAlcyBdICVzIiAlICh0YWcsIHJlbF9uYW1lKSkKICAgICAgICAgICAgaWYgZXJyIGFuZCBzdGF0dXMgPT0gIm5vayI6CiAgICAgICAgICAgICAgICBpZiBub3QgUFkzIGFuZCBpc2luc3RhbmNlKGVyciwgYnl0ZXMpOgogICAgICAgICAgICAgICAgICAgIGVyciA9IGVyci5kZWNvZGUoInV0Zi04IiwgInJlcGxhY2UiKQogICAgICAgICAgICAgICAgc3lzLnN0ZGVyci53cml0ZShlcnIgKyAiXG4iKQoKICAgIGlmIEhBU19FWEVDVVRPUiBhbmQgbGVuKHBhdGhzKSA+IDE6CiAgICAgICAgd29ya2VycyA9IG1pbig4LCBnZXRhdHRyKG9zLCAiY3B1X2NvdW50IiwgbGFtYmRhOiA0KSgpIG9yIDQsIGxlbihwYXRocykpCiAgICAgICAgd2l0aCBUaHJlYWRQb29sRXhlY3V0b3IobWF4X3dvcmtlcnM9d29ya2VycykgYXMgZXg6CiAgICAgICAgICAgIGZ1dHVyZXMgPSBbZXguc3VibWl0KHByb2Nlc3Nfb25lLCBwKSBmb3IgcCBpbiBwYXRoc10KICAgICAgICAgICAgZm9yIGZ1dCBpbiBhc19jb21wbGV0ZWQoZnV0dXJlcyk6CiAgICAgICAgICAgICAgICBzdCwgcmVsLCBlcnIgPSBmdXQucmVzdWx0KCkKICAgICAgICAgICAgICAgIF9yZXBvcnQoc3QsIHJlbCwgZXJyKQogICAgZWxzZToKICAgICAgICBmb3IgcCBpbiBwYXRoczoKICAgICAgICAgICAgc3QsIHJlbCwgZXJyID0gcHJvY2Vzc19vbmUocCkKICAgICAgICAgICAgX3JlcG9ydChzdCwgcmVsLCBlcnIpCgogICAgcHJpbnQoIlxuUlBZQyA9ICclZCcsIE9LID0gJXMnJWQnJXMsIE5PSyA9ICVzJyVkJyVzLCBTS0lQID0gJXMnJWQnJXNcbiIgJSAoCiAgICAgICAgc3RhdHNbInJweWMiXSwgR1JFLCBzdGF0c1sib2siXSwgUkVTLCBSRUQsIHN0YXRzWyJub2siXSwgUkVTLCBDWUEsIHN0YXRzWyJza2lwIl0sIFJFUwogICAgKSkKICAgIGlmIHN0YXRzWyJub2siXSA+IDA6CiAgICAgICAgc3lzLmV4aXQoMSkKCgppZiBfX25hbWVfXyA9PSAiX19tYWluX18iOgogICAgbWFpbigpCg=="
)

set "UNREN_A1=!wosmsg0.%LNG%!"
set "UNREN_A2=!wos_decrypt_all!"
call :pwsh_exp
if not exist "!wos_decrypt_all!" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=    !FCREATE.%LNG%! !YEL!!wos_decrypt_all!!RES!. !UNACONT.%LNG%!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    pause>nul|set /p=".       !ANYKEY.%LNG%!..."

    set "UNREN_A1=3"
    call :exitn
) else (
    set "UNREN_A1=!OK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)

set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!wosmsg1.%LNG%!"
call :elog
cd /d "!WORKDIR!"
set "wos_args="
if !NOBACKUP! EQU 1 set "wos_args=--nobackup"
echo("!PYTHONGAME!" !PYNOASSERT! -c "!UNREN_PYBOOT!" "!wos_decrypt_all!" !wos_args! >> "!UNRENLOG!"
"!PYTHONGAME!" !PYNOASSERT! -c "!UNREN_PYBOOT!" "!wos_decrypt_all!" !wos_args! 2>> "!UNRENLOG!"
if !errorlevel! NEQ 0 (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!LOGCHK.%LNG%!"
    set "UNREN_A3="
    call :elog
) else (
    set "UNREN_A1=!OK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)

echo(del /f /q "!wos_decrypt_all!" >> "!UNRENLOG!"
del /f /q "!wos_decrypt_all!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
goto :eof

:decompile
set "decm1.en=Creating decompilation tool"
set "decm1.fr=Création de l'outil de décompilation"
set "decm1.es=Creando la herramienta de descompilación"
set "decm1.it=Creazione dello strumento di decompilazione"
set "decm1.de=Erstellen des Dekompilierungstools"
set "decm1.ru=Создание инструмента декомпиляции"
set "decm1.zh=正在创建反编译工具"

set "decm2.en=Check for RPYC version"
set "decm2.fr=Vérification de la version de RPYC"
set "decm2.es=Comprobación de la versión de RPYC"
set "decm2.it=Controllo della versione di RPYC"
set "decm2.de=Überprüfung der RPYC-Version"
set "decm2.ru=Проверка версии rpRPYCyc"
set "decm2.zh=正在检查 RPYC 版本"

set "decm2a.en=while you are with the version of Ren'Py"
set "decm2a.fr=alors que vous êtes avec la version de Ren'Py"
set "decm2a.es=mientras estás con la versión de Ren'Py"
set "decm2a.it=mentre sei con la versione di Ren'Py"
set "decm2a.de=während Sie mit der Version von Ren'Py sind"
set "decm2a.ru=пока вы с версией Ren'Py"
set "decm2a.zh=当你使用 Ren'Py 版本时"

set "decm2b.en=, proceeding with warnings"
set "decm2b.fr=, en continuant avec des avertissements"
set "decm2b.es=, procediendo con advertencias"
set "decm2b.it=, procedendo con avvertimenti"
set "decm2b.de=, mit Warnungen fortfahren"
set "decm2b.ru=, продолжая с предупреждениями"
set "decm2b.zh=，继续进行警告"

set "decm3.en=Overwrite RPY files after decompilation?"
set "decm3.fr=Écraser les fichiers RPY après la décompilation ?"
set "decm3.es=¿Sobrescribir archivos RPY después de la descompilación?"
set "decm3.it=Sovrascrivere i file RPY dopo la decompilazione?"
set "decm3.de=RPY-Dateien nach der Dekompilierung überschreiben?"
set "decm3.ru=Перезаписать файлы RPY после декомпиляции?"
set "decm3.zh=反编译后是否覆盖 RPY 文件？"

set "decm4.en=Existing RPY files won't be overwritten."
set "decm4.fr=Les fichiers RPY existants ne seront pas écrasés."
set "decm4.es=Los archivos RPY existentes no se sobrescribirán."
set "decm4.it=I file RPY esistenti non verranno sovrascritti."
set "decm4.de=Vorhandene RPY-Dateien werden nicht überschrieben."
set "decm4.ru=Существующие файлы RPY не будут перезаписаны."
set "decm4.zh=现有的 RPY 文件不会被覆盖。"

set "decm5.en=Existing RPY files will be overwritten after decompilation."
set "decm5.fr=Les fichiers RPY existants seront écrasés après la décompilation."
set "decm5.es=Los archivos RPY existentes se sobrescribirán después de la descompilación."
set "decm5.it=I file RPY esistenti verranno sovrascritti dopo la decompilazione."
set "decm5.de=Vorhandene RPY-Dateien werden nach der Dekompilierung überschrieben."
set "decm5.ru=Существующие файлы RPY будут перезаписаны после декомпиляции."
set "decm5.zh=反编译后将覆盖现有的 RPY 文件。"

set "decm6.en=Extracting decomp.cab"
set "decm6.fr=Extraction de decomp.cab"
set "decm6.es=Extrayendo decomp.cab"
set "decm6.it=Estrazione di decomp.cab"
set "decm6.de=Extrahieren von decomp.cab"
set "decm6.ru=Извлечение decomp.cab"
set "decm6.zh=正在提取 decomp.cab"

set "decm7.en=Unable to find:"
set "decm7.fr=Impossible de trouver :"
set "decm7.es=No se puede encontrar:"
set "decm7.it=Impossibile trovare:"
set "decm7.de=Nicht gefunden:"
set "decm7.ru=Не удалось найти:"
set "decm7.zh=找不到："

set "decm8.en=Searching for RPYC files in the game directory"
set "decm8.fr=Recherche de fichiers RPYC dans le répertoire du jeu"
set "decm8.es=Buscando archivos RPYC en el directorio del juego"
set "decm8.it=Cercando file RPYC nella directory di gioco"
set "decm8.de=Suche nach RPYC-Dateien im Spieledirectory"
set "decm8.ru=Поиск файлов RPYC в каталоге игры"
set "decm8.zh=在游戏目录中搜索 RPYC 文件"

set "decm9.en=Decompiling file:"
set "decm9.fr=Décompilation du fichier :"
set "decm9.es=Descompilando archivo:"
set "decm9.it=Decompilazione del file:"
set "decm9.de=Dekompilierung der Datei:"
set "decm9.ru=Декомпиляция файла:"
set "decm9.zh=正在反编译文件："

set "decm10.en=Copy from"
set "decm10.fr=Copie de"
set "decm10.es=Copiar de"
set "decm10.it=Copia da"
set "decm10.de=Kopieren von"
set "decm10.ru=Копировать из"
set "decm10.zh=从复制"

set "decm10a.en=to"
set "decm10a.fr=vers"
set "decm10a.es=a"
set "decm10a.it=a"
set "decm10a.de=nach"
set "decm10a.ru=в"
set "decm10a.zh=到"

set "decm11.en=Overwriting existing RPY file:"
set "decm11.fr=Écrasement du fichier RPY existant :"
set "decm11.es=Sobrescribiendo el archivo RPY existente:"
set "decm11.it=Sovrascrittura del file RPY esistente:"
set "decm11.de=Überschreiben der vorhandenen RPY-Datei:"
set "decm11.ru=Перезапись существующего файла RPY:"
set "decm11.zh=正在覆盖现有的 RPY 文件："

set "decm12.en=WOS SHIELD DETECTED, decrypting before decompilation."
set "decm12.fr=BOUCLIER WOS DÉTECTÉ, décryptage avant la décompilation."
set "decm12.es=ESCUDO WOS DETECTADO, desencriptando antes de la decompilación."
set "decm12.it=SCUDO WOS RILEVATO, decriptazione prima della decompilazione."
set "decm12.de=WOS-SCHILD ERKANNT, Entschlüsselung vor der Dekompilierung."
set "decm12.ru=ОБНАРУЖЕН ЩИТ WOS, расшифровка перед декомпиляцией."
set "decm12.zh=检测到 WOS 盾牌，正在解密后 进行反编译。"

set "decm13.en=Decompiling all RPYC files in the game directory."
set "decm13.fr=Décompilation de tous les fichiers RPYC dans le répertoire du jeu."
set "decm13.es=Descompilando todos los archivos RPYC en el directorio del juego."
set "decm13.it=Decompilazione di tutti i file RPYC nella directory di gioco."
set "decm13.de=Dekompilierung aller RPYC-Dateien im Spieledirectory."
set "decm13.ru=Декомпиляция всех файлов RPYC в каталоге игры."
set "decm13.zh=正在反编译游戏目录中的所有 RPYC 文件。"

cd /d "!WORKDIR!"

:: Write to temporary file first, then convert. Needed due to binary file and avoid antivirus false positive.
set "decompcab=!UNREN_TMP!\decomp.cab"
set "decompilerdir=!UNREN_TMP!\decompiler"
set "unrpycpy=!UNREN_TMP!\unrpyc.py"
set "deobfuscate=!UNREN_TMP!\deobfuscate.py"
set "unren_rpyc_runner=!UNREN_TMP!\unren_rpyc_runner.py"

:: Check if game use WOS shield, if so use wos_decrypt_all before decompilation.
if exist ".\renpy\wos_rpyc_loader.py" (
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!YEL!!decm12.%LNG%!!RES!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    call :wos_decrypt_all
)

:: Create unified multi-core RPYC driver & detect RPYC bytecode version
>"!unren_rpyc_runner!.b64" (
    <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uCiMgLSotIGNvZGluZzogdXRmLTggLSotCgojIFVuaWZpZWQgSGlnaC1TcGVlZCBNdWx0aS1Db3JlIFJQWUMgRGV0ZWN0aW9uICYgRGVjb21waWxhdGlvbiBEcml2ZXIKIyBDb21wYXRpYmxlIHdpdGggUHl0aG9uIDIuNyAodW5ycHljIHYxLjMuMikgYW5kIFB5dGhvbiA+PSAzLjkgKHVucnB5YyB2Mi4wLjQpCgpmcm9tIF9fZnV0dXJlX18gaW1wb3J0IHByaW50X2Z1bmN0aW9uCmltcG9ydCBzeXMKaW1wb3J0IG9zCmltcG9ydCBzdHJ1Y3QKaW1wb3J0IHpsaWIKaW1wb3J0IHBpY2tsZXRvb2xzCmltcG9ydCBhcmdwYXJzZQppbXBvcnQgc2h1dGlsCmltcG9ydCBjb2RlY3MKaW1wb3J0IGpzb24KaW1wb3J0IHRpbWUKaW1wb3J0IHRlbXBmaWxlCmltcG9ydCBzdWJwcm9jZXNzCmltcG9ydCByZQppbXBvcnQgdHJhY2ViYWNrCgpQWTMgPSBzeXMudmVyc2lvbl9pbmZvWzBdID49IDMKX0hBU19TQ0FORElSID0gaGFzYXR0cihvcywgJ3NjYW5kaXInKQoKCmRlZiBfc2FmZV90ZXh0KHMpOgogICAgaWYgcyBpcyBOb25lOgogICAgICAgIHJldHVybiAnJyBpZiBQWTMgZWxzZSB1JycKICAgIGlmIGlzaW5zdGFuY2UocywgYnl0ZXMpOgogICAgICAgIGlmIFBZMzoKICAgICAgICAgICAgcmV0dXJuIHMuZGVjb2RlKCd1dGYtOCcsICdyZXBsYWNlJykKICAgICAgICB0cnk6CiAgICAgICAgICAgIHJldHVybiBzLmRlY29kZSgndXRmLTgnKQogICAgICAgIGV4Y2VwdCBVbmljb2RlRGVjb2RlRXJyb3I6CiAgICAgICAgICAgIHJldHVybiBzLmRlY29kZSgnbGF0aW4tMScsICdyZXBsYWNlJykKICAgIHJldHVybiBzIGlmIGlzaW5zdGFuY2Uocywgc3RyIGlmIFBZMyBlbHNlIHVuaWNvZGUpIGVsc2UgKHN0cihzKSBpZiBQWTMgZWxzZSB1bmljb2RlKHMpKQoKCmRlZiBfcHkyX2FyZyhwKToKICAgIGlmIFBZMyBvciBub3QgaXNpbnN0YW5jZShwLCB1bmljb2RlKToKICAgICAgICByZXR1cm4gcAogICAgZnNfZW5jID0gc3lzLmdldGZpbGVzeXN0ZW1lbmNvZGluZygpIG9yICdtYmNzJwogICAgdHJ5OgogICAgICAgIHJldHVybiBwLmVuY29kZShmc19lbmMpCiAgICBleGNlcHQgVW5pY29kZUVuY29kZUVycm9yOgogICAgICAgIHRyeToKICAgICAgICAgICAgcmV0dXJuIG9zLnBhdGgucmVscGF0aChwKS5lbmNvZGUoZnNfZW5jKQogICAgICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgICAgIHBhc3MKICAgICAgICBpZiBzeXMucGxhdGZvcm0gPT0gJ3dpbjMyJzoKICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgaW1wb3J0IGN0eXBlcwogICAgICAgICAgICAgICAgYnVmID0gY3R5cGVzLmNyZWF0ZV91bmljb2RlX2J1ZmZlcigzMjc2OCkKICAgICAgICAgICAgICAgIGlmIGN0eXBlcy53aW5kbGwua2VybmVsMzIuR2V0U2hvcnRQYXRoTmFtZVcocCwgYnVmLCAzMjc2OCk6CiAgICAgICAgICAgICAgICAgICAgcmV0dXJuIGJ1Zi52YWx1ZS5lbmNvZGUoZnNfZW5jKQogICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgICAgICAgICAgcGFzcwogICAgICAgIHJldHVybiBwLmVuY29kZShmc19lbmMsICdyZXBsYWNlJykKCgpkZWYgX2RlY29kZV9mc19hcmcocCk6CiAgICBpZiBQWTMgb3Igbm90IGlzaW5zdGFuY2UocCwgYnl0ZXMpOgogICAgICAgIHJldHVybiBwCiAgICBmc19lbmMgPSBzeXMuZ2V0ZmlsZXN5c3RlbWVuY29kaW5nKCkgb3IgJ21iY3MnCiAgICB0cnk6CiAgICAgICAgcmV0dXJuIHAuZGVjb2RlKGZzX2VuYykKICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgcmV0dXJuIHAuZGVjb2RlKCd1dGYtOCcsICdyZXBsYWNlJykKCgpkZWYgX2VuYWJsZV92dF93aW5kb3dzKCk6CiAgICBpZiBzeXMucGxhdGZvcm0gIT0gJ3dpbjMyJzoKICAgICAgICByZXR1cm4KICAgIHRyeToKICAgICAgICBpbXBvcnQgY3R5cGVzCiAgICAgICAgazMyID0gY3R5cGVzLndpbmRsbC5rZXJuZWwzMgogICAgICAgIGggPSBrMzIuR2V0U3RkSGFuZGxlKC0xMSkKICAgICAgICBtID0gY3R5cGVzLmNfdWxvbmcoMCkKICAgICAgICBrMzIuR2V0Q29uc29sZU1vZGUoaCwgY3R5cGVzLmJ5cmVmKG0pKQogICAgICAgIGszMi5TZXRDb25zb2xlTW9kZShoLCBtLnZhbHVlIHwgMHgwMDA0KQogICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICBwYXNzCgoKX2VuYWJsZV92dF93aW5kb3dzKCkKQ1lBID0gJ1wwMzNbOTZtJwpHUkUgPSAnXDAzM1s5Mm0nClJFRCA9ICdcMDMzWzkxbScKWUVMID0gJ1wwMzNbOTNtJwpSRVMgPSAnXDAzM1swbScKCgojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQojIEZhc3QgU2luZ2xlLVBhc3MgUlBZQyBWZXJzaW9uIERldGVjdG9yICh2NyB2cyB2OCspCiMgRXhpdCBjb2RlczogMCA9IFB5MiAvIFJlbidQeSA8PSA3LCAxID0gUHkzIC8gUmVuJ1B5ID49IDgsIDIgPSBObyBSUFlDIGZvdW5kCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tClBSRUZFUlJFRF9SUFlDID0gKCdzY3JpcHQucnB5YycsICdzY3JlZW5zLnJweWMnLCAnc2NyZWVuLnJweWMnLCAnb3B0aW9ucy5ycHljJywgJ2d1aS5ycHljJykKCgpkZWYgX2ZpbmRfc2FtcGxlX3JweWMoZ2FtZV9kaXIpOgogICAgYnlfbmFtZSA9IHt9CiAgICBmaXJzdF9hbnkgPSBOb25lCiAgICBmb3Igcm9vdCwgXywgZmlsZXMgaW4gb3Mud2FsayhnYW1lX2Rpcik6CiAgICAgICAgZm9yIGZuIGluIGZpbGVzOgogICAgICAgICAgICBsb3cgPSBmbi5sb3dlcigpCiAgICAgICAgICAgIGlmIGxvdy5lbmRzd2l0aCgnLnJweWMnKSBvciBsb3cuZW5kc3dpdGgoJy5ycHltYycpOgogICAgICAgICAgICAgICAgZnVsbCA9IG9zLnBhdGguam9pbihyb290LCBmbikKICAgICAgICAgICAgICAgIGlmIGZpcnN0X2FueSBpcyBOb25lOgogICAgICAgICAgICAgICAgICAgIGZpcnN0X2FueSA9IGZ1bGwKICAgICAgICAgICAgICAgIGlmIGxvdyBpbiBQUkVGRVJSRURfUlBZQyBhbmQgbG93IG5vdCBpbiBieV9uYW1lOgogICAgICAgICAgICAgICAgICAgIGJ5X25hbWVbbG93XSA9IGZ1bGwKICAgICAgICBpZiAnc2NyaXB0LnJweWMnIGluIGJ5X25hbWU6CiAgICAgICAgICAgIHJldHVybiBieV9uYW1lWydzY3JpcHQucnB5YyddCiAgICBmb3IgY2FuZCBpbiBQUkVGRVJSRURfUlBZQzoKICAgICAgICBpZiBjYW5kIGluIGJ5X25hbWU6CiAgICAgICAgICAgIHJldHVybiBieV9uYW1lW2NhbmRdCiAgICByZXR1cm4gZmlyc3RfYW55CgoKZGVmIF9kZXRlY3RfcGlja2xlX2lzX3B5MihzYW1wbGUpOgogICAgaXNfcHkyID0gRmFsc2UKICAgIHRyeToKICAgICAgICBmb3Igb3Bjb2RlLCBhcmcsIF8gaW4gcGlja2xldG9vbHMuZ2Vub3BzKHNhbXBsZSk6CiAgICAgICAgICAgIGlmIG9wY29kZS5jb2RlID09ICdceDgwJzoKICAgICAgICAgICAgICAgIGlmIGFyZyA8IDI6CiAgICAgICAgICAgICAgICAgICAgcmV0dXJuIFRydWUKICAgICAgICAgICAgICAgIGlmIGFyZyA+IDI6CiAgICAgICAgICAgICAgICAgICAgcmV0dXJuIEZhbHNlCiAgICAgICAgICAgIGlmIG9wY29kZS5jb2RlIGluICdUVSc6CiAgICAgICAgICAgICAgICByZXR1cm4gVHJ1ZQogICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICBwYXNzCiAgICByZXR1cm4gaXNfcHkyCgoKZGVmIGRldGVjdF9ycHljX3ZlcnNpb24oZ2FtZV9kaXIpOgogICAgcGF0aCA9IF9maW5kX3NhbXBsZV9ycHljKGdhbWVfZGlyKQogICAgaWYgcGF0aCBpcyBOb25lOgogICAgICAgIHN5cy5zdGRlcnIud3JpdGUoIk5vIHJweWMgZmlsZSBmb3VuZCBpbiAnJXMnXG4iICUgZ2FtZV9kaXIpCiAgICAgICAgcmV0dXJuIDIKCiAgICB3aXRoIG9wZW4ocGF0aCwgJ3JiJykgYXMgZjoKICAgICAgICBoZWFkID0gZi5yZWFkKDEwMjQpCgogICAgaWYgaGVhZC5zdGFydHN3aXRoKGInUkVOUFkgUlBDMicpOgogICAgICAgIHBvcyA9IDEwCiAgICAgICAgc2xvdDEgPSBOb25lCiAgICAgICAgZm9yIF8gaW4gcmFuZ2UoMTYpOgogICAgICAgICAgICBpZiBwb3MgKyAxMiA+IGxlbihoZWFkKToKICAgICAgICAgICAgICAgIGJyZWFrCiAgICAgICAgICAgIHNsb3QsIHN0YXJ0LCBsZW5ndGggPSBzdHJ1Y3QudW5wYWNrKCc8SUlJJywgaGVhZFtwb3M6cG9zICsgMTJdKQogICAgICAgICAgICBwb3MgKz0gMTIKICAgICAgICAgICAgaWYgc2xvdCA9PSAwOgogICAgICAgICAgICAgICAgYnJlYWsKICAgICAgICAgICAgaWYgc2xvdCA9PSAxOgogICAgICAgICAgICAgICAgc2xvdDEgPSAoc3RhcnQsIGxlbmd0aCkKICAgICAgICAgICAgICAgIGJyZWFrCiAgICAgICAgaWYgc2xvdDEgaXMgTm9uZToKICAgICAgICAgICAgc3lzLnN0ZGVyci53cml0ZSgnRGV0ZWN0ZWQ6IFJFTlBZIFJQQzIgKHVua25vd24gc2xvdCwgJXMpXG4nICUgb3MucGF0aC5iYXNlbmFtZShwYXRoKSkKICAgICAgICAgICAgcmV0dXJuIDEKICAgICAgICBzdGFydCwgbGVuZ3RoID0gc2xvdDEKICAgICAgICByZWFkX2xlbiA9IG1pbihsZW5ndGgsIDMyNzY4KQogICAgICAgIHdpdGggb3BlbihwYXRoLCAncmInKSBhcyBmOgogICAgICAgICAgICBmLnNlZWsoc3RhcnQpCiAgICAgICAgICAgIGNvbXAgPSBmLnJlYWQocmVhZF9sZW4pCiAgICAgICAgdHJ5OgogICAgICAgICAgICBkID0gemxpYi5kZWNvbXByZXNzb2JqKCkKICAgICAgICAgICAgc2FtcGxlID0gZC5kZWNvbXByZXNzKGNvbXAsIDE2Mzg0KQogICAgICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgICAgIHRyeToKICAgICAgICAgICAgICAgIGJvdW5kZWRfbGVuID0gbWluKGxlbmd0aCwgMTAyNCAqIDEwMjQpCiAgICAgICAgICAgICAgICB3aXRoIG9wZW4ocGF0aCwgJ3JiJykgYXMgZjoKICAgICAgICAgICAgICAgICAgICBmLnNlZWsoc3RhcnQpCiAgICAgICAgICAgICAgICAgICAgY29tcF9mdWxsID0gZi5yZWFkKGJvdW5kZWRfbGVuKQogICAgICAgICAgICAgICAgZCA9IHpsaWIuZGVjb21wcmVzc29iaigpCiAgICAgICAgICAgICAgICBzYW1wbGUgPSBkLmRlY29tcHJlc3MoY29tcF9mdWxsLCA2NTUzNikKICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICAgICAgICAgIHN5cy5zdGRlcnIud3JpdGUoJ0RldGVjdGVkOiBvYmZ1c2NhdGVkL25vbi1zdGFuZGFyZCBSUEMyICglcylcbicgJSBvcy5wYXRoLmJhc2VuYW1lKHBhdGgpKQogICAgICAgICAgICAgICAgcmV0dXJuIDEKICAgICAgICBpc19weTIgPSBfZGV0ZWN0X3BpY2tsZV9pc19weTIoc2FtcGxlKQogICAgICAgIGxhYmVsID0gJ1JFTlBZIFJQQzIgKFB5MiAvIFJlblB5IDw9IDcpJyBpZiBpc19weTIgZWxzZSAnUkVOUFkgUlBDMiAoUHkzIC8gUmVuUHkgPj0gOCknCiAgICAgICAgc3lzLnN0ZGVyci53cml0ZSgnRGV0ZWN0ZWQ6ICVzICglcylcbicgJSAobGFiZWwsIG9zLnBhdGguYmFzZW5hbWUocGF0aCkpKQogICAgICAgIHJldHVybiAwIGlmIGlzX3B5MiBlbHNlIDEKCiAgICBpZiBoZWFkLnN0YXJ0c3dpdGgoYidSRU5QWSBSUEMzJyk6CiAgICAgICAgc3lzLnN0ZGVyci53cml0ZSgnRGV0ZWN0ZWQ6IFJFTlBZIFJQQzMgKCVzKVxuJyAlIG9zLnBhdGguYmFzZW5hbWUocGF0aCkpCiAgICAgICAgcmV0dXJuIDEKCiAgICAjIFJQWUMgdjEgKHJhdyB6bGliIHBpY2tsZSkgb3Igb2JmdXNjYXRlZAogICAgdHJ5OgogICAgICAgIGQgPSB6bGliLmRlY29tcHJl"
    <nul set /p="c3NvYmooKQogICAgICAgIHNhbXBsZSA9IGQuZGVjb21wcmVzcyhoZWFkLCA4MTkyKQogICAgICAgIGlmIF9kZXRlY3RfcGlja2xlX2lzX3B5MihzYW1wbGUpOgogICAgICAgICAgICBzeXMuc3RkZXJyLndyaXRlKCdEZXRlY3RlZDogUlBZQyB2MSAvIFJlblB5IDw9IDYgKCVzKVxuJyAlIG9zLnBhdGguYmFzZW5hbWUocGF0aCkpCiAgICAgICAgICAgIHJldHVybiAwCiAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgIHBhc3MKICAgIHN5cy5zdGRlcnIud3JpdGUoJ0RldGVjdGVkOiB1bmtub3duL29iZnVzY2F0ZWQgUlBZQyAoJXMpXG4nICUgb3MucGF0aC5iYXNlbmFtZShwYXRoKSkKICAgIHJldHVybiAxCgoKIyAtLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0KIyBNdWx0aXByb2Nlc3NpbmcgaGVscGVycyAoc2FmZSBmb3IgV2luZG93cyBzcGF3biAmIFB5dGhvbiAyLjcgLyAzLngpCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tCmRlZiBfd29ya2VyX2luaXQodW5ycHljX2Rpcik6CiAgICBpZiB1bnJweWNfZGlyIGFuZCB1bnJweWNfZGlyIG5vdCBpbiBzeXMucGF0aDoKICAgICAgICBzeXMucGF0aC5pbnNlcnQoMCwgdW5ycHljX2RpcikKCgpkZWYgX2NoZWNrX211bHRpcHJvY2Vzc2luZygpOgogICAgdHJ5OgogICAgICAgIGZyb20gbXVsdGlwcm9jZXNzaW5nIGltcG9ydCBQb29sLCBMb2NrLCBjcHVfY291bnQKICAgICAgICBpbXBvcnQgX211bHRpcHJvY2Vzc2luZyAgIyBub3FhCiAgICAgICAgbGsgPSBMb2NrKCkKICAgICAgICBkZWwgbGsKICAgICAgICByZXR1cm4gVHJ1ZSwgUG9vbCwgY3B1X2NvdW50KCkKICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgdHJ5OgogICAgICAgICAgICBlbnZfY3B1cyA9IGludChvcy5lbnZpcm9uLmdldCgnTlVNQkVSX09GX1BST0NFU1NPUlMnLCAnMCcpIG9yIDApCiAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICAgICAgZW52X2NwdXMgPSAwCiAgICAgICAgaWYgZW52X2NwdXMgPD0gMDoKICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgZnJvbSBtdWx0aXByb2Nlc3NpbmcgaW1wb3J0IGNwdV9jb3VudAogICAgICAgICAgICAgICAgZW52X2NwdXMgPSBjcHVfY291bnQoKQogICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgICAgICAgICAgZW52X2NwdXMgPSA0CiAgICAgICAgcmV0dXJuIEZhbHNlLCBOb25lLCBtYXgoMSwgZW52X2NwdXMpCgoKZGVmIF9idWlsZF91bnJweWNfYXJncyhjbG9iYmVyLCB0cnlfaGFyZGVyLCBpbml0X29mZnNldCk6CiAgICByZXR1cm4gYXJncGFyc2UuTmFtZXNwYWNlKAogICAgICAgIGNsb2JiZXI9Ym9vbChjbG9iYmVyKSwKICAgICAgICB0cnlfaGFyZGVyPWJvb2wodHJ5X2hhcmRlciksCiAgICAgICAgZHVtcD1GYWxzZSwKICAgICAgICBkZWNvbXBpbGVfcHl0aG9uPUZhbHNlLAogICAgICAgIG5vX3B5ZXhwcj1GYWxzZSwKICAgICAgICBjb21wYXJhYmxlPUZhbHNlLAogICAgICAgIHRyYW5zbGF0b3I9Tm9uZSwKICAgICAgICB0YWdfb3V0c2lkZV9ibG9jaz1GYWxzZSwKICAgICAgICBpbml0X29mZnNldD1ib29sKGluaXRfb2Zmc2V0KSwKICAgICAgICBzbF9jdXN0b21fbmFtZXM9Tm9uZSwKICAgICkKCgpkZWYgX3NhZmVfZGVjb21waWxlX3BhdGgocm9vdCwgcGF0aCk6CiAgICByb290X3JlYWwgPSBvcy5wYXRoLm5vcm1jYXNlKG9zLnBhdGgucmVhbHBhdGgocm9vdCkpCiAgICB0YXJnZXQgPSBvcy5wYXRoLm5vcm1jYXNlKG9zLnBhdGgucmVhbHBhdGgocGF0aCkpCiAgICBpZiBub3QgdGFyZ2V0LnN0YXJ0c3dpdGgocm9vdF9yZWFsICsgb3Muc2VwKToKICAgICAgICByZXR1cm4gRmFsc2UKICAgIGN1ciA9IG9zLnBhdGguYWJzcGF0aChwYXRoKQogICAgd2hpbGUgb3MucGF0aC5ub3JtY2FzZShjdXIpICE9IHJvb3RfcmVhbDoKICAgICAgICBpZiBvcy5wYXRoLmlzbGluayhjdXIpOgogICAgICAgICAgICByZXR1cm4gRmFsc2UKICAgICAgICBwYXJlbnQgPSBvcy5wYXRoLmRpcm5hbWUoY3VyKQogICAgICAgIGlmIHBhcmVudCA9PSBjdXI6CiAgICAgICAgICAgIHJldHVybiBGYWxzZQogICAgICAgIGN1ciA9IHBhcmVudAogICAgcmV0dXJuIFRydWUKCgpkZWYgX3NjYW5fcnB5Y19maWxlcyhnYW1lX2Rpcik6CiAgICBpZiBfSEFTX1NDQU5ESVI6CiAgICAgICAgc3RhY2sgPSBbZ2FtZV9kaXJdCiAgICAgICAgd2hpbGUgc3RhY2s6CiAgICAgICAgICAgIGN1ciA9IHN0YWNrLnBvcCgpCiAgICAgICAgICAgIHRyeToKICAgICAgICAgICAgICAgIGl0ID0gb3Muc2NhbmRpcihjdXIpCiAgICAgICAgICAgIGV4Y2VwdCBPU0Vycm9yOgogICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgZm9yIGVudHJ5IGluIGl0OgogICAgICAgICAgICAgICAgICAgIHRyeToKICAgICAgICAgICAgICAgICAgICAgICAgaWYgZW50cnkuaXNfZGlyKGZvbGxvd19zeW1saW5rcz1GYWxzZSk6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICBzdGFjay5hcHBlbmQoZW50cnkucGF0aCkKICAgICAgICAgICAgICAgICAgICAgICAgZWxpZiBlbnRyeS5pc19maWxlKGZvbGxvd19zeW1saW5rcz1GYWxzZSk6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICBsb3cgPSBlbnRyeS5uYW1lLmxvd2VyKCkKICAgICAgICAgICAgICAgICAgICAgICAgICAgIGlmIGxvdy5lbmRzd2l0aCgnLnJweWMnKSBvciBsb3cuZW5kc3dpdGgoJy5ycHltYycpOgogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIHlpZWxkIGVudHJ5LnBhdGgKICAgICAgICAgICAgICAgICAgICBleGNlcHQgT1NFcnJvcjoKICAgICAgICAgICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICAgICAgZmluYWxseToKICAgICAgICAgICAgICAgIGNsb3NlID0gZ2V0YXR0cihpdCwgJ2Nsb3NlJywgTm9uZSkKICAgICAgICAgICAgICAgIGlmIGNsb3NlIGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgICAgIGNsb3NlKCkKICAgIGVsc2U6CiAgICAgICAgZm9yIHJvb3QsIF8sIGZpbGVzIGluIG9zLndhbGsoZ2FtZV9kaXIpOgogICAgICAgICAgICBmb3IgZm4gaW4gZmlsZXM6CiAgICAgICAgICAgICAgICBsb3cgPSBmbi5sb3dlcigpCiAgICAgICAgICAgICAgICBpZiBsb3cuZW5kc3dpdGgoJy5ycHljJykgb3IgbG93LmVuZHN3aXRoKCcucnB5bWMnKToKICAgICAgICAgICAgICAgICAgICB5aWVsZCBvcy5wYXRoLmpvaW4ocm9vdCwgZm4pCgoKZGVmIF9vdXRwdXRfZm9yX3JweWMocGF0aCk6CiAgICBiYXNlLCBleHQgPSBvcy5wYXRoLnNwbGl0ZXh0KHBhdGgpCiAgICBpZiBleHQubG93ZXIoKSA9PSAnLnJweW1jJzoKICAgICAgICByZXR1cm4gYmFzZSArICcucnB5bScKICAgIHJldHVybiBiYXNlICsgJy5ycHknCgoKZGVmIF9oYXNfcGVuZGluZ19ycHljKGdhbWVfZGlyLCBjbG9iYmVyKToKICAgIHJldHVybiBhbnkoY2xvYmJlciBvciBub3Qgb3MucGF0aC5leGlzdHMoX291dHB1dF9mb3JfcnB5YyhwYXRoKSkKICAgICAgICAgICAgICAgZm9yIHBhdGggaW4gX3NjYW5fcnB5Y19maWxlcyhnYW1lX2RpcikpCgoKZGVmIF9zaGFyZF9ieV9zaXplKGl0ZW1zX3dpdGhfc2l6ZXMsIG5fYmlucyk6CiAgICBiaW5zID0gW1tdIGZvciBfIGluIHJhbmdlKG5fYmlucyldCiAgICBsb2FkcyA9IFswXSAqIG5fYmlucwogICAgZm9yIHBhdGgsIHN6IGluIGl0ZW1zX3dpdGhfc2l6ZXM6CiAgICAgICAgaWR4ID0gMAogICAgICAgIGJlc3QgPSBsb2Fkc1swXQogICAgICAgIGZvciBpIGluIHJhbmdlKDEsIG5fYmlucyk6CiAgICAgICAgICAgIGlmIGxvYWRzW2ldIDwgYmVzdDoKICAgICAgICAgICAgICAgIGJlc3QgPSBsb2Fkc1tpXQogICAgICAgICAgICAgICAgaWR4ID0gaQogICAgICAgIGJpbnNbaWR4XS5hcHBlbmQocGF0aCkKICAgICAgICBsb2Fkc1tpZHhdICs9IG1heCgxLCBzeikKICAgIHJldHVybiBbYiBmb3IgYiBpbiBiaW5zIGlmIGJdCgoKZGVmIF9pbXBvcnRfdW5ycHljKGxvZ2ZpbGU9Tm9uZSk6CiAgICB0cnk6CiAgICAgICAgaW1wb3J0IF9tdWx0aXByb2Nlc3NpbmcKICAgIGV4Y2VwdCBJbXBvcnRFcnJvciBhcyBlOgogICAgICAgIGlmIHN0cihlKSBub3QgaW4gKCJObyBtb2R1bGUgbmFtZWQgJ19tdWx0aXByb2Nlc3NpbmcnIiwgIk5vIG1vZHVsZSBuYW1lZCBfbXVsdGlwcm9jZXNzaW5nIik6CiAgICAgICAgICAgIHJhaXNlCiAgICBlbHNlOgogICAgICAgIGltcG9ydCB1bnJweWMKICAgICAgICByZXR1cm4gdW5ycHljCgogICAgIyBPbmx5IGRpc2NhcmQgdGhlIGtub3duIGltcG9ydCB0cmFjZWJhY2sgdG9nZXRoZXIgd2l0aCBpdHMgZmFsbGJhY2sgYmFubmVyLgogICAgYmFubmVyID0gcmUuY29tcGlsZSgKICAgICAgICByIig/bSleVHJhY2ViYWNrIFwobW9zdCByZWNlbnQgY2FsbCBsYXN0XCk6XHI/XG4iCiAgICAgICAgciIoPzpbIFx0XS4qXHI/XG4pKiIKICAgICAgICByIig/Ok1vZHVsZU5vdEZvdW5kRXJyb3J8SW1wb3J0RXJyb3IpOiBObyBtb2R1bGUgbmFtZWQgWydcIl0/X211bHRpcHJvY2Vzc2luZ1snXCJdP1xyP1xuIgogICAgICAgIHIiVGhlIG11bHRpcHJvY2Vzc2luZyBtb2R1bGUgaXMgbm90IGF2YWlsYWJsZSBvciBicm9rZW4hIFByb2NlZWRpbmcgd2l0aCBzaW5nbGUgdGhyZWFkZWQgIgogICAgICAgIHIiZGVjb21waWxhdGlvblwuIFRoaXMgd2lsbCBiZSBzbG93XC5ccj9cbig/OlxyP1xuKT8iKQogICAgc2F2ZWRfc3Rkb3V0ID0gc3lzLnN0ZG91dAogICAgd2l0aCB0ZW1wZmlsZS5UZW1wb3JhcnlGaWxlKG1vZGU9J3crJykgYXMgY2FwdHVyZWQ6CiAgICAgICAgdHJ5OgogICAgICAgICAgICBzeXMuc3Rkb3V0ID0gY2FwdHVyZWQKICAgICAgICAgICAgaW1wb3J0IHVucnB5YwogICAgICAgIGZpbmFsbHk6CiAgICAgICAgICAgIHN5cy5zdGRvdXQgPSBzYXZlZF9zdGRvdXQKICAgICAgICAgICAgY2FwdHVyZWQuc2VlaygwKQogICAgICAgICAgICBvdXRwdXQgPSBiYW5uZXIuc3ViKCcnLCBjYXB0dXJlZC5yZWFkKCkpCiAgICAgICAgICAgIGlmIG91dHB1dDoKICAgICAgICAgICAgICAgIGlmIGxvZ2ZpbGU6CiAgICAgICAgICAgICAgICAgICAgd2l0aCBjb2RlY3Mub3Blbihsb2dmaWxlLCAnYScsIGVuY29kaW5nPSd1dGYtOCcpIGFzIGxvZzoKICAgICAgICAgICAgICAgICAgICAgICAgbG9nLndyaXRlKF9zYWZlX3RleHQob3V0cHV0KSkKICAgICAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICAgICAgc3lzLnN0ZGVyci53cml0ZShvdXRwdXQpCiAgICByZXR1cm4gdW5ycHljCgoKZGVmIF9ydW5fd29ya2VyX3NoYXJkKGFyZ3MpOgogICAgdW5ycHljX2RpciA9IF9kZWNvZGVfZnNfYXJnKGFyZ3MudW5ycHljX2RpcikKICAgIHdvcmtlcl9zaGFyZCA9IF9kZWNvZGVfZnNfYXJnKGFyZ3Mud29ya2VyX3NoYXJkKQogICAgc2hhcmRfb3V0ID0gX2RlY29kZV9mc19hcmcoYXJncy5zaGFyZF9vdXQpCgogICAgX3dvcmtlcl9pbml0KHVucnB5Y19kaXIpCiAgICB1bnJweWMgPSBfaW1wb3J0X3VucnB5YyhhcmdzLmxvZ2ZpbGUpCgogICAgd3JhcF9wYXRoID0gdW5ycHljLlBhdGggaWYgKFBZMyBhbmQgaGFzYXR0cih1bnJweWMsICdQYXRoJykpIGVsc2UgKGxhbWJkYSBwOiBwKQogICAgdWFyZ3MgPSBfYnVpbGRf"
    <nul set /p="dW5ycHljX2FyZ3MoYXJncy5jbG9iYmVyLCBhcmdzLnRyeV9oYXJkZXIsIGFyZ3MuaW5pdF9vZmZzZXQpCgogICAgd2l0aCBjb2RlY3Mub3Blbih3b3JrZXJfc2hhcmQsICdyJywgZW5jb2Rpbmc9J3V0Zi04JykgYXMgZjoKICAgICAgICBwYXRocyA9IFtsbi5yc3RyaXAoJ1xyXG4nKSBmb3IgbG4gaW4gZiBpZiBsbi5zdHJpcCgpXQoKICAgIGNvdW50cyA9IHsnb2snOiAwLCAnc2tpcCc6IDAsICdlcnJvcic6IDAsICdiYWRfaGVhZGVyJzogMH0KICAgIGxvZ3MgPSBbXQogICAgZm9yIHAgaW4gcGF0aHM6CiAgICAgICAgdHJ5OgogICAgICAgICAgICBjdHggPSB1bnJweWMud29ya2VyX2NvbW1vbigodWFyZ3MsIHdyYXBfcGF0aChwKSkpCiAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICAgICAgY291bnRzWydlcnJvciddICs9IDEKICAgICAgICAgICAgbG9ncy5hcHBlbmQoX3NhZmVfdGV4dChwKSArICdcbicgKyBfc2FmZV90ZXh0KHRyYWNlYmFjay5mb3JtYXRfZXhjKCkpKQogICAgICAgICAgICBjb250aW51ZQogICAgICAgIHN0ID0gZ2V0YXR0cihjdHgsICdzdGF0ZScsICdlcnJvcicpCiAgICAgICAgY291bnRzW3N0XSA9IGNvdW50cy5nZXQoc3QsIDApICsgMQogICAgICAgIGlmIHN0ICE9ICdvayc6CiAgICAgICAgICAgIGZvciBsbiBpbiAoZ2V0YXR0cihjdHgsICdsb2dfY29udGVudHMnLCBOb25lKSBvciBbXSk6CiAgICAgICAgICAgICAgICBsb2dzLmFwcGVuZChfc2FmZV90ZXh0KGxuKSkKCiAgICBvdXRfb2JqID0geydjb3VudHMnOiBjb3VudHMsICdsb2dzJzogbG9nc30KICAgIHdpdGggY29kZWNzLm9wZW4oc2hhcmRfb3V0LCAndycsIGVuY29kaW5nPSd1dGYtOCcpIGFzIGY6CiAgICAgICAganNvbi5kdW1wKG91dF9vYmosIGYsIGVuc3VyZV9hc2NpaT1GYWxzZSkKCgpkZWYgX2RlY29tcGlsZV9iYXRjaGVzKHRvZG8sIHVhcmdzLCB3cmFwX3BhdGgsIHdvcmtlcnMsIHRyeV9oYXJkZXIpOgogICAgIyBMYXJnZSBmaWxlcyBnZXQgdGhlaXIgb3duIHRhc2s7IHNtYWxsIGJhdGNoZXMgYXJlIGJvdW5kZWQgYnkgY291bnQgYW5kIGJ5dGVzLgogICAgbGltaXQgPSAyNTYgKiAxMDI0CiAgICBjb3VudCA9IDEgaWYgdHJ5X2hhcmRlciBlbHNlIG1heCgxLCBtaW4oOCwgbGVuKHRvZG8pIC8vICh3b3JrZXJzICogNCkpKQogICAgYmF0Y2ggPSBbXQogICAgc2l6ZSA9IDAKICAgIGZvciBwYXRoLCBuYnl0ZXMgaW4gdG9kbzoKICAgICAgICBpZiBiYXRjaCBhbmQgKG5ieXRlcyA+PSBsaW1pdCBvciBsZW4oYmF0Y2gpID49IGNvdW50IG9yIHNpemUgKyBuYnl0ZXMgPiBsaW1pdCk6CiAgICAgICAgICAgIHlpZWxkIGJhdGNoCiAgICAgICAgICAgIGJhdGNoID0gW10KICAgICAgICAgICAgc2l6ZSA9IDAKICAgICAgICBiYXRjaC5hcHBlbmQoKHVhcmdzLCB3cmFwX3BhdGgocGF0aCkpKQogICAgICAgIHNpemUgKz0gbmJ5dGVzCiAgICAgICAgaWYgbmJ5dGVzID49IGxpbWl0OgogICAgICAgICAgICB5aWVsZCBiYXRjaAogICAgICAgICAgICBiYXRjaCA9IFtdCiAgICAgICAgICAgIHNpemUgPSAwCiAgICBpZiBiYXRjaDoKICAgICAgICB5aWVsZCBiYXRjaAoKCmRlZiBfZGVjb21waWxlX2JhdGNoKHdvcmtfYXJncyk6CiAgICBpbXBvcnQgdW5ycHljCiAgICByZXN1bHRzID0gW10KICAgIGZvciBhcmcgaW4gd29ya19hcmdzOgogICAgICAgIHRyeToKICAgICAgICAgICAgY3R4ID0gdW5ycHljLndvcmtlcl9jb21tb24oYXJnKQogICAgICAgICAgICByZXN1bHRzLmFwcGVuZCgoX3NhZmVfdGV4dChhcmdbMV0pLCBnZXRhdHRyKGN0eCwgJ3N0YXRlJywgJ2Vycm9yJyksCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBbX3NhZmVfdGV4dChsbikgZm9yIGxuIGluIChnZXRhdHRyKGN0eCwgJ2xvZ19jb250ZW50cycsIE5vbmUpIG9yIFtdKV0pKQogICAgICAgIGV4Y2VwdCBFeGNlcHRpb24gYXMgZToKICAgICAgICAgICAgcmVzdWx0cy5hcHBlbmQoKF9zYWZlX3RleHQoYXJnWzFdKSwgJ2Vycm9yJywgW19zYWZlX3RleHQoZSldKSkKICAgIHJldHVybiByZXN1bHRzCgoKZGVmIF9kZWNvbXBpbGVfYWxsKGFyZ3MpOgogICAgdDAgPSB0aW1lLnRpbWUoKQogICAgZ2FtZV9kaXIgPSBvcy5wYXRoLmFic3BhdGgoYXJncy5nYW1lZGlyKQogICAgdW5ycHljX2RpciA9IG9zLnBhdGguYWJzcGF0aChhcmdzLnVucnB5Y19kaXIpIGlmIGFyZ3MudW5ycHljX2RpciBlbHNlIG9zLmdldGN3ZCgpCiAgICBfd29ya2VyX2luaXQodW5ycHljX2RpcikKICAgIHVucnB5YyA9IF9pbXBvcnRfdW5ycHljKGFyZ3MubG9nZmlsZSkKCiAgICB3cmFwX3BhdGggPSB1bnJweWMuUGF0aCBpZiAoUFkzIGFuZCBoYXNhdHRyKHVucnB5YywgJ1BhdGgnKSkgZWxzZSAobGFtYmRhIHA6IHApCiAgICB1YXJncyA9IF9idWlsZF91bnJweWNfYXJncyhhcmdzLmNsb2JiZXIsIGFyZ3MudHJ5X2hhcmRlciwgYXJncy5pbml0X29mZnNldCkKCiAgICBhbGxfZmlsZXMgPSBsaXN0KF9zY2FuX3JweWNfZmlsZXMoZ2FtZV9kaXIpKQogICAgaWYgbm90IGFsbF9maWxlczoKICAgICAgICBwcmludCgnWyAlc1NLSVAlcyBdIE5vIFJQWUMgZmlsZXMgZm91bmQgaW4gJXMuJyAlIChDWUEsIFJFUywgZ2FtZV9kaXIpKQogICAgICAgIHJldHVybiAwCgogICAgbG9nZiA9IE5vbmUKICAgIGlmIGFyZ3MubG9nZmlsZToKICAgICAgICB0cnk6CiAgICAgICAgICAgIGxvZ2YgPSBjb2RlY3Mub3BlbihhcmdzLmxvZ2ZpbGUsICdhJywgZW5jb2Rpbmc9J3V0Zi04JykKICAgICAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgICAgICBsb2dmID0gTm9uZQoKICAgIHRvZG8gPSBbXQogICAgcHJlX3NraXBwZWQgPSAwCiAgICBiYWNrdXBfZXJyb3JzID0gMAoKICAgIGZvciBwIGluIGFsbF9maWxlczoKICAgICAgICBvdXRfcCA9IF9vdXRwdXRfZm9yX3JweWMocCkKICAgICAgICBpZiBub3QgYWxsKF9zYWZlX2RlY29tcGlsZV9wYXRoKGdhbWVfZGlyLCBxKSBmb3IgcSBpbiAocCwgb3V0X3AsIG91dF9wICsgJy5vcmcnKSk6CiAgICAgICAgICAgIGJhY2t1cF9lcnJvcnMgKz0gMQogICAgICAgICAgICBpZiBsb2dmOgogICAgICAgICAgICAgICAgbG9nZi53cml0ZSgnQmxvY2tlZCB1bnNhZmUgZGVjb21waWxlciBwYXRoOiAlc1xuJyAlIF9zYWZlX3RleHQocCkpCiAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgaWYgb3MucGF0aC5leGlzdHMob3V0X3ApOgogICAgICAgICAgICBpZiBub3QgYXJncy5jbG9iYmVyOgogICAgICAgICAgICAgICAgcHJlX3NraXBwZWQgKz0gMQogICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICAgICAgaWYgbm90IGFyZ3Mubm9iYWNrdXA6CiAgICAgICAgICAgICAgICBvcmdfcCA9IG91dF9wICsgJy5vcmcnCiAgICAgICAgICAgICAgICBpZiBub3Qgb3MucGF0aC5leGlzdHMob3JnX3ApOgogICAgICAgICAgICAgICAgICAgIHRyeToKICAgICAgICAgICAgICAgICAgICAgICAgc2h1dGlsLmNvcHkyKG91dF9wLCBvcmdfcCkKICAgICAgICAgICAgICAgICAgICAgICAgaWYgbG9nZjoKICAgICAgICAgICAgICAgICAgICAgICAgICAgIGxvZ2Yud3JpdGUoJ0JhY2t1cDogJXMgLT4gJXNcbicgJSAoX3NhZmVfdGV4dChvdXRfcCksIF9zYWZlX3RleHQob3JnX3ApKSkKICAgICAgICAgICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6CiAgICAgICAgICAgICAgICAgICAgICAgIGJhY2t1cF9lcnJvcnMgKz0gMQogICAgICAgICAgICAgICAgICAgICAgICBpZiBsb2dmOgogICAgICAgICAgICAgICAgICAgICAgICAgICAgbG9nZi53cml0ZSgnQmFja3VwIGZhaWxlZCBmb3IgJXM6ICVzXG4nICUgKF9zYWZlX3RleHQob3V0X3ApLCBfc2FmZV90ZXh0KGUpKSkKICAgICAgICAgICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICB0cnk6CiAgICAgICAgICAgIHN6ID0gb3MucGF0aC5nZXRzaXplKHApCiAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICAgICAgc3ogPSAwCiAgICAgICAgdG9kby5hcHBlbmQoKHAsIHN6KSkKCiAgICB0b2RvLnNvcnQoa2V5PWxhbWJkYSBpdGVtOiBpdGVtWzFdLCByZXZlcnNlPVRydWUpCiAgICB0b3RhbF90b2RvID0gbGVuKHRvZG8pCgogICAgaWYgdG90YWxfdG9kbyA9PSAwOgogICAgICAgIGVsYXBzZWQgPSB0aW1lLnRpbWUoKSAtIHQwCiAgICAgICAgcHJpbnQoJ1sgJXNTS0lQJXMgXSBBbGwgJWQgUlBZQyBmaWxlKHMpIGFscmVhZHkgaGF2ZSAucnB5IGZpbGVzICglLjJmcykuJyAlICgKICAgICAgICAgICAgQ1lBLCBSRVMsIHByZV9za2lwcGVkLCBlbGFwc2VkKSkKICAgICAgICBpZiBsb2dmOgogICAgICAgICAgICBsb2dmLndyaXRlKCdSUFlDIHN1bW1hcnk6IHRvdGFsPSVkLCBvaz0wLCBza2lwPSVkLCBlcnJvcj0wLCBiYWRfaGVhZGVyPTAgKCUuMmZzKVxuJyAlICgKICAgICAgICAgICAgICAgIGxlbihhbGxfZmlsZXMpLCBwcmVfc2tpcHBlZCwgZWxhcHNlZCkpCiAgICAgICAgICAgIGxvZ2YuY2xvc2UoKQogICAgICAgIHJldHVybiAxIGlmIGJhY2t1cF9lcnJvcnMgZWxzZSAwCgogICAgaGFzX21wLCBQb29sQ2xzLCBuY3B1ID0gX2NoZWNrX211bHRpcHJvY2Vzc2luZygpCiAgICBpZiBhcmdzLm1wX3NwYXduIGFuZCBoYXNfbXA6CiAgICAgICAgdHJ5OgogICAgICAgICAgICBpbXBvcnQgbXVsdGlwcm9jZXNzaW5nCiAgICAgICAgICAgIGlmIGhhc2F0dHIobXVsdGlwcm9jZXNzaW5nLCAnZ2V0X2NvbnRleHQnKToKICAgICAgICAgICAgICAgIFBvb2xDbHMgPSBtdWx0aXByb2Nlc3NpbmcuZ2V0X2NvbnRleHQoJ3NwYXduJykuUG9vbAogICAgICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgICAgIGhhc19tcCA9IEZhbHNlCiAgICBpZiBhcmdzLmZvcmNlX3N1YnByb2M6CiAgICAgICAgaGFzX21wID0gRmFsc2UKCiAgICB0cnk6CiAgICAgICAgYXJnX3Byb2NzID0gaW50KGFyZ3MucHJvY2Vzc2VzIG9yIDApCiAgICBleGNlcHQgKFR5cGVFcnJvciwgVmFsdWVFcnJvcik6CiAgICAgICAgYXJnX3Byb2NzID0gMAogICAgdHJ5OgogICAgICAgIGVudl9wcm9jcyA9IGludChvcy5lbnZpcm9uLmdldCgnVU5SRU5fUFJPQ0VTU0VTJywgJzAnKSBvciAwKQogICAgZXhjZXB0IChUeXBlRXJyb3IsIFZhbHVlRXJyb3IpOgogICAgICAgIGVudl9wcm9jcyA9IDAKICAgIHJlcV9wcm9jcyA9IGFyZ19wcm9jcyBpZiBhcmdfcHJvY3MgPiAwIGVsc2UgZW52X3Byb2NzCiAgICBpZiByZXFfcHJvY3MgPiAwOgogICAgICAgIG5jcHUgPSBtYXgoMSwgbWluKHJlcV9wcm9jcywgMzIpKQogICAgZWxzZToKICAgICAgICBuY3B1ID0gbWF4KDEsIG1pbihuY3B1LCAzMikpCgogICAgY291bnRzID0geydvayc6IDAsICdza2lwJzogcHJlX3NraXBwZWQsICdlcnJvcic6IGJhY2t1cF9lcnJvcnMsICdiYWRfaGVhZGVyJzogMH0KICAgIHRvdGFsX2J5dGVzID0gc3VtKHN6IGZvciBfLCBzeiBpbiB0b2RvKQoKICAgIG1vZGVfbGFiZWwgPSAnJwogICAgdHJ5OgogICAgICAgICMgVGllciAxOiBJbi1wcm9jZXNzIGZhc3QgcGF0aCBmb3IgdGlueSB3b3JrbG9hZHMgb3IgMS1DUFUgZW52aXJvbm1lbnRzCiAgICAgICAgaWYgKG5jcHUgPD0gMSBvciB0b3RhbF90b2RvIDw9IDEgb3IKICAgICAgICAgICAgICAgIChub3QgYXJncy50cnlfaGFyZGVyIGFuZAogICAgICAgICAgICAgICAgICh0b3RhbF9ieXRlcyA8IDI0NTc2IG9yICh0b3RhbF90b2RvIDw9IDIgYW5kIHRvdGFsX2J5dGVzIDwgMjU2ICogMTAyNCkpKSk6CiAgICAgICAg"
    <nul set /p="ICAgIG1vZGVfbGFiZWwgPSAnaW4tcHJvY2VzcyAoMSB3b3JrZXIpJwogICAgICAgICAgICBmb3IgaWR4LCAocCwgXykgaW4gZW51bWVyYXRlKHRvZG8sIDEpOgogICAgICAgICAgICAgICAgY3R4ID0gdW5ycHljLndvcmtlcl9jb21tb24oKHVhcmdzLCB3cmFwX3BhdGgocCkpKQogICAgICAgICAgICAgICAgc3QgPSBnZXRhdHRyKGN0eCwgJ3N0YXRlJywgJ2Vycm9yJykKICAgICAgICAgICAgICAgIGNvdW50c1tzdF0gPSBjb3VudHMuZ2V0KHN0LCAwKSArIDEKICAgICAgICAgICAgICAgIGlmIHN0ICE9ICdvaycgYW5kIGxvZ2Y6CiAgICAgICAgICAgICAgICAgICAgZm9yIGxuIGluIChnZXRhdHRyKGN0eCwgJ2xvZ19jb250ZW50cycsIE5vbmUpIG9yIFtdKToKICAgICAgICAgICAgICAgICAgICAgICAgbG9nZi53cml0ZShfc2FmZV90ZXh0KGxuKSArICdcbicpCiAgICAgICAgICAgICAgICBpZiBpZHggPT0gdG90YWxfdG9kbyBvciBpZHggJSAxMCA9PSAwOgogICAgICAgICAgICAgICAgICAgIHN5cy5zdGRvdXQud3JpdGUoJ1xyWyAgICAgIF0gRGVjb21waWxpbmcgUlBZQzogJWQvJWQgKCVzKScgJSAoaWR4LCB0b3RhbF90b2RvLCBtb2RlX2xhYmVsKSkKICAgICAgICAgICAgICAgICAgICBzeXMuc3Rkb3V0LmZsdXNoKCkKCiAgICAgICAgIyBUaWVyIDI6IE5hdGl2ZSBtdWx0aXByb2Nlc3NpbmcuUG9vbAogICAgICAgIGVsaWYgaGFzX21wIGFuZCBQb29sQ2xzIGlzIG5vdCBOb25lOgogICAgICAgICAgICB3b3JrZXJzID0gbWluKG5jcHUsIHRvdGFsX3RvZG8sIDMyKQogICAgICAgICAgICBtb2RlX2xhYmVsID0gJ211bHRpcHJvY2Vzc2luZyAoJWQgd29ya2VycyknICUgd29ya2VycwoKICAgICAgICAgICAgd29ya19hcmdzID0gX2RlY29tcGlsZV9iYXRjaGVzKHRvZG8sIHVhcmdzLCB3cmFwX3BhdGgsIHdvcmtlcnMsIGFyZ3MudHJ5X2hhcmRlcikKICAgICAgICAgICAgcG9vbCA9IE5vbmUKICAgICAgICAgICAgY29tcGxldGVkID0gc2V0KCkKICAgICAgICAgICAgZG9uZSA9IDAKICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgaWYgbm90IFBZMyBhbmQgaXNpbnN0YW5jZSh1bnJweWNfZGlyLCB1bmljb2RlKToKICAgICAgICAgICAgICAgICAgICBmc19lbmMgPSBzeXMuZ2V0ZmlsZXN5c3RlbWVuY29kaW5nKCkgb3IgJ21iY3MnCiAgICAgICAgICAgICAgICAgICAgdW5ycHljX2Rpcl9lbnYgPSB1bnJweWNfZGlyLmVuY29kZShmc19lbmMpCiAgICAgICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgICAgIHVucnB5Y19kaXJfZW52ID0gdW5ycHljX2RpcgogICAgICAgICAgICAgICAgY3VyX3BwID0gb3MuZW52aXJvbi5nZXQoJ1BZVEhPTlBBVEgnLCAnJykKICAgICAgICAgICAgICAgIGlmIHVucnB5Y19kaXJfZW52IG5vdCBpbiBjdXJfcHAuc3BsaXQob3MucGF0aHNlcCk6CiAgICAgICAgICAgICAgICAgICAgb3MuZW52aXJvblsnUFlUSE9OUEFUSCddID0gdW5ycHljX2Rpcl9lbnYgKyAob3MucGF0aHNlcCArIGN1cl9wcCBpZiBjdXJfcHAgZWxzZSAnJykKCiAgICAgICAgICAgICAgICBwb29sID0gUG9vbENscyhwcm9jZXNzZXM9d29ya2VycywgaW5pdGlhbGl6ZXI9X3dvcmtlcl9pbml0LCBpbml0YXJncz0odW5ycHljX2RpciwpKQogICAgICAgICAgICAgICAgZm9yIHJlc3VsdHMgaW4gcG9vbC5pbWFwX3Vub3JkZXJlZChfZGVjb21waWxlX2JhdGNoLCB3b3JrX2FyZ3MsIDEpOgogICAgICAgICAgICAgICAgICAgIGZvciBjb21wbGV0ZWRfcGF0aCwgc3QsIGxvZ3MgaW4gcmVzdWx0czoKICAgICAgICAgICAgICAgICAgICAgICAgY29tcGxldGVkLmFkZChjb21wbGV0ZWRfcGF0aCkKICAgICAgICAgICAgICAgICAgICAgICAgZG9uZSArPSAxCiAgICAgICAgICAgICAgICAgICAgICAgIGNvdW50c1tzdF0gPSBjb3VudHMuZ2V0KHN0LCAwKSArIDEKICAgICAgICAgICAgICAgICAgICAgICAgaWYgc3QgIT0gJ29rJyBhbmQgbG9nZjoKICAgICAgICAgICAgICAgICAgICAgICAgICAgIGZvciBsbiBpbiBsb2dzOgogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGxvZ2Yud3JpdGUoX3NhZmVfdGV4dChsbikgKyAnXG4nKQogICAgICAgICAgICAgICAgICAgICAgICBpZiBkb25lID09IHRvdGFsX3RvZG8gb3IgZG9uZSAlIDEwID09IDA6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICBzeXMuc3Rkb3V0LndyaXRlKCdcclsgICAgICBdIERlY29tcGlsaW5nIFJQWUM6ICVkLyVkICglcyknICUgKGRvbmUsIHRvdGFsX3RvZG8sIG1vZGVfbGFiZWwpKQogICAgICAgICAgICAgICAgICAgICAgICAgICAgc3lzLnN0ZG91dC5mbHVzaCgpCiAgICAgICAgICAgICAgICBwb29sLmNsb3NlKCkKICAgICAgICAgICAgICAgIHBvb2wuam9pbigpCiAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgICAgICAgICBpZiBwb29sIGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgICAgIHRyeToKICAgICAgICAgICAgICAgICAgICAgICAgcG9vbC50ZXJtaW5hdGUoKQogICAgICAgICAgICAgICAgICAgICAgICBwb29sLmpvaW4oKQogICAgICAgICAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgICAgICAgICAgICAgICAgIHBhc3MKICAgICAgICAgICAgICAgIHRvZG8gPSBbKHAsIHN6KSBmb3IgcCwgc3ogaW4gdG9kbyBpZiBfc2FmZV90ZXh0KHApIG5vdCBpbiBjb21wbGV0ZWRdCiAgICAgICAgICAgICAgICBoYXNfbXAgPSBGYWxzZQogICAgICAgICAgICAgICAgc3lzLnN0ZGVyci53cml0ZSgnTXVsdGlwcm9jZXNzaW5nIGZhaWxlZDsgZmFsbGluZyBiYWNrIHRvIHN1YnByb2Nlc3Nlcy5cbicpCgogICAgICAgICMgVGllciAzOiBTdWJwcm9jZXNzIHNoYXJkIHBvb2wgKGZhbGxiYWNrIHdoZW4gX211bHRpcHJvY2Vzc2luZyBpcyBzdHJpcHBlZCBmcm9tIFJlbidQeSBQeXRob24pCiAgICAgICAgaWYgbW9kZV9sYWJlbCAhPSAnaW4tcHJvY2VzcyAoMSB3b3JrZXIpJyBhbmQgKG5vdCBoYXNfbXAgb3IgUG9vbENscyBpcyBOb25lKToKICAgICAgICAgICAgd29ya2VycyA9IG1pbihuY3B1LCA4LCBtYXgoMiwgKHRvdGFsX3RvZG8gKyAxKSAvLyAyKSkKICAgICAgICAgICAgYmlucyA9IF9zaGFyZF9ieV9zaXplKHRvZG8sIHdvcmtlcnMpCiAgICAgICAgICAgIG1vZGVfbGFiZWwgPSAnc3VicHJvYy1wb29sICglZCB3b3JrZXJzKScgJSBsZW4oYmlucykKICAgICAgICAgICAgc3lzLnN0ZG91dC53cml0ZSgnXHJbICAgICAgXSBEZWNvbXBpbGluZyAlZCBSUFlDIGZpbGUocykgdXNpbmcgJXMuLi4nICUgKHRvdGFsX3RvZG8sIG1vZGVfbGFiZWwpKQogICAgICAgICAgICBzeXMuc3Rkb3V0LmZsdXNoKCkKCiAgICAgICAgICAgIHRlbXBfZGlyID0gdGVtcGZpbGUubWtkdGVtcChwcmVmaXg9J3VucmVuX3JweWNfJykKICAgICAgICAgICAgcHJvY3MgPSBbXQogICAgICAgICAgICB0cnk6CiAgICAgICAgICAgICAgICBjaGlsZF9lbnYgPSBvcy5lbnZpcm9uLmNvcHkoKQogICAgICAgICAgICAgICAgY2hpbGRfZW52LnBvcCgnUFlUSE9OSE9NRScsIE5vbmUpCgogICAgICAgICAgICAgICAgYmFzZV9jbWQgPSBbX3B5Ml9hcmcoc3lzLmV4ZWN1dGFibGUpXQogICAgICAgICAgICAgICAgaWYgZ2V0YXR0cihzeXMuZmxhZ3MsICdpZ25vcmVfZW52aXJvbm1lbnQnLCAwKToKICAgICAgICAgICAgICAgICAgICBiYXNlX2NtZC5hcHBlbmQoJy1FJykKICAgICAgICAgICAgICAgIGlmIGdldGF0dHIoc3lzLmZsYWdzLCAnb3B0aW1pemUnLCAwKToKICAgICAgICAgICAgICAgICAgICBiYXNlX2NtZC5hcHBlbmQoJy1PJykKICAgICAgICAgICAgICAgIGJhc2VfY21kLmV4dGVuZChbX3B5Ml9hcmcob3MucGF0aC5hYnNwYXRoKF9fZmlsZV9fKSksICctLXVucnB5Yy1kaXInLCBfcHkyX2FyZyh1bnJweWNfZGlyKV0pCiAgICAgICAgICAgICAgICBpZiBhcmdzLmNsb2JiZXI6CiAgICAgICAgICAgICAgICAgICAgYmFzZV9jbWQuYXBwZW5kKCctLWNsb2JiZXInKQogICAgICAgICAgICAgICAgaWYgYXJncy50cnlfaGFyZGVyOgogICAgICAgICAgICAgICAgICAgIGJhc2VfY21kLmFwcGVuZCgnLS10cnktaGFyZGVyJykKICAgICAgICAgICAgICAgIGlmIGFyZ3MuaW5pdF9vZmZzZXQ6CiAgICAgICAgICAgICAgICAgICAgYmFzZV9jbWQuYXBwZW5kKCctLWluaXQtb2Zmc2V0JykKCiAgICAgICAgICAgICAgICBmb3IgaWR4LCBzaGFyZF9wYXRocyBpbiBlbnVtZXJhdGUoYmlucyk6CiAgICAgICAgICAgICAgICAgICAgc2hhcmRfaW4gPSBvcy5wYXRoLmpvaW4odGVtcF9kaXIsICdpbl8lZC50eHQnICUgaWR4KQogICAgICAgICAgICAgICAgICAgIHNoYXJkX291dCA9IG9zLnBhdGguam9pbih0ZW1wX2RpciwgJ291dF8lZC5qc29uJyAlIGlkeCkKICAgICAgICAgICAgICAgICAgICB3aXRoIGNvZGVjcy5vcGVuKHNoYXJkX2luLCAndycsIGVuY29kaW5nPSd1dGYtOCcpIGFzIHNmOgogICAgICAgICAgICAgICAgICAgICAgICBmb3Igc3AgaW4gc2hhcmRfcGF0aHM6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICBzZi53cml0ZShfc2FmZV90ZXh0KHNwKSArICdcbicpCiAgICAgICAgICAgICAgICAgICAgY21kID0gYmFzZV9jbWQgKyBbJy0td29ya2VyLXNoYXJkJywgX3B5Ml9hcmcoc2hhcmRfaW4pLCAnLS1zaGFyZC1vdXQnLCBfcHkyX2FyZyhzaGFyZF9vdXQpXQogICAgICAgICAgICAgICAgICAgICMgRGlzay1iYWNrZWQgY2FwdHVyZSBhdm9pZHMgcGlwZSBkZWFkbG9ja3MgYW5kIHVuYm91bmRlZCB3b3JrZXIgb3V0cHV0LgogICAgICAgICAgICAgICAgICAgIGNhcHR1cmVkID0gdGVtcGZpbGUuVGVtcG9yYXJ5RmlsZSgpCiAgICAgICAgICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgICAgICAgICBwID0gc3VicHJvY2Vzcy5Qb3BlbihjbWQsIGVudj1jaGlsZF9lbnYsIHN0ZG91dD1jYXB0dXJlZCwgc3RkZXJyPXN1YnByb2Nlc3MuU1RET1VUKQogICAgICAgICAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgICAgICAgICAgICAgICAgIGNhcHR1cmVkLmNsb3NlKCkKICAgICAgICAgICAgICAgICAgICAgICAgcmFpc2UKICAgICAgICAgICAgICAgICAgICBwcm9jcy5hcHBlbmQoKHAsIHNoYXJkX291dCwgbGVuKHNoYXJkX3BhdGhzKSwgY2FwdHVyZWQpKQoKICAgICAgICAgICAgICAgIGRvbmUgPSB0b3RhbF90b2RvIC0gbGVuKHRvZG8pCiAgICAgICAgICAgICAgICBmb3IgcCwgc2hhcmRfb3V0LCBzaGFyZF9sZW4sIGNhcHR1cmVkIGluIHByb2NzOgogICAgICAgICAgICAgICAgICAgIHJjID0gcC53YWl0KCkKICAgICAgICAgICAgICAgICAgICBjYXB0dXJlZC5zZWVrKDApCiAgICAgICAgICAgICAgICAgICAgcmVhZGVyID0gY29kZWNzLmdldHJlYWRlcigndXRmLTgnKShjYXB0dXJlZCwgZXJyb3JzPSdyZXBsYWNlJykKICAgICAgICAgICAgICAgICAgICB3aGlsZSBUcnVlOgogICAgICAgICAgICAgICAgICAgICAgICBvdXRwdXQgPSByZWFkZXIucmVhZCg2NTUzNikKICAgICAgICAgICAgICAgICAgICAgICAgaWYgbm90IG91dHB1dDoKICAgICAgICAgICAgICAgICAgICAgICAgICAgIGJyZWFrCiAgICAgICAgICAgICAgICAgICAgICAgIGlmIGxvZ2Y6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICBsb2dmLndyaXRlKG91dHB1dCkKICAgICAgICAgICAgICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgICAgICAgICAgICAgIHN5cy5zdGRlcnIud3JpdGUoX3NhZmVf"
    <nul set /p="dGV4dChvdXRwdXQpKQogICAgICAgICAgICAgICAgICAgIG9rX3NoYXJkID0gRmFsc2UKICAgICAgICAgICAgICAgICAgICBpZiBvcy5wYXRoLmlzZmlsZShzaGFyZF9vdXQpOgogICAgICAgICAgICAgICAgICAgICAgICB0cnk6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICB3aXRoIGNvZGVjcy5vcGVuKHNoYXJkX291dCwgJ3InLCBlbmNvZGluZz0ndXRmLTgnKSBhcyBzZjoKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICByZXMgPSBqc29uLmxvYWQoc2YpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBpZiBpc2luc3RhbmNlKHJlcywgZGljdCkgYW5kIGlzaW5zdGFuY2UocmVzLmdldCgnY291bnRzJyksIGRpY3QpOgogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGZvciBrLCB2IGluIHJlc1snY291bnRzJ10uaXRlbXMoKToKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgY291bnRzW2tdID0gY291bnRzLmdldChrLCAwKSArIGludCh2KQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGlmIGxvZ2Y6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGZvciBsbiBpbiAocmVzLmdldCgnbG9ncycpIG9yIFtdKToKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGxvZ2Yud3JpdGUoX3NhZmVfdGV4dChsbikgKyAnXG4nKQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIG9rX3NoYXJkID0gVHJ1ZQogICAgICAgICAgICAgICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICBpZiBsb2dmOgogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGxvZ2Yud3JpdGUoJ0ludmFsaWQgc2hhcmQgb3V0cHV0ICVzIChyYz0lcyk6ICVzXG4nICUgKAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBfc2FmZV90ZXh0KHNoYXJkX291dCksIHJjLCBfc2FmZV90ZXh0KGUpKSkKICAgICAgICAgICAgICAgICAgICBpZiBub3Qgb2tfc2hhcmQ6CiAgICAgICAgICAgICAgICAgICAgICAgIGNvdW50c1snZXJyb3InXSArPSBzaGFyZF9sZW4KICAgICAgICAgICAgICAgICAgICAgICAgaWYgbG9nZjoKICAgICAgICAgICAgICAgICAgICAgICAgICAgIGxvZ2Yud3JpdGUoJ1dvcmtlciBzaGFyZCBmYWlsZWQgKHJjPSVzLCBtaXNzaW5nL2ludmFsaWQgJXMpOiAlZCBmaWxlKHMpXG4nICUgKAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIHJjLCBfc2FmZV90ZXh0KHNoYXJkX291dCksIHNoYXJkX2xlbikpCiAgICAgICAgICAgICAgICAgICAgZG9uZSArPSBzaGFyZF9sZW4KICAgICAgICAgICAgICAgICAgICBzeXMuc3Rkb3V0LndyaXRlKCdcclsgICAgICBdIFByb2Nlc3NlZCAlZC8lZCBSUFlDOyBkZWNvbXBpbGVkICVkICglcyknICUgKAogICAgICAgICAgICAgICAgICAgICAgICBkb25lLCB0b3RhbF90b2RvLCBjb3VudHNbJ29rJ10sIG1vZGVfbGFiZWwpKQogICAgICAgICAgICAgICAgICAgIHN5cy5zdGRvdXQuZmx1c2goKQogICAgICAgICAgICBmaW5hbGx5OgogICAgICAgICAgICAgICAgZm9yIHAsIF8sIF8sIGNhcHR1cmVkIGluIHByb2NzOgogICAgICAgICAgICAgICAgICAgIGlmIHAucG9sbCgpIGlzIE5vbmU6CiAgICAgICAgICAgICAgICAgICAgICAgIHRyeToKICAgICAgICAgICAgICAgICAgICAgICAgICAgIHAudGVybWluYXRlKCkKICAgICAgICAgICAgICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICAgICAgICAgICAgICAgICAgICAgIHBhc3MKICAgICAgICAgICAgICAgIGZvciBwLCBfLCBfLCBjYXB0dXJlZCBpbiBwcm9jczoKICAgICAgICAgICAgICAgICAgICBpZiBwLnBvbGwoKSBpcyBOb25lOgogICAgICAgICAgICAgICAgICAgICAgICB0cnk6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICBwLmtpbGwoKQogICAgICAgICAgICAgICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgICAgICAgICAgICAgICAgICAgICAgcGFzcwogICAgICAgICAgICAgICAgICAgIHRyeToKICAgICAgICAgICAgICAgICAgICAgICAgcC53YWl0KCkKICAgICAgICAgICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgICAgICAgICAgICAgICAgICBwYXNzCiAgICAgICAgICAgICAgICAgICAgY2FwdHVyZWQuY2xvc2UoKQogICAgICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgICAgIHNodXRpbC5ybXRyZWUodGVtcF9kaXIpCiAgICAgICAgICAgICAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgICAgICAgICAgICAgIHBhc3MKCiAgICAgICAgZWxhcHNlZCA9IHRpbWUudGltZSgpIC0gdDAKICAgICAgICBzdGF0dXMgPSAoJyAgJXNPSyVzICAnICUgKEdSRSwgUkVTKSkgaWYgY291bnRzWydlcnJvciddID09IDAgZWxzZSAoJyAgJXNOT0slcyAnICUgKFJFRCwgUkVTKSkKICAgICAgICBzeXMuc3Rkb3V0LndyaXRlKCdcclslc10gRGVjb21waWxlZCAlZC8lZCBSUFlDIGZpbGUocykgaW4gJS4yZnMgWyVzXVxuJyAlICgKICAgICAgICAgICAgc3RhdHVzLCBjb3VudHNbJ29rJ10sIHRvdGFsX3RvZG8sIGVsYXBzZWQsIG1vZGVfbGFiZWwpKQogICAgICAgIHByaW50KCcgICAgICAgICBPSz0lcyVkJXMsIFNLSVA9JXMlZCVzLCBCQURfSEVBREVSPSVzJWQlcywgRVJST1JTPSVzJWQlcycgJSAoCiAgICAgICAgICAgIEdSRSwgY291bnRzWydvayddLCBSRVMsCiAgICAgICAgICAgIENZQSwgY291bnRzWydza2lwJ10sIFJFUywKICAgICAgICAgICAgWUVMLCBjb3VudHNbJ2JhZF9oZWFkZXInXSwgUkVTLAogICAgICAgICAgICBSRUQgaWYgY291bnRzWydlcnJvciddIGVsc2UgR1JFLCBjb3VudHNbJ2Vycm9yJ10sIFJFUykpCiAgICAgICAgc3lzLnN0ZG91dC5mbHVzaCgpCgogICAgICAgIGlmIGxvZ2Y6CiAgICAgICAgICAgIGxvZ2Yud3JpdGUoJ1JQWUMgc3VtbWFyeSAoJXMpOiB0b3RhbD0lZCwgb2s9JWQsIHNraXA9JWQsIGJhZF9oZWFkZXI9JWQsIGVycm9yPSVkICglLjJmcylcbicgJSAoCiAgICAgICAgICAgICAgICBtb2RlX2xhYmVsLCBsZW4oYWxsX2ZpbGVzKSwgY291bnRzWydvayddLCBjb3VudHNbJ3NraXAnXSwgY291bnRzWydiYWRfaGVhZGVyJ10sIGNvdW50c1snZXJyb3InXSwgZWxhcHNlZCkpCiAgICBmaW5hbGx5OgogICAgICAgIGlmIGxvZ2Y6CiAgICAgICAgICAgIGxvZ2YuY2xvc2UoKQoKICAgIHJldHVybiAwIGlmIGNvdW50c1snZXJyb3InXSA9PSAwIGVsc2UgMQoKCmRlZiBtYWluKCk6CiAgICBwYXJzZXIgPSBhcmdwYXJzZS5Bcmd1bWVudFBhcnNlcihkZXNjcmlwdGlvbj0nVW5SZW4gZmFzdCBtdWx0aS1jb3JlIFJQWUMgZHJpdmVyJykKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy0tZGV0ZWN0LXZlcnNpb24nLCBkZXN0PSdkZXRlY3RfdmVyc2lvbicsCiAgICAgICAgICAgICAgICAgICAgICAgIGhlbHA9J0RldGVjdCBSUFlDIFB5dGhvbiB2ZXJzaW9uIGluIEdBTUVESVIgKGV4aXQgMD1QeTIvdjcsIDE9UHkzL3Y4KywgMj1ub25lKScpCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctLWNoZWNrLXBlbmRpbmcnLCBhY3Rpb249J3N0b3JlX3RydWUnLAogICAgICAgICAgICAgICAgICAgICAgICBoZWxwPSdFeGl0IDAgaWYgZGVjb21waWxhdGlvbiBpcyBuZWVkZWQsIG90aGVyd2lzZSAyJykKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy0tZGVjb21waWxlJywgYWN0aW9uPSdzdG9yZV90cnVlJywKICAgICAgICAgICAgICAgICAgICAgICAgaGVscD0nRGVjb21waWxlIGFsbCBSUFlDL1JQWU1DIGZpbGVzIHVuZGVyIEdBTUVESVInKQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLS1nYW1lZGlyJywgZGVmYXVsdD0nZ2FtZScsCiAgICAgICAgICAgICAgICAgICAgICAgIGhlbHA9J1BhdGggdG8gZ2FtZSBkaXJlY3RvcnknKQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLS11bnJweWMtZGlyJywgZGVzdD0ndW5ycHljX2RpcicsIGRlZmF1bHQ9Jy4nLAogICAgICAgICAgICAgICAgICAgICAgICBoZWxwPSdEaXJlY3RvcnkgY29udGFpbmluZyB1bnBhY2tlZCB1bnJweWMucHkgYW5kIGRlY29tcGlsZXIvJykKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy0tY2xvYmJlcicsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsCiAgICAgICAgICAgICAgICAgICAgICAgIGhlbHA9J092ZXJ3cml0ZSBleGlzdGluZyAucnB5IGZpbGVzJykKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy0tbm9iYWNrdXAnLCBhY3Rpb249J3N0b3JlX3RydWUnLAogICAgICAgICAgICAgICAgICAgICAgICBoZWxwPSdEbyBub3QgY3JlYXRlIC5ycHkub3JnIGJhY2t1cHMgYmVmb3JlIG92ZXJ3cml0aW5nJykKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy0tdHJ5LWhhcmRlcicsIGRlc3Q9J3RyeV9oYXJkZXInLCBhY3Rpb249J3N0b3JlX3RydWUnLAogICAgICAgICAgICAgICAgICAgICAgICBoZWxwPSdFbmFibGUgZGVvYmZ1c2NhdGlvbiB3b3JrYXJvdW5kcycpCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctLWluaXQtb2Zmc2V0JywgZGVzdD0naW5pdF9vZmZzZXQnLCBhY3Rpb249J3N0b3JlX3RydWUnLAogICAgICAgICAgICAgICAgICAgICAgICBoZWxwPSdHdWVzcyBpbml0IG9mZnNldCBzdGF0ZW1lbnRzIChmb3IgbGVnYWN5IHVucnB5YyB2MS4zLjIpJykKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy0tcHJvY2Vzc2VzJywgZGVmYXVsdD0wLAogICAgICAgICAgICAgICAgICAgICAgICBoZWxwPSdPdmVycmlkZSB3b3JrZXIgY291bnQgKDA9YXV0byknKQogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLS1sb2dmaWxlJywgZGVmYXVsdD0nJywKICAgICAgICAgICAgICAgICAgICAgICAgaGVscD0nT3B0aW9uYWwgbG9nIGZpbGUgcGF0aCcpCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctLWZvcmNlLXN1YnByb2MnLCBkZXN0PSdmb3JjZV9zdWJwcm9jJywgYWN0aW9uPSdzdG9yZV90cnVlJywKICAgICAgICAgICAgICAgICAgICAgICAgaGVscD0nRm9yY2Ugc3VicHJvY2VzcyBzaGFyZCBwb29sIChmb3IgdGVzdGluZy9zdHJpcHBlZCBQeXRob24pJykKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy0tbXAtc3Bhd24nLCBkZXN0PSdtcF9zcGF3bicsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsCiAgICAgICAgICAgICAgICAgICAgICAgIGhlbHA9YXJncGFyc2UuU1VQUFJFU1MpCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctLXdvcmtlci1zaGFyZCcsIGRlc3Q9J3dvcmtlcl9zaGFyZCcsIGRlZmF1bHQ9JycsCiAgICAgICAgICAgICAgICAgICAgICAgIGhlbHA9YXJncGFyc2UuU1VQUFJFU1MpCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctLXNoYXJkLW91dCcsIGRlc3Q9J3NoYXJkX291dCcsIGRlZmF1bHQ9JycsCiAgICAgICAgICAgICAgICAgICAgICAgIGhlbHA9YXJncGFyc2UuU1VQUFJFU1MpCgogICAgYXJncyA9IHBhcnNlci5wYXJzZV9hcmdzKCkKCiAgICBpZiBhcmdzLmNoZWNrX3BlbmRpbmc6CiAgICAgICAgc3lzLmV4aXQoMCBpZiBfaGFzX3BlbmRpbmdfcnB5YyhhcmdzLmdhbWVkaXIsIGFyZ3MuY2xvYmJlcikgZWxzZSAyKQoKICAgIGlmIGFyZ3MuZGV0ZWN0X3ZlcnNpb246CiAgICAgICAgc3lzLmV4aXQoZGV0ZWN0X3JweWNfdmVyc2lvbihhcmdzLmRldGVjdF92ZXJzaW9uKSkKCiAgICBpZiBhcmdzLndvcmtlcl9zaGFyZDoKICAgICAgICBfcnVuX3dvcmtlcl9zaGFyZChhcmdzKQogICAgICAgIHJldHVybgoKICAgIGlmIGFy"
    <nul set /p="Z3MuZGVjb21waWxlOgogICAgICAgIHN5cy5leGl0KF9kZWNvbXBpbGVfYWxsKGFyZ3MpKQoKICAgIHBhcnNlci5wcmludF9oZWxwKCkKICAgIHN5cy5leGl0KDEpCgoKaWYgX19uYW1lX18gPT0gJ19fbWFpbl9fJzoKICAgIGlmIHN5cy5wbGF0Zm9ybSA9PSAnd2luMzInOgogICAgICAgIHRyeToKICAgICAgICAgICAgZnJvbSBtdWx0aXByb2Nlc3NpbmcgaW1wb3J0IGZyZWV6ZV9zdXBwb3J0CiAgICAgICAgICAgIGZyZWV6ZV9zdXBwb3J0KCkKICAgICAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgICAgICBwYXNzCiAgICBtYWluKCkK"
)

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!decm2.%LNG%!"
set "UNREN_A2=!unren_rpyc_runner!"
call :pwsh_exp
if not exist "!unren_rpyc_runner!" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!FCREATE.%LNG%! !YEL!!unren_rpyc_runner!!RES!. !UNACONT.%LNG%!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    pause>nul|set /p=".       !ANYKEY.%LNG%!..."
    set "UNREN_A1=3"
    call :exitn
)

echo("!PYTHONSYST!" !PYOPTS! -c "!UNREN_PYBOOT!" "!unren_rpyc_runner!" --detect-version "!UNREN_GAMEDIR!" >> "!UNRENLOG!"
"!PYTHONSYST!" !PYOPTS! -c "!UNREN_PYBOOT!" "!unren_rpyc_runner!" --detect-version "!UNREN_GAMEDIR!" 2>> "!UNRENLOG!"
set "rpyc_det=!errorlevel!"

if !rpyc_det! EQU 2 (
    set "UNREN_A1=!SKIP!"
    set "UNREN_A2=!YEL!!NOTFOUND.%LNG%!!RES!"
    set "UNREN_A3="
    call :elog
    goto :decompile_cleanup
)
if !rpyc_det! NEQ 0 if !rpyc_det! NEQ 1 (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!LOGCHK.%LNG%!"
    set "UNREN_A3="
    call :elog
    goto :decompile_cleanup
)

if !OVERWRITE! EQU 0 (
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!decm3.%LNG%!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!ENTERYN.%LNG%! "
    set "UNREN_A2=OSJYN"
    set "UNREN_A3=N"
    set "UNREN_A4=!CTIME!"
    set "UNREN_A5=-rawMsg"
    call :choiceEx
    if not defined UNREN_CHOICE_OK exit /b 1
    if errorlevel 5 (
        set "owrpy=n"
        set "UNREN_A1=!INFO! !YEL!!decm4.%LNG%!!RES!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    ) else (
        set "owrpy=y"
        set "UNREN_A1=!INFO! !YEL!!decm5.%LNG%!!RES!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    )
) else (
    set "owrpy=y"
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!INFO! !YEL!!decm5.%LNG%!!RES!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)

set "UNREN_CLOBBER_FLAG="
if "!owrpy!" == "y" set "UNREN_CLOBBER_FLAG=--clobber"
"!PYTHONSYST!" !PYOPTS! -c "!UNREN_PYBOOT!" "!unren_rpyc_runner!" --check-pending --gamedir "!UNREN_GAMEDIR!" !UNREN_CLOBBER_FLAG! 2>>"!UNRENLOG!"
set "UNREN_PENDING_RC=!errorlevel!"
if !UNREN_PENDING_RC! NEQ 0 (
    set "UNREN_A1=!SKIP!"
    set "UNREN_A2=No RPYC/RPYMC files need decompilation."
    if !UNREN_PENDING_RC! NEQ 2 (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!LOGCHK.%LNG%!"
    )
    set "UNREN_A3="
    call :elog
    del /q "!unren_rpyc_runner!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    goto :eof
)

:: Discover another interpreter only when the bytecode requires it.
set "UNREN_REQUIRED_PYTHON="
if !rpyc_det! EQU 0 if not defined PYTHONV2 set "UNREN_REQUIRED_PYTHON=2"
if !rpyc_det! EQU 1 if not defined PYTHONV3 set "UNREN_REQUIRED_PYTHON=3"
if defined UNREN_REQUIRED_PYTHON call :CheckPythonSystem
set "UNREN_REQUIRED_PYTHON="

set "DEC_UNRPYC_NEW=!UNRPYC_NEW!"
set "DEC_PYTHON=!PYTHONSYST!"
set "DEC_PYOPTS=!PYOPTS!"

if !rpyc_det! EQU 0 (
    if !RENPYVERSION! GEQ 8 (
        set "UNREN_A1=!WARN!"
        set "UNREN_A2=!RED!v2/Py2!RES!,"
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=!INFO! !decm2a.%LNG%! !YEL!v8+!RES!!decm2b.%LNG%!."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        if defined PYTHONV2 (
            set "DEC_UNRPYC_NEW=n"
            set "DEC_PYTHON=!PYTHONV2!"
            set "DEC_PYOPTS=!PYTHONV2OPTS!"
        )
    ) else (
        set "UNREN_A1=!OK!"
        set "UNREN_A2=!YEL!v2/Py2!RES!."
        set "UNREN_A3="
        call :elog
        if defined PYTHONV2 (
            set "DEC_UNRPYC_NEW=n"
            set "DEC_PYTHON=!PYTHONV2!"
            set "DEC_PYOPTS=!PYTHONV2OPTS!"
        )
    )
) else (
    if !RENPYVERSION! LEQ 7 (
        set "UNREN_A1=!WARN!"
        set "UNREN_A2=!RED!v3/Py3!RES!,"
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=!INFO! !decm2a.%LNG%! !YEL!v7-!RES!!decm2b.%LNG%!."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        if defined PYTHONV3 (
            set "DEC_UNRPYC_NEW=y"
            set "DEC_PYTHON=!PYTHONV3!"
            set "DEC_PYOPTS=!PYTHONV3OPTS!"
        )
    ) else (
        set "UNREN_A1=!OK!"
        set "UNREN_A2=!YEL!v3/Py3!RES!."
        set "UNREN_A3="
        call :elog
        if defined PYTHONV3 (
            set "DEC_UNRPYC_NEW=y"
            set "DEC_PYTHON=!PYTHONV3!"
            set "DEC_PYOPTS=!PYTHONV3OPTS!"
        )
    )
)

:: Display all the variables in the log for debugging purpose
set "UNREN_A1=RPYC after detect phase"
call :DisplayVars

if "!DEC_UNRPYC_NEW!" == "n" (
    REM unrpyc by CensoredUsername
    REM https://github.com/CensoredUsername/unrpyc
    REM __title__ = "Unrpyc Legacy for Ren'Py v7 and lower"
    REM __version__ = 'v1.3.2'
    >"!decompcab!.b64" (
        <nul set /p="TVNDRgAAAAAvzAMAAAAAAKvKAwAAAAAAAwEBAA0AAAAAAAAALAAAAAgAAAAAAAAAAIAAgCMgQ29weXJpZ2h0IChjKSAyMDIxLTIwMjQgQ2Vuc29yZWRVc2VybmFtZQojCiMgUGVybWlzc2lvbiBpcyBoZXJlYnkgZ3JhbnRlZCwgZnJlZSBvZiBjaGFyZ2UsIHRvIGFueSBwZXJzb24gb2J0YWluaW5nIGEgY29weQojIG9mIHRoaXMgc29mdHdhcmUgYW5kIGFzc29jaWF0ZWQgZG9jdW1lbnRhdGlvbiBmaWxlcyAodGhlICJTb2Z0d2FyZSIpLCB0byBkZWFsCiMgaW4gdGhlIFNvZnR3YXJlIHdpdGhvdXQgcmVzdHJpY3Rpb24sIGluY2x1ZGluZyB3aXRob3V0IGxpbWl0YXRpb24gdGhlIHJpZ2h0cwojIHRvIHVzZSwgY29weSwgbW9kaWZ5LCBtZXJnZSwgcHVibGlzaCwgZGlzdHJpYnV0ZSwgc3VibGljZW5zZSwgYW5kL29yIHNlbGwKIyBjb3BpZXMgb2YgdGhlIFNvZnR3YXJlLCBhbmQgdG8gcGVybWl0IHBlcnNvbnMgdG8gd2hvbSB0aGUgU29mdHdhcmUgaXMKIyBmdXJuaXNoZWQgdG8gZG8gc28sIHN1YmplY3QgdG8gdGhlIGZvbGxvd2luZyBjb25kaXRpb25zOgojCiMgVGhlIGFib3ZlIGNvcHlyaWdodCBub3RpY2UgYW5kIHRoaXMgcGVybWlzc2lvbiBub3RpY2Ugc2hhbGwgYmUgaW5jbHVkZWQgaW4KIyBhbGwgY29waWVzIG9yIHN1YnN0YW50aWFsIHBvcnRpb25zIG9mIHRoZSBTb2Z0d2FyZS4KIwojIFRIRSBTT0ZUV0FSRSBJUyBQUk9WSURFRCAiQVMgSVMiLCBXSVRIT1VUIFdBUlJBTlRZIE9GIEFOWSBLSU5ELCBFWFBSRVNTIE9SCiMgSU1QTElFRCwgSU5DTFVESU5HIEJVVCBOT1QgTElNSVRFRCBUTyBUSEUgV0FSUkFOVElFUyBPRiBNRVJDSEFOVEFCSUxJVFksCiMgRklUTkVTUyBGT1IgQSBQQVJUSUNVTEFSIFBVUlBPU0UgQU5EIE5PTklORlJJTkdFTUVOVC4gSU4gTk8gRVZFTlQgU0hBTEwgVEhFCiMgQVVUSE9SUyBPUiBDT1BZUklHSFQgSE9MREVSUyBCRSBMSUFCTEUgRk9SIEFOWSBDTEFJTSwgREFNQUdFUyBPUiBPVEhFUgojIExJQUJJTElUWSwgV0hFVEhFUiBJTiBBTiBBQ1RJT04gT0YgQ09OVFJBQ1QsIFRPUlQgT1IgT1RIRVJXSVNFLCBBUklTSU5HIEZST00sCiMgT1VUIE9GIE9SIElOIENPTk5FQ1RJT04gV0lUSCBUSEUgU09GVFdBUkUgT1IgVEhFIFVTRSBPUiBPVEhFUiBERUFMSU5HUyBJTiBUSEUKIyBTT0ZUV0FSRS4KCgoKIyBUaGlzIGZpbGUgY29udGFpbnMgZG9jdW1lbnRlZCBzdHJhdGVnaWVzIHVzZWQgYWdhaW5zdCBrbm93biBvYmZ1c2NhdGlvbiB0ZWNobmlxdWVzIGFuZCBzb21lIG1hY2hpbmVyeQojIHRvIHRlc3QgdGhlbSBhZ2FpbnN0LgoKIyBBcmNoaXRlY3R1cmUgaXMgcHJldHR5IHNpbXBsZS4gVGhlcmUncyBhdCBsZWFzdCB0d28gc3RlcHMgaW4gdW5wYWNraW5nIHRoZSBycHljIGZvcm1hdC4KIyBSUFlDMiBpcyBhbiBhcmNoaXZlIGZvcm1hdCB0aGF0IGNhbiBjb250YWluIG11bHRpcGxlIHN0cmVhbXMgKHJlZmVycmVkIHRvIGFzIHNsb3RzKQojIFRoZSBmaXJzdCBzdGVwIGlzIGV4dHJhY3RpbmcgdGhlIHNsb3QgZnJvbSBpdCwgd2hpY2ggaXMgZG9uZSBieSBvbmUgb2YgdGhlIGV4dHJhY3RvcnMuCiMgVGhlc2UgYWxsIGdpdmUgYSBibG9iIHRoYXQncyBlaXRoZXIgc3RpbGwgemxpYi1jb21wcmVzc2VkIG9yIGp1c3QgdGhlIHJhdyBzbG90CiMgKHNvbWUgbWV0aG9kcyByZWx5IG9uIHRoZSB6bGliIGNvbXByZXNzaW9uIHRvIGZpZ3VyZSBvdXQgdGhlIHNsb3QgbGVuZ3RoKQojIFRoZW4sIHRoZXJlJ3MgMCBvciBtb3JlIHN0ZXBzIG9mIGRlY3J5cHRpbmcgdGhlIGRhdGEgaW4gdGhhdCBzbG90LiBUaGlzIGVuZHMgdXAgb2Z0ZW4KIyBiZWluZyBsYXllcnMgb2YgYmFzZTY0LCBzdHJpbmctZXNjYXBlLCBoZXgtZW5jb2RpbmcsIHpsaWItY29tcHJlc3Npb24sIGV0Yy4KIyBXZSBoYW5kbGUgdGhpcyBieSBqdXN0IHRyeWluZyB0aGVzZSBieSBjaGVja2luZyBpZiB0aGV5IGZpdC4KCmltcG9ydCBiYXNlNjQKaW1wb3J0IG9zCmltcG9ydCBzdHJ1Y3QKaW1wb3J0IHpsaWIKZnJvbSBjb2xsZWN0aW9ucyBpbXBvcnQgQ291bnRlcgpmcm9tIGRlY29tcGlsZXIucmVucHljb21wYXQgaW1wb3J0IHBpY2tsZV9zYWZlX2xvYWRzCgoKIyBFeHRyYWN0b3JzIGFyZSBzaW1wbGUgZnVuY3Rpb25zIG9mIChmb2JqLCBzbG90bm8pIC0+IGJ5dGVzCiMgVGhleSByYWlzZSBWYWx1ZUVycm9yIGlmIHRoZXkgZmFpbApFWFRSQUNUT1JTID0gW10KZGVmIGV4dHJhY3RvcihmKToKICAgIEVYVFJBQ1RPUlMuYXBwZW5kKGYpCiAgICByZXR1cm4gZgoKIyBEZWNyeXB0b3JzIGFyZSBzaW1wbGUgZnVuY3Rpb25zIG9mIChieXRlcywgQ291bnRlcikgLT5ieXRlcwojIFRoZXkgcmV0dXJuIE5vbmUgaWYgdGhleSBmYWlsLiBJZiB0aGV5IHJldHVybiB0aGVpciBpbnB1dCB0aGV5J3JlIGFsc28gY29uc2lkZXJlZCB0byBoYXZlIGZhaWxlZC4KREVDUllQVE9SUyA9IFtdCmRlZiBkZWNyeXB0b3IoZik6CiAgICBERUNSWVBUT1JTLmFwcGVuZChmKQogICAgcmV0dXJuIGYKCgojIEFkZCBnYW1lLXNwZWNpZmljIGN1c3RvbSBleHRyYWN0aW9uIC8gZGVjcnlwdGlvbiBsb2dpYyBoZXJlCgojIEVuZCBvZiBjdXN0b20gZXh0cmFjdGlvbi9kZWNyeXB0aW9uIGxvZ2ljCgoKQGV4dHJhY3RvcgpkZWYgZXh0cmFjdF9zbG90X3JweWMoZiwgc2xvdCk6CiAgICAiIiIKICAgIFNsb3QgZXh0cmFjdG9yIGZvciBhIGZpbGUgdGhhdCdzIGluIHRoZSBhY3R1YWwgcnB5YyBmb3JtYXQKICAgICIiIgogICAgZi5zZWVrKDApCiAgICBkYXRhID0gZi5yZWFkKCkKICAgIGlmIGRhdGFbOjEwXSAhPSBiJ1JFTlBZIFJQQzInOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkluY29ycmVjdCBIZWFkZXIiKQoKICAgIHBvc2l0aW9uID0gMTAKICAgIHNsb3RzID0ge30KCiAgICB3aGlsZSBwb3NpdGlvbiArIDEyIDw9IGxlbihkYXRhKToKICAgICAgICBzbG90aWQsIHN0YXJ0LCBsZW5ndGggPSBzdHJ1Y3QudW5wYWNrKCI8SUlJIiwgZGF0YVtwb3NpdGlvbiA6IHBvc2l0aW9uICsgMTJdKQogICAgICAgIGlmIChzbG90aWQsIHN0YXJ0LCBsZW5ndGgpID09ICgwLCAwLCAwKToKICAgICAgICAgICAgYnJlYWsKCiAgICAgICAgaWYgc3RhcnQgKyBsZW5ndGggPj0gbGVuKGRhdGEpOgogICAgICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCJCcm9rZW4gc2xvdCBlbnRyeSIpCgogICAgICAgIHNsb3RzW3Nsb3RpZF0gPSAoc3RhcnQsIGxlbmd0aCkKICAgICAgICBwb3NpdGlvbiArPSAxMgogICAgZWxzZToKICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCJCcm9rZW4gc2xvdCBoZWFkZXIgc3RydWN0dXJlIikKCiAgICBpZiBzbG90IG5vdCBpbiBzbG90czoKICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCJVbmtub3duIHNsb3QgaWQiKQoKICAgIHN0YXJ0LCBsZW5ndGggPSBzbG90c1tzbG90XQogICAgcmV0dXJuIGRhdGFbc3RhcnQgOiBzdGFydCArIGxlbmd0aF0KCkBleHRyYWN0b3IKZGVmIGV4dHJhY3Rfc2xvdF9sZWdhY3koZiwgc2xvdCk6CiAgICAiIiIKICAgIFNsb3QgZXh0cmFjdG9yIGZvciB0aGUgbGVnYWN5IGZvcm1hdAogICAgIiIiCiAgICBpZiBzbG90ICE9IDE6CiAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigiTGVnYWN5IGZvcm1hdCBvbmx5IHN1cHBvcnRzIDEgc2xvdCIpCgogICAgZi5zZWVrKDApCiAgICBkYXRhID0gZi5yZWFkKCkKCiAgICB0cnk6CiAgICAgICAgZGF0YSA9IHpsaWIuZGVjb21wcmVzcyhkYXRhKQogICAgZXhjZXB0IHpsaWIuZXJyb3I6CiAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigiTGVnYWN5IGZvcm1hdCBkaWQgbm90IGNvbnRhaW4gYSB6bGliIGJsb2IiKQoKICAgIHJldHVybiBkYXRhCgpAZXh0cmFjdG9yCmRlZiBleHRyYWN0X3Nsb3RfaGVhZGVyc2NhbihmLCBzbG90KToKICAgICIiIgogICAgU2xvdCBleHRyYWN0b3IgZm9yIHRoaW5ncyB0aGF0IGNoYW5nZWQgdGhlIG1hZ2ljIGFuZCBzbyBtb3ZlZCB0aGUgaGVhZGVyIGFyb3VuZC4KICAgICIiIgogICAgZi5zZWVrKDApCiAgICBkYXRhID0gZi5yZWFkKCkKCiAgICBwb3NpdGlvbiA9IDAKICAgIHdoaWxlIHBvc2l0aW9uICsgMzYgPCBsZW4oZGF0YSk6CiAgICAgICAgYSxiLGMsZCxlLGYsZyxoLGkgPSBzdHJ1Y3QudW5wYWNrKCI8SUlJSUlJSUlJIiwgZGF0YVtwb3NpdGlvbiA6IHBvc2l0aW9uICsgMzZdKQogICAgICAgIGlmIGEgPT0gMSBhbmQgZCA9PSAyIGFuZCBnID09IDAgYW5kIGIgKyBjID09IGU6CiAgICAgICAgICAgIGJyZWFrOwogICAgICAgIHBvc2l0aW9uICs9IDEKCiAgICBlbHNlOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkNvdWxkbid0IGZpbmQgYSBoZWFkZXIiKQoKICAgIHNsb3RzID0ge30KICAgIHdoaWxlIHBvc2l0aW9uICsgMTIgPD0gbGVuKGRhdGEpOgogICAgICAgIHNsb3RpZCwgc3RhcnQsIGxlbmd0aCA9IHN0cnVjdC51bnBhY2soIjxJSUkiLCBkYXRhW3Bvc2l0aW9uIDogcG9zaXRpb24gKyAxMl0pCiAgICAgICAgaWYgKHNsb3RpZCwgc3RhcnQsIGxlbmd0aCkgPT0gKDAsIDAsIDApOgogICAgICAgICAgICBicmVhawoKICAgICAgICBpZiBzdGFydCArIGxlbmd0aCA+PSBsZW4oZGF0YSk6CiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkJyb2tlbiBzbG90IGVudHJ5IikKCiAgICAgICAgc2xvdHNbc2xvdGlkXSA9IChzdGFydCwgbGVuZ3RoKQogICAgICAgIHBvc2l0aW9uICs9IDEyCiAgICBlbHNlOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkJyb2tlbiBzbG90IGhlYWRlciBzdHJ1Y3R1cmUiKQoKICAgIGlmIHNsb3Qgbm90IGluIHNsb3RzOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIlVua25vd24gc2xvdCBpZCIpCgogICAgc3RhcnQsIGxlbmd0aCA9IHNsb3RzW3Nsb3RdCiAgICByZXR1cm4gZGF0YVtzdGFydCA6IHN0YXJ0ICsgbGVuZ3RoXQoKQGV4dHJhY3RvcgpkZWYgZXh0cmFjdF9zbG90X3psaWJzY2FuKGYsIHNsb3QpOgogICAgIiIiCiAgICBTbG90IGV4dHJhY3RvciBmb3IgdGhpbmdzIHRoYXQgZnVja2VkIHdpdGggdGhlIGhlYWRlciBzdHJ1Y3R1cmUgdG8gdGhlIHBvaW50IHdoZXJlIGl0J3MgZWFzaWVyCiAgICB0byBqdXN0IG5vdCBib3RoZXIgd2l0aCBpdCBhbmQgaW5zdGVhZCB3ZSBqdXN0IGxvb2sgZm9yIHZhbGlkIHpsaWIgY2h1bmtzIGRpcmVjdGx5LgogICAgIiIiCiAgICBmLnNlZWsoMCkKICAgIGRhdGEgPSBmLnJlYWQoKQoKICAgIHN0YXJ0X3Bvc2l0aW9ucyA9IFtdCgogICAgZm9yIGkgaW4gcmFuZ2UobGVuKGRhdGEpIC0gMSk6CiAgICAgICAgaWYgZGF0YVtpXSAhPSAiXHg3OCI6CiAgICAgICAgICAgIGNvbnRpbnVlCgogICAgICAgIGlmIChvcmQoZGF0YVtpXSkgKiAyNTYgKyBvcmQoZGF0YVtpICsgMV0pKSAlIDMxICE9IDA6CiAgICAgICAgICAgIGNvbnRpbnVlCgogICAgICAgIHN0YXJ0X3Bvc2l0aW9ucy5hcHBlbmQoaSkKCiAgICBjaHVua3MgPSBbXQogICAgZm9yIHBvc2l0aW9uIGluIHN0YXJ0X3Bvc2l0aW9uczoKICAgICAgICB0cnk6CiAgICAgICAgICAgIGNodW5rID0gemxpYi5kZWNvbXByZXNzKGRhdGFbcG9zaXRpb246XSkKICAgICAgICBleGNlcHQgemxpYi5lcnJvcjoKICAgICAgICAgICAgY29udGludWUKICAgICAgICBjaHVua3MuYXBwZW5kKGNodW5rKQoKICAgIGlmIHNsb3QgPiBsZW4oY2h1bmtzKToKICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCJabGlic2NhbiBkaWQgbm90IGZpbmQgZW5vdWdoIGNodW5rcyIpCgogICAgcmV0dXJuIGNodW5rc1tzbG90IC0gMV0KCgpAZGVjcnlwdG9y"
        <nul set /p="CmRlZiBkZWNyeXB0X3psaWIoZGF0YSwgY291bnQpOgogICAgdHJ5OgogICAgICAgIGluZmxhdGVyID0gemxpYi5kZWNvbXByZXNzb2JqKCkKICAgICAgICByZXN1bHQgPSBpbmZsYXRlci5kZWNvbXByZXNzKGRhdGEsIDUzNjg3MDkxMykKICAgICAgICBpZiBsZW4ocmVzdWx0KSA+IDUzNjg3MDkxMiBvciBpbmZsYXRlci51bmNvbnN1bWVkX3RhaWw6CiAgICAgICAgICAgIHJldHVybiBOb25lCiAgICAgICAgdGFpbCA9IGluZmxhdGVyLmZsdXNoKCkKICAgICAgICBpZiBsZW4ocmVzdWx0KSArIGxlbih0YWlsKSA+IDUzNjg3MDkxMjoKICAgICAgICAgICAgcmV0dXJuIE5vbmUKICAgICAgICByZXR1cm4gcmVzdWx0ICsgdGFpbAogICAgZXhjZXB0IHpsaWIuZXJyb3I6CiAgICAgICAgcmV0dXJuIE5vbmUKCkBkZWNyeXB0b3IKZGVmIGRlY3J5cHRfaGV4KGRhdGEsIGNvdW50KToKICAgIGlmIG5vdCBhbGwoaSBpbiAiYWJjZGVmQUJDREVGMDEyMzQ1Njc4OSIgZm9yIGkgaW4gY291bnQua2V5cygpKToKICAgICAgICByZXR1cm4gTm9uZQogICAgdHJ5OgogICAgICAgIHJldHVybiBkYXRhLmRlY29kZSgiaGV4IikKICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgcmV0dXJuIE5vbmUKCkBkZWNyeXB0b3IKZGVmIGRlY3J5cHRfYmFzZTY0KGRhdGEsIGNvdW50KToKICAgIGlmIG5vdCBhbGwoaSBpbiAiYWJjZGVmZ2hpamtsbW5vcHFyc3R1dnd4eXpBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWjAxMjM0NTY3ODkrLz1cbiIgZm9yIGkgaW4gY291bnQua2V5cygpKToKICAgICAgICByZXR1cm4gTm9uZQogICAgdHJ5OgogICAgICAgIHJldHVybiBiYXNlNjQuYjY0ZGVjb2RlKGRhdGEpCiAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgIHJldHVybiBOb25lCgpAZGVjcnlwdG9yCmRlZiBkZWNyeXB0X3N0cmluZ19lc2NhcGUoZGF0YSwgY291bnQpOgogICAgaWYgbm90IGFsbChvcmQoaSkgPj0gMHgyMCBhbmQgb3JkKGkpIDwgMHg4MCBmb3IgaSBpbiBjb3VudC5rZXlzKCkpOgogICAgICAgIHJldHVybiBOb25lCiAgICB0cnk6CiAgICAgICAgbmV3ZGF0YSA9IGRhdGEuZGVjb2RlKCJzdHJpbmctZXNjYXBlIikKICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgcmV0dXJuIE5vbmUKICAgIGlmIG5ld2RhdGEgPT0gZGF0YToKICAgICAgICByZXR1cm4gTm9uZQogICAgcmV0dXJuIG5ld2RhdGEKCgpkZWYgYXNzZXJ0X2lzX25vcm1hbF9ycHljKGYpOgogICAgIiIiCiAgICBBbmFseXplIHRoZSBzdHJ1Y3R1cmUgb2YgYSBzaW5nbGUgcnB5YyBmaWxlIG9iamVjdCBmb3IgY29ycmVjdG5lc3MuCiAgICBEb2VzIG5vdCBhY3R1YWxseSBzYXkgYW55dGhpbmcgYWJvdXQgdGhlIF9jb250ZW50c18gb2YgdGhhdCBzZWN0aW9uLCBqdXN0IHRoYXQgd2Ugd2VyZSBhYmxlCiAgICB0byBzbGljZSBpdCBvdXQgb2YgdGhlcmUuCgogICAgSWYgc3VjY2VzZnVsLCByZXR1cm5zIHRoZSB1bmNvbXByZXNzZWQgY29udGVudHMgb2YgdGhlIGZpcnN0IHN0b3JhZ2Ugc2xvdC4KICAgICIiIgoKICAgIGYuc2VlaygwKQogICAgaGVhZGVyID0gZi5yZWFkKDEwMjQpCiAgICBmLnNlZWsoMCkKCiAgICBpZiBoZWFkZXJbOjEwXSAhPSBiJ1JFTlBZIFJQQzInOgogICAgICAgICMgZWl0aGVyIGxlZ2FjeSwgb3Igc29tZW9uZSBtZXNzZWQgd2l0aCB0aGUgaGVhZGVyCgogICAgICAgICMgYXNzdW1pbmcgbGVnYWN5LCBzZWUgaWYgdGhpcyB0aGluZyBpcyBhIHZhbGlkIHpsaWIgYmxvYgogICAgICAgIHJhd19kYXRhID0gZi5yZWFkKCkKICAgICAgICBmLnNlZWsoMCkKCiAgICAgICAgdHJ5OgogICAgICAgICAgICB1bmNvbXByZXNzZWQgPSB6bGliLmRlY29tcHJlc3MocmF3X2RhdGEpCiAgICAgICAgZXhjZXB0IHpsaWIuZXJyb3I6CiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkRpZCBub3QgZmluZCBSRU5QWSBSUEMyIGhlYWRlciwgYnV0IGludGVycHJldGF0aW9uIGFzIGxlZ2FjeSBmaWxlIGZhaWxlZCIpCgogICAgICAgIHJldHVybiB1bmNvbXByZXNzZWQKCgogICAgZWxzZToKICAgICAgICBpZiBsZW4oaGVhZGVyKSA8IDQ2OgogICAgICAgICAgICAjIDEwIGJ5dGVzIGhlYWRlciArIDQgKiA5IGJ5dGVzIGNvbnRlbnQgdGFibGUKICAgICAgICAgICAgcmV0dXJuIFZhbHVlRXJyb3IoIkZpbGUgdG9vIHNob3J0IikKCiAgICAgICAgYSxiLGMsZCxlLGYsZyxoLGkgPSBzdHJ1Y3QudW5wYWNrKCI8SUlJSUlJSUlJIiwgaGVhZGVyWzEwOiA0Nl0pCgogICAgICAgICMgZG9lcyB0aGUgaGVhZGVyIGZvcm1hdCBtYXRjaCBkZWZhdWx0IHJlbidweSBnZW5lcmF0ZWQgZmlsZXM/CiAgICAgICAgaWYgbm90IChhID09IDEgYW5kIGIgPT0gNDYgYW5kIGQgPT0gMiBhbmQgKGcsIGgsIGkpID09ICgwLCAwLCAwKSBhbmQgYiArIGMgPT0gZSk6CiAgICAgICAgICAgIHJldHVybiBWYWx1ZUVycm9yKCJIZWFkZXIgZGF0YSBpcyBhYm5vcm1hbCwgZGlkIHRoZSBmb3JtYXQgZ2FpbiBleHRyYSBmaWVsZHM/IikKCiAgICAgICAgZi5zZWVrKGIpCiAgICAgICAgcmF3X2RhdGEgPSBmLnJlYWQoYykKICAgICAgICBmLnNlZWsoMCkKICAgICAgICBpZiBsZW4ocmF3X2RhdGEpICE9IGM6CiAgICAgICAgICAgIHJldHVybiBWYWx1ZUVycm9yKCJIZWFkZXIgZGF0YSBpcyBpbmNvbXBhdGlibGUgd2l0aCBmaWxlIGxlbmd0aCIpCgogICAgICAgIHRyeToKICAgICAgICAgICAgdW5jb21wcmVzc2VkID0gemxpYi5kZWNvbXByZXNzKHJhd19kYXRhKQogICAgICAgIGV4Y2VwdCB6bGliLmVycm9yOgogICAgICAgICAgICByZXR1cm4gVmFsdWVFcnJvcigiU2xvdCAxIGRpZCBub3QgY29udGFpbiBhIHpsaWIgYmxvYiIpCgogICAgICAgIGlmIG5vdCB1bmNvbXByZXNzZWQuZW5kc3dpdGgoIi4iKToKICAgICAgICAgICAgcmV0dXJuIFZhbHVlRXJyb3IoIlNsb3QgMSBkaWQgbm90IGNvbnRhaW4gYSBzaW1wbGUgcGlja2xlIikKCiAgICAgICAgcmV0dXJuIHVuY29tcHJlc3NlZAoKCmRlZiByZWFkX2FzdChmLCBjb250ZXh0KToKICAgIGRpYWdub3NpcyA9IFsiQXR0ZW1wdGluZyB0byBkZW9iZnVzY2F0ZSBmaWxlOiJdCgogICAgcmF3X2RhdGFzID0gc2V0KCkKCiAgICBmb3IgZXh0cmFjdG9yIGluIEVYVFJBQ1RPUlM6CiAgICAgICAgdHJ5OgogICAgICAgICAgICBkYXRhID0gZXh0cmFjdG9yKGYsIDEpCiAgICAgICAgZXhjZXB0IFZhbHVlRXJyb3IgYXMgZToKICAgICAgICAgICAgZGlhZ25vc2lzLmFwcGVuZCgic3RyYXRlZ3kgJXMgZmFpbGVkOiAlcyIgJSAoZXh0cmFjdG9yLl9fbmFtZV9fLCBlLm1lc3NhZ2UpKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIGRpYWdub3Npcy5hcHBlbmQoInN0cmF0ZWd5ICVzIHN1Y2Nlc3MiICUgZXh0cmFjdG9yLl9fbmFtZV9fKQogICAgICAgICAgICByYXdfZGF0YXMuYWRkKGRhdGEpCgogICAgaWYgbm90IHJhd19kYXRhczoKICAgICAgICBkaWFnbm9zaXMuYXBwZW5kKCJBbGwgc3RyYXRlZ2llcyBmYWlsZWQuIFVuYWJsZSB0byBleHRyYWN0IGRhdGEiKQogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIlxuIi5qb2luKGRpYWdub3NpcykpCgogICAgaWYgbGVuKHJhd19kYXRhcykgIT0gMToKICAgICAgICBkaWFnbm9zaXMuYXBwZW5kKCJTdHJhdGVnaWVzIHByb2R1Y2VkIGRpZmZlcmVudCByZXN1bHRzLiBUcnlpbmcgYWxsIG9wdGlvbnMiKQoKICAgIGRhdGEgPSBOb25lCiAgICBmb3IgcmF3X2RhdGEgaW4gcmF3X2RhdGFzOgogICAgICAgIHRyeToKICAgICAgICAgICAgZGF0YSwgc3RtdHMsIGQgPSB0cnlfZGVjcnlwdF9zZWN0aW9uKHJhd19kYXRhKQogICAgICAgIGV4Y2VwdCBWYWx1ZUVycm9yIGFzIGU6CiAgICAgICAgICAgIGRpYWdub3Npcy5hcHBlbmQoZS5tZXNzYWdlKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIGRpYWdub3Npcy5leHRlbmQoZCkKICAgICAgICAgICAgY29udGV4dC5sb2coIlxuIi5qb2luKGRpYWdub3NpcykpCiAgICAgICAgICAgIHJldHVybiBzdG10cwoKICAgIGRpYWdub3Npcy5hcHBlbmQoIkFsbCBzdHJhdGVnaWVzIGZhaWxlZC4gVW5hYmxlIHRvIGRlb2JmdXNjYXRlIGRhdGEiKQogICAgcmFpc2UgVmFsdWVFcnJvcigiXG4iLmpvaW4oZGlhZ25vc2lzKSkKCgpkZWYgdHJ5X2RlY3J5cHRfc2VjdGlvbihyYXdfZGF0YSk6CiAgICBkaWFnbm9zaXMgPSBbXQoKICAgIGxheWVycyA9IDAKICAgIHdoaWxlIGxheWVycyA8IDEwOgogICAgICAgICMgY2FuIHdlIGxvYWQgaXQgeWV0PwogICAgICAgIHRyeToKICAgICAgICAgICAgZGF0YSwgc3RtdHMgPSBwaWNrbGVfc2FmZV9sb2FkcyhyYXdfZGF0YSkKICAgICAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgICAgICBwYXNzCiAgICAgICAgZWxzZToKICAgICAgICAgICAgcmV0dXJuIGRhdGEsIHN0bXRzLCBkaWFnbm9zaXMKCiAgICAgICAgbGF5ZXJzICs9IDEKICAgICAgICBjb3VudCA9IENvdW50ZXIocmF3X2RhdGEpCgogICAgICAgIGZvciBkZWNyeXB0b3IgaW4gREVDUllQVE9SUzoKICAgICAgICAgICAgbmV3ZGF0YSA9IGRlY3J5cHRvcihyYXdfZGF0YSwgY291bnQpCiAgICAgICAgICAgIGlmIG5ld2RhdGEgaXMgTm9uZToKICAgICAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICByYXdfZGF0YSA9IG5ld2RhdGEKICAgICAgICAgICAgICAgIGRpYWdub3Npcy5hcHBlbmQoInBlcmZvcm1lZCBhIHJvdW5kIG9mICVzIiAlIGRlY3J5cHRvci5fX25hbWVfXykKICAgICAgICAgICAgICAgIGJyZWFrCiAgICAgICAgZWxzZToKICAgICAgICAgICAgYnJlYWsKCiAgICBkaWFnbm9zaXMuYXBwZW5kKCJEaWQgbm90IGtub3cgaG93IHRvIGRlY3J5cHQgZGF0YS4iKQogICAgcmFpc2UgVmFsdWVFcnJvcigiXG4iLmpvaW4oZGlhZ25vc2lzKSkKIyEvdXNyL2Jpbi9lbnYgcHl0aG9uMgoKIyBDb3B5cmlnaHQgKGMpIDIwMTItMjAyNCBZdXJpIEsuIFNjaGxlc25lciwgQ2Vuc29yZWRVc2VybmFtZSwgSmFja21jYmFybgojCiMgUGVybWlzc2lvbiBpcyBoZXJlYnkgZ3JhbnRlZCwgZnJlZSBvZiBjaGFyZ2UsIHRvIGFueSBwZXJzb24gb2J0YWluaW5nIGEgY29weQojIG9mIHRoaXMgc29mdHdhcmUgYW5kIGFzc29jaWF0ZWQgZG9jdW1lbnRhdGlvbiBmaWxlcyAodGhlICJTb2Z0d2FyZSIpLCB0byBkZWFsCiMgaW4gdGhlIFNvZnR3YXJlIHdpdGhvdXQgcmVzdHJpY3Rpb24sIGluY2x1ZGluZyB3aXRob3V0IGxpbWl0YXRpb24gdGhlIHJpZ2h0cwojIHRvIHVzZSwgY29weSwgbW9kaWZ5LCBtZXJnZSwgcHVibGlzaCwgZGlzdHJpYnV0ZSwgc3VibGljZW5zZSwgYW5kL29yIHNlbGwKIyBjb3BpZXMgb2YgdGhlIFNvZnR3YXJlLCBhbmQgdG8gcGVybWl0IHBlcnNvbnMgdG8gd2hvbSB0aGUgU29mdHdhcmUgaXMKIyBmdXJuaXNoZWQgdG8gZG8gc28sIHN1YmplY3QgdG8gdGhlIGZvbGxvd2luZyBjb25kaXRpb25zOgojCiMgVGhlIGFib3ZlIGNvcHlyaWdodCBub3RpY2UgYW5kIHRoaXMgcGVybWlzc2lvbiBub3RpY2Ugc2hhbGwgYmUgaW5jbHVkZWQgaW4KIyBhbGwgY29waWVzIG9yIHN1YnN0YW50aWFsIHBvcnRpb25zIG9mIHRoZSBTb2Z0d2FyZS4KIwojIFRIRSBTT0ZUV0FSRSBJUyBQUk9WSURFRCAiQVMgSVMiLCBXSVRIT1VUIFdBUlJBTlRZIE9GIEFOWSBLSU5ELCBFWFBSRVNTIE9SCiMgSU1QTElFRCwgSU5DTFVESU5HIEJVVCBOT1QgTElNSVRFRCBUTyBUSEUgV0FSUkFOVElFUyBPRiBNRVJDSEFOVEFCSUxJVFksCiMgRklUTkVTUyBGT1Ig"
        <nul set /p="QSBQQVJUSUNVTEFSIFBVUlBPU0UgQU5EIE5PTklORlJJTkdFTUVOVC4gSU4gTk8gRVZFTlQgU0hBTEwgVEhFCiMgQVVUSE9SUyBPUiBDT1BZUklHSFQgSE9MREVSUyBCRSBMSUFCTEUgRk9SIEFOWSBDTEFJTSwgREFNQUdFUyBPUiBPVEhFUgojIExJQUJJTElUWSwgV0hFVEhFUiBJTiBBTiBBQ1RJT04gT0YgQ09OVFJBQ1QsIFRPUlQgT1IgT1RIRVJXSVNFLCBBUklTSU5HIEZST00sCiMgT1VUIE9GIE9SIElOIENPTk5FQ1RJT04gV0lUSCBUSEUgU09GVFdBUkUgT1IgVEhFIFVTRSBPUiBPVEhFUiBERUFMSU5HUyBJTiBUSEUKIyBTT0ZUV0FSRS4KCl9fdGl0bGVfXyA9ICJVbnJweWMiCl9fdmVyc2lvbl9fID0gJ3YxLjMuMicKX191cmxfXyA9ICJodHRwczovL2dpdGh1Yi5jb20vQ2Vuc29yZWRVc2VybmFtZS91bnJweWMiCgoKaW1wb3J0IGFyZ3BhcnNlCmltcG9ydCBjb2RlY3MKaW1wb3J0IGdsb2IKaW1wb3J0IGl0ZXJ0b29scwpmcm9tIG9wZXJhdG9yIGltcG9ydCBpdGVtZ2V0dGVyCmZyb20gb3MgaW1wb3J0IHBhdGgsIHdhbGsKaW1wb3J0IHN0cnVjdAppbXBvcnQgc3lzCmltcG9ydCB0cmFjZWJhY2sKaW1wb3J0IHpsaWIKCnRyeToKICAgIGZyb20gbXVsdGlwcm9jZXNzaW5nIGltcG9ydCBQb29sLCBjcHVfY291bnQKZXhjZXB0IEltcG9ydEVycm9yOgogICAgIyBNb2NrIHJlcXVpcmVkIHN1cHBvcnQgd2hlbiBtdWx0aXByb2Nlc3NpbmcgaXMgdW5hdmFpbGFibGUKICAgIGRlZiBjcHVfY291bnQoKToKICAgICAgICByZXR1cm4gMQoKaW1wb3J0IGRlY29tcGlsZXIKaW1wb3J0IGRlb2JmdXNjYXRlCmZyb20gZGVjb21waWxlciBpbXBvcnQgYXN0ZHVtcCwgdHJhbnNsYXRlCmZyb20gZGVjb21waWxlci5yZW5weWNvbXBhdCBpbXBvcnQgKHBpY2tsZV9zYWZlX2xvYWRzLCBwaWNrbGVfc2FmZV9kdW1wcywgcGlja2xlX2xvYWRzKQoKCmNsYXNzIENvbnRleHQ6CiAgICBkZWYgX19pbml0X18oc2VsZik6CiAgICAgICAgIyBsaXN0IG9mIGxvZyBsaW5lcyB0byBwcmludAogICAgICAgIHNlbGYubG9nX2NvbnRlbnRzID0gW10KCiAgICAgICAgIyBhbnkgZXhjZXB0aW9uIHRoYXQgb2NjdXJyZWQKICAgICAgICBzZWxmLmVycm9yID0gTm9uZQoKCiAgICAgICAgIyBzdGF0ZSBvZiB3aGF0IGNhc2Ugd2FzIGVuY291bnRlcmVkCiAgICAgICAgIyBvcHRpb25zOgogICAgICAgICMgICAgIGVycm9yOiAgICAgIChkZWZhdWx0KSBhbiB1bmV4cGVjdGVkIGV4Y2VwdGlvbiB3YXMgcmFpc2VkCiAgICAgICAgIyAgICAgb2s6ICAgICAgICAgdGhlIHByb2Nlc3MgY29uY2x1ZGVkIHN1Y2Nlc3NmdWxseQogICAgICAgICMgICAgIGJhZF9oZWFkZXI6IHRoZSBnaXZlbiBmaWxlIGNhbm5vdCBiZSBwYXJzZWQgYXMgYSBub3JtYWwgcnB5YyBmaWxlCiAgICAgICAgIyAgICAgc2tpcDogICAgICAgdGhlIGdpdmVuIGZpbGUgd2FzIHNraXBwZWQgZHVlIHRvIGEgcHJlZXhpc3Rpbmcgb3V0cHV0IGZpbGUKICAgICAgICBzZWxmLnN0YXRlID0gImVycm9yIgoKICAgICAgICAjIHJldHVybiB2YWx1ZSBmcm9tIHRoZSB3b3JrZXIsIGlmIGFueQogICAgICAgIHNlbGYudmFsdWUgPSBOb25lCgogICAgZGVmIGxvZyhzZWxmLCBtZXNzYWdlKToKICAgICAgICBzZWxmLmxvZ19jb250ZW50cy5hcHBlbmQobWVzc2FnZSkKCiAgICBkZWYgc2V0X2Vycm9yKHNlbGYsIGVycm9yKToKICAgICAgICBzZWxmLmVycm9yID0gZXJyb3IKCiAgICBkZWYgc2V0X3N0YXRlKHNlbGYsIHN0YXRlKToKICAgICAgICBzZWxmLnN0YXRlID0gc3RhdGUKCiAgICBkZWYgc2V0X3Jlc3VsdChzZWxmLCB2YWx1ZSk6CiAgICAgICAgc2VsZi52YWx1ZSA9IHZhbHVlCgoKY2xhc3MgQmFkUnB5Y0V4Y2VwdGlvbihFeGNlcHRpb24pOgogICAgIiIiRXhjZXB0aW9uIHJhaXNlZCB3aGVuIHdlIGNvdWxkbid0IHBhcnNlIHRoZSBycHljIGFyY2hpdmUgZm9ybWF0IiIiCiAgICBwYXNzCgoKIyBBUEkKCmRlZiByZWFkX2FzdF9mcm9tX2ZpbGUoaW5fZmlsZSwgY29udGV4dCk6CiAgICAjIFJlYWRzIHJweWMgdjEgb3IgdjIgZmlsZQogICAgIyB2MSBmaWxlcyBhcmUganVzdCBhIHpsaWIgY29tcHJlc3NlZCBwaWNrbGUgYmxvYiBjb250YWluaW5nIHNvbWUgZGF0YSBhbmQgdGhlIGFzdAogICAgIyB2MiBmaWxlcyBjb250YWluIGEgYmFzaWMgYXJjaGl2ZSBzdHJ1Y3R1cmUgdGhhdCBjYW4gYmUgcGFyc2VkIHRvIGZpbmQgdGhlIHNhbWUgYmxvYgogICAgcmF3X2NvbnRlbnRzID0gaW5fZmlsZS5yZWFkKCkKICAgIGZpbGVfc3RhcnQgPSByYXdfY29udGVudHNbOjUwXQoKICAgIGlmIG5vdCByYXdfY29udGVudHMuc3RhcnRzd2l0aCgiUkVOUFkgUlBDMiIpOgogICAgICAgICMgaWYgdGhlIGhlYWRlciBpc24ndCBwcmVzZW50LCBpdCBzaG91bGQgYmUgYSBSUFlDIFYxIGZpbGUsIHdoaWNoIGlzIGp1c3QgdGhlIGJsb2IKICAgICAgICBjb250ZW50cyA9IHJhd19jb250ZW50cwoKICAgIGVsc2U6CiAgICAgICAgIyBwYXJzZSB0aGUgYXJjaGl2ZSBzdHJ1Y3R1cmUKICAgICAgICBwb3NpdGlvbiA9IDEwCiAgICAgICAgY2h1bmtzID0ge30KICAgICAgICBoYXZlX2Vycm9yZWQgPSBGYWxzZQoKICAgICAgICBmb3IgZXhwZWN0ZWRfc2xvdCBpbiB4cmFuZ2UoMSwgMHg3RkZGRkZGRik6CiAgICAgICAgICAgIHNsb3QsIHN0YXJ0LCBsZW5ndGggPSBzdHJ1Y3QudW5wYWNrKCJJSUkiLCByYXdfY29udGVudHNbcG9zaXRpb246IHBvc2l0aW9uICsgMTJdKQoKICAgICAgICAgICAgaWYgc2xvdCA9PSAwOgogICAgICAgICAgICAgICAgYnJlYWsKCiAgICAgICAgICAgIGlmIHNsb3QgIT0gZXhwZWN0ZWRfc2xvdCBhbmQgbm90IGhhdmVfZXJyb3JlZDoKICAgICAgICAgICAgICAgIGhhdmVfZXJyb3JlZCA9IFRydWUKCiAgICAgICAgICAgICAgICBjb250ZXh0LmxvZygKICAgICAgICAgICAgICAgICAgICAiV2FybmluZzogRW5jb3VudGVyZWQgYW4gdW5leHBlY3RlZCBzbG90IHN0cnVjdHVyZS4gSXQgaXMgcG9zc2libGUgdGhlIFxuIgogICAgICAgICAgICAgICAgICAgICIgICAgZmlsZSBoZWFkZXIgc3RydWN0dXJlIGhhcyBiZWVuIGNoYW5nZWQuIikKCiAgICAgICAgICAgIHBvc2l0aW9uICs9IDEyCgogICAgICAgICAgICBjaHVua3Nbc2xvdF0gPSByYXdfY29udGVudHNbc3RhcnQ6IHN0YXJ0ICsgbGVuZ3RoXQoKICAgICAgICBpZiBub3QgMSBpbiBjaHVua3M6CiAgICAgICAgICAgIGNvbnRleHQuc2V0X3N0YXRlKCdiYWRfaGVhZGVyJykKICAgICAgICAgICAgcmFpc2UgQmFkUnB5Y0V4Y2VwdGlvbigKICAgICAgICAgICAgICAgICJVbmFibGUgdG8gZmluZCB0aGUgcmlnaHQgc2xvdCB0byBsb2FkIGZyb20gdGhlIHJweWMgZmlsZS4gVGhlIGZpbGUgaGVhZGVyICIKICAgICAgICAgICAgICAgICJzdHJ1Y3R1cmUgaGFzIGJlZW4gY2hhbmdlZC4gRmlsZSBoZWFkZXI6ICVzIiAlIGZpbGVfc3RhcnQpCgogICAgICAgIGNvbnRlbnRzID0gY2h1bmtzWzFdCgogICAgdHJ5OgogICAgICAgIGluZmxhdGVyID0gemxpYi5kZWNvbXByZXNzb2JqKCkKICAgICAgICBleHBhbmRlZCA9IGluZmxhdGVyLmRlY29tcHJlc3MoY29udGVudHMsIDUzNjg3MDkxMykKICAgICAgICBpZiBsZW4oZXhwYW5kZWQpID4gNTM2ODcwOTEyIG9yIGluZmxhdGVyLnVuY29uc3VtZWRfdGFpbDoKICAgICAgICAgICAgcmFpc2UgemxpYi5lcnJvcignZGVjb21wcmVzc2VkIFJQWUMgZGF0YSBleGNlZWRzIDUxMiBNaUIgc2FmZXR5IGxpbWl0JykKICAgICAgICB0YWlsID0gaW5mbGF0ZXIuZmx1c2goKQogICAgICAgIGlmIGxlbihleHBhbmRlZCkgKyBsZW4odGFpbCkgPiA1MzY4NzA5MTI6CiAgICAgICAgICAgIHJhaXNlIHpsaWIuZXJyb3IoJ2RlY29tcHJlc3NlZCBSUFlDIGRhdGEgZXhjZWVkcyA1MTIgTWlCIHNhZmV0eSBsaW1pdCcpCiAgICAgICAgY29udGVudHMgPSBleHBhbmRlZCArIHRhaWwKICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgY29udGV4dC5zZXRfc3RhdGUoJ2JhZF9oZWFkZXInKQogICAgICAgIHJhaXNlIEJhZFJweWNFeGNlcHRpb24oCiAgICAgICAgICAgICJEaWQgbm90IGZpbmQgYSB6bGliIGNvbXByZXNzZWQgYmxvYiB3aGVyZSBpdCB3YXMgZXhwZWN0ZWQuIEVpdGhlciB0aGUgaGVhZGVyIGhhcyBiZWVuICIKICAgICAgICAgICAgIm1vZGlmaWVkIG9yIHRoZSBmaWxlIHN0cnVjdHVyZSBoYXMgYmVlbiBjaGFuZ2VkLiBGaWxlIGhlYWRlcjogJXMiICUgZmlsZV9zdGFydCkKCiAgICBfLCBzdG10cyA9IHBpY2tsZV9zYWZlX2xvYWRzKGNvbnRlbnRzKQogICAgcmV0dXJuIHN0bXRzCgoKZGVmIGdldF9hc3QoaW5fZmlsZSwgdHJ5X2hhcmRlciwgY29udGV4dCk6CiAgICAiIiIKICAgIE9wZW5zIHRoZSBycHljIGZpbGUgYXQgcGF0aCBpbl9maWxlIHRvIGxvYWQgdGhlIGNvbnRhaW5lZCBBU1QuCiAgICBJZiB0cnlfaGFyZGVyIGlzIFRydWUsIGFuIGF0dGVtcHQgd2lsbCBiZSBtYWRlIHRvIHdvcmsgYXJvdW5kIG9iZnVzY2F0aW9uIHRlY2huaXF1ZXMuCiAgICBFbHNlLCBpdCBpcyBsb2FkZWQgYXMgYSBub3JtYWwgcnB5YyBmaWxlLgogICAgIiIiCiAgICB3aXRoIG9wZW4oaW5fZmlsZSwgJ3JiJykgYXMgaW5fZmlsZToKICAgICAgICBpZiB0cnlfaGFyZGVyOgogICAgICAgICAgICBhc3QgPSBkZW9iZnVzY2F0ZS5yZWFkX2FzdChpbl9maWxlLCBjb250ZXh0KQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIGFzdCA9IHJlYWRfYXN0X2Zyb21fZmlsZShpbl9maWxlLCBjb250ZXh0KQogICAgcmV0dXJuIGFzdAoKCmRlZiBkZWNvbXBpbGVfcnB5YyhpbnB1dF9maWxlbmFtZSwgY29udGV4dCwgb3ZlcndyaXRlPUZhbHNlLCB0cnlfaGFyZGVyPUZhbHNlLCBkdW1wPUZhbHNlLAogICAgICAgICAgICAgICAgICAgZGVjb21waWxlX3B5dGhvbj1GYWxzZSwgY29tcGFyYWJsZT1GYWxzZSwgbm9fcHlleHByPUZhbHNlLCB0cmFuc2xhdG9yPU5vbmUsCiAgICAgICAgICAgICAgICAgICB0YWdfb3V0c2lkZV9ibG9jaz1GYWxzZSwgaW5pdF9vZmZzZXQ9RmFsc2UsIHNsX2N1c3RvbV9uYW1lcz1Ob25lKToKCiAgICAjIE91dHB1dCBmaWxlbmFtZSBpcyBpbnB1dCBmaWxlbmFtZSBidXQgd2l0aCAucnB5IGV4dGVuc2lvbgogICAgZmlsZXBhdGgsIGV4dCA9IHBhdGguc3BsaXRleHQoaW5wdXRfZmlsZW5hbWUpCiAgICBpZiBkdW1wOgogICAgICAgIG91dF9maWxlbmFtZSA9IGZpbGVwYXRoICsgIi50eHQiCiAgICBlbGlmIGV4dCA9PSAiLnJweW1jIjoKICAgICAgICBvdXRfZmlsZW5hbWUgPSBmaWxlcGF0aCArICIucnB5bSIKICAgIGVsc2U6CiAgICAgICAgb3V0X2ZpbGVuYW1lID0gZmlsZXBhdGggKyAiLnJweSIKCiAgICBpZiBub3Qgb3ZlcndyaXRlIGFuZCBwYXRoLmV4aXN0cyhvdXRfZmlsZW5hbWUpOgogICAgICAgIGNvbnRleHQubG9nKCdTa2lwcGluZyAlcy4gJXMgYWxyZWFkeSBleGlzdHMuJyAlIChpbnB1dF9maWxlbmFtZSwgb3V0X2ZpbGVuYW1lKSkKICAgICAgICBjb250ZXh0LnNldF9zdGF0ZSgnc2tpcCcpCiAgICAgICAgcmV0dXJuCgogICAgY29udGV4dC5sb2coJ0RlY29tcGlsaW5nICVzIHRvICVzIC4uLicgJSAoaW5wdXRfZmlsZW5hbWUsIG91dF9maWxlbmFtZSkpCiAgICBhc3QgPSBnZXRfYXN0KGlucHV0X2ZpbGVuYW1lLCB0cnlfaGFyZGVyLCBjb250ZXh0KQoKICAgIHdpdGggY29kZWNzLm9wZW4ob3V0X2ZpbGVuYW1lLCAndycsIGVuY29kaW5nPSd1dGYtOCcpIGFzIG91dF9maWxlOgogICAgICAgIGlmIGR1bXA6CiAg"
        <nul set /p="ICAgICAgICAgIGFzdGR1bXAucHByaW50KG91dF9maWxlLCBhc3QsIGRlY29tcGlsZV9weXRob249ZGVjb21waWxlX3B5dGhvbiwgY29tcGFyYWJsZT1jb21wYXJhYmxlLAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBub19weWV4cHI9bm9fcHlleHByKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIG9wdGlvbnMgPSBkZWNvbXBpbGVyLk9wdGlvbnMobG9nPWNvbnRleHQubG9nX2NvbnRlbnRzLCBkZWNvbXBpbGVfcHl0aG9uPWRlY29tcGlsZV9weXRob24sIHRyYW5zbGF0b3I9dHJhbnNsYXRvciwKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICB0YWdfb3V0c2lkZV9ibG9jaz10YWdfb3V0c2lkZV9ibG9jaywgaW5pdF9vZmZzZXQ9aW5pdF9vZmZzZXQsIHNsX2N1c3RvbV9uYW1lcz1zbF9jdXN0b21fbmFtZXMpCgogICAgICAgICAgICBkZWNvbXBpbGVyLnBwcmludChvdXRfZmlsZSwgYXN0LCBvcHRpb25zKQoKICAgIGNvbnRleHQuc2V0X3N0YXRlKCdvaycpCgoKZGVmIHdvcmtlcl90bChhcmdfdHVwKToKICAgICIiIgogICAgVGhpcyBmaWxlIGltcGxlbWVudHMgdGhlIGZpcnN0IHBhc3Mgb2YgdGhlIHRyYW5zbGF0aW9uIGZlYXR1cmUuIEl0IGdhdGhlcnMgVEwtZGF0YSBmcm9tIHRoZQogICAgZ2l2ZW4gcnB5YyBmaWxlcywgdG8gYmUgdXNlZCBieSB0aGUgY29tbW9uIHdvcmtlciB0byB0cmFuc2xhdGUgd2hpbGUgZGVjb21waWxpbmcuCiAgICBhcmdfdHVwIGlzIChhcmdzLCBmaWxlbmFtZSkuIFJldHVybnMgdGhlIGdhdGhlcmVkIFRMIGRhdGEgaW4gdGhlIGNvbnRleHQuCiAgICAiIiIKICAgIGFyZ3MsIGZpbGVuYW1lID0gYXJnX3R1cAogICAgY29udGV4dCA9IENvbnRleHQoKQoKICAgIHRyeToKICAgICAgICBjb250ZXh0LmxvZygnRXh0cmFjdGluZyB0cmFuc2xhdGlvbnMgZnJvbSAlcy4uLicgJSBmaWxlbmFtZSkKICAgICAgICBhc3QgPSBnZXRfYXN0KGZpbGVuYW1lLCBhcmdzLnRyeV9oYXJkZXIsIGNvbnRleHQpCgogICAgICAgIHRsX2luc3QgPSB0cmFuc2xhdGUuVHJhbnNsYXRvcihhcmdzLnRyYW5zbGF0ZSwgVHJ1ZSkKICAgICAgICB0bF9pbnN0LnRyYW5zbGF0ZV9kaWFsb2d1ZShhc3QpCgogICAgICAgICMgdGhpcyBvYmplY3QgaGFzIHRvIGJlIHNlbnQgYmFjayB0byB0aGUgbWFpbiBwcm9jZXNzLCBmb3Igd2hpY2ggaXQgbmVlZHMgdG8gYmUgcGlja2xlZC4KICAgICAgICAjIHRoZSBkZWZhdWx0IHBpY2tsZXIgY2Fubm90IHBpY2tsZSBmYWtlIGNsYXNzZXMgY29ycmVjdGx5LCBzbyBtYW51YWxseSBoYW5kbGUgdGhhdCBoZXJlLgogICAgICAgIGNvbnRleHQuc2V0X3Jlc3VsdChwaWNrbGVfc2FmZV9kdW1wcygodGxfaW5zdC5kaWFsb2d1ZSwgdGxfaW5zdC5zdHJpbmdzKSkpCiAgICAgICAgY29udGV4dC5zZXRfc3RhdGUoIm9rIikKCiAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6CiAgICAgICAgY29udGV4dC5zZXRfZXJyb3IoZSkKICAgICAgICBjb250ZXh0LmxvZygnRXJyb3Igd2hpbGUgZXh0cmFjdGluZyB0cmFuc2xhdGlvbnMgZnJvbSAlcycgJSBmaWxlbmFtZSkKICAgICAgICBjb250ZXh0LmxvZyh0cmFjZWJhY2suZm9ybWF0X2V4YygpKQoKICAgIHJldHVybiBjb250ZXh0CgoKZGVmIHdvcmtlcl9jb21tb24oYXJnX3R1cCk6CiAgICAiIiIKICAgIFRoZSBjb3JlIG9mIHVucnB5Yy4gYXJnX3R1cCBpcyAoYXJncywgZmlsZW5hbWUpLiBUaGlzIHdvcmtlciB3aWxsIHVucGFjayB0aGUgZmlsZSBhdCBmaWxlbmFtZSwKICAgIGRlY29tcGlsZSBpdCwgYW5kIHdyaXRlIHRoZSBvdXRwdXQgdG8gaXQncyBjb3JyZXNwb25kaW5nIHJweSBmaWxlLgogICAgIiIiCgogICAgKGFyZ3MsIGZpbGVuYW1lKSA9IGFyZ190dXAKICAgIGNvbnRleHQgPSBDb250ZXh0KCkKCiAgICBpZiBhcmdzLnRyYW5zbGF0b3I6CiAgICAgICAgYXJncy50cmFuc2xhdG9yID0gcGlja2xlX2xvYWRzKGFyZ3MudHJhbnNsYXRvcikKCiAgICB0cnk6CiAgICAgICAgZGVjb21waWxlX3JweWMoCiAgICAgICAgICAgIGZpbGVuYW1lLCBjb250ZXh0LCBhcmdzLmNsb2JiZXIsIHRyeV9oYXJkZXI9YXJncy50cnlfaGFyZGVyLCBkdW1wPWFyZ3MuZHVtcCwKICAgICAgICAgICAgZGVjb21waWxlX3B5dGhvbj1hcmdzLmRlY29tcGlsZV9weXRob24sIG5vX3B5ZXhwcj1hcmdzLm5vX3B5ZXhwciwKICAgICAgICAgICAgY29tcGFyYWJsZT1hcmdzLmNvbXBhcmFibGUsIHRyYW5zbGF0b3I9YXJncy50cmFuc2xhdG9yLAogICAgICAgICAgICB0YWdfb3V0c2lkZV9ibG9jaz1hcmdzLnRhZ19vdXRzaWRlX2Jsb2NrLCBpbml0X29mZnNldD1hcmdzLmluaXRfb2Zmc2V0LAogICAgICAgICAgICBzbF9jdXN0b21fbmFtZXM9YXJncy5zbF9jdXN0b21fbmFtZXMKICAgICAgICApCgogICAgZXhjZXB0IEV4Y2VwdGlvbiwgZToKICAgICAgICBjb250ZXh0LnNldF9lcnJvcihlKQogICAgICAgIGNvbnRleHQubG9nKCJFcnJvciB3aGlsZSBkZWNvbXBpbGluZyAlczoiICUgZmlsZW5hbWUpCiAgICAgICAgY29udGV4dC5sb2codHJhY2ViYWNrLmZvcm1hdF9leGMoKSkKCiAgICByZXR1cm4gY29udGV4dAoKCmRlZiBydW5fd29ya2Vycyh3b3JrZXIsIGNvbW1vbl9hcmdzLCBwcml2YXRlX2FyZ3MsIHBhcmFsbGVsaXNtKToKICAgICIiIgogICAgUnVucyB3b3JrZXIgaW4gcGFyYWxsZWwgdXNpbmcgbXVsdGlwcm9jZXNzaW5nLCB3aXRoIGEgbWF4IG9mIGBwYXJhbGxlbGlzbWAgcHJvY2Vzc2VzLgogICAgV29ya2VycyBhcmUgY2FsbGVkIGFzIHdvcmtlcigoY29tbW9uX2FyZ3MsIHByaXZhdGVfYXJnc1tpXSkpLgogICAgV29ya2VycyBzaG91bGQgcmV0dXJuIGFuIGluc3RhbmNlIG9mIGBDb250ZXh0YCBhcyByZXR1cm4gdmFsdWUuCiAgICAiIiIKCiAgICB3b3JrZXJfYXJncyA9ICgoY29tbW9uX2FyZ3MsIHgpIGZvciB4IGluIHByaXZhdGVfYXJncykKCiAgICByZXN1bHRzID0gW10KICAgIGlmIHBhcmFsbGVsaXNtID4gMToKICAgICAgICBwb29sID0gUG9vbChwYXJhbGxlbGlzbSkKICAgICAgICB0cnk6CiAgICAgICAgICAgIGZvciByZXN1bHQgaW4gcG9vbC5pbWFwKHdvcmtlciwgd29ya2VyX2FyZ3MsIDEpOgogICAgICAgICAgICAgICAgcmVzdWx0cy5hcHBlbmQocmVzdWx0KQoKICAgICAgICAgICAgICAgIGZvciBsaW5lIGluIHJlc3VsdC5sb2dfY29udGVudHM6CiAgICAgICAgICAgICAgICAgICAgcHJpbnQobGluZSkKCiAgICAgICAgICAgICAgICBwcmludCgiIikKCiAgICAgICAgZmluYWxseToKICAgICAgICAgICAgcG9vbC5jbG9zZSgpCgogICAgZWxzZToKICAgICAgICBmb3IgcmVzdWx0IGluIG1hcCh3b3JrZXIsIHdvcmtlcl9hcmdzKToKICAgICAgICAgICAgcmVzdWx0cy5hcHBlbmQocmVzdWx0KQoKICAgICAgICAgICAgZm9yIGxpbmUgaW4gcmVzdWx0LmxvZ19jb250ZW50czoKICAgICAgICAgICAgICAgIHByaW50KGxpbmUpCgogICAgICAgICAgICBwcmludCgiIikKCiAgICByZXR1cm4gcmVzdWx0cwoKCmRlZiBwYXJzZV9zbF9jdXN0b21fbmFtZXModW5wYXJzZWRfYXJndW1lbnRzKToKICAgICMgcGFyc2UgYSBsaXN0IG9mIHN0cmluZ3MgaW4gdGhlIGZvcm1hdAogICAgIyBjbGFzc25hbWU9bmFtZS1uY2hpbGRyZW4gaW50byB7Y2xhc3NuYW1lOiAobmFtZSwgbmNoaWxkcmVuKX0KICAgIHBhcnNlZF9hcmd1bWVudHMgPSB7fQogICAgZm9yIGFyZ3VtZW50IGluIHVucGFyc2VkX2FyZ3VtZW50czoKICAgICAgICBjb250ZW50ID0gYXJndW1lbnQuc3BsaXQoIj0iKQogICAgICAgIGlmIGxlbihjb250ZW50KSAhPSAyOgogICAgICAgICAgICByYWlzZSBFeGNlcHRpb24oIkJhZCBmb3JtYXQgaW4gY3VzdG9tIHNsIGRpc3BsYXlhYmxlIHJlZ2lzdHJhdGlvbjogJ3t9JyIuZm9ybWF0KGFyZ3VtZW50KSkKCiAgICAgICAgY2xhc3NuYW1lLCBuYW1lID0gY29udGVudAogICAgICAgIHNwbGl0ID0gbmFtZS5zcGxpdCgiLSIpCiAgICAgICAgaWYgbGVuKHNwbGl0KSA9PSAxOgogICAgICAgICAgICBhbW91bnQgPSAibWFueSIKCiAgICAgICAgZWxpZiBsZW4oc3BsaXQpID09IDI6CiAgICAgICAgICAgIG5hbWUsIGFtb3VudCA9IHNwbGl0CiAgICAgICAgICAgIGlmIGFtb3VudCA9PSAiMCI6CiAgICAgICAgICAgICAgICBhbW91bnQgPSAwCiAgICAgICAgICAgIGVsaWYgYW1vdW50ID09ICIxIjoKICAgICAgICAgICAgICAgIGFtb3VudCA9IDEKICAgICAgICAgICAgZWxpZiBhbW91bnQgPT0gIm1hbnkiOgogICAgICAgICAgICAgICAgcGFzcwogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgcmFpc2UgRXhjZXB0aW9uKCJCYWQgY2hpbGQgbm9kZSBjb3VudCBpbiBjdXN0b20gc2wgZGlzcGxheWFibGUgcmVnaXN0cmF0aW9uOiAne30nIi5mb3JtYXQoYXJndW1lbnQpKQoKICAgICAgICBlbHNlOgogICAgICAgICAgICByYWlzZSBFeGNlcHRpb24oIkJhZCBmb3JtYXQgaW4gY3VzdG9tIHNsIGRpc3BsYXlhYmxlIHJlZ2lzdHJhdGlvbjogJ3t9JyIuZm9ybWF0KGFyZ3VtZW50KSkKCiAgICAgICAgcGFyc2VkX2FyZ3VtZW50c1tjbGFzc25hbWVdID0gKG5hbWUsIGFtb3VudCkKCiAgICByZXR1cm4gcGFyc2VkX2FyZ3VtZW50cwoKZGVmIHBsdXJhbF9zKG4sIHVuaXQpOgogICAgIiIiQ29ycmVjdGx5IHVzZXMgdGhlIHBsdXJhbCBmb3JtIG9mICd1bml0JyB3aGVuICduJyBpcyBub3Qgb25lIiIiCiAgICByZXR1cm4gKCIxICVzIiAlIHVuaXQpIGlmIG4gPT0gMSBlbHNlICIlcyAlc3MiICUgKG4sIHVuaXQpCgpkZWYgbWFpbigpOgogICAgaWYgbm90IHN5cy52ZXJzaW9uX2luZm9bOjJdID09ICgyLCA3KToKICAgICAgICByYWlzZSBFeGNlcHRpb24oCiAgICAgICAgICAgICInJXMgJXMnIG11c3QgYmUgZXhlY3V0ZWQgd2l0aCBQeXRob24gMi43LlxuIiAlIChfX3RpdGxlX18sIF9fdmVyc2lvbl9fKSArCiAgICAgICAgICAgICJZb3UgYXJlIHJ1bm5pbmcgJXMiICUgc3lzLnZlcnNpb24pCgogICAgIyBweXRob24yNyB1bnJweWMucHkgWy1jXSBbLWRdIFstLXB5dGhvbi1zY3JlZW5zfC0tYXN0LXNjcmVlbnN8LS1uby1zY3JlZW5zXSBmaWxlIFtmaWxlIC4uLl0KICAgIGNjX251bSA9IGNwdV9jb3VudCgpCiAgICBwYXJzZXIgPSBhcmdwYXJzZS5Bcmd1bWVudFBhcnNlcihkZXNjcmlwdGlvbj0iRGVjb21waWxlIC5ycHljLy5ycHltYyBmaWxlcyIpCgogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLWMnLCAnLS1jbG9iYmVyJywgZGVzdD0nY2xvYmJlcicsIGFjdGlvbj0nc3RvcmVfdHJ1ZScsCiAgICAgICAgICAgICAgICAgICAgICAgIGhlbHA9Im92ZXJ3cml0ZXMgZXhpc3Rpbmcgb3V0cHV0IGZpbGVzIikKCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctcCcsICctLXByb2Nlc3NlcycsIGRlc3Q9J3Byb2Nlc3NlcycsIGFjdGlvbj0nc3RvcmUnLCB0eXBlPWludCwKICAgICAgICAgICAgICAgICAgICAgICAgY2hvaWNlcz1yYW5nZSgxLCBjY19udW0pLCBkZWZhdWx0PWNjX251bSAtIDEgaWYgY2NfbnVtID4gMiBlbHNlIDEsCiAgICAgICAgICAgICAgICAgICAgICAgIGhlbHA9InVzZSB0aGUgc3BlY2lmaWVkIG51bWJlciBvciBwcm9jZXNzZXMgdG8gZGVjb21waWxlLiIKICAgICAgICAgICAgICAgICAgICAgICAgIkRlZmF1bHRzIHRvIHRoZSBhbW91bnQgb2YgaHcgdGhyZWFkcyBhdmFpbGFibGUgbWludXMgb25lLCBkaXNhYmxlZCB3aGVuIG11bGlwcm9jZXNzaW5nIGlzIHVuYXZhaWxhYmxlLiIpCgog"
        <nul set /p="ICAgYXN0ZHVtcCA9IHBhcnNlci5hZGRfYXJndW1lbnRfZ3JvdXAoJ2FzdGR1bXAgb3B0aW9ucycsICdBbGwgdW5ycHljIG9wdGlvbnMgcmVsYXRlZCB0byBhc3QtZHVtcGluZy4nKQogICAgYXN0ZHVtcC5hZGRfYXJndW1lbnQoCiAgICAgICAgJy1kJywKICAgICAgICAnLS1kdW1wJywKICAgICAgICBkZXN0PSdkdW1wJywKICAgICAgICBhY3Rpb249J3N0b3JlX3RydWUnLAogICAgICAgIGhlbHA9Ikluc3RlYWQgb2YgZGVjb21waWxpbmcsIHByZXR0eSBwcmludCB0aGUgYXN0IHRvIGEgZmlsZSIpCgogICAgYXN0ZHVtcC5hZGRfYXJndW1lbnQoCiAgICAgICAgJy0tc2wxLWFzLXB5dGhvbicsCiAgICAgICAgZGVzdD0nZGVjb21waWxlX3B5dGhvbicsCiAgICAgICAgYWN0aW9uPSdzdG9yZV90cnVlJywKICAgICAgICBoZWxwPSJPbmx5IGR1bXBpbmcgYW5kIGZvciBkZWNvbXBpbGluZyBzY3JlZW4gbGFuZ3VhZ2UgMSBzY3JlZW5zLiAiCiAgICAgICAgIkNvbnZlcnQgU0wxIFB5dGhvbiBBU1QgdG8gUHl0aG9uIGNvZGUgaW5zdGVhZCBvZiBkdW1waW5nIGl0IG9yIGNvbnZlcnRpbmcgaXQgdG8gc2NyZWVubGFuZy4iKQoKICAgIGFzdGR1bXAuYWRkX2FyZ3VtZW50KAogICAgICAgICctLWNvbXBhcmFibGUnLAogICAgICAgIGRlc3Q9J2NvbXBhcmFibGUnLAogICAgICAgIGFjdGlvbj0nc3RvcmVfdHJ1ZScsCiAgICAgICAgaGVscD0iT25seSBmb3IgZHVtcGluZywgcmVtb3ZlIHNldmVyYWwgZmFsc2UgZGlmZmVyZW5jZXMgd2hlbiBjb21wYXJpbmcgZHVtcHMuICIKICAgICAgICAiVGhpcyBzdXBwcmVzc2VzIGF0dHJpYnV0ZXMgdGhhdCBhcmUgZGlmZmVyZW50IGV2ZW4gd2hlbiB0aGUgY29kZSBpcyBpZGVudGljYWwsIHN1Y2ggYXMgZmlsZSBtb2RpZmljYXRpb24gdGltZXMuICIpCgogICAgYXN0ZHVtcC5hZGRfYXJndW1lbnQoCiAgICAgICAgJy0tbm8tcHlleHByJywKICAgICAgICBkZXN0PSdub19weWV4cHInLAogICAgICAgIGFjdGlvbj0nc3RvcmVfdHJ1ZScsCiAgICAgICAgaGVscD0iT25seSBmb3IgZHVtcGluZywgZGlzYWJsZSBzcGVjaWFsIGhhbmRsaW5nIG9mIFB5RXhwciBvYmplY3RzLCBpbnN0ZWFkIHByaW50aW5nIHRoZW0gYXMgc3RyaW5ncy4gIgogICAgICAgICJUaGlzIGlzIHVzZWZ1bCB3aGVuIGNvbXBhcmluZyBkdW1wcyBmcm9tIGRpZmZlcmVudCB2ZXJzaW9ucyBvZiBSZW4nUHkuICIKICAgICAgICAgICAgICAgICAgICAgICAgIkl0IHNob3VsZCBvbmx5IGJlIHVzZWQgaWYgbmVjZXNzYXJ5LCBzaW5jZSBpdCB3aWxsIGNhdXNlIGxvc3Mgb2YgaW5mb3JtYXRpb24gc3VjaCBhcyBsaW5lIG51bWJlcnMuIikKCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KAogICAgICAgICctdCcsCiAgICAgICAgJy0tdHJhbnNsYXRlJywKICAgICAgICBkZXN0PSd0cmFuc2xhdGUnLAogICAgICAgIHR5cGU9c3RyLAogICAgICAgIGFjdGlvbj0nc3RvcmUnLAogICAgICAgIGhlbHA9IkNoYW5nZXMgdGhlIGRpYWxvZ3VlIGxhbmd1YWdlIGluIHRoZSBkZWNvbXBpbGVkIHNjcmlwdCBmaWxlcywgdXNpbmcgYSB0cmFuc2xhdGlvbiAiCiAgICAgICAgImFscmVhZHkgcHJlc2VudCBpbiB0aGUgdGwgZGlyLiIpCgogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLS10YWctb3V0c2lkZS1ibG9jaycsIGRlc3Q9J3RhZ19vdXRzaWRlX2Jsb2NrJywgYWN0aW9uPSdzdG9yZV90cnVlJywKICAgICAgICAgICAgICAgICAgICAgICAgaGVscD0iQWx3YXlzIHB1dCBTTDIgJ3RhZydzIG9uIHRoZSBzYW1lIGxpbmUgYXMgJ3NjcmVlbicgcmF0aGVyIHRoYW4gaW5zaWRlIHRoZSBibG9jay4gIgogICAgICAgICAgICAgICAgICAgICAgICAiVGhpcyB3aWxsIGJyZWFrIGNvbXBpbGluZyB3aXRoIFJlbidQeSA3LjMgYW5kIGFib3ZlLCBidXQgaXMgbmVlZGVkIHRvIGdldCBjb3JyZWN0IGxpbmUgbnVtYmVycyAiCiAgICAgICAgICAgICAgICAgICAgICAgICJmcm9tIHNvbWUgZmlsZXMgY29tcGlsZWQgd2l0aCBvbGRlciBSZW4nUHkgdmVyc2lvbnMuIikKCiAgICBwYXJzZXIuYWRkX2FyZ3VtZW50KCctLWluaXQtb2Zmc2V0JywgZGVzdD0naW5pdF9vZmZzZXQnLCBhY3Rpb249J3N0b3JlX3RydWUnLAogICAgICAgICAgICAgICAgICAgICAgICBoZWxwPSJBdHRlbXB0IHRvIGd1ZXNzIHdoZW4gaW5pdCBvZmZzZXQgc3RhdGVtZW50cyB3ZXJlIHVzZWQgYW5kIGluc2VydCB0aGVtLiAiCiAgICAgICAgICAgICAgICAgICAgICAgICJUaGlzIGlzIGFsd2F5cyBzYWZlIHRvIGVuYWJsZSBpZiB0aGUgZ2FtZSdzIFJlbidQeSB2ZXJzaW9uIHN1cHBvcnRzIGluaXQgb2Zmc2V0IHN0YXRlbWVudHMsICIKICAgICAgICAgICAgICAgICAgICAgICAgImFuZCB0aGUgZ2VuZXJhdGVkIGNvZGUgaXMgZXhhY3RseSBlcXVpdmFsZW50LCBvbmx5IGxlc3MgY2x1dHRlcmVkLiIpCgogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnZmlsZScsIHR5cGU9c3RyLCBuYXJncz0nKycsCiAgICAgICAgICAgICAgICAgICAgICAgIGhlbHA9IlRoZSBmaWxlbmFtZXMgdG8gZGVjb21waWxlLiAiCiAgICAgICAgICAgICAgICAgICAgICAgICJBbGwgLnJweWMgZmlsZXMgaW4gYW55IGRpcmVjdG9yaWVzIHBhc3NlZCBvciB0aGVpciBzdWJkaXJlY3RvcmllcyB3aWxsIGFsc28gYmUgZGVjb21waWxlZC4iKQoKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoJy0tdHJ5LWhhcmRlcicsIGRlc3Q9InRyeV9oYXJkZXIiLCBhY3Rpb249InN0b3JlX3RydWUiLAogICAgICAgICAgICAgICAgICAgICAgICBoZWxwPSJUcmllcyBzb21lIHdvcmthcm91bmRzIGFnYWluc3QgY29tbW9uIG9iZnVzY2F0aW9uIG1ldGhvZHMuIFRoaXMgaXMgYSBsb3Qgc2xvd2VyLiIpCgogICAgcGFyc2VyLmFkZF9hcmd1bWVudCgnLS1yZWdpc3Rlci1zbC1kaXNwbGF5YWJsZScsIGRlc3Q9InNsX2N1c3RvbV9uYW1lcyIsIHR5cGU9c3RyLCBuYXJncz0nKycsCiAgICAgICAgICAgICAgICAgICAgICAgIGhlbHA9IkFjY2VwdHMgbWFwcGluZyBzZXBhcmF0ZWQgYnkgJz0nLCAiCiAgICAgICAgICAgICAgICAgICAgICAgICJ3aGVyZSB0aGUgZmlyc3QgYXJndW1lbnQgaXMgdGhlIG5hbWUgb2YgdGhlIHVzZXItZGVmaW5lZCBkaXNwbGF5YWJsZSBvYmplY3QsICIKICAgICAgICAgICAgICAgICAgICAgICAgImFuZCB0aGUgc2Vjb25kIGFyZ3VtZW50IGlzIGEgc3RyaW5nIGNvbnRhaW5pbmcgdGhlIG5hbWUgb2YgdGhlIGRpc3BsYXlhYmxlLCIKICAgICAgICAgICAgICAgICAgICAgICAgInBvdGVudGlhbGx5IGZvbGxvd2VkIGJ5IGEgJy0nLCBhbmQgdGhlIGFtb3VudCBvZiBjaGlsZHJlbiB0aGUgZGlzcGxheWFibGUgdGFrZXMiCiAgICAgICAgICAgICAgICAgICAgICAgICIodmFsaWQgb3B0aW9ucyBhcmUgJzAnLCAnMScgb3IgJ21hbnknLCB3aXRoICdtYW55JyBiZWluZyB0aGUgZGVmYXVsdCkiKQoKICAgIHBhcnNlci5hZGRfYXJndW1lbnQoCiAgICAgICAgJy0tdmVyc2lvbicsCiAgICAgICAgYWN0aW9uPSd2ZXJzaW9uJywKICAgICAgICB2ZXJzaW9uPSIlcyAlcyIgJSAoX190aXRsZV9fLCBfX3ZlcnNpb25fXykpCgogICAgYXJncyA9IHBhcnNlci5wYXJzZV9hcmdzKCkKCiAgICAjIENhdGNoIGltcG9zc2libGUgYXJnIGNvbWJpbmF0aW9ucyBzbyB0aGV5IGRvbid0IHByb2R1Y2Ugc3RyYW5nZSBlcnJvcnMgb3IgZmFpbCBzaWxlbnRseQogICAgaWYgKGFyZ3Mubm9fcHlleHByIG9yIGFyZ3MuY29tcGFyYWJsZSkgYW5kIG5vdCBhcmdzLmR1bXA6CiAgICAgICAgYXAuZXJyb3IoIk9wdGlvbnMgJy0tY29tcGFyYWJsZScgYW5kICctLW5vX3B5ZXhwcicgcmVxdWlyZSAnLS1kdW1wJy4iKQoKICAgIGlmIGFyZ3MuZHVtcCBhbmQgYXJncy50cmFuc2xhdGU6CiAgICAgICAgYXAuZXJyb3IoIk9wdGlvbnMgJy0tdHJhbnNsYXRlJyBhbmQgJy0tZHVtcCcgY2Fubm90IGJlIHVzZWQgdG9nZXRoZXIuIikKCiAgICBpZiBhcmdzLnNsX2N1c3RvbV9uYW1lcyBpcyBub3QgTm9uZToKICAgICAgICB0cnk6CiAgICAgICAgICAgIGFyZ3Muc2xfY3VzdG9tX25hbWVzID0gcGFyc2Vfc2xfY3VzdG9tX25hbWVzKGFyZ3Muc2xfY3VzdG9tX25hbWVzKQogICAgICAgIGV4Y2VwdCBFeGNlcHRpb24sIGU6CiAgICAgICAgICAgIHByaW50KCJcbiIuam9pbihlLmFyZ3MpKQogICAgICAgICAgICByZXR1cm4KCiAgICAjIEV4cGFuZCB3aWxkY2FyZHMKICAgIGRlZiBnbG9iX29yX2NvbXBsYWluKHMpOgogICAgICAgIHJldHZhbCA9IGdsb2IuZ2xvYihzKQogICAgICAgIGlmIG5vdCByZXR2YWw6CiAgICAgICAgICAgIHByaW50KCJGaWxlIG5vdCBmb3VuZDogIiArIHMpCiAgICAgICAgcmV0dXJuIHJldHZhbAogICAgZmlsZXNBbmREaXJzID0gbWFwKGdsb2Jfb3JfY29tcGxhaW4sIGFyZ3MuZmlsZSkKICAgICMgQ29uY2F0ZW5hdGUgbGlzdHMKICAgIGZpbGVzQW5kRGlycyA9IGxpc3QoaXRlcnRvb2xzLmNoYWluKCpmaWxlc0FuZERpcnMpKQoKICAgICMgUmVjdXJzaXZlbHkgYWRkIC5ycHljIGZpbGVzIGZyb20gYW55IGRpcmVjdG9yaWVzIHBhc3NlZAogICAgd29ya2xpc3QgPSBbXQogICAgZm9yIGkgaW4gZmlsZXNBbmREaXJzOgogICAgICAgIGlmIHBhdGguaXNkaXIoaSk6CiAgICAgICAgICAgIGZvciBkaXJwYXRoLCBkaXJuYW1lcywgZmlsZW5hbWVzIGluIHdhbGsoaSk6CiAgICAgICAgICAgICAgICB3b3JrbGlzdC5leHRlbmQocGF0aC5qb2luKGRpcnBhdGgsIGopIGZvciBqIGluIGZpbGVuYW1lcyBpZiBsZW4oaikgPj0gNSBhbmQgai5lbmRzd2l0aCgoJy5ycHljJywgJy5ycHltYycpKSkKICAgICAgICBlbHNlOgogICAgICAgICAgICB3b3JrbGlzdC5hcHBlbmQoaSkKCiAgICAjIENoZWNrIGlmIHdlIGFjdHVhbGx5IGhhdmUgZmlsZXMuIERvbid0IHdvcnJ5IGFib3V0CiAgICAjIG5vIHBhcmFtZXRlcnMgcGFzc2VkLCBzaW5jZSBBcmd1bWVudFBhcnNlciBjYXRjaGVzIHRoYXQKICAgIGlmIGxlbih3b3JrbGlzdCkgPT0gMDoKICAgICAgICBwcmludCgiTm8gc2NyaXB0IGZpbGVzIHRvIGRlY29tcGlsZS4iKQogICAgICAgIHJldHVybgoKICAgIGlmIGFyZ3MucHJvY2Vzc2VzID4gbGVuKHdvcmtsaXN0KToKICAgICAgICBhcmdzLnByb2Nlc3NlcyA9IGxlbih3b3JrbGlzdCkKCiAgICBwcmludCgiRm91bmQgJXMgdG8gcHJvY2Vzcy4gUGVyZm9ybWluZyBkZWNvbXBpbGF0aW9uIHVzaW5nICVzLiIgJQogICAgICAgICAgKHBsdXJhbF9zKGxlbih3b3JrbGlzdCksICdmaWxlJyksIHBsdXJhbF9zKGFyZ3MucHJvY2Vzc2VzLCAnd29ya2VyJykpKQoKICAgICMgSWYgYSBiaWcgZmlsZSBzdGFydHMgbmVhciB0aGUgZW5kLCB0aGVyZSBjb3VsZCBiZSBhIGxvbmcgdGltZSB3aXRoIG9ubHkgb25lIHRocmVhZCBydW5uaW5nLAogICAgIyB3aGljaCBpcyBpbmVmZmljaWVudC4gQXZvaWQgdGhpcyBieSBzdGFydGluZyBiaWcgZmlsZXMgZmlyc3QuCiAgICB3b3JrbGlzdC5zb3J0KGtleT1sYW1iZGEgeDogcGF0aC5nZXRzaXplKHgpLCByZXZlcnNlPVRydWUpCgogICAgdHJhbnNsYXRpb25fZXJyb3JzID0gMAogICAgYXJncy50cmFuc2xhdG9yID0gTm9uZQogICAgaWYgYXJncy50cmFuc2xhdGU6CiAgICAgICAgIyBGb3IgdHJhbnNsYXRpb24sIHdlIGZpcnN0IG5lZWQgdG8gYW5hbHlzZSBhbGwgZmlsZXMgZm9yIHRyYW5zbGF0aW9uIGRhdGEuCiAgICAgICAgIyBXZSB0aGVuIGNvbGxlY3QgYWxsIG9mIHRoZXNlIGJhY2sgaW50byB0aGUgbWFpbiBwcm9jZXNzLCBhbmQg"
        <nul set /p="YnVpbGQgYQogICAgICAgICMgZGF0YXN0cnVjdHVyZSBvZiBhbGwgb2YgdGhlbS4gVGhpcyBkYXRhc3RydWN0dXJlIGlzIHRoZW4gcGFzc2VkIHRvCiAgICAgICAgIyBhbGwgZGVjb21waWxpbmcgcHJvY2Vzc2VzLgogICAgICAgICMgTm90ZTogYmVjYXVzZSB0aGlzIGRhdGEgY29udGFpbnMgc29tZSBGYWtlQ2xhc3NlcywgTXVsdGlwcm9jZXNzaW5nIGNhbm5vdAogICAgICAgICMgcGFzcyBpdCBiZXR3ZWVuIHByb2Nlc3NlcyAoaXQgcGlja2xlcyB0aGVtLCBhbmQgcGlja2xlIHdpbGwgY29tcGxhaW4gYWJvdXQKICAgICAgICAjIHRoZXNlKS4gVGhlcmVmb3JlLCB3ZSBuZWVkIHRvIG1hbnVhbGx5IHBpY2tsZSBhbmQgdW5waWNrbGUgaXQuCgogICAgICAgIHByaW50KCJTdGVwIDE6IGFuYWx5c2luZyBmaWxlcyBmb3IgdHJhbnNsYXRpb25zLiIpCiAgICAgICAgcmVzdWx0cyA9IHJ1bl93b3JrZXJzKHdvcmtlcl90bCwgYXJncywgd29ya2xpc3QsIGFyZ3MucHJvY2Vzc2VzKQoKICAgICAgICBwcmludCgnQ29tcGlsaW5nIGV4dHJhY3RlZCB0cmFuc2xhdGlvbnMuJykKICAgICAgICB0bF9kaWFsb2d1ZSA9IHt9CiAgICAgICAgdGxfc3RyaW5ncyA9IHt9CiAgICAgICAgZm9yIGVudHJ5IGluIHJlc3VsdHM6CiAgICAgICAgICAgIGlmIGVudHJ5LnN0YXRlICE9ICJvayI6CiAgICAgICAgICAgICAgICB0cmFuc2xhdGlvbl9lcnJvcnMgKz0gMQoKICAgICAgICAgICAgaWYgZW50cnkudmFsdWU6CiAgICAgICAgICAgICAgICBuZXdfZGlhbG9ndWUsIG5ld19zdHJpbmdzID0gcGlja2xlX2xvYWRzKGVudHJ5LnZhbHVlKQogICAgICAgICAgICAgICAgdGxfZGlhbG9ndWUudXBkYXRlKG5ld19kaWFsb2d1ZSkKICAgICAgICAgICAgICAgIHRsX3N0cmluZ3MudXBkYXRlKG5ld19zdHJpbmdzKQoKICAgICAgICB0cmFuc2xhdG9yID0gdHJhbnNsYXRlLlRyYW5zbGF0b3IoTm9uZSkKICAgICAgICB0cmFuc2xhdG9yLmRpYWxvZ3VlID0gdGxfZGlhbG9ndWUKICAgICAgICB0cmFuc2xhdG9yLnN0cmluZ3MgPSB0bF9zdHJpbmdzCiAgICAgICAgYXJncy50cmFuc2xhdG9yID0gcGlja2xlX3NhZmVfZHVtcHModHJhbnNsYXRvcikKCiAgICAgICAgcHJpbnQoIlN0ZXAgMjogZGVjb21waWxpbmcuIikKCiAgICByZXN1bHRzID0gcnVuX3dvcmtlcnMod29ya2VyX2NvbW1vbiwgYXJncywgd29ya2xpc3QsIGFyZ3MucHJvY2Vzc2VzKQoKICAgIHN1Y2Nlc3MgPSBzdW0ocmVzdWx0LnN0YXRlID09ICJvayIgZm9yIHJlc3VsdCBpbiByZXN1bHRzKQogICAgc2tpcHBlZCA9IHN1bShyZXN1bHQuc3RhdGUgPT0gInNraXAiIGZvciByZXN1bHQgaW4gcmVzdWx0cykKICAgIGZhaWxlZCA9IHN1bShyZXN1bHQuc3RhdGUgPT0gImVycm9yIiBmb3IgcmVzdWx0IGluIHJlc3VsdHMpCiAgICBicm9rZW4gPSBzdW0ocmVzdWx0LnN0YXRlID09ICJiYWRfaGVhZGVyIiBmb3IgcmVzdWx0IGluIHJlc3VsdHMpCgoKICAgIHByaW50KCIiKQogICAgcHJpbnQoNTUgKiAnLScpCiAgICBwcmludCgiJXMgJXMgcmVzdWx0cyBzdW1tYXJ5OiIgJSAoX190aXRsZV9fLCBfX3ZlcnNpb25fXykpCiAgICBwcmludCg1NSAqICctJykKICAgIHByaW50KCJQcm9jZXNzZWQgJXMiICUgcGx1cmFsX3MobGVuKHJlc3VsdHMpLCAnZmlsZScpKQoKICAgIHByaW50KCI+ICVzIHdlcmUgc3VjY2Vzc2Z1bGx5IGRlY29tcGlsZWQuIiAlIHBsdXJhbF9zKHN1Y2Nlc3MsICdmaWxlJykpCgogICAgaWYgYnJva2VuOgogICAgICAgIHByaW50KCI+ICVzIGRpZCBub3QgaGF2ZSB0aGUgY29ycmVjdCBoZWFkZXIsICIKICAgICAgICAgICAgICAidGhlc2Ugd2VyZSBpZ25vcmVkLiIgJSBwbHVyYWxfcyhicm9rZW4sICdmaWxlJykpCgogICAgaWYgZmFpbGVkOgogICAgICAgIHByaW50KCI+ICVzIGZhaWxlZCB0byBkZWNvbXBpbGUgZHVlIHRvIGVycm9ycy4iICUgcGx1cmFsX3MoZmFpbGVkLCAnZmlsZScpKQoKICAgIGlmIHNraXBwZWQ6CiAgICAgICAgcHJpbnQoIj4gJXMgd2VyZSBza2lwcGVkIGFzIHRoZSBvdXRwdXQgZmlsZSBhbHJlYWR5IGV4aXN0ZWQuIiAlIHBsdXJhbF9zKHNraXBwZWQsICdmaWxlJykpCgogICAgaWYgdHJhbnNsYXRpb25fZXJyb3JzOgogICAgICAgIHByaW50KCI+ICVzIGZhaWxlZCB0cmFuc2xhdGlvbiBleHRyYWN0aW9uLiIgJSBwbHVyYWxfcyh0cmFuc2xhdGlvbl9lcnJvcnMsICdmaWxlJykpCgoKICAgIGlmIHNraXBwZWQ6CiAgICAgICAgcHJpbnQoIiIpCiAgICAgICAgcHJpbnQoIlRvIG92ZXJ3cml0ZSBleGlzdGluZyBmaWxlcyBpbnN0ZWFkIG9mIHNraXBwaW5nIHRoZW0sIHVzZSB0aGUgLS1jbG9iYmVyIGZsYWcuIikKCiAgICBpZiBicm9rZW46CiAgICAgICAgcHJpbnQoIiIpCiAgICAgICAgcHJpbnQoIlRvIGF0dGVtcHQgdG8gYnlwYXNzIG1vZGlmaWNhdGlvbnMgdG8gdGhlIGZpbGUgaGVhZGVyLCB1c2UgdGhlIC0tdHJ5LWhhcmRlciBmbGFnLiIpCgogICAgaWYgZmFpbGVkOgogICAgICAgIHByaW50KCIiKQogICAgICAgIHByaW50KCJFcnJvcnMgd2VyZSBlbmNvdW50ZXJlZCBkdXJpbmcgZGVjb21waWxhdGlvbi4gQ2hlY2sgdGhlIGxvZyBmb3IgbW9yZSBpbmZvcm1hdGlvbi4iKQogICAgICAgIHByaW50KCJXaGVuIG1ha2luZyBhIGJ1ZyByZXBvcnQsIHBsZWFzZSBpbmNsdWRlIHRoaXMgZW50aXJlIGxvZy4iKQoKaWYgX19uYW1lX18gPT0gJ19fbWFpbl9fJzoKICAgIG1haW4oKQojIENvcHlyaWdodCAoYykgMjAxMi0yMDI0IFl1cmkgSy4gU2NobGVzbmVyLCBDZW5zb3JlZFVzZXJuYW1lLCBKYWNrbWNiYXJuCiMKIyBQZXJtaXNzaW9uIGlzIGhlcmVieSBncmFudGVkLCBmcmVlIG9mIGNoYXJnZSwgdG8gYW55IHBlcnNvbiBvYnRhaW5pbmcgYSBjb3B5CiMgb2YgdGhpcyBzb2Z0d2FyZSBhbmQgYXNzb2NpYXRlZCBkb2N1bWVudGF0aW9uIGZpbGVzICh0aGUgIlNvZnR3YXJlIiksIHRvIGRlYWwKIyBpbiB0aGUgU29mdHdhcmUgd2l0aG91dCByZXN0cmljdGlvbiwgaW5jbHVkaW5nIHdpdGhvdXQgbGltaXRhdGlvbiB0aGUgcmlnaHRzCiMgdG8gdXNlLCBjb3B5LCBtb2RpZnksIG1lcmdlLCBwdWJsaXNoLCBkaXN0cmlidXRlLCBzdWJsaWNlbnNlLCBhbmQvb3Igc2VsbAojIGNvcGllcyBvZiB0aGUgU29mdHdhcmUsIGFuZCB0byBwZXJtaXQgcGVyc29ucyB0byB3aG9tIHRoZSBTb2Z0d2FyZSBpcwojIGZ1cm5pc2hlZCB0byBkbyBzbywgc3ViamVjdCB0byB0aGUgZm9sbG93aW5nIGNvbmRpdGlvbnM6CiMKIyBUaGUgYWJvdmUgY29weXJpZ2h0IG5vdGljZSBhbmQgdGhpcyBwZXJtaXNzaW9uIG5vdGljZSBzaGFsbCBiZSBpbmNsdWRlZCBpbgojIGFsbCBjb3BpZXMgb3Igc3Vic3RhbnRpYWwgcG9ydGlvbnMgb2YgdGhlIFNvZnR3YXJlLgojCiMgVEhFIFNPRlRXQVJFIElTIFBST1ZJREVEICJBUyBJUyIsIFdJVEhPVVQgV0FSUkFOVFkgT0YgQU5ZIEtJTkQsIEVYUFJFU1MgT1IKIyBJTVBMSUVELCBJTkNMVURJTkcgQlVUIE5PVCBMSU1JVEVEIFRPIFRIRSBXQVJSQU5USUVTIE9GIE1FUkNIQU5UQUJJTElUWSwKIyBGSVRORVNTIEZPUiBBIFBBUlRJQ1VMQVIgUFVSUE9TRSBBTkQgTk9OSU5GUklOR0VNRU5ULiBJTiBOTyBFVkVOVCBTSEFMTCBUSEUKIyBBVVRIT1JTIE9SIENPUFlSSUdIVCBIT0xERVJTIEJFIExJQUJMRSBGT1IgQU5ZIENMQUlNLCBEQU1BR0VTIE9SIE9USEVSCiMgTElBQklMSVRZLCBXSEVUSEVSIElOIEFOIEFDVElPTiBPRiBDT05UUkFDVCwgVE9SVCBPUiBPVEhFUldJU0UsIEFSSVNJTkcgRlJPTSwKIyBPVVQgT0YgT1IgSU4gQ09OTkVDVElPTiBXSVRIIFRIRSBTT0ZUV0FSRSBPUiBUSEUgVVNFIE9SIE9USEVSIERFQUxJTkdTIElOIFRIRQojIFNPRlRXQVJFLgoKZnJvbSBfX2Z1dHVyZV9fIGltcG9ydCB1bmljb2RlX2xpdGVyYWxzCmZyb20gdXRpbCBpbXBvcnQgRGVjb21waWxlckJhc2UsIEZpcnN0LCBXb3JkQ29uY2F0ZW5hdG9yLCByZWNvbnN0cnVjdF9wYXJhbWluZm8sIFwKICAgICAgICAgICAgICAgICByZWNvbnN0cnVjdF9hcmdpbmZvLCBzdHJpbmdfZXNjYXBlLCBzcGxpdF9sb2dpY2FsX2xpbmVzLCBEaXNwYXRjaGVyLCBcCiAgICAgICAgICAgICAgICAgc2F5X2dldF9jb2RlLCBPcHRpb25CYXNlCmZyb20gcmVucHljb21wYXQgaW1wb3J0IHJlbnB5Cgpmcm9tIG9wZXJhdG9yIGltcG9ydCBpdGVtZ2V0dGVyCmZyb20gU3RyaW5nSU8gaW1wb3J0IFN0cmluZ0lPCgppbXBvcnQgc2NyZWVuZGVjb21waWxlcgppbXBvcnQgc2wyZGVjb21waWxlcgppbXBvcnQgdGVzdGNhc2VkZWNvbXBpbGVyCmltcG9ydCBhdGxkZWNvbXBpbGVyCmltcG9ydCBjb2RlZ2VuCmltcG9ydCBhc3RkdW1wCgpfX2FsbF9fID0gWyJhc3RkdW1wIiwgAAAAAACAAIAiY29kZWdlbiIsICJtYWdpYyIsICJzY3JlZW5kZWNvbXBpbGVyIiwgInNsMmRlY29tcGlsZXIiLCAidGVzdGNhc2VkZWNvbXBpbGVyIiwgInRyYW5zbGF0ZSIsICJ1dGlsIiwgIk9wdGlvbnMiLCAicHByaW50IiwgIkRlY29tcGlsZXIiLCAicmVucHljb21wYXQiXQoKCiMgTWFpbiBBUEkKCiMgT2JqZWN0IHRoYXQgY2FycmllcyBjb25maWd1cmFibGUgZGVjb21waWxhdGlvbiBvcHRpb25zCmNsYXNzIE9wdGlvbnMoT3B0aW9uQmFzZSk6CiAgICBkZWYgX19pbml0X18oc2VsZiwgaW5kZW50YXRpb249IiAgICAiLCBsb2c9Tm9uZSwgZGVjb21waWxlX3B5dGhvbj1GYWxzZSwKICAgICAgICAgICAgICAgICB0cmFuc2xhdG9yPU5vbmUsIGluaXRfb2Zmc2V0PUZhbHNlLCB0YWdfb3V0c2lkZV9ibG9jaz1GYWxzZSwKICAgICAgICAgICAgICAgICBzbF9jdXN0b21fbmFtZXM9Tm9uZSk6CiAgICAgICAgc3VwZXIoT3B0aW9ucywgc2VsZikuX19pbml0X18oaW5kZW50YXRpb249aW5kZW50YXRpb24sIGxvZz1sb2cpCgogICAgICAgICMgZGVjb21waWxhdGlvbiBvcHRpb25zCiAgICAgICAgc2VsZi5kZWNvbXBpbGVfcHl0aG9uID0gZGVjb21waWxlX3B5dGhvbgogICAgICAgIHNlbGYudHJhbnNsYXRvciA9IHRyYW5zbGF0b3IKICAgICAgICBzZWxmLmluaXRfb2Zmc2V0ID0gaW5pdF9vZmZzZXQKICAgICAgICBzZWxmLnRhZ19vdXRzaWRlX2Jsb2NrID0gdGFnX291dHNpZGVfYmxvY2sKICAgICAgICBzZWxmLnNsX2N1c3RvbV9uYW1lcyA9IHNsX2N1c3RvbV9uYW1lcwoKZGVmIHBwcmludChvdXRfZmlsZSwgYXN0LCBvcHRpb25zPU9wdGlvbnMoKSk6CiAgICBEZWNvbXBpbGVyKG91dF9maWxlLCBvcHRpb25zKS5kdW1wKGFzdCkKCiMgSW1wbGVtZW50YXRpb24KCmNsYXNzIERlY29tcGlsZXIoRGVjb21waWxlckJhc2UpOgogICAgIiIiCiAgICBBbiBvYmplY3Qgd2hpY2ggaGFubGRlcyB0aGUgZGVjb21waWxhdGlvbiBvZiByZW5weSBhc3RzIHRvIGEgZ2l2ZW4gc3RyZWFtCiAgICAiIiIKCiAgICAjIFRoaXMgZGljdGlvbmFyeSBpcyBhIG1hcHBpbmcgb2YgQ2xhc3M6IHVuYm91bnRfbWV0aG9kLCB3aGljaCBpcyB1c2VkIHRvIGRldGVybWluZQogICAgIyB3aGF0IG1ldGhvZCB0byBjYWxsIGZvciB3aGljaCBhc3QgY2xhc3MKICAgIGRpc3BhdGNoID0gRGlzcGF0Y2hlcigpCgogICAgZGVmIF9faW5pdF9fKHNlbGYsIG91dF9maWxlLCBvcHRpb25zKToKICAgICAgICBzdXBlcihEZWNvbXBpbGVyLCBzZWxmKS5fX2luaXRfXyhvdXRfZmlsZSwgb3B0aW9ucykKCiAgICAgICAgc2VsZi5wYWlyZWRfd2l0aCA9IEZhbHNlCiAgICAgICAgc2VsZi5zYXlfaW5zaWRlX21lbnUgPSBOb25lCiAgICAgICAgc2VsZi5sYWJlbF9pbnNpZGVf"
        <nul set /p="bWVudSA9IE5vbmUKICAgICAgICBzZWxmLmluX2luaXQgPSBGYWxzZQogICAgICAgIHNlbGYubWlzc2luZ19pbml0ID0gRmFsc2UKICAgICAgICBzZWxmLmluaXRfb2Zmc2V0ID0gMAogICAgICAgIHNlbGYuaXNfMzU2YzZlMzRfb3JfbGF0ZXIgPSBGYWxzZQogICAgICAgIHNlbGYubW9zdF9saW5lc19iZWhpbmQgPSAwCiAgICAgICAgc2VsZi5sYXN0X2xpbmVzX2JlaGluZCA9IDAKCiAgICBkZWYgYWR2YW5jZV90b19saW5lKHNlbGYsIGxpbmVudW1iZXIpOgogICAgICAgIHNlbGYubGFzdF9saW5lc19iZWhpbmQgPSBtYXgoc2VsZi5saW5lbnVtYmVyICsgKDAgaWYgc2VsZi5za2lwX2luZGVudF91bnRpbF93cml0ZSBlbHNlIDEpIC0gbGluZW51bWJlciwgMCkKICAgICAgICBzZWxmLm1vc3RfbGluZXNfYmVoaW5kID0gbWF4KHNlbGYubGFzdF9saW5lc19iZWhpbmQsIHNlbGYubW9zdF9saW5lc19iZWhpbmQpCiAgICAgICAgc3VwZXIoRGVjb21waWxlciwgc2VsZikuYWR2YW5jZV90b19saW5lKGxpbmVudW1iZXIpCgogICAgZGVmIHNhdmVfc3RhdGUoc2VsZik6CiAgICAgICAgcmV0dXJuIChzdXBlcihEZWNvbXBpbGVyLCBzZWxmKS5zYXZlX3N0YXRlKCksCiAgICAgICAgICAgICAgICBzZWxmLnBhaXJlZF93aXRoLCBzZWxmLnNheV9pbnNpZGVfbWVudSwgc2VsZi5sYWJlbF9pbnNpZGVfbWVudSwgc2VsZi5pbl9pbml0LCBzZWxmLm1pc3NpbmdfaW5pdCwgc2VsZi5tb3N0X2xpbmVzX2JlaGluZCwgc2VsZi5sYXN0X2xpbmVzX2JlaGluZCkKCiAgICBkZWYgY29tbWl0X3N0YXRlKHNlbGYsIHN0YXRlKToKICAgICAgICBzdXBlcihEZWNvbXBpbGVyLCBzZWxmKS5jb21taXRfc3RhdGUoc3RhdGVbMF0pCgogICAgZGVmIHJvbGxiYWNrX3N0YXRlKHNlbGYsIHN0YXRlKToKICAgICAgICBzZWxmLnBhaXJlZF93aXRoID0gc3RhdGVbMV0KICAgICAgICBzZWxmLnNheV9pbnNpZGVfbWVudSA9IHN0YXRlWzJdCiAgICAgICAgc2VsZi5sYWJlbF9pbnNpZGVfbWVudSA9IHN0YXRlWzNdCiAgICAgICAgc2VsZi5pbl9pbml0ID0gc3RhdGVbNF0KICAgICAgICBzZWxmLm1pc3NpbmdfaW5pdCA9IHN0YXRlWzVdCiAgICAgICAgc2VsZi5tb3N0X2xpbmVzX2JlaGluZCA9IHN0YXRlWzZdCiAgICAgICAgc2VsZi5sYXN0X2xpbmVzX2JlaGluZCA9IHN0YXRlWzddCiAgICAgICAgc3VwZXIoRGVjb21waWxlciwgc2VsZikucm9sbGJhY2tfc3RhdGUoc3RhdGVbMF0pCgogICAgZGVmIGR1bXAoc2VsZiwgYXN0KToKICAgICAgICBpZiAoaXNpbnN0YW5jZShhc3QsICh0dXBsZSwgbGlzdCkpIGFuZCBsZW4oYXN0KSA+IDEgYW5kCiAgICAgICAgICAgIGlzaW5zdGFuY2UoYXN0Wy0xXSwgcmVucHkuYXN0LlJldHVybikgYW5kCiAgICAgICAgICAgIChub3QgaGFzYXR0cihhc3RbLTFdLCAnZXhwcmVzc2lvbicpIG9yIGFzdFstMV0uZXhwcmVzc2lvbiBpcyBOb25lKSBhbmQKICAgICAgICAgICAgYXN0Wy0xXS5saW5lbnVtYmVyID09IGFzdFstMl0ubGluZW51bWJlcik6CiAgICAgICAgICAgICMgQSB2ZXJ5IGNydWRlIHZlcnNpb24gY2hlY2ssIGJ1dCBjdXJyZW50bHkgdGhlIGJlc3Qgd2UgY2FuIGRvLgogICAgICAgICAgICAjIE5vdGUgdGhhdCB0aGlzIGNvbW1pdCBmaXJzdCBhcHBlYXJzIGluIHRoZSA2Ljk5IHJlbGVhc2UuCiAgICAgICAgICAgIHNlbGYuaXNfMzU2YzZlMzRfb3JfbGF0ZXIgPSBUcnVlCgogICAgICAgIGlmIHNlbGYub3B0aW9ucy50cmFuc2xhdG9yOgogICAgICAgICAgICBzZWxmLm9wdGlvbnMudHJhbnNsYXRvci50cmFuc2xhdGVfZGlhbG9ndWUoYXN0KQoKICAgICAgICBpZiBzZWxmLm9wdGlvbnMuaW5pdF9vZmZzZXQgYW5kIGlzaW5zdGFuY2UoYXN0LCAodHVwbGUsIGxpc3QpKToKICAgICAgICAgICAgc2VsZi5zZXRfYmVzdF9pbml0X29mZnNldChhc3QpCgogICAgICAgICMgc2tpcF9pbmRlbnRfdW50aWxfd3JpdGUgYXZvaWRzIGFuIGluaXRpYWwgYmxhbmsgbGluZQogICAgICAgIHN1cGVyKERlY29tcGlsZXIsIHNlbGYpLmR1bXAoYXN0LCBza2lwX2luZGVudF91bnRpbF93cml0ZT1UcnVlKQogICAgICAgICMgaWYgdGhlcmUncyBhbnl0aGluZyB3ZSB3YW50ZWQgdG8gd3JpdGUgb3V0IGJ1dCBkaWRuJ3QgeWV0LCBkbyBpdCBub3cKICAgICAgICBmb3IgbSBpbiBzZWxmLmJsYW5rX2xpbmVfcXVldWU6CiAgICAgICAgICAgIG0oTm9uZSkKICAgICAgICBzZWxmLndyaXRlKCJcblxuIyBEZWNvbXBpbGVkIGJ5IHVucnB5YyB7djEuMy4yfTogaHR0cHM6Ly9naXRodWIuY29tL0NlbnNvcmVkVXNlcm5hbWUvdW5ycHljIGRldi1icmFuY2hcbiIpCiAgICAgICAgYXNzZXJ0IG5vdCBzZWxmLm1pc3NpbmdfaW5pdCwgIkEgcmVxdWlyZWQgaW5pdCwgaW5pdCBsYWJlbCwgb3IgdHJhbnNsYXRlIGJsb2NrIHdhcyBtaXNzaW5nIgoKICAgIGRlZiBwcmludF9ub2RlKHNlbGYsIGFzdCk6CiAgICAgICAgIyBXZSBzcGVjaWFsLWNhc2UgbGluZSBhZHZhbmNlbWVudCBmb3Igc29tZSB0eXBlcyBpbiB0aGVpciBwcmludAogICAgICAgICMgbWV0aG9kcywgc28gZG9uJ3QgYWR2YW5jZSBsaW5lcyBmb3IgdGhlbSBoZXJlLgogICAgICAgIGlmIGhhc2F0dHIoYXN0LCAnbGluZW51bWJlcicpIGFuZCBub3QgaXNpbnN0YW5jZShhc3QsIChyZW5weS5hc3QuVHJhbnNsYXRlU3RyaW5nLCByZW5weS5hc3QuV2l0aCwgcmVucHkuYXN0LkxhYmVsLCByZW5weS5hc3QuUGFzcywgcmVucHkuYXN0LlJldHVybikpOgogICAgICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShhc3QubGluZW51bWJlcikKCiAgICAgICAgc2VsZi5kaXNwYXRjaC5nZXQodHlwZShhc3QpLCB0eXBlKHNlbGYpLnByaW50X3Vua25vd24pKHNlbGYsIGFzdCkKCiAgICAjIEFUTCBzdWJkZWNvbXBpbGVyIGhvb2sKCiAgICBkZWYgcHJpbnRfYXRsKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5saW5lbnVtYmVyID0gYXRsZGVjb21waWxlci5wcHJpbnQoCiAgICAgICAgICAgIHNlbGYub3V0X2ZpbGUsIGFzdCwgc2VsZi5vcHRpb25zLAogICAgICAgICAgICBzZWxmLmluZGVudF9sZXZlbCwgc2VsZi5saW5lbnVtYmVyLCBzZWxmLnNraXBfaW5kZW50X3VudGlsX3dyaXRlCiAgICAgICAgKQogICAgICAgIHNlbGYuc2tpcF9pbmRlbnRfdW50aWxfd3JpdGUgPSBGYWxzZQoKICAgICMgRGlzcGxheWFibGUgcmVsYXRlZCBmdW5jdGlvbnMKCiAgICBkZWYgcHJpbnRfaW1zcGVjKHNlbGYsIGltc3BlYyk6CiAgICAgICAgaWYgaW1zcGVjWzFdIGlzIG5vdCBOb25lOgogICAgICAgICAgICBiZWdpbiA9ICJleHByZXNzaW9uICVzIiAlIGltc3BlY1sxXQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIGJlZ2luID0gIiAiLmpvaW4oaW1zcGVjWzBdKQoKICAgICAgICB3b3JkcyA9IFdvcmRDb25jYXRlbmF0b3IoYmVnaW4gYW5kIGJlZ2luWy0xXSAhPSAnICcsIFRydWUpCiAgICAgICAgaWYgaW1zcGVjWzJdIGlzIG5vdCBOb25lOgogICAgICAgICAgICB3b3Jkcy5hcHBlbmQoImFzICVzIiAlIGltc3BlY1syXSkKCiAgICAgICAgaWYgbGVuKGltc3BlY1s2XSkgPiAwOgogICAgICAgICAgICB3b3Jkcy5hcHBlbmQoImJlaGluZCAlcyIgJSAnLCAnLmpvaW4oaW1zcGVjWzZdKSkKCiAgICAgICAgaWYgaXNpbnN0YW5jZShpbXNwZWNbNF0sIHVuaWNvZGUpOgogICAgICAgICAgICB3b3Jkcy5hcHBlbmQoIm9ubGF5ZXIgJXMiICUgaW1zcGVjWzRdKQoKICAgICAgICBpZiBpbXNwZWNbNV0gaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHdvcmRzLmFwcGVuZCgiem9yZGVyICVzIiAlIGltc3BlY1s1XSkKCiAgICAgICAgaWYgbGVuKGltc3BlY1szXSkgPiAwOgogICAgICAgICAgICB3b3Jkcy5hcHBlbmQoImF0ICVzIiAlICcsICcuam9pbihpbXNwZWNbM10pKQoKICAgICAgICBzZWxmLndyaXRlKGJlZ2luICsgd29yZHMuam9pbigpKQogICAgICAgIHJldHVybiB3b3Jkcy5uZWVkc19zcGFjZQoKICAgIEBkaXNwYXRjaChyZW5weS5hc3QuSW1hZ2UpCiAgICBkZWYgcHJpbnRfaW1hZ2Uoc2VsZiwgYXN0KToKICAgICAgICBzZWxmLnJlcXVpcmVfaW5pdCgpCiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoImltYWdlICVzIiAlICcgJy5qb2luKGFzdC5pbWduYW1lKSkKICAgICAgICBpZiBhc3QuY29kZSBpcyBub3QgTm9uZToKICAgICAgICAgICAgc2VsZi53cml0ZSgiID0gJXMiICUgYXN0LmNvZGUuc291cmNlKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIGlmIGhhc2F0dHIoYXN0LCAiYXRsIikgYW5kIGFzdC5hdGwgaXMgbm90IE5vbmU6CiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCI6IikKICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfYXRsKGFzdC5hdGwpCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5UcmFuc2Zvcm0pCiAgICBkZWYgcHJpbnRfdHJhbnNmb3JtKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5yZXF1aXJlX2luaXQoKQogICAgICAgIHNlbGYuaW5kZW50KCkKCiAgICAgICAgIyBJZiB3ZSBoYXZlIGFuIGltcGxpY2l0IGluaXQgYmxvY2sgd2l0aCBhIG5vbi1kZWZhdWx0IHByaW9yaXR5LCB3ZSBuZWVkIHRvIHN0b3JlIHRoZSBwcmlvcml0eSBoZXJlLgogICAgICAgIHByaW9yaXR5ID0gIiIKICAgICAgICBpZiBpc2luc3RhbmNlKHNlbGYucGFyZW50LCByZW5weS5hc3QuSW5pdCk6CiAgICAgICAgICAgIGluaXQgPSBzZWxmLnBhcmVudAogICAgICAgICAgICBpZiBpbml0LnByaW9yaXR5ICE9IHNlbGYuaW5pdF9vZmZzZXQgYW5kIGxlbihpbml0LmJsb2NrKSA9PSAxIGFuZCBub3Qgc2VsZi5zaG91bGRfY29tZV9iZWZvcmUoaW5pdCwgYXN0KToKICAgICAgICAgICAgICAgIHByaW9yaXR5ID0gIiAlZCIgJSAoaW5pdC5wcmlvcml0eSAtIHNlbGYuaW5pdF9vZmZzZXQpCiAgICAgICAgc2VsZi53cml0ZSgidHJhbnNmb3JtJXMgJXMiICUgKHByaW9yaXR5LCBhc3QudmFybmFtZSkpCiAgICAgICAgaWYgYXN0LnBhcmFtZXRlcnMgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHNlbGYud3JpdGUocmVjb25zdHJ1Y3RfcGFyYW1pbmZvKGFzdC5wYXJhbWV0ZXJzKSkKCiAgICAgICAgaWYgaGFzYXR0cihhc3QsICJhdGwiKSBhbmQgYXN0LmF0bCBpcyBub3QgTm9uZToKICAgICAgICAgICAgc2VsZi53cml0ZSgiOiIpCiAgICAgICAgICAgIHNlbGYucHJpbnRfYXRsKGFzdC5hdGwpCgogICAgIyBEaXJlY3RpbmcgcmVsYXRlZCBmdW5jdGlvbnMKCiAgICBAZGlzcGF0Y2gocmVucHkuYXN0LlNob3cpCiAgICBkZWYgcHJpbnRfc2hvdyhzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCJzaG93ICIpCiAgICAgICAgbmVlZHNfc3BhY2UgPSBzZWxmLnByaW50X2ltc3BlYyhhc3QuaW1zcGVjKQoKICAgICAgICBpZiBzZWxmLnBhaXJlZF93aXRoOgogICAgICAgICAgICBpZiBuZWVkc19zcGFjZToKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoIiAiKQogICAgICAgICAgICBzZWxmLndyaXRlKCJ3aXRoICVzIiAlIHNlbGYucGFpcmVkX3dpdGgpCiAgICAgICAgICAgIHNlbGYucGFpcmVkX3dpdGggPSBUcnVlCgogICAgICAgIGlmIGhhc2F0dHIoYXN0LCAiYXRsIikgYW5kIGFzdC5hdGwgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHNlbGYud3JpdGUoIjoiKQogICAgICAgICAgICBzZWxmLnByaW50X2F0bChhc3QuYXRsKQoKICAgIEBkaXNwYXRjaChyZW5weS5hc3QuU2hvd0xheWVyKQogICAgZGVmIHByaW50X3Nob3dsYXllcihzZWxmLCBhc3Qp"
        <nul set /p="OgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCJzaG93IGxheWVyICVzIiAlIGFzdC5sYXllcikKCiAgICAgICAgaWYgYXN0LmF0X2xpc3Q6CiAgICAgICAgICAgIHNlbGYud3JpdGUoIiBhdCAlcyIgJSAnLCAnLmpvaW4oYXN0LmF0X2xpc3QpKQoKICAgICAgICBpZiBoYXNhdHRyKGFzdCwgImF0bCIpIGFuZCBhc3QuYXRsIGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKCI6IikKICAgICAgICAgICAgc2VsZi5wcmludF9hdGwoYXN0LmF0bCkKCiAgICBAZGlzcGF0Y2gocmVucHkuYXN0LlNjZW5lKQogICAgZGVmIHByaW50X3NjZW5lKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoInNjZW5lIikKCiAgICAgICAgaWYgYXN0Lmltc3BlYyBpcyBOb25lOgogICAgICAgICAgICBpZiBpc2luc3RhbmNlKGFzdC5sYXllciwgdW5pY29kZSk6CiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCIgb25sYXllciAlcyIgJSBhc3QubGF5ZXIpCiAgICAgICAgICAgIG5lZWRzX3NwYWNlID0gVHJ1ZQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYud3JpdGUoIiAiKQogICAgICAgICAgICBuZWVkc19zcGFjZSA9IHNlbGYucHJpbnRfaW1zcGVjKGFzdC5pbXNwZWMpCgogICAgICAgIGlmIHNlbGYucGFpcmVkX3dpdGg6CiAgICAgICAgICAgIGlmIG5lZWRzX3NwYWNlOgogICAgICAgICAgICAgICAgc2VsZi53cml0ZSgiICIpCiAgICAgICAgICAgIHNlbGYud3JpdGUoIndpdGggJXMiICUgc2VsZi5wYWlyZWRfd2l0aCkKICAgICAgICAgICAgc2VsZi5wYWlyZWRfd2l0aCA9IFRydWUKCiAgICAgICAgaWYgaGFzYXR0cihhc3QsICJhdGwiKSBhbmQgYXN0LmF0bCBpcyBub3QgTm9uZToKICAgICAgICAgICAgc2VsZi53cml0ZSgiOiIpCiAgICAgICAgICAgIHNlbGYucHJpbnRfYXRsKGFzdC5hdGwpCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5IaWRlKQogICAgZGVmIHByaW50X2hpZGUoc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgiaGlkZSAiKQogICAgICAgIG5lZWRzX3NwYWNlID0gc2VsZi5wcmludF9pbXNwZWMoYXN0Lmltc3BlYykKICAgICAgICBpZiBzZWxmLnBhaXJlZF93aXRoOgogICAgICAgICAgICBpZiBuZWVkc19zcGFjZToKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoIiAiKQogICAgICAgICAgICBzZWxmLndyaXRlKCJ3aXRoICVzIiAlIHNlbGYucGFpcmVkX3dpdGgpCiAgICAgICAgICAgIHNlbGYucGFpcmVkX3dpdGggPSBUcnVlCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5XaXRoKQogICAgZGVmIHByaW50X3dpdGgoc2VsZiwgYXN0KToKICAgICAgICAjIHRoZSAncGFpcmVkJyBhdHRyaWJ1dGUgaW5kaWNhdGVzIHRoYXQgdGhpcyB3aXRoCiAgICAgICAgIyBhbmQgd2l0aCBub2RlIGFmdGVyd2FyZHMgYXJlIHBhcnQgb2YgYSBwb3N0Zml4CiAgICAgICAgIyB3aXRoIHN0YXRlbWVudC4gZGV0ZWN0IHRoaXMgYW5kIHByb2Nlc3MgaXQgcHJvcGVybHkKICAgICAgICBpZiBoYXNhdHRyKGFzdCwgInBhaXJlZCIpIGFuZCBhc3QucGFpcmVkIGlzIG5vdCBOb25lOgogICAgICAgICAgICAjIFNhbml0eSBjaGVjay4gY2hlY2sgaWYgdGhlcmUncyBhIG1hdGNoaW5nIHdpdGggc3RhdGVtZW50IHR3byBub2RlcyBmdXJ0aGVyCiAgICAgICAgICAgIGlmIG5vdChpc2luc3RhbmNlKHNlbGYuYmxvY2tbc2VsZi5pbmRleCArIDJdLCByZW5weS5hc3QuV2l0aCkgYW5kCiAgICAgICAgICAgICAgICAgICBzZWxmLmJsb2NrW3NlbGYuaW5kZXggKyAyXS5leHByID09IGFzdC5wYWlyZWQpOgogICAgICAgICAgICAgICAgcmFpc2UgRXhjZXB0aW9uKCJVbm1hdGNoZWQgcGFpcmVkIHdpdGggezB9ICE9IHsxfSIuZm9ybWF0KAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIHJlcHIoc2VsZi5wYWlyZWRfd2l0aCksIHJlcHIoYXN0LmV4cHIpKSkKCiAgICAgICAgICAgIHNlbGYucGFpcmVkX3dpdGggPSBhc3QucGFpcmVkCgogICAgICAgIGVsaWYgc2VsZi5wYWlyZWRfd2l0aDoKICAgICAgICAgICAgIyBDaGVjayBpZiBpdCB3YXMgY29uc3VtZWQgYnkgYSBzaG93L3NjZW5lIHN0YXRlbWVudAogICAgICAgICAgICBpZiBzZWxmLnBhaXJlZF93aXRoIGlzIG5vdCBUcnVlOgogICAgICAgICAgICAgICAgc2VsZi53cml0ZSgiIHdpdGggJXMiICUgYXN0LmV4cHIpCiAgICAgICAgICAgIHNlbGYucGFpcmVkX3dpdGggPSBGYWxzZQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYuYWR2YW5jZV90b19saW5lKGFzdC5saW5lbnVtYmVyKQogICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgIHNlbGYud3JpdGUoIndpdGggJXMiICUgYXN0LmV4cHIpCiAgICAgICAgICAgIHNlbGYucGFpcmVkX3dpdGggPSBGYWxzZQoKICAgIEBkaXNwYXRjaChyZW5weS5hc3QuQ2FtZXJhKQogICAgZGVmIHByaW50X2NhbWVyYShzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCJjYW1lcmEiKQoKICAgICAgICBpZiBhc3QubmFtZSAhPSAibWFzdGVyIjoKICAgICAgICAgICAgc2VsZi53cml0ZSgiICVzIiAlIGFzdC5uYW1lKQoKICAgICAgICBpZiBhc3QuYXRfbGlzdDoKICAgICAgICAgICAgc2VsZi53cml0ZSgiIGF0ICVzIiAlICIsICIuam9pbihhc3QuYXRfbGlzdCkpCgogICAgICAgIGlmIGFzdC5hdGwgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHNlbGYud3JpdGUoIjoiKQogICAgICAgICAgICBzZWxmLnByaW50X2F0bChhc3QuYXRsKQoKICAgICMgRmxvdyBjb250cm9sCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5MYWJlbCkKICAgIGRlZiBwcmludF9sYWJlbChzZWxmLCBhc3QpOgogICAgICAgICMgSWYgYSBDYWxsIGJsb2NrIHByZWNlZGVkIHVzLCBpdCBwcmludGVkIHVzIGFzICJmcm9tIgogICAgICAgIGlmIChzZWxmLmluZGV4IGFuZCBpc2luc3RhbmNlKHNlbGYuYmxvY2tbc2VsZi5pbmRleCAtIDFdLCByZW5weS5hc3QuQ2FsbCkpOgogICAgICAgICAgICByZXR1cm4KCiAgICAgICAgIyBTZWUgaWYgd2UncmUgdGhlIGxhYmVsIGZvciBhIG1lbnUsIHJhdGhlciB0aGFuIGEgc3RhbmRhbG9uZSBsYWJlbC4KICAgICAgICBpZiBub3QgYXN0LmJsb2NrIGFuZCAobm90IGhhc2F0dHIoYXN0LCAncGFyYW1ldGVycycpIG9yIGFzdC5wYXJhbWV0ZXJzIGlzIE5vbmUpOgogICAgICAgICAgICByZW1haW5pbmdfYmxvY2tzID0gbGVuKHNlbGYuYmxvY2spIC0gc2VsZi5pbmRleAogICAgICAgICAgICBpZiByZW1haW5pbmdfYmxvY2tzID4gMToKICAgICAgICAgICAgICAgICMgTGFiZWwgZm9sbG93ZWQgYnkgYSBtZW51CiAgICAgICAgICAgICAgICBuZXh0X2FzdCA9IHNlbGYuYmxvY2tbc2VsZi5pbmRleCArIDFdCiAgICAgICAgICAgICAgICBpZiBpc2luc3RhbmNlKG5leHRfYXN0LCByZW5weS5hc3QuTWVudSkgYW5kIG5leHRfYXN0LmxpbmVudW1iZXIgPT0gYXN0LmxpbmVudW1iZXI6CiAgICAgICAgICAgICAgICAgICAgc2VsZi5sYWJlbF9pbnNpZGVfbWVudSA9IGFzdAogICAgICAgICAgICAgICAgICAgIHJldHVybgoKICAgICAgICAgICAgaWYgcmVtYWluaW5nX2Jsb2NrcyA+IDI6CiAgICAgICAgICAgICAgICAjIExhYmVsLCBmb2xsb3dlZCBieSBhIHNheSwgZm9sbG93ZWQgYnkgYSBtZW51CiAgICAgICAgICAgICAgICBuZXh0X25leHRfYXN0ID0gc2VsZi5ibG9ja1tzZWxmLmluZGV4ICsgMl0KICAgICAgICAgICAgICAgIGlmIChpc2luc3RhbmNlKG5leHRfYXN0LCByZW5weS5hc3QuU2F5KSBhbmQKICAgICAgICAgICAgICAgICAgICBpc2luc3RhbmNlKG5leHRfbmV4dF9hc3QsIHJlbnB5LmFzdC5NZW51KSBhbmQKICAgICAgICAgICAgICAgICAgICBuZXh0X25leHRfYXN0LmxpbmVudW1iZXIgPT0gYXN0LmxpbmVudW1iZXIgYW5kCiAgICAgICAgICAgICAgICAgICAgc2VsZi5zYXlfYmVsb25nc190b19tZW51KG5leHRfYXN0LCBuZXh0X25leHRfYXN0KSk6CgogICAgICAgICAgICAgICAgICAgIHNlbGYubGFiZWxfaW5zaWRlX21lbnUgPSBhc3QKICAgICAgICAgICAgICAgICAgICByZXR1cm4KCiAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2xpbmUoYXN0LmxpbmVudW1iZXIpCiAgICAgICAgc2VsZi5pbmRlbnQoKQoKICAgICAgICAjIEl0J3MgcG9zc2libGUgdGhhdCB3ZSdyZSBhbiAiaW5pdCBsYWJlbCIsIG5vdCBhIHJlZ3VsYXIgbGFiZWwuIFRoZXJlJ3Mgbm8gd2F5IHRvIGtub3cKICAgICAgICAjIGlmIHdlIGFyZSB1bnRpbCB3ZSBwYXJzZSBvdXIgY2hpbGRyZW4sIHNvIHRlbXBvcmFyaWx5IHJlZGlyZWN0IGFsbCBvZiBvdXIgb3V0cHV0IHVudGlsCiAgICAgICAgIyB0aGF0J3MgZG9uZSwgc28gdGhhdCB3ZSBjYW4gc3F1ZWV6ZSBpbiBhbiAiaW5pdCAiIGlmIHdlIGFyZS4KICAgICAgICBvdXRfZmlsZSA9IHNlbGYub3V0X2ZpbGUKICAgICAgICBzZWxmLm91dF9maWxlID0gU3RyaW5nSU8oKQogICAgICAgIG1pc3NpbmdfaW5pdCA9IHNlbGYubWlzc2luZ19pbml0CiAgICAgICAgc2VsZi5taXNzaW5nX2luaXQgPSBGYWxzZQogICAgICAgIHRyeToKICAgICAgICAgICAgc2VsZi53cml0ZSgibGFiZWwgJXMlcyVzOiIgJSAoCiAgICAgICAgICAgICAgICBhc3QubmFtZSwKICAgICAgICAgICAgICAgIHJlY29uc3RydWN0X3BhcmFtaW5mbyhhc3QucGFyYW1ldGVycykgaWYgaGFzYXR0cihhc3QsICdwYXJhbWV0ZXJzJykgZWxzZSAnJywKICAgICAgICAgICAgICAgICIgaGlkZSIgaWYgaGFzYXR0cihhc3QsICdoaWRlJykgYW5kIGFzdC5oaWRlIGVsc2UgIiIpKQogICAgICAgICAgICBzZWxmLnByaW50X25vZGVzKGFzdC5ibG9jaywgMSkKICAgICAgICBmaW5hbGx5OgogICAgICAgICAgICBpZiBzZWxmLm1pc3NpbmdfaW5pdDoKICAgICAgICAgICAgICAgIG91dF9maWxlLndyaXRlKCJpbml0ICIpCiAgICAgICAgICAgIHNlbGYubWlzc2luZ19pbml0ID0gbWlzc2luZ19pbml0CiAgICAgICAgICAgIG91dF9maWxlLndyaXRlKHNlbGYub3V0X2ZpbGUuZ2V0dmFsdWUoKSkKICAgICAgICAgICAgc2VsZi5vdXRfZmlsZSA9IG91dF9maWxlCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5KdW1wKQogICAgZGVmIHByaW50X2p1bXAoc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgianVtcCAlcyVzIiAlICgiZXhwcmVzc2lvbiAiIGlmIGFzdC5leHByZXNzaW9uIGVsc2UgIiIsIGFzdC50YXJnZXQpKQoKICAgIEBkaXNwYXRjaChyZW5weS5hc3QuQ2FsbCkKICAgIGRlZiBwcmludF9jYWxsKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHdvcmRzID0gV29yZENvbmNhdGVuYXRvcihGYWxzZSkKICAgICAgICB3b3Jkcy5hcHBlbmQoImNhbGwiKQogICAgICAgIGlmIGFzdC5leHByZXNzaW9uOgogICAgICAgICAgICB3b3Jkcy5hcHBlbmQoImV4cHJlc3Npb24iKQogICAgICAgIHdvcmRzLmFwcGVuZChhc3QubGFiZWwpCgogICAgICAgIGlmIGhhc2F0dHIoYXN0LCAnYXJndW1lbnRzJykgYW5kIGFzdC5hcmd1bWVudHMgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIGlmIGFzdC5leHByZXNzaW9uOgogICAgICAgICAgICAgICAgd29yZHMuYXBwZW5kKCJwYXNzIikKICAgICAgICAgICAgd29yZHMuYXBwZW5kKHJlY29uc3RydWN0X2FyZ2luZm8oYXN0LmFyZ3VtZW50cykpCgogICAgICAg"
        <nul set /p="ICMgV2UgZG9uJ3QgaGF2ZSB0byBjaGVjayBpZiB0aGVyZSdzIGVub3VnaCBlbGVtZW50cyBoZXJlLAogICAgICAgICMgc2luY2UgYSBMYWJlbCBvciBhIFBhc3MgaXMgYWx3YXlzIGVtaXR0ZWQgYWZ0ZXIgYSBDYWxsLgogICAgICAgIG5leHRfYmxvY2sgPSBzZWxmLmJsb2NrW3NlbGYuaW5kZXggKyAxXQogICAgICAgIGlmIGlzaW5zdGFuY2UobmV4dF9ibG9jaywgcmVucHkuYXN0LkxhYmVsKToKICAgICAgICAgICAgd29yZHMuYXBwZW5kKCJmcm9tICVzIiAlIG5leHRfYmxvY2submFtZSkKCiAgICAgICAgc2VsZi53cml0ZSh3b3Jkcy5qb2luKCkpCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5SZXR1cm4pCiAgICBkZWYgcHJpbnRfcmV0dXJuKHNlbGYsIGFzdCk6CiAgICAgICAgaWYgKChub3QgaGFzYXR0cihhc3QsICdleHByZXNzaW9uJykgb3IgYXN0LmV4cHJlc3Npb24gaXMgTm9uZSkgYW5kIHNlbGYucGFyZW50IGlzIE5vbmUgYW5kCiAgICAgICAgICAgIHNlbGYuaW5kZXggKyAxID09IGxlbihzZWxmLmJsb2NrKSBhbmQgc2VsZi5pbmRleCBhbmQKICAgICAgICAgICAgYXN0LmxpbmVudW1iZXIgPT0gc2VsZi5ibG9ja1tzZWxmLmluZGV4IC0gMV0ubGluZW51bWJlcik6CiAgICAgICAgICAgICMgQXMgb2YgUmVuJ1B5IGNvbW1pdCAzNTZjNmUzNCwgYSByZXR1cm4gc3RhdGVtZW50IGlzIGFkZGVkIHRvCiAgICAgICAgICAgICMgdGhlIGVuZCBvZiBlYWNoIHJweWMgZmlsZS4gRG9uJ3QgaW5jbHVkZSB0aGlzIGluIHRoZSBzb3VyY2UuCiAgICAgICAgICAgIHJldHVybgoKICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShhc3QubGluZW51bWJlcikKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgicmV0dXJuIikKCiAgICAgICAgaWYgaGFzYXR0cihhc3QsICdleHByZXNzaW9uJykgYW5kIGFzdC5leHByZXNzaW9uIGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKCIgJXMiICUgYXN0LmV4cHJlc3Npb24pCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5JZikKICAgIGRlZiBwcmludF9pZihzZWxmLCBhc3QpOgogICAgICAgIHN0YXRlbWVudCA9IEZpcnN0KCJpZiAlczoiLCAiZWxpZiAlczoiKQoKICAgICAgICBmb3IgaSwgKGNvbmRpdGlvbiwgYmxvY2spIGluIGVudW1lcmF0ZShhc3QuZW50cmllcyk6CiAgICAgICAgICAgICMgVGhlIHVuaWNvZGUgc3RyaW5nICJUcnVlIiBpcyB1c2VkIGFzIHRoZSBjb25kaXRpb24gZm9yIGVsc2U6LgogICAgICAgICAgICAjIEJ1dCBpZiBpdCdzIGFuIGFjdHVhbCBleHByZXNzaW9uLCBpdCdzIGEgcmVucHkuYXN0LlB5RXhwcgogICAgICAgICAgICBpZiAoaSArIDEpID09IGxlbihhc3QuZW50cmllcykgYW5kIG5vdCBpc2luc3RhbmNlKGNvbmRpdGlvbiwgcmVucHkuYXN0LlB5RXhwcik6CiAgICAgICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCJlbHNlOiIpCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBpZihoYXNhdHRyKGNvbmRpdGlvbiwgJ2xpbmVudW1iZXInKSk6CiAgICAgICAgICAgICAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2xpbmUoY29uZGl0aW9uLmxpbmVudW1iZXIpCiAgICAgICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKHN0YXRlbWVudCgpICUgY29uZGl0aW9uKQoKICAgICAgICAgICAgc2VsZi5wcmludF9ub2RlcyhibG9jaywgMSkKCiAgICBAZGlzcGF0Y2gocmVucHkuYXN0LldoaWxlKQogICAgZGVmIHByaW50X3doaWxlKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoIndoaWxlICVzOiIgJSBhc3QuY29uZGl0aW9uKQoKICAgICAgICBzZWxmLnByaW50X25vZGVzKGFzdC5ibG9jaywgMSkKCiAgICBAZGlzcGF0Y2gocmVucHkuYXN0LlBhc3MpCiAgICBkZWYgcHJpbnRfcGFzcyhzZWxmLCBhc3QpOgogICAgICAgIGlmIChzZWxmLmluZGV4IGFuZAogICAgICAgICAgICBpc2luc3RhbmNlKHNlbGYuYmxvY2tbc2VsZi5pbmRleCAtIDFdLCByZW5weS5hc3QuQ2FsbCkpOgogICAgICAgICAgICByZXR1cm4KCiAgICAgICAgaWYgKHNlbGYuaW5kZXggPiAxIGFuZAogICAgICAgICAgICBpc2luc3RhbmNlKHNlbGYuYmxvY2tbc2VsZi5pbmRleCAtIDJdLCByZW5weS5hc3QuQ2FsbCkgYW5kCiAgICAgICAgICAgIGlzaW5zdGFuY2Uoc2VsZi5ibG9ja1tzZWxmLmluZGV4IC0gMV0sIHJlbnB5LmFzdC5MYWJlbCkgYW5kCiAgICAgICAgICAgIHNlbGYuYmxvY2tbc2VsZi5pbmRleCAtIDJdLmxpbmVudW1iZXIgPT0gYXN0LmxpbmVudW1iZXIpOgogICAgICAgICAgICByZXR1cm4KCiAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2xpbmUoYXN0LmxpbmVudW1iZXIpCiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoInBhc3MiKQoKICAgIGRlZiBzaG91bGRfY29tZV9iZWZvcmUoc2VsZiwgZmlyc3QsIHNlY29uZCk6CiAgICAgICAgcmV0dXJuIGZpcnN0LmxpbmVudW1iZXIgPCBzZWNvbmQubGluZW51bWJlcgoKICAgIGRlZiByZXF1aXJlX2luaXQoc2VsZik6CiAgICAgICAgaWYgbm90IHNlbGYuaW5faW5pdDoKICAgICAgICAgICAgc2VsZi5taXNzaW5nX2luaXQgPSBUcnVlCgogICAgZGVmIHNldF9iZXN0X2luaXRfb2Zmc2V0KHNlbGYsIG5vZGVzKToKICAgICAgICB2b3RlcyA9IHt9CiAgICAgICAgZm9yIGFzdCBpbiBub2RlczoKICAgICAgICAgICAgaWYgbm90IGlzaW5zdGFuY2UoYXN0LCByZW5weS5hc3QuSW5pdCk6CiAgICAgICAgICAgICAgICBjb250aW51ZQogICAgICAgICAgICBvZmZzZXQgPSBhc3QucHJpb3JpdHkKICAgICAgICAgICAgIyBLZWVwIHRoaXMgYmxvY2sgaW4gc3luYyB3aXRoIHByaW50X2luaXQKICAgICAgICAgICAgaWYgbGVuKGFzdC5ibG9jaykgPT0gMSBhbmQgbm90IHNlbGYuc2hvdWxkX2NvbWVfYmVmb3JlKGFzdCwgYXN0LmJsb2NrWzBdKToKICAgICAgICAgICAgICAgIGlmIGlzaW5zdGFuY2UoYXN0LmJsb2NrWzBdLCByZW5weS5hc3QuU2NyZWVuKToKICAgICAgICAgICAgICAgICAgICBvZmZzZXQgLT0gLTUwMAogICAgICAgICAgICAgICAgZWxpZiBpc2luc3RhbmNlKGFzdC5ibG9ja1swXSwgcmVucHkuYXN0LlRlc3RjYXNlKToKICAgICAgICAgICAgICAgICAgICBvZmZzZXQgLT0gNTAwCiAgICAgICAgICAgICAgICBlbGlmIGlzaW5zdGFuY2UoYXN0LmJsb2NrWzBdLCByZW5weS5hc3QuSW1hZ2UpOgogICAgICAgICAgICAgICAgICAgIG9mZnNldCAtPSA1MDAgaWYgc2VsZi5pc18zNTZjNmUzNF9vcl9sYXRlciBlbHNlIDk5MAogICAgICAgICAgICB2b3Rlc1tvZmZzZXRdID0gdm90ZXMuZ2V0KG9mZnNldCwgMCkgKyAxCiAgICAgICAgaWYgdm90ZXM6CiAgICAgICAgICAgIHdpbm5lciA9IG1heCh2b3Rlcywga2V5PXZvdGVzLmdldCkKICAgICAgICAgICAgIyBJdCdzIG9ubHkgd29ydGggc2V0dGluZyBhbiBpbml0IG9mZnNldCBpZiBpdCB3b3VsZCBzYXZlCiAgICAgICAgICAgICMgbW9yZSB0aGFuIG9uZSBwcmlvcml0eSBzcGVjaWZpY2F0aW9uIHZlcnN1cyBub3Qgc2V0dGluZyBvbmUuCiAgICAgICAgICAgIGlmIHZvdGVzLmdldCgwLCAwKSArIDEgPCB2b3Rlc1t3aW5uZXJdOgogICAgICAgICAgICAgICAgc2VsZi5zZXRfaW5pdF9vZmZzZXQod2lubmVyKQoKICAgIGRlZiBzZXRfaW5pdF9vZmZzZXQoc2VsZiwgb2Zmc2V0KToKICAgICAgICBkZWYgZG9fc2V0X2luaXRfb2Zmc2V0KGxpbmVudW1iZXIpOgogICAgICAgICAgICAjIGlmIHdlIGdvdCB0byB0aGUgZW5kIG9mIHRoZSBmaWxlIGFuZCBoYXZlbid0IGVtaXR0ZWQgdGhpcyB5ZXQsCiAgICAgICAgICAgICMgZG9uJ3QgYm90aGVyLCBzaW5jZSBpdCBvbmx5IGFwcGxpZXMgdG8gc3R1ZmYgYmVsb3cgaXQuCiAgICAgICAgICAgIGlmIGxpbmVudW1iZXIgaXMgTm9uZSBvciBsaW5lbnVtYmVyIC0gc2VsZi5saW5lbnVtYmVyIDw9IDEgb3Igc2VsZi5pbmRlbnRfbGV2ZWw6CiAgICAgICAgICAgICAgICByZXR1cm4gVHJ1ZQogICAgICAgICAgICBpZiBvZmZzZXQgIT0gc2VsZi5pbml0X29mZnNldDoKICAgICAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoImluaXQgb2Zmc2V0ID0gJXMiICUgb2Zmc2V0KQogICAgICAgICAgICAgICAgc2VsZi5pbml0X29mZnNldCA9IG9mZnNldAogICAgICAgICAgICByZXR1cm4gRmFsc2UKCiAgICAgICAgc2VsZi5kb193aGVuX2JsYW5rX2xpbmUoZG9fc2V0X2luaXRfb2Zmc2V0KQoKICAgIEBkaXNwYXRjaChyZW5weS5hc3QuSW5pdCkKICAgIGRlZiBwcmludF9pbml0KHNlbGYsIGFzdCk6CiAgICAgICAgaW5faW5pdCA9IHNlbGYuaW5faW5pdAogICAgICAgIHNlbGYuaW5faW5pdCA9IFRydWUKICAgICAgICB0cnk6CiAgICAgICAgICAgICMgQSBidW5jaCBvZiBzdGF0ZW1lbnRzIGNhbiBoYXZlIGltcGxpY2l0IGluaXQgYmxvY2tzCiAgICAgICAgICAgICMgRGVmaW5lIGhhcyBhIGRlZmF1bHQgcHJpb3JpdHkgb2YgMCwgc2NyZWVuIG9mIC01MDAgYW5kIGltYWdlIG9mIDk5MAogICAgICAgICAgICAjIEtlZXAgdGhpcyBibG9jayBpbiBzeW5jIHdpdGggc2V0X2Jlc3RfaW5pdF9vZmZzZXQKICAgICAgICAgICAgIyBUT0RPIG1lcmdlIHRoaXMgYW5kIHJlcXVpcmVfaW5pdCBpbnRvIGFub3RoZXIgZGVjb3JhdG9yIG9yIHNvbWV0aGluZwogICAgICAgICAgICBpZiBsZW4oYXN0LmJsb2NrKSA9PSAxIGFuZCAoCiAgICAgICAgICAgICAgICBpc2luc3RhbmNlKGFzdC5ibG9ja1swXSwgKHJlbnB5LmFzdC5EZWZpbmUsCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIHJlbnB5LmFzdC5EZWZhdWx0LAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICByZW5weS5hc3QuVHJhbnNmb3JtKSkgb3IKICAgICAgICAgICAgICAgIChhc3QucHJpb3JpdHkgPT0gLTUwMCArIHNlbGYuaW5pdF9vZmZzZXQgYW5kIGlzaW5zdGFuY2UoYXN0LmJsb2NrWzBdLCByZW5weS5hc3QuU2NyZWVuKSkgb3IKICAgICAgICAgICAgICAgIChhc3QucHJpb3JpdHkgPT0gc2VsZi5pbml0X29mZnNldCBhbmQgaXNpbnN0YW5jZShhc3QuYmxvY2tbMF0sIHJlbnB5LmFzdC5TdHlsZSkpIG9yCiAgICAgICAgICAgICAgICAoYXN0LnByaW9yaXR5ID09IDUwMCArIHNlbGYuaW5pdF9vZmZzZXQgYW5kIGlzaW5zdGFuY2UoYXN0LmJsb2NrWzBdLCByZW5weS5hc3QuVGVzdGNhc2UpKSBvcgogICAgICAgICAgICAgICAgKGFzdC5wcmlvcml0eSA9PSAwICsgc2VsZi5pbml0X29mZnNldCBhbmQgaXNpbnN0YW5jZShhc3QuYmxvY2tbMF0sIHJlbnB5LmFzdC5Vc2VyU3RhdGVtZW50KSBhbmQgYXN0LmJsb2NrWzBdLmxpbmUuc3RhcnRzd2l0aCgibGF5ZXJlZGltYWdlICIpKSBvcgogICAgICAgICAgICAgICAgIyBJbWFnZXMgaGFkIHRoZWlyIGRlZmF1bHQgaW5pdCBwcmlvcml0eSBjaGFuZ2VkIGluIGNvbW1pdCA2NzlmOWUzMSAoUmVuJ1B5IDYuOTkuMTApLgogICAgICAgICAgICAgICAgIyBXZSBkb24ndCBoYXZlIGFueSB3YXkgb2YgZGV0ZWN0aW5nIHRoaXMgY29tbWl0LCB0aG91Z2guIFRoZSBjbG9zZXN0IG9uZSB3ZSBjYW4KICAgICAgICAgICAgICAgICMgZGV0ZWN0IGlzIDM1NmM2ZTM0IChSZW4nUHkgNi45OSkuIEZvciBhbnkgdmVyc2lvbnMgaW4gYmV0d2VlbiB0aGVzZSwgd2UnbGwg"
        <nul set /p="ZW1pdAogICAgICAgICAgICAgICAgIyBhbiB1bm5lY2Vzc2FyeSAiaW5pdCA5OTAgIiBiZWZvcmUgaW1hZ2Ugc3RhdGVtZW50cywgYnV0IHRoaXMgZG9lc24ndCBhZmZlY3QgdGhlIEFTVCwKICAgICAgICAgICAgICAgICMgYW5kIGFueSBvdGhlciBzb2x1dGlvbiB3b3VsZCByZXN1bHQgaW4gaW5jb3JyZWN0IGNvZGUgYmVpbmcgZ2VuZXJhdGVkIGluIHNvbWUgY2FzZXMuCiAgICAgICAgICAgICAgICAoYXN0LnByaW9yaXR5ID09ICg1MDAgaWYgc2VsZi5pc18zNTZjNmUzNF9vcl9sYXRlciBlbHNlIDk5MCkgKyBzZWxmLmluaXRfb2Zmc2V0IGFuZCBpc2luc3RhbmNlKGFzdC5ibG9ja1swXSwgcmVucHkuYXN0LkltYWdlKSkpIGFuZCBub3QgKAogICAgICAgICAgICAgICAgc2VsZi5zaG91bGRfY29tZV9iZWZvcmUoYXN0LCBhc3QuYmxvY2tbMF0pKToKICAgICAgICAgICAgICAgICMgSWYgdGhleSBmdWxmaWxsIHRoaXMgY3JpdGVyaWEgd2UganVzdCBwcmludCB0aGUgY29udGFpbmVkIHN0YXRlbWVudAogICAgICAgICAgICAgICAgc2VsZi5wcmludF9ub2Rlcyhhc3QuYmxvY2spCgogICAgICAgICAgICAjIHRyYW5zbGF0ZXN0cmluZyBzdGF0ZW1lbnRzIGFyZSBzcGxpdCBhcGFydCBhbmQgcHV0IGluIGFuIGluaXQgYmxvY2suCiAgICAgICAgICAgIGVsaWYgKGxlbihhc3QuYmxvY2spID4gMCBhbmQKICAgICAgICAgICAgICAgICAgICBhc3QucHJpb3JpdHkgPT0gc2VsZi5pbml0X29mZnNldCBhbmQKICAgICAgICAgICAgICAgICAgICBhbGwoaXNpbnN0YW5jZShpLCByZW5weS5hc3QuVHJhbnNsYXRlU3RyaW5nKSBmb3IgaSBpbiBhc3QuYmxvY2spIGFuZAogICAgICAgICAgICAgICAgICAgIGFsbChpLmxhbmd1YWdlID09IGFzdC5ibG9ja1swXS5sYW5ndWFnZSBmb3IgaSBpbiBhc3QuYmxvY2tbMTpdKSk6CiAgICAgICAgICAgICAgICBzZWxmLnByaW50X25vZGVzKGFzdC5ibG9jaykKCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCJpbml0IikKICAgICAgICAgICAgICAgIGlmIGFzdC5wcmlvcml0eSAhPSBzZWxmLmluaXRfb2Zmc2V0OgogICAgICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoIiAlZCIgJSAoYXN0LnByaW9yaXR5IC0gc2VsZi5pbml0X29mZnNldCkpCgogICAgICAgICAgICAgICAgaWYgbGVuKGFzdC5ibG9jaykgPT0gMSBhbmQgbm90IHNlbGYuc2hvdWxkX2NvbWVfYmVmb3JlKGFzdCwgYXN0LmJsb2NrWzBdKToKICAgICAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCIgIikKICAgICAgICAgICAgICAgICAgICBzZWxmLnNraXBfaW5kZW50X3VudGlsX3dyaXRlID0gVHJ1ZQogICAgICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfbm9kZXMoYXN0LmJsb2NrKQogICAgICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCI6IikKICAgICAgICAgICAgICAgICAgICBzZWxmLnByaW50X25vZGVzKGFzdC5ibG9jaywgMSkKICAgICAgICBmaW5hbGx5OgogICAgICAgICAgICBzZWxmLmluX2luaXQgPSBpbl9pbml0CgogICAgZGVmIHByaW50X3NheV9pbnNpZGVfbWVudShzZWxmKToKICAgICAgICBzZWxmLnByaW50X3NheShzZWxmLnNheV9pbnNpZGVfbWVudSwgaW5tZW51PVRydWUpCiAgICAgICAgc2VsZi5zYXlfaW5zaWRlX21lbnUgPSBOb25lCgogICAgZGVmIHByaW50X21lbnVfaXRlbShzZWxmLCBsYWJlbCwgY29uZGl0aW9uLCBibG9jaywgYXJndW1lbnRzKToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgnIiVzIicgJSBzdHJpbmdfZXNjYXBlKGxhYmVsKSkKCiAgICAgICAgaWYgYXJndW1lbnRzIGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKHJlY29uc3RydWN0X2FyZ2luZm8oYXJndW1lbnRzKSkKCiAgICAgICAgaWYgYmxvY2sgaXMgbm90IE5vbmU6CiAgICAgICAgICAgICMgcmVuJ3B5IHVzZXMgdGhlIHVuaWNvZGUgc3RyaW5nICJUcnVlIiBhcyBjb25kaXRpb24gd2hlbiB0aGVyZSBpc24ndCBvbmUuCiAgICAgICAgICAgIGlmIGlzaW5zdGFuY2UoY29uZGl0aW9uLCByZW5weS5hc3QuUHlFeHByKToKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoIiBpZiAlcyIgJSBjb25kaXRpb24pCiAgICAgICAgICAgIHNlbGYud3JpdGUoIjoiKQogICAgICAgICAgICBzZWxmLnByaW50X25vZGVzKGJsb2NrLCAxKQoKICAgIEBkaXNwYXRjaChyZW5weS5hc3QuTWVudSkKICAgIGRlZiBwcmludF9tZW51KHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoIm1lbnUiKQogICAgICAgIGlmIHNlbGYubGFiZWxfaW5zaWRlX21lbnUgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHNlbGYud3JpdGUoIiAlcyIgJSBzZWxmLmxhYmVsX2luc2lkZV9tZW51Lm5hbWUpCiAgICAgICAgICAgIHNlbGYubGFiZWxfaW5zaWRlX21lbnUgPSBOb25lCgogICAgICAgIGlmIGhhc2F0dHIoYXN0LCAiYXJndW1lbnRzIikgYW5kIGFzdC5hcmd1bWVudHMgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHNlbGYud3JpdGUocmVjb25zdHJ1Y3RfYXJnaW5mbyhhc3QuYXJndW1lbnRzKSkKCiAgICAgICAgc2VsZi53cml0ZSgiOiIpCgogICAgICAgIHdpdGggc2VsZi5pbmNyZWFzZV9pbmRlbnQoKToKICAgICAgICAgICAgaWYgYXN0LndpdGhfIGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgICAgICAgICAgc2VsZi53cml0ZSgid2l0aCAlcyIgJSBhc3Qud2l0aF8pCgogICAgICAgICAgICBpZiBhc3Quc2V0IGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgICAgICAgICAgc2VsZi53cml0ZSgic2V0ICVzIiAlIGFzdC5zZXQpCgogICAgICAgICAgICBpZiBoYXNhdHRyKGFzdCwgIml0ZW1fYXJndW1lbnRzIik6CiAgICAgICAgICAgICAgICBpdGVtX2FyZ3VtZW50cyA9IGFzdC5pdGVtX2FyZ3VtZW50cwogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgaXRlbV9hcmd1bWVudHMgPSBbTm9uZV0gKiBsZW4oYXN0Lml0ZW1zKQoKICAgICAgICAgICAgZm9yIChsYWJlbCwgY29uZGl0aW9uLCBibG9jayksIGFyZ3VtZW50cyBpbiB6aXAoYXN0Lml0ZW1zLCBpdGVtX2FyZ3VtZW50cyk6CiAgICAgICAgICAgICAgICBpZiBzZWxmLm9wdGlvbnMudHJhbnNsYXRvcjoKICAgICAgICAgICAgICAgICAgICBsYWJlbCA9IHNlbGYub3B0aW9ucy50cmFuc2xhdG9yLnN0cmluZ3MuZ2V0KGxhYmVsLCBsYWJlbCkKCiAgICAgICAgICAgICAgICBzdGF0ZSA9IE5vbmUKCiAgICAgICAgICAgICAgICAjIGlmIHRoZSBjb25kaXRpb24gaXMgYSB1bmljb2RlIHN1YmNsYXNzIHdpdGggYSAibGluZW51bWJlciIgYXR0cmlidXRlIGl0IHdhcyBzY3JpcHQuCiAgICAgICAgICAgICAgICAjIElmIGl0IGlzbid0IHJlbidweSB1c2VkIHRvIGluc2VydCBhICJUcnVlIiBzdHJpbmcuIFRoaXMgc3RyaW5nIHVzZWQgdG8gYmUgb2YgdHlwZSBzdHIKICAgICAgICAgICAgICAgICMgYnV0IG5vd2FkYXlzIGl0J3Mgb2YgdGltZSB1bmljb2RlLCBqdXN0IG5vdCBvZiB0eXBlIFB5RXhwcgogICAgICAgICAgICAgICAgaWYgaXNpbnN0YW5jZShjb25kaXRpb24sIHVuaWNvZGUpIGFuZCBoYXNhdHRyKGNvbmRpdGlvbiwgImxpbmVudW1iZXIiKToKICAgICAgICAgICAgICAgICAgICBpZiBzZWxmLnNheV9pbnNpZGVfbWVudSBpcyBub3QgTm9uZSBhbmQgY29uZGl0aW9uLmxpbmVudW1iZXIgPiBzZWxmLmxpbmVudW1iZXIgKyAxOgogICAgICAgICAgICAgICAgICAgICAgICAjIFRoZSBlYXN5IGNhc2U6IHdlIGtub3cgdGhlIGxpbmUgbnVtYmVyIHRoYXQgdGhlIG1lbnUgaXRlbSBpcyBvbiwgYmVjYXVzZSB0aGUgY29uZGl0aW9uIHRlbGxzIHVzCiAgICAgICAgICAgICAgICAgICAgICAgICMgU28gd2UgcHV0IHRoZSBzYXkgc3RhdGVtZW50IGhlcmUgaWYgdGhlcmUncyByb29tIGZvciBpdCwgb3IgZG9uJ3QgaWYgdGhlcmUncyBub3QKICAgICAgICAgICAgICAgICAgICAgICAgc2VsZi5wcmludF9zYXlfaW5zaWRlX21lbnUoKQogICAgICAgICAgICAgICAgICAgIHNlbGYuYWR2YW5jZV90b19saW5lKGNvbmRpdGlvbi5saW5lbnVtYmVyKQogICAgICAgICAgICAgICAgZWxpZiBzZWxmLnNheV9pbnNpZGVfbWVudSBpcyBub3QgTm9uZToKICAgICAgICAgICAgICAgICAgICAjIFRoZSBoYXJkIGNhc2U6IHdlIGRvbid0IGtub3cgdGhlIGxpbmUgbnVtYmVyIHRoYXQgdGhlIG1lbnUgaXRlbSBpcyBvbgogICAgICAgICAgICAgICAgICAgICMgU28gdHJ5IHRvIHB1dCBpdCBpbiwgYnV0IGJlIHByZXBhcmVkIHRvIGJhY2sgaXQgb3V0IGlmIHRoYXQgcHV0cyB1cyBiZWhpbmQgb24gdGhlIGxpbmUgbnVtYmVyCiAgICAgICAgICAgICAgICAgICAgc3RhdGUgPSBzZWxmLnNhdmVfc3RhdGUoKQogICAgICAgICAgICAgICAgICAgIHNlbGYubW9zdF9saW5lc19iZWhpbmQgPSBzZWxmLmxhc3RfbGluZXNfYmVoaW5kCiAgICAgICAgICAgICAgICAgICAgc2VsZi5wcmludF9zYXlfaW5zaWRlX21lbnUoKQoKICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfbWVudV9pdGVtKGxhYmVsLCBjb25kaXRpb24sIGJsb2NrLCBhcmd1bWVudHMpCgogICAgICAgICAgICAgICAgaWYgc3RhdGUgaXMgbm90IE5vbmU6CiAgICAgICAgICAgICAgICAgICAgaWYgc2VsZi5tb3N0X2xpbmVzX2JlaGluZCA+IHN0YXRlWzddOiAjIHN0YXRlWzddIGlzIHRoZSBzYXZlZCB2YWx1ZSBvZiBzZWxmLmxhc3RfbGluZXNfYmVoaW5kCiAgICAgICAgICAgICAgICAgICAgICAgICMgV2UgdHJpZWQgdG8gcHJpbnQgdGhlIHNheSBzdGF0ZW1lbnQgdGhhdCdzIGluc2lkZSB0aGUgbWVudSwgYnV0IGl0IGRpZG4ndCBmaXQgaGVyZQogICAgICAgICAgICAgICAgICAgICAgICAjIFVuZG8gaXQgYW5kIHByaW50IHRoaXMgaXRlbSBhZ2FpbiB3aXRob3V0IGl0LiBXZSdsbCBmaXQgaXQgaW4gbGF0ZXIKICAgICAgICAgICAgICAgICAgICAgICAgc2VsZi5yb2xsYmFja19zdGF0ZShzdGF0ZSkKICAgICAgICAgICAgICAgICAgICAgICAgc2VsZi5wcmludF9tZW51X2l0ZW0obGFiZWwsIGNvbmRpdGlvbiwgYmxvY2ssIGFyZ3VtZW50cykKICAgICAgICAgICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgICAgICAgICBzZWxmLm1vc3RfbGluZXNfYmVoaW5kID0gbWF4KHN0YXRlWzZdLCBzZWxmLm1vc3RfbGluZXNfYmVoaW5kKSAjIHN0YXRlWzZdIGlzIHRoZSBzYXZlZCB2YWx1ZSBvZiBzZWxmLm1vc3RfbGluZXNfYmVoaW5kCiAgICAgICAgICAgICAgICAgICAgICAgIHNlbGYuY29tbWl0X3N0YXRlKHN0YXRlKQoKICAgICAgICAgICAgaWYgc2VsZi5zYXlfaW5zaWRlX21lbnUgaXMgbm90IE5vbmU6CiAgICAgICAgICAgICAgICAjIFRoZXJlIHdhcyBubyByb29tIGZvciB0aGlzIGJlZm9yZSBhbnkgb2YgdGhlIG1lbnUgb3B0aW9ucywgc28gaXQgd2lsbCBqdXN0IGhhdmUgdG8gZ28gYWZ0ZXIgdGhlbSBhbGwKICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfc2F5X2luc2lkZV9tZW51KCkKCiAgICAjIFByb2dyYW1taW5nIHJlbGF0ZWQgZnVuY3Rpb25zCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5QeXRob24pCiAgICBkZWYgcHJpbnRfcHl0aG9uKHNlbGYsIGFzdCwgZWFybHk9RmFsc2UpOgogICAgICAgIHNlbGYuaW5kZW50KCkKCiAgICAgICAg"
        <nul set /p="Y29kZSA9IGFzdC5jb2RlLnNvdXJjZQogICAgICAgIGlmIGNvZGVbMF0gPT0gJ1xuJzoKICAgICAgICAgICAgY29kZSA9IGNvZGVbMTpdCiAgICAgICAgICAgIHNlbGYud3JpdGUoInB5dGhvbiIpCiAgICAgICAgICAgIGlmIGVhcmx5OgogICAgICAgICAgICAgICAgc2VsZi53cml0ZSgiIGVhcmx5IikKICAgICAgICAgICAgaWYgYXN0LmhpZGU6CiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCIgaGlkZSIpCiAgICAgICAgICAgIGlmIGhhc2F0dHIoYXN0LCAic3RvcmUiKSBhbmQgYXN0LnN0b3JlICE9ICJzdG9yZSI6CiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCIgaW4gIikKICAgICAgICAgICAgICAgICMgU3RyaXAgcHJlcGVuZGVkICJzdG9yZS4iCiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKGFzdC5zdG9yZVs2Ol0pCiAgICAgICAgICAgIHNlbGYud3JpdGUoIjoiKQoKICAgICAgICAgICAgd2l0aCBzZWxmLmluY3JlYXNlX2luZGVudCgpOgogICAgICAgICAgICAgICAgc2VsZi53cml0ZV9saW5lcyhzcGxpdF9sb2dpY2FsX2xpbmVzKGNvZGUpKQoKICAgICAgICBlbHNlOgogICAgICAgICAgICBzZWxmLndyaXRlKCIkICVzIiAlIGNvZGUpCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5FYXJseVB5dGhvbikKICAgIGRlZiBwcmludF9lYXJseXB5dGhvbihzZWxmLCBhc3QpOgogICAgICAgIHNlbGYucHJpbnRfcHl0aG9uKGFzdCwgZWFybHk9VHJ1ZSkKCiAgICBAZGlzcGF0Y2gocmVucHkuYXN0LkRlZmluZSkKICAgIGRlZiBwcmludF9kZWZpbmUoc2VsZiwgYXN0KToKICAgICAgICBzZWxmLnJlcXVpcmVfaW5pdCgpCiAgICAgICAgc2VsZi5pbmRlbnQoKQoKICAgICAgICAjIElmIHdlIGhhdmUgYW4gaW1wbGljaXQgaW5pdCBibG9jayB3aXRoIGEgbm9uLWRlZmF1bHQgcHJpb3JpdHksIHdlIG5lZWQgdG8gc3RvcmUgdGhlIHByaW9yaXR5IGhlcmUuCiAgICAgICAgcHJpb3JpdHkgPSAiIgogICAgICAgIGlmIGlzaW5zdGFuY2Uoc2VsZi5wYXJlbnQsIHJlbnB5LmFzdC5Jbml0KToKICAgICAgICAgICAgaW5pdCA9IHNlbGYucGFyZW50CiAgICAgICAgICAgIGlmIGluaXQucHJpb3JpdHkgIT0gc2VsZi5pbml0X29mZnNldCBhbmQgbGVuKGluaXQuYmxvY2spID09IDEgYW5kIG5vdCBzZWxmLnNob3VsZF9jb21lX2JlZm9yZShpbml0LCBhc3QpOgogICAgICAgICAgICAgICAgcHJpb3JpdHkgPSAiICVkIiAlIChpbml0LnByaW9yaXR5IC0gc2VsZi5pbml0X29mZnNldCkKCiAgICAgICAgaW5kZXggPSAiIgogICAgICAgIGlmIGhhc2F0dHIoYXN0LCAiaW5kZXgiKSBhbmQgYXN0LmluZGV4IGlzIG5vdCBOb25lOgogICAgICAgICAgICBpbmRleCA9ICJbJXNdIiAlIGFzdC5pbmRleC5zb3VyY2UKCiAgICAgICAgb3BlcmF0b3IgPSAiPSIKICAgICAgICBpZiBoYXNhdHRyKGFzdCwgIm9wZXJhdG9yIik6CiAgICAgICAgICAgIG9wZXJhdG9yID0gYXN0Lm9wZXJhdG9yCgogICAgICAgIGlmIG5vdCBoYXNhdHRyKGFzdCwgInN0b3JlIikgb3IgYXN0LnN0b3JlID09ICJzdG9yZSI6CiAgICAgICAgICAgIHNlbGYud3JpdGUoImRlZmluZSVzICVzJXMgJXMgJXMiICUgKHByaW9yaXR5LCBhc3QudmFybmFtZSwgaW5kZXgsIG9wZXJhdG9yLCBhc3QuY29kZS5zb3VyY2UpKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYud3JpdGUoImRlZmluZSVzICVzLiVzJXMgJXMgJXMiICUgKHByaW9yaXR5LCBhc3Quc3RvcmVbNjpdLCBhc3QudmFybmFtZSwgaW5kZXgsIG9wZXJhdG9yLCBhc3QuY29kZS5zb3VyY2UpKQoKICAgIEBkaXNwYXRjaChyZW5weS5hc3QuRGVmYXVsdCkKICAgIGRlZiBwcmludF9kZWZhdWx0KHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5yZXF1aXJlX2luaXQoKQogICAgICAgIHNlbGYuaW5kZW50KCkKCiAgICAgICAgIyBJZiB3ZSBoYXZlIGFuIGltcGxpY2l0IGluaXQgYmxvY2sgd2l0aCBhIG5vbi1kZWZhdWx0IHByaW9yaXR5LCB3ZSBuZWVkIHRvIHN0b3JlIHRoZSBwcmlvcml0eSBoZXJlLgogICAgICAgIHByaW9yaXR5ID0gIiIKICAgICAgICBpZiBpc2luc3RhbmNlKHNlbGYucGFyZW50LCByZW5weS5hc3QuSW5pdCk6CiAgICAgICAgICAgIGluaXQgPSBzZWxmLnBhcmVudAogICAgICAgICAgICBpZiBpbml0LnByaW9yaXR5ICE9IHNlbGYuaW5pdF9vZmZzZXQgYW5kIGxlbihpbml0LmJsb2NrKSA9PSAxIGFuZCBub3Qgc2VsZi5zaG91bGRfY29tZV9iZWZvcmUoaW5pdCwgYXN0KToKICAgICAgICAgICAgICAgIHByaW9yaXR5ID0gIiAlZCIgJSAoaW5pdC5wcmlvcml0eSAtIHNlbGYuaW5pdF9vZmZzZXQpCgogICAgICAgIGlmIG5vdCBoYXNhdHRyKGFzdCwgInN0b3JlIikgb3IgYXN0LnN0b3JlID09ICJzdG9yZSI6CiAgICAgICAgICAgIHNlbGYud3JpdGUoImRlZmF1bHQlcyAlcyA9ICVzIiAlIChwcmlvcml0eSwgYXN0LnZhcm5hbWUsIGFzdC5jb2RlLnNvdXJjZSkpCiAgICAgICAgZWxzZToKICAgICAgICAgICAgc2VsZi53cml0ZSgiZGVmYXVsdCVzICVzLiVzID0gJXMiICUgKHByaW9yaXR5LCBhc3Quc3RvcmVbNjpdLCBhc3QudmFybmFtZSwgYXN0LmNvZGUuc291cmNlKSkKCiAgICAjIFNwZWNpYWxzCgogICAgIyBSZXR1cm5zIHdoZXRoZXIgYSBTYXkgc3RhdGVtZW50IGltbWVkaWF0ZWx5IHByZWNlZGluZyBhIE1lbnUgc3RhdGVtZW50CiAgICAjIGFjdHVhbGx5IGJlbG9uZ3MgaW5zaWRlIG9mIHRoZSBNZW51IHN0YXRlbWVudC4KICAgIGRlZiBzYXlfYmVsb25nc190b19tZW51KHNlbGYsIHNheSwgbWVudSk6CiAgICAgICAgcmV0dXJuIChub3Qgc2F5LmludGVyYWN0IGFuZCBzYXkud2hvIGlzIG5vdCBOb25lIGFuZAogICAgICAgICAgICBzYXkud2l0aF8gaXMgTm9uZSBhbmQKICAgICAgICAgICAgKG5vdCBoYXNhdHRyKHNheSwgImF0dHJpYnV0ZXMiKSBvciBzYXkuYXR0cmlidXRlcyBpcyBOb25lKSBhbmQKICAgICAgICAgICAgaXNpbnN0YW5jZShtZW51LCByZW5weS5hc3QuTWVudSkgYW5kCiAgICAgICAgICAgIG1lbnUuaXRlbXNbMF1bMl0gaXMgbm90IE5vbmUgYW5kCiAgICAgICAgICAgIG5vdCBzZWxmLnNob3VsZF9jb21lX2JlZm9yZShzYXksIG1lbnUpKQoKICAgIEBkaXNwYXRjaChyZW5weS5hc3QuU2F5KQogICAgZGVmIHByaW50X3NheShzZWxmLCBhc3QsIGlubWVudT1GYWxzZSk6CiAgICAgICAgIyBpZiB0aGlzIHNheSBzdGF0ZW1lbnQgcHJlY2VkZXMgYSBtZW51IHN0YXRlbWVudCwgcG9zdHBvbmUgZW1pdHRpbmcgaXQgdW50aWwgd2UncmUgaGFuZGxpbmcKICAgICAgICAjIHRoZSBtZW51CiAgICAgICAgaWYgKG5vdCBpbm1lbnUgYW5kIHNlbGYuaW5kZXggKyAxIDwgbGVuKHNlbGYuYmxvY2spIGFuZAogICAgICAgICAgICBzZWxmLnNheV9iZWxvbmdzX3RvX21lbnUoYXN0LCBzZWxmLmJsb2NrW3NlbGYuaW5kZXggKyAxXSkpOgogICAgICAgICAgICBzZWxmLnNheV9pbnNpZGVfbWVudSA9IGFzdAogICAgICAgICAgICByZXR1cm4KCiAgICAgICAgIyBlbHNlIGp1c3Qgd3JpdGUgaXQuCiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoc2F5X2dldF9jb2RlKGFzdCwgaW5tZW51KSkKCiAgICBAZGlzcGF0Y2gocmVucHkuYXN0LlVzZXJTdGF0ZW1lbnQpCiAgICBkZWYgcHJpbnRfdXNlcnN0YXRlbWVudChzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKGFzdC5saW5lKQoKICAgICAgICBpZiBoYXNhdHRyKGFzdCwgImJsb2NrIikgYW5kIGFzdC5ibG9jazoKICAgICAgICAgICAgd2l0aCBzZWxmLmluY3JlYXNlX2luZGVudCgpOgogICAgICAgICAgICAgICAgc2VsZi5wcmludF9sZXgoYXN0LmJsb2NrKQoKICAgIGRlZiBwcmludF9sZXgoc2VsZiwgbGV4KToKICAgICAgICBmb3IgZmlsZSwgbGluZW51bWJlciwgY29udGVudCwgYmxvY2sgaW4gbGV4OgogICAgICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShsaW5lbnVtYmVyKQogICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgIHNlbGYud3JpdGUoY29udGVudCkKICAgICAgICAgICAgaWYgYmxvY2s6CiAgICAgICAgICAgICAgICB3aXRoIHNlbGYuaW5jcmVhc2VfaW5kZW50KCk6CiAgICAgICAgICAgICAgICAgICAgc2VsZi5wcmludF9sZXgoYmxvY2spCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5TdHlsZSkKICAgIGRlZiBwcmludF9zdHlsZShzZWxmLCBhc3QpOgogICAgICAgIHNlbGYucmVxdWlyZV9pbml0KCkKICAgICAgICBrZXl3b3JkcyA9IHthc3QubGluZW51bWJlcjogV29yZENvbmNhdGVuYXRvcihGYWxzZSwgVHJ1ZSl9CgogICAgICAgICMgVGhlc2UgZG9uJ3Qgc3RvcmUgYSBsaW5lIG51bWJlciwgc28ganVzdCBwdXQgdGhlbSBvbiB0aGUgZmlyc3QgbGluZQogICAgICAgIGlmIGFzdC5wYXJlbnQgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIGtleXdvcmRzW2FzdC5saW5lbnVtYmVyXS5hcHBlbmQoImlzICVzIiAlIGFzdC5wYXJlbnQpCiAgICAgICAgaWYgYXN0LmNsZWFyOgogICAgICAgICAgICBrZXl3b3Jkc1thc3QubGluZW51bWJlcl0uYXBwZW5kKCJjbGVhciIpCiAgICAgICAgaWYgYXN0LnRha2UgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIGtleXdvcmRzW2FzdC5saW5lbnVtYmVyXS5hcHBlbmQoInRha2UgJXMiICUgYXN0LnRha2UpCiAgICAgICAgZm9yIGRlbG5hbWUgaW4gYXN0LmRlbGF0dHI6CiAgICAgICAgICAgIGtleXdvcmRzW2FzdC5saW5lbnVtYmVyXS5hcHBlbmQoImRlbCAlcyIgJSBkZWxuYW1lKQoKICAgICAgICAjIFRoZXNlIGRvIHN0b3JlIGEgbGluZSBudW1iZXIKICAgICAgICBpZiBhc3QudmFyaWFudCBpcyBub3QgTm9uZToKICAgICAgICAgICAgaWYgYXN0LnZhcmlhbnQubGluZW51bWJlciBub3QgaW4ga2V5d29yZHM6CiAgICAgICAgICAgICAgICBrZXl3b3Jkc1thc3QudmFyaWFudC5saW5lbnVtYmVyXSA9IFdvcmRDb25jYXRlbmF0b3IoRmFsc2UpCiAgICAgICAgICAgIGtleXdvcmRzW2FzdC52YXJpYW50LmxpbmVudW1iZXJdLmFwcGVuZCgidmFyaWFudCAlcyIgJSBhc3QudmFyaWFudCkKICAgICAgICBmb3Iga2V5LCB2YWx1ZSBpbiBhc3QucHJvcGVydGllcy5pdGVyaXRlbXMoKToKICAgICAgICAgICAgaWYgdmFsdWUubGluZW51bWJlciBub3QgaW4ga2V5d29yZHM6CiAgICAgICAgICAgICAgICBrZXl3b3Jkc1t2YWx1ZS5saW5lbnVtYmVyXSA9IFdvcmRDb25jYXRlbmF0b3IoRmFsc2UpCiAgICAgICAgICAgIGtleXdvcmRzW3ZhbHVlLmxpbmVudW1iZXJdLmFwcGVuZCgiJXMgJXMiICUgKGtleSwgdmFsdWUpKQoKICAgICAgICBrZXl3b3JkcyA9IHNvcnRlZChbKGssIHYuam9pbigpKSBmb3IgaywgdiBpbiBrZXl3b3Jkcy5pdGVtcygpXSwKICAgICAgICAgICAgICAgICAgICAgICAgICBrZXk9aXRlbWdldHRlcigwKSkKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgic3R5bGUgJXMiICUgYXN0LnN0eWxlX25hbWUpCiAgICAgICAgaWYga2V5d29yZHNbMF1bMV06CiAgICAgICAgICAgIHNlbGYud3JpdGUoIiAlcyIgJSBrZXl3b3Jkc1swXVsxXSkKICAgICAgICBpZiBsZW4oa2V5d29yZHMpID4gMToKICAgICAgICAgICAgc2VsZi53cml0ZSgiOiIpCiAgICAgICAgICAgIHdpdGggc2VsZi5pbmNyZWFzZV9pbmRlbnQoKToKICAgICAgICAgICAgICAgIGZvciBpIGluIGtleXdvcmRzWzE6XToKICAgICAgICAgICAgICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShpWzBdKQog"
        <nul set /p="ICAgICAgICAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgICAgICAgICBzZWxmLndyaXRlKGlbMV0pCgogICAgIyBUcmFuc2xhdGlvbiBmdW5jdGlvbnMKCiAgICBAZGlzcGF0Y2gocmVucHkuYXN0LlRyYW5zbGF0ZSkKICAgIGRlZiBwcmludF90cmFuc2xhdGUoc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgidHJhbnNsYXRlICVzICVzOiIgJSAoYXN0Lmxhbmd1YWdlIG9yICJOb25lIiwgYXN0LmlkZW50aWZpZXIpKQoKICAgICAgICBzZWxmLnByaW50X25vZGVzKGFzdC5ibG9jaywgMSkKCiAgICBAZGlzcGF0Y2gocmVucHkuYXN0LkVuZFRyYW5zbGF0ZSkKICAgIGRlZiBwcmludF9lbmR0cmFuc2xhdGUoc2VsZiwgYXN0KToKICAgICAgICAjIGFuIGltcGxpY2l0bHkgYWRkZWQgbm9kZSB3aGljaCBkb2VzIG5vdGhpbmcuLi4KICAgICAgICBwYXNzCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5UcmFuc2xhdGVTdHJpbmcpCiAgICBkZWYgcHJpbnRfdHJhbnNsYXRlc3RyaW5nKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5yZXF1aXJlX2luaXQoKQogICAgICAgICMgV2FzIHRoZSBsYXN0IG5vZGUgYSB0cmFuc2xhdGVzdHJpbmdzIG5vZGU/CiAgICAgICAgaWYgbm90KHNlbGYuaW5kZXggYW5kCiAgICAgICAgICAgICAgIGlzaW5zdGFuY2Uoc2VsZi5ibG9ja1tzZWxmLmluZGV4IC0gMV0sIHJlbnB5LmFzdC5UcmFuc2xhdGVTdHJpbmcpIGFuZAogICAgICAgICAgICAgICBzZWxmLmJsb2NrW3NlbGYuaW5kZXggLSAxXS5sYW5ndWFnZSA9PSBhc3QubGFuZ3VhZ2UpOgogICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgIHNlbGYud3JpdGUoInRyYW5zbGF0ZSAlcyBzdHJpbmdzOiIgJSBhc3QubGFuZ3VhZ2Ugb3IgIk5vbmUiKQoKICAgICAgICAjIFRyYW5zbGF0ZVN0cmluZydzIGxpbmVudW1iZXIgcmVmZXJzIHRvIHRoZSBsaW5lIHdpdGggIm9sZCIsIG5vdCB0byB0aGUKICAgICAgICAjIGxpbmUgd2l0aCAidHJhbnNsYXRlICVzIHN0cmluZ3M6IgogICAgICAgIHdpdGggc2VsZi5pbmNyZWFzZV9pbmRlbnQoKToKICAgICAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2xpbmUoYXN0LmxpbmVudW1iZXIpCiAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgc2VsZi53cml0ZSgnb2xkICIlcyInICUgc3RyaW5nX2VzY2FwZShhc3Qub2xkKSkKICAgICAgICAgICAgaWYgaGFzYXR0cihhc3QsICduZXdsb2MnKToKICAgICAgICAgICAgICAgIHNlbGYuYWR2YW5jZV90b19saW5lKGFzdC5uZXdsb2NbMV0pCiAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgc2VsZi53cml0ZSgnbmV3ICIlcyInICUgc3RyaW5nX2VzY2FwZShhc3QubmV3KSkKCiAgICBAZGlzcGF0Y2gocmVucHkuYXN0LlRyYW5zbGF0ZUJsb2NrKQogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5UcmFuc2xhdGVFYXJseUJsb2NrKQogICAgZGVmIHByaW50X3RyYW5zbGF0ZWJsb2NrKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoInRyYW5zbGF0ZSAlcyAiICUgKGFzdC5sYW5ndWFnZSBvciAiTm9uZSIpKQoKICAgICAgICBzZWxmLnNraXBfaW5kZW50X3VudGlsX3dyaXRlID0gVHJ1ZQoKICAgICAgICBpbl9pbml0ID0gc2VsZi5pbl9pbml0CiAgICAgICAgaWYgbGVuKGFzdC5ibG9jaykgPT0gMSBhbmQgaXNpbnN0YW5jZShhc3QuYmxvY2tbMF0sIChyZW5weS5hc3QuUHl0aG9uLCByZW5weS5hc3QuU3R5bGUpKToKICAgICAgICAgICAgIyBSZW4nUHkgY291bnRzIHRoZSBUcmFuc2xhdGVCbG9jayBmcm9tICJ0cmFuc2xhdGUgcHl0aG9uIiBhbmQgInRyYW5zbGF0ZSBzdHlsZSIgYXMgYW4gSW5pdC4KICAgICAgICAgICAgc2VsZi5pbl9pbml0ID0gVHJ1ZQogICAgICAgIHRyeToKICAgICAgICAgICAgc2VsZi5wcmludF9ub2Rlcyhhc3QuYmxvY2spCiAgICAgICAgZmluYWxseToKICAgICAgICAgICAgc2VsZi5pbl9pbml0ID0gaW5faW5pdAoKICAgICMgU2NyZWVucwoKICAgIEBkaXNwYXRjaChyZW5weS5hc3QuU2NyZWVuKQogICAgZGVmIHByaW50X3NjcmVlbihzZWxmLCBhc3QpOgogICAgICAgIHNlbGYucmVxdWlyZV9pbml0KCkKICAgICAgICBzY3JlZW4gPSBhc3Quc2NyZWVuCiAgICAgICAgaWYgaXNpbnN0YW5jZShzY3JlZW4sIHJlbnB5LnNjcmVlbmxhbmcuU2NyZWVuTGFuZ1NjcmVlbik6CiAgICAgICAgICAgIHNlbGYubGluZW51bWJlciA9IHNjcmVlbmRlY29tcGlsZXIucHByaW50KAogICAgICAgICAgICAgICAgc2VsZi5vdXRfZmlsZSwgc2NyZWVuLCBzZWxmLm9wdGlvbnMsCiAgICAgICAgICAgICAgICBzZWxmLmluZGVudF9sZXZlbCwgc2VsZi5saW5lbnVtYmVyLCBzZWxmLnNraXBfaW5kZW50X3VudGlsX3dyaXRlCiAgICAgICAgICAgICkKICAgICAgICAgICAgc2VsZi5za2lwX2luZGVudF91bnRpbF93cml0ZSA9IEZhbHNlCgogICAgICAgIGVsaWYgaXNpbnN0YW5jZShzY3JlZW4sIHJlbnB5LnNsMi5zbGFzdC5TTFNjcmVlbik6CiAgICAgICAgICAgIHNlbGYubGluZW51bWJlciA9IHNsMmRlY29tcGlsZXIucHByaW50KAogICAgICAgICAgICAgICAgc2VsZi5vdXRfZmlsZSwgc2NyZWVuLCBzZWxmLm9wdGlvbnMsCiAgICAgICAgICAgICAgICBzZWxmLmluZGVudF9sZXZlbCwgc2VsZi5saW5lbnVtYmVyLCBzZWxmLnNraXBfaW5kZW50X3VudGlsX3dyaXRlCiAgICAgICAgICAgICkKICAgICAgICAgICAgc2VsZi5za2lwX2luZGVudF91bnRpbF93cml0ZSA9IEZhbHNlCiAgICAgICAgZWxzZToKICAgICAgICAgICAgc2VsZi5wcmludF91bmtub3duKHNjcmVlbikKCiAgICAjIFRlc3RjYXNlcwoKICAgIEBkaXNwYXRjaChyZW5weS5hc3QuVGVzdGNhc2UpCiAgICBkZWYgcHJpbgAAAAAAgACAdF90ZXN0Y2FzZShzZWxmLCBhc3QpOgogICAgICAgIHNlbGYucmVxdWlyZV9pbml0KCkKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgndGVzdGNhc2UgJXM6JyAlIGFzdC5sYWJlbCkKICAgICAgICBzZWxmLmxpbmVudW1iZXIgPSB0ZXN0Y2FzZWRlY29tcGlsZXIucHByaW50KAogICAgICAgICAgICBzZWxmLm91dF9maWxlLCBhc3QudGVzdC5ibG9jaywgc2VsZi5vcHRpb25zLAogICAgICAgICAgICBzZWxmLmluZGVudF9sZXZlbCArIDEsIHNlbGYubGluZW51bWJlciwgc2VsZi5za2lwX2luZGVudF91bnRpbF93cml0ZQogICAgICAgICkKICAgICAgICBzZWxmLnNraXBfaW5kZW50X3VudGlsX3dyaXRlID0gRmFsc2UKCiAgICAjIFJweSBweXRob24gZGlyZWN0aXZlcwoKICAgIEBkaXNwYXRjaChyZW5weS5hc3QuUlBZKQogICAgZGVmIHByaW50X3JweV9weXRob24oc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgicnB5IHB5dGhvbiAlcyIgJSBhc3QucmVzdCkKIyBDb3B5cmlnaHQgKGMpIDIwMTMtMjAyNCBDZW5zb3JlZFVzZXJuYW1lLCBKYWNrbWNiYXJuCiMKIyBQZXJtaXNzaW9uIGlzIGhlcmVieSBncmFudGVkLCBmcmVlIG9mIGNoYXJnZSwgdG8gYW55IHBlcnNvbiBvYnRhaW5pbmcgYSBjb3B5CiMgb2YgdGhpcyBzb2Z0d2FyZSBhbmQgYXNzb2NpYXRlZCBkb2N1bWVudGF0aW9uIGZpbGVzICh0aGUgIlNvZnR3YXJlIiksIHRvIGRlYWwKIyBpbiB0aGUgU29mdHdhcmUgd2l0aG91dCByZXN0cmljdGlvbiwgaW5jbHVkaW5nIHdpdGhvdXQgbGltaXRhdGlvbiB0aGUgcmlnaHRzCiMgdG8gdXNlLCBjb3B5LCBtb2RpZnksIG1lcmdlLCBwdWJsaXNoLCBkaXN0cmlidXRlLCBzdWJsaWNlbnNlLCBhbmQvb3Igc2VsbAojIGNvcGllcyBvZiB0aGUgU29mdHdhcmUsIGFuZCB0byBwZXJtaXQgcGVyc29ucyB0byB3aG9tIHRoZSBTb2Z0d2FyZSBpcwojIGZ1cm5pc2hlZCB0byBkbyBzbywgc3ViamVjdCB0byB0aGUgZm9sbG93aW5nIGNvbmRpdGlvbnM6CiMKIyBUaGUgYWJvdmUgY29weXJpZ2h0IG5vdGljZSBhbmQgdGhpcyBwZXJtaXNzaW9uIG5vdGljZSBzaGFsbCBiZSBpbmNsdWRlZCBpbgojIGFsbCBjb3BpZXMgb3Igc3Vic3RhbnRpYWwgcG9ydGlvbnMgb2YgdGhlIFNvZnR3YXJlLgojCiMgVEhFIFNPRlRXQVJFIElTIFBST1ZJREVEICJBUyBJUyIsIFdJVEhPVVQgV0FSUkFOVFkgT0YgQU5ZIEtJTkQsIEVYUFJFU1MgT1IKIyBJTVBMSUVELCBJTkNMVURJTkcgQlVUIE5PVCBMSU1JVEVEIFRPIFRIRSBXQVJSQU5USUVTIE9GIE1FUkNIQU5UQUJJTElUWSwKIyBGSVRORVNTIEZPUiBBIFBBUlRJQ1VMQVIgUFVSUE9TRSBBTkQgTk9OSU5GUklOR0VNRU5ULiBJTiBOTyBFVkVOVCBTSEFMTCBUSEUKIyBBVVRIT1JTIE9SIENPUFlSSUdIVCBIT0xERVJTIEJFIExJQUJMRSBGT1IgQU5ZIENMQUlNLCBEQU1BR0VTIE9SIE9USEVSCiMgTElBQklMSVRZLCBXSEVUSEVSIElOIEFOIEFDVElPTiBPRiBDT05UUkFDVCwgVE9SVCBPUiBPVEhFUldJU0UsIEFSSVNJTkcgRlJPTSwKIyBPVVQgT0YgT1IgSU4gQ09OTkVDVElPTiBXSVRIIFRIRSBTT0ZUV0FSRSBPUiBUSEUgVVNFIE9SIE9USEVSIERFQUxJTkdTIElOIFRIRQojIFNPRlRXQVJFLgoKZnJvbSBfX2Z1dHVyZV9fIGltcG9ydCB1bmljb2RlX2xpdGVyYWxzCgppbXBvcnQgc3lzCmltcG9ydCBpbnNwZWN0CmltcG9ydCBjb2RlZ2VuCmltcG9ydCBhc3QgYXMgcHlfYXN0CmltcG9ydCByZW5weQoKZGVmIHBwcmludChvdXRfZmlsZSwgYXN0LCBkZWNvbXBpbGVfcHl0aG9uPUZhbHNlLCBjb21wYXJhYmxlPUZhbHNlLCBub19weWV4cHI9RmFsc2UpOgogICAgIyBUaGUgbWFpbiBmdW5jdGlvbiBvZiB0aGlzIG1vZHVsZSwgYSB3cmFwcGVyIHdoaWNoIHNldHMKICAgICMgdGhlIGNvbmZpZyBhbmQgY3JlYXRlcyB0aGUgQXN0RHVtcGVyIGluc3RhbmNlCiAgICBBc3REdW1wZXIob3V0X2ZpbGUsIGRlY29tcGlsZV9weXRob249ZGVjb21waWxlX3B5dGhvbiwgY29tcGFyYWJsZT1jb21wYXJhYmxlLCBub19weWV4cHI9bm9fcHlleHByKS5kdW1wKGFzdCkKCmNsYXNzIEFzdER1bXBlcihvYmplY3QpOgogICAgIiIiCiAgICBBbiBvYmplY3Qgd2hpY2ggaGFuZGxlcyB0aGUgd2Fsa2luZyBvZiBhIHRyZWUgb2YgcHl0aG9uIG9iamVjdHMKICAgIGl0IHdpbGwgY3JlYXRlIGEgaHVtYW4tcmVhZGFibGUgcmVwcmVzZW50YXRpb24gb2YgYWxsIGludGVyZXN0aW5nCiAgICBhdHRyaWJ1dGVzIGFuZCB3cml0ZSB0aGlzIHRvIGEgZ2l2ZW4gc3RyZWFtCiAgICAiIiIKICAgIE1BUF9PUEVOID0ge2xpc3Q6ICdbJywgdHVwbGU6ICcoJywgc2V0OiAnc2V0KHsnLCBmcm96ZW5zZXQ6ICdmcm96ZW5zZXQoeyd9CiAgICBNQVBfQ0xPU0UgPSB7bGlzdDogJ10nLCB0dXBsZTogJyknLCBzZXQ6ICd9KScsIGZyb3plbnNldDogJ30pJ30KCiAgICBkZWYgX19pbml0X18oc2VsZiwgb3V0X2ZpbGU9Tm9uZSwgZGVjb21waWxlX3B5dGhvbj1GYWxzZSwgbm9fcHlleHByPUZhbHNlLAogICAgICAgICAgICAgICAgIGNvbXBhcmFibGU9RmFsc2UsIGluZGVudGF0aW9uPXUnICAgICcpOgogICAgICAgIHNlbGYuaW5kZW50YXRpb24gPSBpbmRlbnRhdGlvbgogICAgICAgIHNlbGYub3V0X2ZpbGUgPSBvdXRfZmlsZSBvciBzeXMuc3Rkb3V0CiAgICAgICAgc2VsZi5kZWNvbXBpbGVfcHl0aG9uID0gZGVjb21waWxlX3B5dGhvbgogICAgICAgIHNlbGYuY29tcGFyYWJsZSA9IGNvbXBhcmFibGUKICAgICAgICBzZWxmLm5vX3B5ZXhwciA9IG5vX3B5ZXhwcgoKICAg"
        <nul set /p="IGRlZiBkdW1wKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5saW5lbnVtYmVyID0gMQogICAgICAgIHNlbGYuaW5kZW50ID0gMAogICAgICAgIHNlbGYucGFzc2VkID0gW10gIyBXZSdsbCBrZWVwIGEgc3RhY2sgb2Ygb2JqZWN0cyB3aGljaCB3ZSd2ZSB0cmF2ZXJzZWQgaGVyZSBzbyB3ZSBkb24ndCByZWN1cnNlIGVuZGxlc3NseSBvbiBjaXJjdWxhciByZWZlcmVuY2VzCiAgICAgICAgc2VsZi5wYXNzZWRfd2hlcmUgPSBbXQogICAgICAgIHNlbGYucHJpbnRfYXN0KGFzdCkKCiAgICBkZWYgcHJpbnRfYXN0KHNlbGYsIGFzdCk6CiAgICAgICAgIyBEZWNpZGVzIHdoaWNoIGZ1bmN0aW9uIHNob3VsZCBiZSB1c2VkIHRvIHByaW50IHRoZSBnaXZlbiBhc3Qgb2JqZWN0LgogICAgICAgIHRyeToKICAgICAgICAgICAgaSA9IHNlbGYucGFzc2VkLmluZGV4KGFzdCkKICAgICAgICBleGNlcHQgVmFsdWVFcnJvcjoKICAgICAgICAgICAgcGFzcwogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYucCgnPGNpcmN1bGFyIHJlZmVyZW5jZSB0byBvYmplY3Qgb24gbGluZSAlZD4nICUgc2VsZi5wYXNzZWRfd2hlcmVbaV0pCiAgICAgICAgICAgIHJldHVybgogICAgICAgIHNlbGYucGFzc2VkLmFwcGVuZChhc3QpCiAgICAgICAgc2VsZi5wYXNzZWRfd2hlcmUuYXBwZW5kKHNlbGYubGluZW51bWJlcikKICAgICAgICBpZiBpc2luc3RhbmNlKGFzdCwgKGxpc3QsIHR1cGxlLCBzZXQsIGZyb3plbnNldCkpOgogICAgICAgICAgICBzZWxmLnByaW50X2xpc3QoYXN0KQogICAgICAgIGVsaWYgaXNpbnN0YW5jZShhc3QsIHJlbnB5LmFzdC5QeUV4cHIpOgogICAgICAgICAgICBzZWxmLnByaW50X3B5ZXhwcihhc3QpCiAgICAgICAgZWxpZiBpc2luc3RhbmNlKGFzdCwgZGljdCk6CiAgICAgICAgICAgIHNlbGYucHJpbnRfZGljdChhc3QpCiAgICAgICAgZWxpZiBpc2luc3RhbmNlKGFzdCwgKHN0ciwgdW5pY29kZSkpOgogICAgICAgICAgICBzZWxmLnByaW50X3N0cmluZyhhc3QpCiAgICAgICAgZWxpZiBpc2luc3RhbmNlKGFzdCwgKGludCwgbG9uZywgYm9vbCkpIG9yIGFzdCBpcyBOb25lOgogICAgICAgICAgICBzZWxmLnByaW50X290aGVyKGFzdCkKICAgICAgICBlbGlmIGluc3BlY3QuaXNjbGFzcyhhc3QpOgogICAgICAgICAgICBzZWxmLnByaW50X2NsYXNzKGFzdCkKICAgICAgICBlbGlmIGlzaW5zdGFuY2UoYXN0LCBvYmplY3QpOgogICAgICAgICAgICBzZWxmLnByaW50X29iamVjdChhc3QpCiAgICAgICAgZWxzZToKICAgICAgICAgICAgc2VsZi5wcmludF9vdGhlcihhc3QpCiAgICAgICAgc2VsZi5wYXNzZWRfd2hlcmUucG9wKCkKICAgICAgICBzZWxmLnBhc3NlZC5wb3AoKQoKICAgIGRlZiBwcmludF9saXN0KHNlbGYsIGFzdCk6CiAgICAgICAgIyBoYW5kbGVzIHRoZSBwcmludGluZyBvZiBzaW1wbGUgY29udGFpbmVycyBvZiBOIGVsZW1lbnRzLgogICAgICAgIGlmIHR5cGUoYXN0KSBub3QgaW4gKGxpc3QsIHR1cGxlLCBzZXQsIGZyb3plbnNldCk6CiAgICAgICAgICAgIHNlbGYucChyZXByKHR5cGUoYXN0KSkpCgogICAgICAgICAgICBmb3IgayBpbiAobGlzdCwgdHVwbGUsIHNldCwgZnJvemVuc2V0KToKICAgICAgICAgICAgICAgIGlmIGlzaW5zdGFuY2UoYXN0LCBrKToKICAgICAgICAgICAgICAgICAgICBrbGFzcyA9IGsKCiAgICAgICAgZWxzZToKICAgICAgICAgICAga2xhc3MgPSBhc3QuX19jbGFzc19fCgogICAgICAgIHNlbGYucChzZWxmLk1BUF9PUEVOW2tsYXNzXSkKCiAgICAgICAgc2VsZi5pbmQoMSwgYXN0KQogICAgICAgIGZvciBpLCBvYmogaW4gZW51bWVyYXRlKGFzdCk6CiAgICAgICAgICAgIHNlbGYucHJpbnRfYXN0KG9iaikKICAgICAgICAgICAgaWYgaSsxICE9IGxlbihhc3QpOgogICAgICAgICAgICAgICAgc2VsZi5wKCcsJykKICAgICAgICAgICAgICAgIHNlbGYuaW5kKCkKICAgICAgICBzZWxmLmluZCgtMSwgYXN0KQogICAgICAgIHNlbGYucChzZWxmLk1BUF9DTE9TRVtrbGFzc10pCgogICAgZGVmIHByaW50X2RpY3Qoc2VsZiwgYXN0KToKICAgICAgICAjIGhhbmRsZXMgdGhlIHByaW50aW5nIG9mIGRpY3Rpb25hcmllcwogICAgICAgIGlmIHR5cGUoYXN0KSAhPSBkaWN0OgogICAgICAgICAgICBzZWxmLnAocmVwcih0eXBlKGFzdCkpKQoKICAgICAgICBzZWxmLnAoJ3snKQoKICAgICAgICBzZWxmLmluZCgxLCBhc3QpCiAgICAgICAgZm9yIGksIGtleSBpbiBlbnVtZXJhdGUoYXN0KToKICAgICAgICAgICAgc2VsZi5wcmludF9hc3Qoa2V5KQogICAgICAgICAgICBzZWxmLnAoJzogJykKICAgICAgICAgICAgc2VsZi5wcmludF9hc3QoYXN0W2tleV0pCiAgICAgICAgICAgIGlmIGkrMSAhPSBsZW4oYXN0KToKICAgICAgICAgICAgICAgIHNlbGYucCgnLCcpCiAgICAgICAgICAgICAgICBzZWxmLmluZCgpCiAgICAgICAgc2VsZi5pbmQoLTEsIGFzdCkKICAgICAgICBzZWxmLnAoJ30nKQoKICAgIGRlZiBzaG91bGRfcHJpbnRfa2V5KHNlbGYsIGFzdCwga2V5KToKICAgICAgICBpZiBrZXkuc3RhcnRzd2l0aCgnXycpIG9yIG5vdCBoYXNhdHRyKGFzdCwga2V5KSBvciBpbnNwZWN0Lmlzcm91dGluZShnZXRhdHRyKGFzdCwga2V5KSk6CiAgICAgICAgICAgIHJldHVybiBGYWxzZQogICAgICAgIGVsaWYgbm90IHNlbGYuY29tcGFyYWJsZToKICAgICAgICAgICAgcmV0dXJuIFRydWUKICAgICAgICBlbGlmIGtleSA9PSAnc2VyaWFsJzoKICAgICAgICAgICAgYXN0LnNlcmlhbCA9IDAKICAgICAgICBlbGlmIGtleSA9PSAnY29sX29mZnNldCc6CiAgICAgICAgICAgIGFzdC5jb2xfb2Zmc2V0ID0gMCAjIFRPRE8gbWF5YmUgbWFrZSB0aGlzIG1hdGNoPwogICAgICAgIGVsaWYga2V5ID09ICduYW1lJyBhbmQgdHlwZShhc3QubmFtZSkgPT0gdHVwbGU6CiAgICAgICAgICAgIG5hbWUgPSBhc3QubmFtZVswXQogICAgICAgICAgICBpZiBpc2luc3RhbmNlKG5hbWUsIHVuaWNvZGUpOgogICAgICAgICAgICAgICAgbmFtZSA9IG5hbWUuZW5jb2RlKCd1dGYtOCcpCiAgICAgICAgICAgIGFzdC5uYW1lID0gKG5hbWUuc3BsaXQoYicvJylbLTFdLCAwLCAwKQogICAgICAgIGVsaWYga2V5ID09ICdsb2NhdGlvbicgYW5kIHR5cGUoYXN0LmxvY2F0aW9uKSA9PSB0dXBsZToKICAgICAgICAgICAgaWYgbGVuKGFzdC5sb2NhdGlvbikgPT0gNDoKICAgICAgICAgICAgICAgIGFzdC5sb2NhdGlvbiA9IChhc3QubG9jYXRpb25bMF0uc3BsaXQoJy8nKVstMV0uc3BsaXQoJ1xcJylbLTFdLCBhc3QubG9jYXRpb25bMV0sIGFzdC5sb2NhdGlvblsyXSwgMCkKICAgICAgICAgICAgZWxpZiBsZW4oYXN0LmxvY2F0aW9uKSA9PSAzOgogICAgICAgICAgICAgICAgYXN0LmxvY2F0aW9uID0gKGFzdC5sb2NhdGlvblswXS5zcGxpdCgnLycpWy0xXS5zcGxpdCgnXFwnKVstMV0sIGFzdC5sb2NhdGlvblsxXSwgMCkKICAgICAgICAgICAgZWxpZiBsZW4oYXN0LmxvY2F0aW9uKSA9PSAyOgogICAgICAgICAgICAgICAgYXN0LmxvY2F0aW9uID0gKGFzdC5sb2NhdGlvblswXS5zcGxpdCgnLycpWy0xXS5zcGxpdCgnXFwnKVstMV0sIGFzdC5sb2NhdGlvblsxXSkKICAgICAgICBlbGlmIGtleSA9PSAnbG9jJyBhbmQgdHlwZShhc3QubG9jKSA9PSB0dXBsZToKICAgICAgICAgICAgYXN0LmxvYyA9IChhc3QubG9jWzBdLnNwbGl0KCcvJylbLTFdLnNwbGl0KCdcXCcpWy0xXSwgYXN0LmxvY1sxXSkKICAgICAgICBlbGlmIGtleSA9PSAnZmlsZW5hbWUnOgogICAgICAgICAgICBhc3QuZmlsZW5hbWUgPSBhc3QuZmlsZW5hbWUuc3BsaXQoJy8nKVstMV0uc3BsaXQoJ1xcJylbLTFdCiAgICAgICAgZWxpZiAoa2V5ID09ICdwYXJhbWV0ZXJzJyBhbmQgYXN0LnBhcmFtZXRlcnMgaXMgTm9uZSBhbmQKICAgICAgICAgICAgaXNpbnN0YW5jZShhc3QsIHJlbnB5LnNjcmVlbmxhbmcuU2NyZWVuTGFuZ1NjcmVlbikpOgogICAgICAgICAgICAjIFdoZW4gbm8gcGFyYW1ldGVycyBleGlzdCwgc29tZSB2ZXJzaW9ucyBvZiBSZW4nUHkgc2V0IHBhcmFtZXRlcnMKICAgICAgICAgICAgIyB0byBOb25lIGFuZCBzb21lIGRvbid0IHNldCBpdCBhdCBhbGwuCiAgICAgICAgICAgIHJldHVybiBGYWxzZQogICAgICAgIGVsaWYgKGtleSA9PSAnaGlkZScgYW5kIGFzdC5oaWRlID09IEZhbHNlIGFuZAogICAgICAgICAgICAoaXNpbnN0YW5jZShhc3QsIHJlbnB5LmFzdC5QeXRob24pIG9yCiAgICAgICAgICAgIGlzaW5zdGFuY2UoYXN0LCByZW5weS5hc3QuTGFiZWwpKSk6CiAgICAgICAgICAgICMgV2hlbiBoaWRlIGlzbid0IHNldCwgc29tZSB2ZXJzaW9ucyBvZiBSZW4nUHkgc2V0IGl0IHRvIEZhbHNlIGFuZAogICAgICAgICAgICAjIHNvbWUgZG9uJ3Qgc2V0IGl0IGF0IGFsbC4KICAgICAgICAgICAgcmV0dXJuIEZhbHNlCiAgICAgICAgZWxpZiAoa2V5ID09ICdhdHRyaWJ1dGVzJyBhbmQgYXN0LmF0dHJpYnV0ZXMgaXMgTm9uZSBhbmQKICAgICAgICAgICAgaXNpbnN0YW5jZShhc3QsIHJlbnB5LmFzdC5TYXkpKToKICAgICAgICAgICAgIyBXaGVuIG5vIGF0dHJpYnV0ZXMgYXJlIHNldCwgc29tZSB2ZXJzaW9ucyBvZiBSZW4nUHkgc2V0IGl0IHRvIE5vbmUKICAgICAgICAgICAgIyBhbmQgc29tZSBkb24ndCBzZXQgaXQgYXQgYWxsLgogICAgICAgICAgICByZXR1cm4gRmFsc2UKICAgICAgICBlbGlmIChrZXkgPT0gJ3RlbXBvcmFyeV9hdHRyaWJ1dGVzJyBhbmQgYXN0LnRlbXBvcmFyeV9hdHRyaWJ1dGVzIGlzIE5vbmUgYW5kCiAgICAgICAgICAgIGlzaW5zdGFuY2UoYXN0LCByZW5weS5hc3QuU2F5KSk6CiAgICAgICAgICAgICMgV2hlbiBubyB0ZW1wb3JhcnkgYXR0cmlidXRlcyBhcmUgc2V0LCBzb21lIHZlcnNpb25zIG9mIFJlbidQeSBzZXQKICAgICAgICAgICAgIyBpdCB0byBOb25lIGFuZCBzb21lIGRvbid0IHNldCBpdCBhdCBhbGwuCiAgICAgICAgICAgIHJldHVybiBGYWxzZQogICAgICAgIGVsaWYgKGtleSA9PSAncm9sbGJhY2snIGFuZCBhc3Qucm9sbGJhY2sgPT0gJ25vcm1hbCcgYW5kCiAgICAgICAgICAgIGlzaW5zdGFuY2UoYXN0LCByZW5weS5hc3QuU2F5KSk6CiAgICAgICAgICAgICMgV2hlbiByb2xsYmFjayBpcyBub3JtYWwsIHNvbWUgdmVyc2lvbnMgb2YgUmVuJ1B5IHNldCBpdCB0byAnbm9ybWFsJwogICAgICAgICAgICAjIGFuZCBzb21lIGRvbid0IHNldCBpdCBhdCBhbGwuCiAgICAgICAgICAgIHJldHVybiBGYWxzZQogICAgICAgIGVsaWYgKGtleSA9PSAnYmxvY2snIGFuZCBhc3QuYmxvY2sgPT0gW10gYW5kCiAgICAgICAgICAgIGlzaW5zdGFuY2UoYXN0LCByZW5weS5hc3QuVXNlclN0YXRlbWVudCkpOgogICAgICAgICAgICAjIFdoZW4gdGhlcmUncyBubyBibG9jaywgc29tZSB2ZXJzaW9ucyBvZiBSZW4nUHkgc2V0IGl0IHRvIE5vbmUKICAgICAgICAgICAgIyBhbmQgc29tZSBkb24ndCBzZXQgaXQgYXQgYWxsLgogICAgICAgICAgICByZXR1cm4gRmFsc2UKICAgICAgICBlbGlmIChrZXkgPT0gJ3N0b3JlJyBhbmQgYXN0LnN0b3JlID09ICdzdG9yZScgYW5kCiAgICAgICAgICAgIGlzaW5zdGFuY2UoYXN0LCByZW5weS5hc3QuUHl0aG9uKSk6CiAgICAgICAgICAgICMgV2hlbiBhIHN0b3JlIGlzbid0IHNwZWNpZmllZCwgc29tZSB2ZXJzaW9ucyBvZiBSZW4nUHkgc2V0IGl0IHRvCiAgICAgICAgICAgICMgInN0b3JlIiBhbmQgc29tZSBkb24ndCBzZXQgaXQgYXQgYWxsLgogICAgICAgICAgICByZXR1cm4gRmFsc2UKICAg"
        <nul set /p="ICAgICBlbGlmIGtleSA9PSAndHJhbnNsYXRhYmxlJyBhbmQgaXNpbnN0YW5jZShhc3QsIHJlbnB5LmFzdC5Vc2VyU3RhdGVtZW50KToKICAgICAgICAgICAgIyBPbGQgdmVyc2lvbnMgb2YgUmVuJ1B5IGRpZG4ndCBoYXZlIHRoaXMgYXR0cmlidXRlLCBhbmQgaXQncyBub3QKICAgICAgICAgICAgIyBjb250cm9sbGFibGUgZnJvbSB0aGUgc291cmNlLgogICAgICAgICAgICByZXR1cm4gRmFsc2UKICAgICAgICBlbGlmIGtleSA9PSAnaG90c3BvdCcgYW5kIGlzaW5zdGFuY2UoYXN0LCByZW5weS5zbDIuc2xhc3QuU0xEaXNwbGF5YWJsZSk6CiAgICAgICAgICAgICMgT2xkIHZlcnNpb25zIG9mIFJlbidQeSBkaWRuJ3QgaGF2ZSB0aGlzIGF0dHJpYnV0ZSwgYW5kIGl0J3Mgbm90CiAgICAgICAgICAgICMgY29udHJvbGxhYmxlIGZyb20gdGhlIHNvdXJjZS4KICAgICAgICAgICAgcmV0dXJuIEZhbHNlCiAgICAgICAgcmV0dXJuIFRydWUKCiAgICBkZWYgcHJpbnRfb2JqZWN0KHNlbGYsIGFzdCk6CiAgICAgICAgIyBoYW5kbGVzIHRoZSBwcmludGluZyBvZiBhbnl0aGluZyB1bmtub3duIHdoaWNoIGluaGVydHMgZnJvbSBvYmplY3QuCiAgICAgICAgIyBwcmludHMgdGhlIHZhbHVlcyBvZiByZWxldmFudCBhdHRyaWJ1dGVzIGluIGEgZGljdGlvbmFyeS1saWtlIHdheQogICAgICAgICMgaXQgd2lsbCBub3QgcHJpbnQgYW55dGhpbmcgd2hpY2ggaXMgYSBib3VuZCBtZXRob2Qgb3Igc3RhcnRzIHdpdGggYSBfCiAgICAgICAgc2VsZi5wKCc8JykKICAgICAgICBzZWxmLnAoc3RyKGFzdC5fX2NsYXNzX18pWzg6LTJdIGlmIGhhc2F0dHIoYXN0LCAnX19jbGFzc19fJykgIGVsc2Ugc3RyKGFzdCkpCgogICAgICAgIGlmIGlzaW5zdGFuY2UoYXN0LCBweV9hc3QuTW9kdWxlKSBhbmQgc2VsZi5kZWNvbXBpbGVfcHl0aG9uOgogICAgICAgICAgICBzZWxmLnAoJy5jb2RlID0gJykKICAgICAgICAgICAgc2VsZi5wcmludF9hc3QoY29kZWdlbi50b19zb3VyY2UoYXN0LCB1bmljb2RlKHNlbGYuaW5kZW50YXRpb24pKSkKICAgICAgICAgICAgc2VsZi5wKCc+JykKICAgICAgICAgICAgcmV0dXJuCgogICAgICAgIGtleXMgPSBsaXN0KGkgZm9yIGkgaW4gZGlyKGFzdCkgaWYgc2VsZi5zaG91bGRfcHJpbnRfa2V5KGFzdCwgaSkpCiAgICAgICAgaWYga2V5czoKICAgICAgICAgICAgc2VsZi5wKCcgJykKICAgICAgICBzZWxmLmluZCgxLCBrZXlzKQogICAgICAgIGZvciBpLCBrZXkgaW4gZW51bWVyYXRlKGtleXMpOgogICAgICAgICAgICBzZWxmLnAoJy4nKQogICAgICAgICAgICBzZWxmLnAoc3RyKGtleSkpCiAgICAgICAgICAgIHNlbGYucCgnID0gJykKICAgICAgICAgICAgc2VsZi5wcmludF9hc3QoZ2V0YXR0cihhc3QsIGtleSkpCiAgICAgICAgICAgIGlmIGkrMSAhPSBsZW4oa2V5cyk6CiAgICAgICAgICAgICAgICBzZWxmLnAoJywnKQogICAgICAgICAgICAgICAgc2VsZi5pbmQoKQogICAgICAgIHNlbGYuaW5kKC0xLCBrZXlzKQogICAgICAgIHNlbGYucCgnPicpCgogICAgZGVmIHByaW50X3B5ZXhwcihzZWxmLCBhc3QpOgogICAgICAgIGlmIG5vdCBzZWxmLm5vX3B5ZXhwcjoKICAgICAgICAgICAgc2VsZi5wcmludF9vYmplY3QoYXN0KQogICAgICAgICAgICBzZWxmLnAoJyA9ICcpCiAgICAgICAgc2VsZi5wcmludF9zdHJpbmcoYXN0KQoKICAgIGRlZiBwcmludF9jbGFzcyhzZWxmLCBhc3QpOgogICAgICAgICMgaGFuZGxlcyB0aGUgcHJpbnRpbmcgb2YgY2xhc3NlcwogICAgICAgIHNlbGYucCgnPGNsYXNzICcpCiAgICAgICAgc2VsZi5wKHN0cihhc3QpWzg6LTJdKQogICAgICAgIHNlbGYucCgnPicpCgogICAgZGVmIHByaW50X3N0cmluZyhzZWxmLCBhc3QpOgogICAgICAgICMgcHJpbnRzIHRoZSByZXByZXNlbnRhdGlvbiBvZiBhIHN0cmluZy4gSWYgdGhlcmUgYXJlIG5ld2xpbmVzIGluIHRoaXMgc3RyaW5nLAogICAgICAgICMgaXQgd2lsbCBwcmludCBpdCBhcyBhIGRvY3N0cmluZy4KICAgICAgICBpZiBiJ1xuJyBpbiBhc3Q6CiAgICAgICAgICAgIGFzdGxpc3QgPSBhc3Quc3BsaXQoYidcbicpCiAgICAgICAgICAgIGlmIGlzaW5zdGFuY2UoYXN0LCB1bmljb2RlKToKICAgICAgICAgICAgICAgIHNlbGYucCgndScpCiAgICAgICAgICAgIHNlbGYucCgnIiIiJykKICAgICAgICAgICAgc2VsZi5wKHNlbGYuZXNjYXBlX3N0cmluZyhhc3RsaXN0LnBvcCgwKSkpCiAgICAgICAgICAgIGZvciBpLCBpdGVtIGluIGVudW1lcmF0ZShhc3RsaXN0KToKICAgICAgICAgICAgICAgIHNlbGYucCgnXG4nKQogICAgICAgICAgICAgICAgc2VsZi5wKHNlbGYuZXNjYXBlX3N0cmluZyhpdGVtKSkKICAgICAgICAgICAgc2VsZi5wKCciIiInKQogICAgICAgICAgICBzZWxmLmluZCgpCgogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYucChyZXByKGFzdCkpCgogICAgZGVmIGVzY2FwZV9zdHJpbmcoc2VsZiwgc3RyaW5nKToKICAgICAgICAjIGVzc2VudGlhbGx5IHRoZSByZXByZXNlbnRhdGlvbiBvZiBhIHN0cmluZyB3aXRob3V0IHRoZSBzdXJyb3VuZGluZyBxdW90ZXMKICAgICAgICBpZiBpc2luc3RhbmNlKHN0cmluZywgdW5pY29kZSk6CiAgICAgICAgICAgIHJldHVybiByZXByKHN0cmluZylbMjotMV0KICAgICAgICBlbGlmIGlzaW5zdGFuY2Uoc3RyaW5nLCBzdHIpOgogICAgICAgICAgICByZXR1cm4gcmVwcihzdHJpbmcpWzE6LTFdCiAgICAgICAgZWxzZToKICAgICAgICAgICAgcmV0dXJuIHN0cmluZwoKICAgIGRlZiBwcmludF9vdGhlcihzZWxmLCBhc3QpOgogICAgICAgICMgdXNlZCBhcyBhIGxhc3QgZmFsbGJhY2sKICAgICAgICBzZWxmLnAocmVwcihhc3QpKQoKICAgIGRlZiBpbmQoc2VsZiwgZGlmZl9pbmRlbnQ9MCwgYXN0PU5vbmUpOgogICAgICAgICMgcHJpbnQgYSBuZXdsaW5lIGFuZCBpbmRlbnQuIGRpZmZfaW5kZW50IHJlcHJlc2VudHMgdGhlIGRpZmZlcmVuY2UgaW4gaW5kZW50YXRpb24KICAgICAgICAjIGNvbXBhcmVkIHRvIHRoZSBsYXN0IGxpbmUuIGl0IHdpbGwgY2hlY2ggdGhlIGxlbmd0aCBvZiBhc3QgdG8gZGV0ZXJtaW5lIGlmIGl0CiAgICAgICAgIyBzaG91bGRuJ3QgaW5kZW50IGluIGNhc2UgdGhlcmUncyBvbmx5IG9uZSBvciB6ZXJvIG9iamVjdHMgaW4gdGhpcyBvYmplY3QgdG8gcHJpbnQKICAgICAgICBpZiBhc3QgaXMgTm9uZSBvciBsZW4oYXN0KSA+IDE6CiAgICAgICAgICAgIHNlbGYuaW5kZW50ICs9IGRpZmZfaW5kZW50CiAgICAgICAgICAgIHNlbGYucCh1J1xuJyArIHNlbGYuaW5kZW50YXRpb24gKiBzZWxmLmluZGVudCkKCiAgICBkZWYgcChzZWxmLCBzdHJpbmcpOgogICAgICAgICMgd3JpdGUgdGhlIHN0cmluZyB0byB0aGUgc3RyZWFtCiAgICAgICAgc3RyaW5nID0gdW5pY29kZShzdHJpbmcpCiAgICAgICAgc2VsZi5saW5lbnVtYmVyICs9IHN0cmluZy5jb3VudCgnXG4nKQogICAgICAgIHNlbGYub3V0X2ZpbGUud3JpdGUoc3RyaW5nKQojIENvcHlyaWdodCAoYykgMjAxMi0yMDI0IFl1cmkgSy4gU2NobGVzbmVyLCBDZW5zb3JlZFVzZXJuYW1lLCBKYWNrbWNiYXJuCiMKIyBQZXJtaXNzaW9uIGlzIGhlcmVieSBncmFudGVkLCBmcmVlIG9mIGNoYXJnZSwgdG8gYW55IHBlcnNvbiBvYnRhaW5pbmcgYSBjb3B5CiMgb2YgdGhpcyBzb2Z0d2FyZSBhbmQgYXNzb2NpYXRlZCBkb2N1bWVudGF0aW9uIGZpbGVzICh0aGUgIlNvZnR3YXJlIiksIHRvIGRlYWwKIyBpbiB0aGUgU29mdHdhcmUgd2l0aG91dCByZXN0cmljdGlvbiwgaW5jbHVkaW5nIHdpdGhvdXQgbGltaXRhdGlvbiB0aGUgcmlnaHRzCiMgdG8gdXNlLCBjb3B5LCBtb2RpZnksIG1lcmdlLCBwdWJsaXNoLCBkaXN0cmlidXRlLCBzdWJsaWNlbnNlLCBhbmQvb3Igc2VsbAojIGNvcGllcyBvZiB0aGUgU29mdHdhcmUsIGFuZCB0byBwZXJtaXQgcGVyc29ucyB0byB3aG9tIHRoZSBTb2Z0d2FyZSBpcwojIGZ1cm5pc2hlZCB0byBkbyBzbywgc3ViamVjdCB0byB0aGUgZm9sbG93aW5nIGNvbmRpdGlvbnM6CiMKIyBUaGUgYWJvdmUgY29weXJpZ2h0IG5vdGljZSBhbmQgdGhpcyBwZXJtaXNzaW9uIG5vdGljZSBzaGFsbCBiZSBpbmNsdWRlZCBpbgojIGFsbCBjb3BpZXMgb3Igc3Vic3RhbnRpYWwgcG9ydGlvbnMgb2YgdGhlIFNvZnR3YXJlLgojCiMgVEhFIFNPRlRXQVJFIElTIFBST1ZJREVEICJBUyBJUyIsIFdJVEhPVVQgV0FSUkFOVFkgT0YgQU5ZIEtJTkQsIEVYUFJFU1MgT1IKIyBJTVBMSUVELCBJTkNMVURJTkcgQlVUIE5PVCBMSU1JVEVEIFRPIFRIRSBXQVJSQU5USUVTIE9GIE1FUkNIQU5UQUJJTElUWSwKIyBGSVRORVNTIEZPUiBBIFBBUlRJQ1VMQVIgUFVSUE9TRSBBTkQgTk9OSU5GUklOR0VNRU5ULiBJTiBOTyBFVkVOVCBTSEFMTCBUSEUKIyBBVVRIT1JTIE9SIENPUFlSSUdIVCBIT0xERVJTIEJFIExJQUJMRSBGT1IgQU5ZIENMQUlNLCBEQU1BR0VTIE9SIE9USEVSCiMgTElBQklMSVRZLCBXSEVUSEVSIElOIEFOIEFDVElPTiBPRiBDT05UUkFDVCwgVE9SVCBPUiBPVEhFUldJU0UsIEFSSVNJTkcgRlJPTSwKIyBPVVQgT0YgT1IgSU4gQ09OTkVDVElPTiBXSVRIIFRIRSBTT0ZUV0FSRSBPUiBUSEUgVVNFIE9SIE9USEVSIERFQUxJTkdTIElOIFRIRQojIFNPRlRXQVJFLgoKZnJvbSBfX2Z1dHVyZV9fIGltcG9ydCB1bmljb2RlX2xpdGVyYWxzCmZyb20gdXRpbCBpbXBvcnQgRGVjb21waWxlckJhc2UsIFdvcmRDb25jYXRlbmF0b3IsIERpc3BhdGNoZXIKCmltcG9ydCByZW5weQoKZGVmIHBwcmludChvdXRfZmlsZSwgYXN0LCBvcHRpb25zLAogICAgICAgICAgIGluZGVudF9sZXZlbD0wLCBsaW5lbnVtYmVyPTEsIHNraXBfaW5kZW50X3VudGlsX3dyaXRlPUZhbHNlKToKICAgIHJldHVybiBBVExEZWNvbXBpbGVyKG91dF9maWxlLCBvcHRpb25zKS5kdW1wKAogICAgICAgIGFzdCwgaW5kZW50X2xldmVsLCBsaW5lbnVtYmVyLCBza2lwX2luZGVudF91bnRpbF93cml0ZSkKCmNsYXNzIEFUTERlY29tcGlsZXIoRGVjb21waWxlckJhc2UpOgogICAgIiIiCiAgICBBbiBvYmplY3QgdGhhdCBoYW5kbGVzIGRlY29tcGlsYXRpb24gb2YgYXRsIGJsb2NrcyBmcm9tIHRoZSByZW4ncHkgQVNUCiAgICAiIiIKCiAgICBkaXNwYXRjaCA9IERpc3BhdGNoZXIoKQoKICAgIGRlZiBkdW1wKHNlbGYsIGFzdCwgaW5kZW50X2xldmVsPTAsIGxpbmVudW1iZXI9MSwgc2tpcF9pbmRlbnRfdW50aWxfd3JpdGU9RmFsc2UpOgogICAgICAgICMgQXQgdGhpcyBwb2ludCwgdGhlIHByZWNlZGluZyAiOiIgaGFzIGJlZW4gd3JpdHRlbiwgYW5kIGluZGVudCBoYXNuJ3QgYmVlbiBpbmNyZWFzZWQgeWV0LgogICAgICAgICMgVGhlcmUncyBubyBjb21tb24gc3ludGF4IGZvciBzdGFydGluZyBhbiBBVEwgbm9kZSwgYW5kIHRoZSBiYXNlIGJsb2NrIHRoYXQgaXMgY3JlYXRlZAogICAgICAgICMgaXMganVzdCBhIFJhd0Jsb2NrLiBub3JtYWxseSBSYXdCbG9ja3MgYXJlIGNyZWF0ZWQgd2l0aGEgYmxvY2s6IHN0YXRlbWVudCBzbyB3ZSBjYW5ub3QKICAgICAgICAjIGp1c3QgcmV1c2UgdGhlIG5vZGUgZm9yIHRoYXQuIEluc3RlYWQsIHdlIGltcGxlbWVudCB0aGUgdG9wIGxldmVsIG5vZGUgZGlyZWN0bHkgaGVyZQogICAgICAgIHNlbGYuaW5kZW50X2xldmVsID0gaW5kZW50X2xldmVsCiAgICAgICAgc2VsZi5saW5lbnVtYmVyID0gbGluZW51bWJlcgogICAgICAgIHNlbGYuc2tpcF9pbmRlbnRfdW50aWxfd3JpdGUgPSBza2lwX2luZGVudF91bnRpbF93"
        <nul set /p="cml0ZQoKICAgICAgICBzZWxmLnByaW50X2Jsb2NrKGFzdCkKCiAgICAgICAgcmV0dXJuIHNlbGYubGluZW51bWJlcgoKICAgIGRlZiBwcmludF9ub2RlKHNlbGYsIGFzdCk6CiAgICAgICAgIyBMaW5lIGFkdmFuY2VtZW50IGxvZ2ljOgogICAgICAgIGlmIGhhc2F0dHIoYXN0LCAibG9jIik6CiAgICAgICAgICAgIGlmIGlzaW5zdGFuY2UoYXN0LCByZW5weS5hdGwuUmF3QmxvY2spOgogICAgICAgICAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2Jsb2NrKGFzdCkKCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShhc3QubG9jWzFdKQoKICAgICAgICBzZWxmLmRpc3BhdGNoLmdldCh0eXBlKGFzdCksIHR5cGUoc2VsZikucHJpbnRfdW5rbm93bikoc2VsZiwgYXN0KQoKICAgIGRlZiBwcmludF9ibG9jayhzZWxmLCBibG9jayk6CiAgICAgICAgIyBQcmludHMgYSBibG9jayBvZiBBVEwgc3RhdGVtZW50cwogICAgICAgICMgYmxvY2sgaXMgYSByZW5weS5hdGwuUmF3QmxvY2sgaW5zdGFuY2UuCiAgICAgICAgd2l0aCBzZWxmLmluY3JlYXNlX2luZGVudCgpOgogICAgICAgICAgICBpZiBibG9jay5zdGF0ZW1lbnRzOgogICAgICAgICAgICAgICAgc2VsZi5wcmludF9ub2RlcyhibG9jay5zdGF0ZW1lbnRzKQoKICAgICAgICAgICAgIyBJZiBhIHN0YXRlbWVudCBlbmRzIHdpdGggYSBjb2xvbiBidXQgaGFzIG5vIGJsb2NrIGFmdGVyIGl0LCBsb2Mgd2lsbAogICAgICAgICAgICAjIGdldCBzZXQgdG8gKCcnLCAwKS4gVGhhdCBpc24ndCBzdXBwb3NlZCB0byBiZSB2YWxpZCBzeW50YXgsIGJ1dCBpdCdzCiAgICAgICAgICAgICMgdGhlIG9ubHkgdGhpbmcgdGhhdCBjYW4gZ2VuZXJhdGUgdGhhdCwgc28gd2UgZG8gbm90IHdyaXRlICJwYXNzIiB0aGVuLgogICAgICAgICAgICBlbGlmIGJsb2NrLmxvYyAhPSAoJycsIDApOgoKICAgICAgICAgICAgICAgICMgaWYgdGhlcmUgd2VyZSBubyBjb250ZW50cyBpbnNlcnQgYSBwYXNzIG5vZGUgdG8ga2VlcCBzeW50YXggdmFsaWQuCiAgICAgICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCJwYXNzIikKCiAgICBkZWYgYWR2YW5jZV90b19ibG9jayhzZWxmLCBibG9jayk6CiAgICAgICAgIyBub3RlOiB0aGUgbG9jYXRpb24gcHJvcGVydHkgb2YgYSBSYXdCbG9jayBwb2ludHMgdG8gdGhlIGZpcnN0IGxpbmUgb2YgdGhlIGJsb2NrLAogICAgICAgICMgbm90IHRoZSBzdGF0ZW1lbnQgdGhhdCBjcmVhdGVkIGl0LgogICAgICAgICMgaXQgY2FuIGFsc28gY29udGFpbiB0aGUgZm9sbG93aW5nIG5vbnNlbnNlIGlmIHRoZXJlIHdhcyBubyBibG9jayBmb3Igc29tZSByZWFzb24uCiAgICAgICAgaWYgYmxvY2subG9jICE9ICgnJywgMCk6CiAgICAgICAgICAgIHNlbGYuYWR2YW5jZV90b19saW5lKGJsb2NrLmxvY1sxXSAtIDEpCgogICAgQGRpc3BhdGNoKHJlbnB5LmF0bC5SYXdNdWx0aXB1cnBvc2UpCiAgICBkZWYgcHJpbnRfYXRsX3Jhd211bHRpKHNlbGYsIGFzdCk6CiAgICAgICAgd2FycF93b3JkcyA9IFdvcmRDb25jYXRlbmF0b3IoRmFsc2UpCgogICAgICAgICMgd2FycGVycwogICAgICAgICMgSSB0aGluayBzb21ldGhpbmcgY2hhbmdlZCBhYm91dCB0aGUgaGFuZGxpbmcgb2YgcGF1c2UsIHRoYXQgbGFzdCBzcGVjaWFsIGNhc2UgZG9lc24ndCBsb29rIG5lY2Vzc2FyeSBhbnltb3JlCiAgICAgICAgIyBhcyBhIHByb3BlciBwYXVzZSB3YXJwZXIgZXhpc3RzIG5vdyBidXQgd2UnbGwga2VlcCBpdCBhcm91bmQgZm9yIGJhY2t3YXJkcyBjb21wYXRhYmlsaXR5CiAgICAgICAgaWYgYXN0LndhcnBfZnVuY3Rpb246CiAgICAgICAgICAgIHdhcnBfd29yZHMuYXBwZW5kKCJ3YXJwIiwgYXN0LndhcnBfZnVuY3Rpb24sIGFzdC5kdXJhdGlvbikKICAgICAgICBlbGlmIGFzdC53YXJwZXI6CiAgICAgICAgICAgIHdhcnBfd29yZHMuYXBwZW5kKGFzdC53YXJwZXIsIGFzdC5kdXJhdGlvbikKICAgICAgICBlbGlmIGFzdC5kdXJhdGlvbiAhPSAiMCI6CiAgICAgICAgICAgIHdhcnBfd29yZHMuYXBwZW5kKCJwYXVzZSIsIGFzdC5kdXJhdGlvbikKCiAgICAgICAgd2FycCA9IHdhcnBfd29yZHMuam9pbigpCiAgICAgICAgd29yZHMgPSBXb3JkQ29uY2F0ZW5hdG9yKHdhcnAgYW5kIHdhcnBbLTFdICE9ICcgJywgVHJ1ZSkKCiAgICAgICAgIyByZXZvbHV0aW9uCiAgICAgICAgaWYgYXN0LnJldm9sdXRpb246CiAgICAgICAgICAgIHdvcmRzLmFwcGVuZChhc3QucmV2b2x1dGlvbikKCiAgICAgICAgIyBjaXJjbGVzCiAgICAgICAgaWYgYXN0LmNpcmNsZXMgIT0gIjAiOgogICAgICAgICAgICB3b3Jkcy5hcHBlbmQoImNpcmNsZXMgJXMiICUgYXN0LmNpcmNsZXMpCgogICAgICAgICMgc3BsaW5lcwogICAgICAgIHNwbGluZV93b3JkcyA9IFdvcmRDb25jYXRlbmF0b3IoRmFsc2UpCiAgICAgICAgZm9yIG5hbWUsIGV4cHJlc3Npb25zIGluIGFzdC5zcGxpbmVzOgogICAgICAgICAgICBzcGxpbmVfd29yZHMuYXBwZW5kKG5hbWUsIGV4cHJlc3Npb25zWy0xXSkKICAgICAgICAgICAgZm9yIGV4cHJlc3Npb24gaW4gZXhwcmVzc2lvbnNbOi0xXToKICAgICAgICAgICAgICAgIHNwbGluZV93b3Jkcy5hcHBlbmQoImtub3QiLCBleHByZXNzaW9uKQogICAgICAgIHdvcmRzLmFwcGVuZChzcGxpbmVfd29yZHMuam9pbigpKQoKICAgICAgICAjIHByb3BlcnRpZXMKICAgICAgICBwcm9wZXJ0eV93b3JkcyA9IFdvcmRDb25jYXRlbmF0b3IoRmFsc2UpCiAgICAgICAgZm9yIGtleSwgdmFsdWUgaW4gYXN0LnByb3BlcnRpZXM6CiAgICAgICAgICAgIHByb3BlcnR5X3dvcmRzLmFwcGVuZChrZXksIHZhbHVlKQogICAgICAgIHdvcmRzLmFwcGVuZChwcm9wZXJ0eV93b3Jkcy5qb2luKCkpCgogICAgICAgICMgd2l0aAogICAgICAgIGV4cHJlc3Npb25fd29yZHMgPSBXb3JkQ29uY2F0ZW5hdG9yKEZhbHNlKQogICAgICAgICMgVE9ETyBUaGVyZSdzIGEgbG90IG9mIGNhc2VzIHdoZXJlIHBhc3MgaXNuJ3QgbmVlZGVkLCBzaW5jZSB3ZSBjb3VsZAogICAgICAgICMgcmVvcmRlciBzdHVmZiBzbyB0aGVyZSdzIG5ldmVyIDIgZXhwcmVzc2lvbnMgaW4gYSByb3cuIChBbmQgaXQncyBuZXZlcgogICAgICAgICMgbmVjZXNzYXJ5IGZvciB0aGUgbGFzdCBvbmUsIGJ1dCB3ZSBkb24ndCBrbm93IHdoYXQgdGhlIGxhc3Qgb25lIGlzCiAgICAgICAgIyBzaW5jZSBpdCBjb3VsZCBnZXQgcmVvcmRlcmVkLikKICAgICAgICBuZWVkc19wYXNzID0gbGVuKGFzdC5leHByZXNzaW9ucykgPiAxCiAgICAgICAgZm9yIChleHByZXNzaW9uLCB3aXRoX2V4cHJlc3Npb24pIGluIGFzdC5leHByZXNzaW9uczoKICAgICAgICAgICAgZXhwcmVzc2lvbl93b3Jkcy5hcHBlbmQoZXhwcmVzc2lvbikKICAgICAgICAgICAgaWYgd2l0aF9leHByZXNzaW9uOgogICAgICAgICAgICAgICAgZXhwcmVzc2lvbl93b3Jkcy5hcHBlbmQoIndpdGgiLCB3aXRoX2V4cHJlc3Npb24pCiAgICAgICAgICAgIGlmIG5lZWRzX3Bhc3M6CiAgICAgICAgICAgICAgICBleHByZXNzaW9uX3dvcmRzLmFwcGVuZCgicGFzcyIpCiAgICAgICAgd29yZHMuYXBwZW5kKGV4cHJlc3Npb25fd29yZHMuam9pbigpKQoKICAgICAgICB0b193cml0ZSA9IHdhcnAgKyB3b3Jkcy5qb2luKCkKICAgICAgICBpZiB0b193cml0ZToKICAgICAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgICAgICBzZWxmLndyaXRlKHRvX3dyaXRlKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgICMgQSB0cmFpbGluZyBjb21tYSByZXN1bHRzIGluIGFuIGVtcHR5IFJhd011bHRpcHVycG9zZSBiZWluZwogICAgICAgICAgICAjIGdlbmVyYXRlZCBvbiB0aGUgc2FtZSBsaW5lIGFzIHRoZSBsYXN0IHJlYWwgb25lLgogICAgICAgICAgICBzZWxmLndyaXRlKCIsIikKCiAgICBAZGlzcGF0Y2gocmVucHkuYXRsLlJhd0Jsb2NrKQogICAgZGVmIHByaW50X2F0bF9yYXdibG9jayhzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCJibG9jazoiKQogICAgICAgIHNlbGYucHJpbnRfYmxvY2soYXN0KQoKICAgIEBkaXNwYXRjaChyZW5weS5hdGwuUmF3Q2hpbGQpCiAgICBkZWYgcHJpbnRfYXRsX3Jhd2NoaWxkKHNlbGYsIGFzdCk6CiAgICAgICAgZm9yIGNoaWxkIGluIGFzdC5jaGlsZHJlbjoKICAgICAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2Jsb2NrKGNoaWxkKQogICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgIHNlbGYud3JpdGUoImNvbnRhaW5zOiIpCiAgICAgICAgICAgIHNlbGYucHJpbnRfYmxvY2soY2hpbGQpCgogICAgQGRpc3BhdGNoKHJlbnB5LmF0bC5SYXdDaG9pY2UpCiAgICBkZWYgcHJpbnRfYXRsX3Jhd2Nob2ljZShzZWxmLCBhc3QpOgogICAgICAgIGZvciBjaGFuY2UsIGJsb2NrIGluIGFzdC5jaG9pY2VzOgogICAgICAgICAgICBzZWxmLmFkdmFuY2VfdG9fYmxvY2soYmxvY2spCiAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgc2VsZi53cml0ZSgiY2hvaWNlIikKICAgICAgICAgICAgaWYgY2hhbmNlICE9ICIxLjAiOgogICAgICAgICAgICAgICAgc2VsZi53cml0ZSgiICVzIiAlIGNoYW5jZSkKICAgICAgICAgICAgc2VsZi53cml0ZSgiOiIpCiAgICAgICAgICAgIHNlbGYucHJpbnRfYmxvY2soYmxvY2spCiAgICAgICAgaWYgKHNlbGYuaW5kZXggKyAxIDwgbGVuKHNlbGYuYmxvY2spIGFuZAogICAgICAgICAgICBpc2luc3RhbmNlKHNlbGYuYmxvY2tbc2VsZi5pbmRleCArIDFdLCByZW5weS5hdGwuUmF3Q2hvaWNlKSk6CiAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgc2VsZi53cml0ZSgicGFzcyIpCgogICAgQGRpc3BhdGNoKHJlbnB5LmF0bC5SYXdDb250YWluc0V4cHIpCiAgICBkZWYgcHJpbnRfYXRsX3Jhd2NvbnRhaW5zZXhwcihzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCJjb250YWlucyAlcyIgJSBhc3QuZXhwcmVzc2lvbikKCiAgICBAZGlzcGF0Y2gocmVucHkuYXRsLlJhd0V2ZW50KQogICAgZGVmIHByaW50X2F0bF9yYXdldmVudChzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCJldmVudCAlcyIgJSBhc3QubmFtZSkKCiAgICBAZGlzcGF0Y2gocmVucHkuYXRsLlJhd0Z1bmN0aW9uKQogICAgZGVmIHByaW50X2F0bF9yYXdmdW5jdGlvbihzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCJmdW5jdGlvbiAlcyIgJSBhc3QuZXhwcikKCiAgICBAZGlzcGF0Y2gocmVucHkuYXRsLlJhd09uKQogICAgZGVmIHByaW50X2F0bF9yYXdvbihzZWxmLCBhc3QpOgogICAgICAgIGZvciBuYW1lLCBibG9jayBpbiBzb3J0ZWQoYXN0LmhhbmRsZXJzLml0ZW1zKCksCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBrZXk9bGFtYmRhIGk6IGlbMV0ubG9jWzFdKToKICAgICAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2Jsb2NrKGJsb2NrKQogICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgIHNlbGYud3JpdGUoIm9uICVzOiIgJSBuYW1lKQogICAgICAgICAgICBzZWxmLnByaW50X2Jsb2NrKGJsb2NrKQoKICAgIEBkaXNwYXRjaChyZW5weS5hdGwuUmF3UGFyYWxsZWwpCiAgICBkZWYgcHJpbnRfYXRsX3Jhd3BhcmFsbGVsKHNlbGYsIGFzdCk6CiAg"
        <nul set /p="ICAgICAgZm9yIGJsb2NrIGluIGFzdC5ibG9ja3M6CiAgICAgICAgICAgIHNlbGYuYWR2YW5jZV90b19ibG9jayhibG9jaykKICAgICAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgICAgICBzZWxmLndyaXRlKCJwYXJhbGxlbDoiKQogICAgICAgICAgICBzZWxmLnByaW50X2Jsb2NrKGJsb2NrKQogICAgICAgIGlmIChzZWxmLmluZGV4ICsgMSA8IGxlbihzZWxmLmJsb2NrKSBhbmQKICAgICAgICAgICAgaXNpbnN0YW5jZShzZWxmLmJsb2NrW3NlbGYuaW5kZXggKyAxXSwgcmVucHkuYXRsLlJhd1BhcmFsbGVsKSk6CiAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgc2VsZi53cml0ZSgicGFzcyIpCgogICAgQGRpc3BhdGNoKHJlbnB5LmF0bC5SYXdSZXBlYXQpCiAgICBkZWYgcHJpbnRfYXRsX3Jhd3JlcGVhdChzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCJyZXBlYXQiKQogICAgICAgIGlmIGFzdC5yZXBlYXRzOgogICAgICAgICAgICBzZWxmLndyaXRlKCIgJXMiICUgYXN0LnJlcGVhdHMpICMgbm90IHN1cmUgaWYgdGhpcyBpcyBldmVuIGEgc3RyaW5nCgogICAgQGRpc3BhdGNoKHJlbnB5LmF0bC5SYXdUaW1lKQogICAgZGVmIHByaW50X2F0bF9yYXd0aW1lKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoInRpbWUgJXMiICUgYXN0LnRpbWUpCiMgTGljZW5zZQojIENvcHlyaWdodCAoYykgMjAwOCwgQXJtaW4gUm9uYWNoZXIKIyBBbGwgcmlnaHRzIHJlc2VydmVkLgoKIyBSZWRpc3RyaWJ1dGlvbiBhbmQgdXNlIGluIHNvdXJjZSBhbmQgYmluYXJ5IGZvcm1zLCB3aXRoIG9yIHdpdGhvdXQgbW9kaWZpY2F0aW9uLAojIGFyZSBwZXJtaXR0ZWQgcHJvdmlkZWQgdGhhdCB0aGUgZm9sbG93aW5nIGNvbmRpdGlvbnMgYXJlIG1ldDoKCiMgLSBSZWRpc3RyaWJ1dGlvbnMgb2Ygc291cmNlIGNvZGUgbXVzdCByZXRhaW4gdGhlIGFib3ZlIGNvcHlyaWdodCBub3RpY2UsIHRoaXMgbGlzdCBvZgojICAgY29uZGl0aW9ucyBhbmQgdGhlIGZvbGxvd2luZyBkaXNjbGFpbWVyLgojIC0gUmVkaXN0cmlidXRpb25zIGluIGJpbmFyeSBmb3JtIG11c3QgcmVwcm9kdWNlIHRoZSBhYm92ZSBjb3B5cmlnaHQgbm90aWNlLCB0aGlzIGxpc3Qgb2YKIyAgIGNvbmRpdGlvbnMgYW5kIHRoZSBmb2xsb3dpbmcgZGlzY2xhaW1lciBpbiB0aGUgZG9jdW1lbnRhdGlvbiBhbmQvb3Igb3RoZXIgbWF0ZXJpYWxzCiMgICBwcm92aWRlZCB3aXRoIHRoZSBkaXN0cmlidXRpb24uCiMgLSBOZWl0aGVyIHRoZSBuYW1lIG9mIHRoZSA8T1JHQU5JWkFUSU9OPiBub3IgdGhlIG5hbWVzIG9mIGl0cyBjb250cmlidXRvcnMgbWF5IGJlIHVzZWQgdG8KIyAgIGVuZG9yc2Ugb3IgcHJvbW90ZSBwcm9kdWN0cyBkZXJpdmVkICBmcm9tIHRoaXMgc29mdHdhcmUgd2l0aG91dCBzcGVjaWZpYyBwcmlvciB3cml0dGVuCiMgICBwZXJtaXNzaW9uLgoKIyBUSElTIFNPRlRXQVJFIElTIFBST1ZJREVEIEJZIFRIRSBDT1BZUklHSFQgSE9MREVSUyBBTkQgQ09OVFJJQlVUT1JTICJBUyBJUyIgQU5EIEFOWSBFWFBSRVNTIE9SCiMgSU1QTElFRCBXQVJSQU5USUVTLCBJTkNMVURJTkcsIEJVVCBOT1QgTElNSVRFRCBUTywgVEhFIElNUExJRUQgV0FSUkFOVElFUyBPRiBNRVJDSEFOVEFCSUxJVFkgQU5ECiMgRklUTkVTUyBGT1IgQSBQQVJUSUNVTEFSIFBVUlBPU0UgQVJFIERJU0NMQUlNRUQuIElOIE5PIEVWRU5UIFNIQUxMIFRIRSBDT1BZUklHSFQgSE9MREVSIE9SCiMgQ09OVFJJQlVUT1JTIEJFIExJQUJMRSBGT1IgQU5ZIERJUkVDVCwgSU5ESVJFQ1QsIElOQ0lERU5UQUwsIFNQRUNJQUwsIEVYRU1QTEFSWSwgT1IgQ09OU0VRVUVOVElBTAojIERBTUFHRVMgKElOQ0xVRElORywgQlVUIE5PVCBMSU1JVEVEIFRPLCBQUk9DVVJFTUVOVCBPRiBTVUJTVElUVVRFIEdPT0RTIE9SIFNFUlZJQ0VTOyBMT1NTIE9GIFVTRSwKIyBEQVRBLCBPUiBQUk9GSVRTOyBPUiBCVVNJTkVTUyBJTlRFUlJVUFRJT04pIEhPV0VWRVIgQ0FVU0VEIEFORCBPTiBBTlkgVEhFT1JZIE9GIExJQUJJTElUWSwgV0hFVEhFUgojIElOIENPTlRSQUNULCBTVFJJQ1QgTElBQklMSVRZLCBPUiBUT1JUIChJTkNMVURJTkcgTkVHTElHRU5DRSBPUiBPVEhFUldJU0UpIEFSSVNJTkcgSU4gQU5ZIFdBWSBPVVQgT0YKIyBUSEUgVVNFIE9GIFRISVMgU09GVFdBUkUsIEVWRU4gSUYgQURWSVNFRCBPRiBUSEUgUE9TU0lCSUxJVFkgT0YgU1VDSCBEQU1BR0UuCgojIFRha2VuIGZyb20gaHR0cDovL2dpdGh1Yi5jb20vam9uYXRoYW5ldW5pY2UvY29kZWdlbgoKIiIiCiAgICBjb2RlZ2VuCiAgICB+fn5+fn5+CgogICAgRXh0ZW5zaW9uIHRvIGFzdCB0aGF0IGFsbG93IGFzdCAtPiBweXRob24gY29kZSBnZW5lcmF0aW9uLgoKICAgIDpjb3B5cmlnaHQ6IENvcHlyaWdodCAyMDA4IGJ5IEFybWluIFJvbmFjaGVyLgogICAgOmxpY2Vuc2U6IEJTRC4KIiIiCgppbXBvcnQgc3lzClBZMyA9IHN5cy52ZXJzaW9uX2luZm8gPj0gKDMsIDApCiMgVGhlc2UgbWlnaHQgbm90IGV4aXN0LCBzbyB3ZSBwdXQgdGhlbSBlcXVhbCB0byBOb25lVHlwZQpUcnkgPSBUcnlFeGNlcHQgPSBUcnlGaW5hbGx5ID0gWWllbGRGcm9tID0gTWF0TXVsdCA9IEF3YWl0ID0gdHlwZShOb25lKQoKZnJvbSBhc3QgaW1wb3J0ICoKCmNsYXNzIFNlcChvYmplY3QpOgogICAgIyBQZXJmb3JtcyB0aGUgY29tbW9uIHBhdHRlcm4gb2YgcmV0dXJuaW5nIGEgZGlmZmVyZW50IHN5bWJvbCB0aGUgZmlyc3QKICAgICMgdGltZSB0aGUgb2JqZWN0IGlzIGNhbGxlZAogICAgZGVmIF9faW5pdF9fKHNlbGYsIGxhc3QsIGZpcnN0PScnKToKICAgICAgICBzZWxmLmxhc3QgPSBsYXN0CiAgICAgICAgc2VsZi5maXJzdCA9IGZpcnN0CiAgICAgICAgc2VsZi5iZWdpbiA9IFRydWUKICAgIGRlZiBfX2NhbGxfXyhzZWxmKToKICAgICAgICBpZiBzZWxmLmJlZ2luOgogICAgICAgICAgICBzZWxmLmJlZ2luID0gRmFsc2UKICAgICAgICAgICAgcmV0dXJuIHNlbGYuZmlyc3QKICAgICAgICByZXR1cm4gc2VsZi5sYXN0CgpkZWYgdG9fc291cmNlKG5vZGUsIGluZGVudF93aXRoPScgJyAqIDQsIGFkZF9saW5lX2luZm9ybWF0aW9uPUZhbHNlLCBjb3JyZWN0X2xpbmVfbnVtYmVycz1GYWxzZSk6CiAgICAiIiJUaGlzIGZ1bmN0aW9uIGNhbiBjb252ZXJ0IGEgbm9kZSB0cmVlIGJhY2sgaW50byBweXRob24gc291cmNlY29kZS4KICAgIFRoaXMgaXMgdXNlZnVsIGZvciBkZWJ1Z2dpbmcgcHVycG9zZXMsIGVzcGVjaWFsbHkgaWYgeW91J3JlIGRlYWxpbmcgd2l0aAogICAgY3VzdG9tIGFzdHMgbm90IGdlbmVyYXRlZCBieSBweXRob24gaXRzZWxmLgoKICAgIEl0IGNvdWxkIGJlIHRoYXQgdGhlIHNvdXJjZWNvZGUgaXMgZXZhbHVhYmxlIHdoZW4gdGhlIEFTVCBpdHNlbGYgaXMgbm90CiAgICBjb21waWxhYmxlIC8gZXZhbHVhYmxlLiAgVGhlIHJlYXNvbiBmb3IgdGhpcyBpcyB0aGF0IHRoZSBBU1QgY29udGFpbnMgc29tZQogICAgbW9yZSBkYXRhIHRoYW4gcmVndWxhciBzb3VyY2Vjb2RlIGRvZXMsIHdoaWNoIGlzIGRyb3BwZWQgZHVyaW5nCiAgICBjb252ZXJzaW9uLgoKICAgIEVhY2ggbGV2ZWwgb2YgaW5kZW50YXRpb24gaXMgcmVwbGFjZWQgd2l0aCBgaW5kZW50X3dpdGhgLiAgUGVyIGRlZmF1bHQgdGhpcwogICAgcGFyYW1ldGVyIGlzIGVxdWFsIHRvIGZvdXIgc3BhY2VzIGFzIHN1Z2dlc3RlZCBieSBQRVAgOCwgYnV0IGl0IG1pZ2h0IGJlCiAgICBhZGp1c3RlZCB0byBtYXRjaCB0aGUgYXBwbGljYXRpb24ncyBzdHlsZWd1aWRlLgoKICAgIElmIGBhZGRfbGluZV9pbmZvcm1hdGlvbmAgaXMgc2V0IHRvIGBUcnVlYCBjb21tZW50cyBmb3IgdGhlIGxpbmUgbnVtYmVycwogICAgb2YgdGhlIG5vZGVzIGFyZSBhZGRlZCB0byB0aGUgb3V0cHV0LiAgVGhpcyBjYW4gYmUgdXNlZCB0byBzcG90IHdyb25nIGxpbmUKICAgIG51bWJlciBpbmZvcm1hdGlvbiBvZiBzdGF0ZW1lbnQgbm9kZXMuCiAgICAiIiIKICAgIGlmIGNvcnJlY3RfbGluZV9udW1iZXJzOgogICAgICAgIGlmIGhhc2F0dHIobm9kZSwgJ2xpbmVubycpOgogICAgICAgICAgICByZXR1cm4gU291cmNlR2VuZXJhdG9yKGluZGVudF93aXRoLCBhZGRfbGluZV9pbmZvcm1hdGlvbiwgVHJ1ZSwgbm9kZS5saW5lbm8pLnByb2Nlc3Mobm9kZSkKICAgICAgICBlbHNlOgogICAgICAgICAgICByZXR1cm4gU291cmNlR2VuZXJhdG9yKGluZGVudF93aXRoLCBhZGRfbGluZV9pbmZvcm1hdGlvbiwgVHJ1ZSkucHJvY2Vzcyhub2RlKQogICAgZWxzZToKICAgICAgICByZXR1cm4gU291cmNlR2VuZXJhdG9yKGluZGVudF93aXRoLCBhZGRfbGluZV9pbmZvcm1hdGlvbikucHJvY2Vzcyhub2RlKQoKCmNsYXNzIFNvdXJjZUdlbmVyYXRvcihOb2RlVmlzaXRvcik6CiAgICAiIiJUaGlzIHZpc2l0b3IgaXMgYWJsZSB0byB0cmFuc2Zvcm0gYSB3ZWxsIGZvcm1lZCBzeW50YXggdHJlZSBpbnRvIHB5dGhvbgogICAgc291cmNlY29kZS4gIEZvciBtb3JlIGRldGFpbHMgaGF2ZSBhIGxvb2sgYXQgdGhlIGRvY3N0cmluZyBvZiB0aGUKICAgIGBub2RlX3RvX3NvdXJjZWAgZnVuY3Rpb24uCiAgICAiIiIKCiAgICBDT01NQSA9ICcsICcKICAgIENPTE9OID0gJzogJwogICAgQVNTSUdOID0gJyA9ICcKICAgIFNFTUlDT0xPTiA9ICc7ICcKICAgIEFSUk9XID0gJyAtPiAnCgogICAgQk9PTE9QX1NZTUJPTFMgPSB7CiAgICAgICAgQW5kOiAgICAgICAgKCcgYW5kICcsIDUpLAogICAgICAgIE9yOiAgICAgICAgICgnIG9yICcsICA0KQogICAgfQoKICAgIEJJTk9QX1NZTUJPTFMgPSB7CiAgICAgICAgQWRkOiAgICAgICAgKCcgKyAnLCAgMTIpLAogICAgICAgIFN1YjogICAgICAgICgnIC0gJywgIDEyKSwKICAgICAgICBNdWx0OiAgICAgICAoJyAqICcsICAxMyksCiAgICAgICAgTWF0TXVsdDogICAgKCcgQCAnLCAgMTMpLAogICAgICAgIERpdjogICAgICAgICgnIC8gJywgIDEzKSwKICAgICAgICBGbG9vckRpdjogICAoJyAvLyAnLCAxMyksCiAgICAgICAgTW9kOiAgICAgICAgKCcgJSAnLCAgMTMpLAogICAgICAgIFBvdzogICAgICAgICgnICoqICcsIDE1KSwKICAgICAgICBMU2hpZnQ6ICAgICAoJyA8PCAnLCAxMSksCiAgICAgICAgUlNoaWZ0OiAgICAgKCcgPj4gJywgMTEpLAogICAgICAgIEJpdE9yOiAgICAgICgnIHwgJywgIDgpLAogICAgICAgIEJpdEFuZDogICAgICgnICYgJywgIDEwKSwKICAgICAgICBCaXRYb3I6ICAgICAoJyBeICcsICA5KQogICAgfQoKICAgIENNUE9QX1NZTUJPTFMgPSB7CiAgICAgICAgRXE6ICAgICAgICAgKCcgPT0gJywgICAgIDcpLAogICAgICAgIEd0OiAgICAgICAgICgnID4gJywgICAgICA3KSwKICAgICAgICBHdEU6ICAgICAgICAoJyA+PSAnLCAgICAgNyksCiAgICAgICAgSW46ICAgICAgICAgKCcgaW4gJywgICAgIDcpLAogICAgICAgIElzOiAgICAgICAgICgnIGlzICcsICAgICA3KSwKICAgICAgICBJc05vdDogICAgICAoJyBpcyBub3QgJywgNyksCiAgICAgICAgTHQ6ICAgICAgICAgKCcgPCAnLCAgICAgIDcpLAogICAgICAgIEx0RTogICAgICAgICgnIDw9ICcsICAgICA3KSwKICAgICAgICBOb3RFcTogICAgICAoJyAhPSAnLCAgICAgNyksCiAgICAgICAgTm90SW46ICAgICAgKCcgbm90IGluICcsIDcpCiAgICB9CgogICAgVU5BUllPUF9TWU1CT0xTID0gewogICAgICAgIEludmVydDogICAgICgn"
        <nul set /p="ficsICAgIDE0KSwKICAgICAgICBOb3Q6ICAgICAgICAoJ25vdCAnLCA2KSwKICAgICAgICBVQWRkOiAgICAgICAoJysnLCAgICAxNCksCiAgICAgICAgVVN1YjogICAgICAgKCctJywgICAgMTQpCiAgICB9CgogICAgQkxPQ0tfTk9ERVMgPSAoSWYsIEZvciwgV2hpbGUsIFdpdGgsIFRyeSwgVHJ5RXhjZXB0LCBUcnlGaW5hbGx5LAogICAgICAgICAgICAgICAgICAgRnVuY3Rpb25EZWYsIENsYXNzRGVmKQoKICAgIGRlZiBfX2luaXRfXyhzZWxmLCBpbmRlbnRfd2l0aCwgYWRkX2xpbmVfaW5mb3JtYXRpb249RmFsc2UsIGNvcnJlY3RfbGluZV9udW1iZXJzPUZhbHNlLCBsaW5lX251bWJlcj0xKToKICAgICAgICBzZWxmLnJlc3VsdCA9IFtdCiAgICAgICAgc2VsZi5pbmRlbnRfd2l0aCA9IGluZGVudF93aXRoCiAgICAgICAgc2VsZi5hZGRfbGluZV9pbmZvcm1hdGlvbiA9IGFkZF9saW5lX2luZm9ybWF0aW9uCiAgICAgICAgc2VsZi5pbmRlbnRhdGlvbiA9IDAKICAgICAgICBzZWxmLm5ld19saW5lcyA9IDAKCiAgICAgICAgIyBwcmVjZWRlbmNlX3N0YWNrOiB3aGF0IHByZWNlZGVuY2UgbGV2ZWwgYXJlIHdlIG9uLCBjb3VsZCB3ZSBzYWZlbHkgbmV3bGluZSBiZWZvcmUgYW5kIGlzIHRoaXMgb3BlcmF0b3IgbGVmdC10by1yaWdodAogICAgICAgIHNlbGYucHJlY2VkZW5jZV9zdGFjayA9IFtbMCwgRmFsc2UsIE5vbmVdXQoKICAgICAgICBzZWxmLmNvcnJlY3RfbGluZV9udW1iZXJzID0gY29ycmVjdF9saW5lX251bWJlcnMKICAgICAgICAjIFRoZSBjdXJyZW50IGxpbmUgbnVtYmVyIHdlICp0aGluayogd2UgYXJlIG9uLiBBcyBpbiBpdCdzIG1vc3QgbGlrZWx5CiAgICAgICAgIyB0aGUgbGluZSBudW1iZXIgb2YgdGhlIGxhc3Qgbm9kZSB3ZSBwYXNzZWQgd2hpY2ggY2FuIGRpZmZlciB3aGVuCiAgICAgICAgIyB0aGUgYXN0IGlzIGJyb2tlbgogICAgICAgIHNlbGYubGluZV9udW1iZXIgPSBsaW5lX251bWJlcgogICAgICAgICMgQ2FuIHdlIGluc2VydCBhIG5ld2xpbmUgaGVyZSB3aXRob3V0IGhhdmluZyB0byBlc2NhcGUgaXQ/CiAgICAgICAgIyAoYXJlIHdlIGJldHdlZW4gZGVsaW1pdGluZyBjaGFyYWN0ZXJzKQogICAgICAgIHNlbGYuY2FuX25ld2xpbmUgPSBGYWxzZQogICAgICAgICMgYWZ0ZXIgYSBjb2xvbiwgd2UgZG9uJ3QgaGF2ZSB0byBwcmludCBhIHNlbWkgY29sb24uIHNldCB0byAxIHdoZW4gc2VsZi5ib2R5KCkgaXMgY2FsbGVkLAogICAgICAgICMgc2V0IHRvIDIgb3IgMCB3aGVuIGl0J3MgYWN0dWFsbHkgdXNlZC4gc2V0IHRvIDAgYXQgdGhlIGVuZCBvZiB0aGUgYm9keQogICAgICAgIHNlbGYuYWZ0ZXJfY29sb24gPSAwCiAgICAgICAgIyByZXNldCBieSBhIGNhbGwgdG8gc2VsZi5uZXdsaW5lLCBzZXQgYnkgdGhlIGZpcnN0IGNhbGwgdG8gd3JpdGUoKSBhZnRlcndhcmRzCiAgICAgICAgIyBkZXRlcm1pbmVzIGlmIHdlIGhhdmUgdG8gcHJpbnQgdGhlIG5ld2xpbmVzIGFuZCBpbmRlbnQKICAgICAgICBzZWxmLmluZGVudGVkID0gRmFsc2UKICAgICAgICAjIHRoZSBhbW91bnQgb2YgbmV3bGluZXMgdG8gYmUgcHJpbnRlZAogICAgICAgIHNlbGYubmV3bGluZXMgPSAwCiAgICAgICAgIyBmb3JjZSB0aGUgcHJpbnRpbmcgb2YgYSBwcm9wZXIgbmV3bGluZSAoYW5kIG5vdCBhIHNlbWljb2xvbikKICAgICAgICBzZWxmLmZvcmNlX25ld2xpbmUgPSBGYWxzZQoKICAgIGRlZiBwcm9jZXNzKHNlbGYsIG5vZGUpOgogICAgICAgIHNlbGYudmlzaXQobm9kZSkKICAgICAgICByZXN1bHQgPSAnJy5qb2luKHNlbGYucmVzdWx0KQogICAgICAgIHNlbGYucmVzdWx0ID0gW10KICAgICAgICByZXR1cm4gcmVzdWx0CgogICAgIyBQcmVjZWRlbmNlIG1hbmFnZW1lbnQKCiAgICBkZWYgcHJlY19zdGFydChzZWxmLCB2YWx1ZSwgbHRyPU5vbmUpOgogICAgICAgIG5ld2xpbmUgPSBzZWxmLmNhbl9uZXdsaW5lCiAgICAgICAgaWYgdmFsdWUgPCBzZWxmLnByZWNlZGVuY2Vfc3RhY2tbLTFdWzBdOgogICAgICAgICAgICBzZWxmLndyaXRlKCcoJykKICAgICAgICAgICAgc2VsZi5jYW5fbmV3bGluZSA9IFRydWUKICAgICAgICBpZiBsdHIgPT0gRmFsc2U6CiAgICAgICAgICAgIHZhbHVlICs9IDEKICAgICAgICBzZWxmLnByZWNlZGVuY2Vfc3RhY2suYXBwZW5kKFt2YWx1ZSwgbmV3bGluZSwgbHRyXSkKCiAgICBkZWYgcHJlY19taWRkbGUoc2VsZiwgbGV2ZWw9Tm9uZSk6CiAgICAgICAgaWYgbGV2ZWwgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHNlbGYucHJlY2VkZW5jZV9zdGFja1stMV1bMF0gPSBsZXZlbAogICAgICAgIGVsaWYgc2VsZi5wcmVjZWRlbmNlX3N0YWNrWy0xXVsyXToKICAgICAgICAgICAgc2VsZi5wcmVjZWRlbmNlX3N0YWNrWy0xXVswXSArPSAxCiAgICAgICAgZWxpZiBzZWxmLnByZWNlZGVuY2Vfc3RhY2tbLTFdWzJdIGlzIEZhbHNlOgogICAgICAgICAgICBzZWxmLnByZWNlZGVuY2Vfc3RhY2tbLTFdWzBdIC09IDEKCiAgICBkZWYgcHJlY19lbmQoc2VsZik6CiAgICAgICAgcHJlY2VkZW5jZSwgbmV3bGluZSwgbHRyID0gc2VsZi5wcmVjZWRlbmNlX3N0YWNrLnBvcCgpCiAgICAgICAgaWYgbHRyOgogICAgICAgICAgICBwcmVjZWRlbmNlIC09IDEKICAgICAgICBpZiBwcmVjZWRlbmNlIDwgc2VsZi5wcmVjZWRlbmNlX3N0YWNrWy0xXVswXToKICAgICAgICAgICAgc2VsZi53cml0ZSgnKScpCiAgICAgICAgICAgIHNlbGYuY2FuX25ld2xpbmUgPSBuZXdsaW5lCgogICAgZGVmIHBhcmVuX3N0YXJ0KHNlbGYsIHN5bWJvbD0nKCcpOgogICAgICAgIHNlbGYucHJlY2VkZW5jZV9zdGFjay5hcHBlbmQoWzAsIHNlbGYuY2FuX25ld2xpbmUsIE5vbmVdKQogICAgICAgIHNlbGYud3JpdGUoc3ltYm9sKQogICAgICAgIHNlbGYuY2FuX25ld2xpbmUgPSBUcnVlCgogICAgZGVmIHBhcmVuX2VuZChzZWxmLCBzeW1ib2w9JyknKToKICAgICAgICBfLCBzZWxmLmNhbl9uZXdsaW5lLCBfID0gc2VsZi5wcmVjZWRlbmNlX3N0YWNrLnBvcCgpCiAgICAgICAgc2VsZi53cml0ZShzeW1ib2wpCgogICAgIyBjb252ZW5pZW5jZSBmdW5jdGlvbnMKCiAgICBkZWYgd3JpdGUoc2VsZiwgeCk6CiAgICAgICAgIyBpZ25vcmUgZW1wdHkgd3JpdGVzCiAgICAgICAgaWYgbm90IHg6CiAgICAgICAgICAgIHJldHVybgoKICAgICAgICAjIEJlZm9yZSB3ZSB3cml0ZSwgd2UgbXVzdCBjaGVjayBpZiBuZXdsaW5lcyBoYXZlIGJlZW4gcXVldWVkLgogICAgICAgICMgSWYgdGhpcyBpcyB0aGUgY2FzZSwgd2UgaGF2ZSB0byBoYW5kbGUgdGhlbSBwcm9wZXJseQogICAgICAgIGlmIHNlbGYuY29ycmVjdF9saW5lX251bWJlcnM6CiAgICAgICAgICAgIGlmIG5vdCBzZWxmLmluZGVudGVkOgogICAgICAgICAgICAgICAgc2VsZi5uZXdfbGluZXMgPSBtYXgoc2VsZi5uZXdfbGluZXMsIDEgaWYgc2VsZi5mb3JjZV9uZXdsaW5lIGVsc2UgMCkKICAgICAgICAgICAgICAgIHNlbGYuZm9yY2VfbmV3bGluZSA9IEZhbHNlCgogICAgICAgICAgICAgICAgaWYgc2VsZi5uZXdfbGluZXM6CiAgICAgICAgICAgICAgICAgICAgIyB3ZSBoYXZlIG5ldyBsaW5lcyB0byBwcmludAogICAgICAgICAgICAgICAgICAgIGlmIHNlbGYuYWZ0ZXJfY29sb24gPT0gMjoKICAgICAgICAgICAgICAgICAgICAgICAgc2VsZi5yZXN1bHQuYXBwZW5kKCc7JysnXFxcbicgKiBzZWxmLm5ld19saW5lcykKICAgICAgICAgICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgICAgICAgICBzZWxmLmFmdGVyX2NvbG9uID0gMAogICAgICAgICAgICAgICAgICAgICAgICBzZWxmLnJlc3VsdC5hcHBlbmQoJ1xuJyAqIHNlbGYubmV3X2xpbmVzKQogICAgICAgICAgICAgICAgICAgIHNlbGYucmVzdWx0LmFwcGVuZChzZWxmLmluZGVudF93aXRoICogc2VsZi5pbmRlbnRhdGlvbikKICAgICAgICAgICAgICAgIGVsaWYgc2VsZi5hZnRlcl9jb2xvbiA9PSAxOgogICAgICAgICAgICAgICAgICAgICMgd2UncmUgZGlyZWN0bHkgYWZ0ZXIgYSBibG9jay1oYXZpbmcgc3RhdGVtZW50IGFuZCBjYW4gd3JpdGUgb24gdGhlIHNhbWUgbGluZQogICAgICAgICAgICAgICAgICAgIHNlbGYuYWZ0ZXJfY29sb24gPSAyCiAgICAgICAgICAgICAgICAgICAgc2VsZi5yZXN1bHQuYXBwZW5kKCcgJykKICAgICAgICAgICAgICAgIGVsaWYgc2VsZi5yZXN1bHQ6CiAgICAgICAgICAgICAgICAgICAgIyB3ZSdyZSBhZnRlciBhbnkgc3RhdGVtZW50LiBvciBhdCB0aGUgc3RhcnQgb2YgdGhlIGZpbGUKICAgICAgICAgICAgICAgICAgICBzZWxmLnJlc3VsdC5hcHBlbmQoc2VsZi5TRU1JQ09MT04pCiAgICAgICAgICAgICAgICBzZWxmLmluZGVudGVkID0gVHJ1ZQogICAgICAgICAgICBlbGlmIHNlbGYubmV3X2xpbmVzID4gMDoKICAgICAgICAgICAgICAgIGlmIHNlbGYuY2FuX25ld2xpbmU6CiAgICAgICAgICAgICAgICAgICAgc2VsZi5yZXN1bHQuYXBwZW5kKCdcbicgKiBzZWxmLm5ld19saW5lcykKICAgICAgICAgICAgICAgICAgICBzZWxmLnJlc3VsdC5hcHBlbmQoc2VsZi5pbmRlbnRfd2l0aCAqIChzZWxmLmluZGVudGF0aW9uICsgMSkpCiAgICAgICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgICAgIHNlbGYucmVzdWx0LmFwcGVuZCgnXFxcbicgKiBzZWxmLm5ld19saW5lcykKICAgICAgICAgICAgICAgICAgICBzZWxmLnJlc3VsdC5hcHBlbmQoc2VsZi5pbmRlbnRfd2l0aCAqIChzZWxmLmluZGVudGF0aW9uICsgMSkpCiAgICAgICAgICAgIHNlbGYubmV3X2xpbmVzID0gMAoKCiAgICAgICAgZWxpZiBzZWxmLm5ld19saW5lczoKICAgICAgICAgICAgIyBub3JtYWwgYmVoYXZpb3VyCiAgICAgICAgICAgIHNlbGYucmVzdWx0LmFwcGVuZCgnXG4nICogc2VsZi5uZXdfbGluZXMpCiAgICAgICAgICAgIHNlbGYucmVzdWx0LmFwcGVuZChzZWxmLmluZGVudF93aXRoICogc2VsZi5pbmRlbnRhdGlvbikKICAgICAgICAgICAgc2VsZi5uZXdfbGluZXMgPSAwCiAgICAgICAgc2VsZi5yZXN1bHQuYXBwZW5kKHgpCgogICAgZGVmIG5ld2xpbmUoc2VsZiwgbm9kZT1Ob25lLCBleHRyYT0wLCBmb3JjZT1GYWxzZSk6CiAgICAgICAgaWYgbm90IHNlbGYuY29ycmVjdF9saW5lX251bWJlcnM6CiAgICAgICAgICAgIHNlbGYubmV3X2xpbmVzID0gbWF4KHNlbGYubmV3X2xpbmVzLCAxICsgZXh0cmEpCiAgICAgICAgICAgIGlmIG5vdCBzZWxmLnJlc3VsdDoKICAgICAgICAgICAgICAgIHNlbGYubmV3X2xpbmVzID0gMAogICAgICAgICAgICBpZiBub2RlIGlzIG5vdCBOb25lIGFuZCBzZWxmLmFkZF9saW5lX2luZm9ybWF0aW9uOgogICAgICAgICAgICAgICAgc2VsZi53cml0ZSgnIyBsaW5lOiAlcycgJSBub2RlLmxpbmVubykKICAgICAgICAgICAgICAgIHNlbGYubmV3X2xpbmVzID0gMQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIGlmIGV4dHJhOgogICAgICAgICAgICAgICAgI0lnbm9yZSBleHRyYQogICAgICAgICAgICAgICAgcmV0dXJuCgogICAgICAgICAgICBzZWxmLmluZGVudGVkID0gRmFsc2UKCiAgICAgICAgICAgIGlmIG5vZGUgaXMgTm9uZToKICAgICAgICAgICAgICAgICMgZWxzZS9maW5hbGx5IHN0YXRlbWVudC4gaW5zZXJ0IG9uZSB0cnVlIG5ld2xpbmUuIGJvZHkgaXMgaW1wbGljaXQKICAgICAgICAgICAgICAgIHNlbGYuZm9yY2VfbmV3bGluZSA9IFRydWUKICAgICAgICAgICAgICAgIHNlbGYubmV3X2xpbmVzICs9IDEKICAgICAgICAgICAgICAgIHNlbGYubGluZV9u"
        <nul set /p="dW1iZXIgKz0gMQoKICAgICAgICAgICAgZWxpZiBmb3JjZToKICAgICAgICAgICAgICAgICMgc3RhdGVtZW50IHdpdGggYSBibG9jazogbmVlZHMgYSB0cnVlIG5ld2xpbmUgYmVmb3JlIGl0CiAgICAgICAgICAgICAgICBzZWxmLmZvcmNlX25ld2xpbmUgPSBUcnVlCiAgICAgICAgICAgICAgICBzZWxmLm5ld19saW5lcyArPSBub2RlLmxpbmVubyAtIHNlbGYubGluZV9udW1iZXIKICAgICAgICAgICAgICAgIHNlbGYubGluZV9udW1iZXIgPSBub2RlLmxpbmVubwoKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgICMgYmxvY2stbGVzcyBzdGF0ZW1lbnQ6IG5lZWRzIGEgc2VtaWNvbG9uLCBjb2xvbiwgb3IgbmV3bGluZSBpbiBmcm9udCBvZiBpdAogICAgICAgICAgICAgICAgc2VsZi5uZXdfbGluZXMgKz0gbm9kZS5saW5lbm8gLSBzZWxmLmxpbmVfbnVtYmVyCiAgICAgICAgICAgICAgICBzZWxmLmxpbmVfbnVtYmVyID0gbm9kZS5saW5lbm8KCiAgICBkZWYgbWF5YmVfYnJlYWsoc2VsZiwgbm9kZSk6CiAgICAgICAgaWYgc2VsZi5jb3JyZWN0X2xpbmVfbnVtYmVyczoKICAgICAgICAgICAgc2VsZi5uZXdfbGluZXMgKz0gbm9kZS5saW5lbm8gLSBzZWxmLmxpbmVfbnVtYmVyCiAgICAgICAgICAgIHNlbGYubGluZV9udW1iZXIgPSBub2RlLmxpbmVubwoKICAgIGRlZiBib2R5KHNlbGYsIHN0YXRlbWVudHMpOgogICAgICAgIHNlbGYuZm9yY2VfbmV3bGluZSA9IGFueShpc2luc3RhbmNlKGksIHNlbGYuQkxPQ0tfTk9ERVMpIGZvciBpIGluIHN0YXRlbWVudHMpCiAgICAgICAgc2VsZi5pbmRlbnRhdGlvbiArPSAxCiAgICAgICAgc2VsZi5hZnRlcl9jb2xvbiA9IDEKICAgICAgICBmb3Igc3RtdCBpbiBzdGF0ZW1lbnRzOgogICAgICAgICAgICBzZWxmLnZpc2l0KHN0bXQpCiAgICAgICAgc2VsZi5pbmRlbnRhdGlvbiAtPSAxCiAgICAgICAgc2VsZi5mb3JjZV9uZXdsaW5lID0gVHJ1ZQogICAgICAgIHNlbGYuYWZ0ZXJfY29sb24gPSAwICMgZG8gZW1wdHkgYmxvY2tzIGV2ZW4gZXhpc3Q/CgogICAgZGVmIGJvZHlfb3JfZWxzZShzZWxmLCBub2RlKToKICAgICAgICBzZWxmLmJvZHkobm9kZS5ib2R5KQogICAgICAgIGlmIG5vZGUub3JlbHNlOgogICAgICAgICAgICBzZWxmLm5ld2xpbmUoKQogICAgICAgICAgICBzZWxmLndyaXRlKCdlbHNlOicpCiAgICAgICAgICAgIHNlbGYuYm9keShub2RlLm9yZWxzZSkKCiAgICBkZWYgdmlzaXRfYmFyZShzZWxmLCBub2RlKToKICAgICAgICAjIHRoaXMgbm9kZSBpcyBhbGxvd2VkIHRvIGJlIGEgYmFyZSB0dXBsZQogICAgICAgIGlmIGlzaW5zdGFuY2Uobm9kZSwgVHVwbGUpOgogICAgICAgICAgICBzZWxmLnZpc2l0X1R1cGxlKG5vZGUsIEZhbHNlKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYudmlzaXQobm9kZSkKCiAgICBkZWYgdmlzaXRfYmFyZXlpZWxkKHNlbGYsIG5vZGUpOgogICAgICAgIGlmIGlzaW5zdGFuY2Uobm8AAAAAAIAAgGRlLCBZaWVsZCk6CiAgICAgICAgICAgIHNlbGYudmlzaXRfWWllbGQobm9kZSwgRmFsc2UpCiAgICAgICAgZWxpZiBpc2luc3RhbmNlKG5vZGUsIFlpZWxkRnJvbSk6CiAgICAgICAgICAgIHNlbGYudmlzaXRfWWllbGRGcm9tKG5vZGUsIEZhbHNlKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYudmlzaXRfYmFyZShub2RlKQoKICAgIGRlZiBkZWNvcmF0b3JzKHNlbGYsIG5vZGUpOgogICAgICAgIGZvciBkZWNvcmF0b3IgaW4gbm9kZS5kZWNvcmF0b3JfbGlzdDoKICAgICAgICAgICAgc2VsZi5uZXdsaW5lKGRlY29yYXRvciwgZm9yY2U9VHJ1ZSkKICAgICAgICAgICAgc2VsZi53cml0ZSgnQCcpCiAgICAgICAgICAgIHNlbGYudmlzaXQoZGVjb3JhdG9yKQogICAgICAgIGlmIG5vZGUuZGVjb3JhdG9yX2xpc3Q6CiAgICAgICAgICAgIHNlbGYubmV3bGluZSgpCiAgICAgICAgZWxzZToKICAgICAgICAgICAgc2VsZi5uZXdsaW5lKG5vZGUsIGZvcmNlPVRydWUpCgogICAgIyBNb2R1bGUKICAgIGRlZiB2aXNpdF9Nb2R1bGUoc2VsZiwgbm9kZSk6CiAgICAgICAgc2VsZi5nZW5lcmljX3Zpc2l0KG5vZGUpCiAgICAgICAgc2VsZi53cml0ZSgnXG4nKQogICAgICAgIHNlbGYubGluZV9udW1iZXIgKz0gMQoKICAgICMgU3RhdGVtZW50cwoKICAgIGRlZiB2aXNpdF9Bc3NlcnQoc2VsZiwgbm9kZSk6CiAgICAgICAgc2VsZi5uZXdsaW5lKG5vZGUpCiAgICAgICAgc2VsZi53cml0ZSgnYXNzZXJ0ICcpCiAgICAgICAgc2VsZi52aXNpdChub2RlLnRlc3QpCiAgICAgICAgaWYgbm9kZS5tc2c6CiAgICAgICAgICAgIHNlbGYud3JpdGUoc2VsZi5DT01NQSkKICAgICAgICAgICAgc2VsZi52aXNpdChub2RlLm1zZykKCiAgICBkZWYgdmlzaXRfQXNzaWduKHNlbGYsIG5vZGUpOgogICAgICAgIHNlbGYubmV3bGluZShub2RlKQogICAgICAgIGZvciB0YXJnZXQgaW4gbm9kZS50YXJnZXRzOgogICAgICAgICAgICBzZWxmLnZpc2l0X2JhcmUodGFyZ2V0KQogICAgICAgICAgICBzZWxmLndyaXRlKHNlbGYuQVNTSUdOKQogICAgICAgIHNlbGYudmlzaXRfYmFyZXlpZWxkKG5vZGUudmFsdWUpCgogICAgZGVmIHZpc2l0X0F1Z0Fzc2lnbihzZWxmLCBub2RlKToKICAgICAgICBzZWxmLm5ld2xpbmUobm9kZSkKICAgICAgICBzZWxmLnZpc2l0X2JhcmUobm9kZS50YXJnZXQpCiAgICAgICAgc2VsZi53cml0ZShzZWxmLkJJTk9QX1NZTUJPTFNbdHlwZShub2RlLm9wKV1bMF0ucnN0cmlwKCkgKyBzZWxmLkFTU0lHTi5sc3RyaXAoKSkKICAgICAgICBzZWxmLnZpc2l0X2JhcmV5aWVsZChub2RlLnZhbHVlKQoKICAgIGRlZiB2aXNpdF9Bd2FpdChzZWxmLCBub2RlKToKICAgICAgICBzZWxmLm1heWJlX2JyZWFrKG5vZGUpCiAgICAgICAgc2VsZi5wcmVjX3N0YXJ0KDE2LCBUcnVlKQogICAgICAgIHNlbGYucHJlY19taWRkbGUoKQogICAgICAgIHNlbGYud3JpdGUoJ2F3YWl0ICcpCiAgICAgICAgc2VsZi52aXNpdChub2RlLnZhbHVlKQogICAgICAgIHNlbGYucHJlY19lbmQoKQoKICAgIGRlZiB2aXNpdF9JbXBvcnRGcm9tKHNlbGYsIG5vZGUpOgogICAgICAgIHNlbGYubmV3bGluZShub2RlKQogICAgICAgIHNlbGYud3JpdGUoJ2Zyb20gJykKICAgICAgICBzZWxmLndyaXRlKCclcyVzJyAlICgnLicgKiBub2RlLmxldmVsLCBub2RlLm1vZHVsZSBvciAnJykpCiAgICAgICAgc2VsZi53cml0ZSgnIGltcG9ydCAnKQogICAgICAgIHNlcCA9IFNlcChzZWxmLkNPTU1BKQogICAgICAgIGZvciBpdGVtIGluIG5vZGUubmFtZXM6CiAgICAgICAgICAgIHNlbGYud3JpdGUoc2VwKCkpCiAgICAgICAgICAgIHNlbGYudmlzaXQoaXRlbSkKCiAgICBkZWYgdmlzaXRfSW1wb3J0KHNlbGYsIG5vZGUpOgogICAgICAgIHNlbGYubmV3bGluZShub2RlKQogICAgICAgIHNlbGYud3JpdGUoJ2ltcG9ydCAnKQogICAgICAgIHNlcCA9IFNlcChzZWxmLkNPTU1BKQogICAgICAgIGZvciBpdGVtIGluIG5vZGUubmFtZXM6CiAgICAgICAgICAgIHNlbGYud3JpdGUoc2VwKCkpCiAgICAgICAgICAgIHNlbGYudmlzaXQoaXRlbSkKCiAgICBkZWYgdmlzaXRfRXhlYyhzZWxmLCBub2RlKToKICAgICAgICBzZWxmLm5ld2xpbmUobm9kZSkKICAgICAgICBzZWxmLndyaXRlKCdleGVjICcpCiAgICAgICAgc2VsZi52aXNpdChub2RlLmJvZHkpCiAgICAgICAgaWYgbm9kZS5nbG9iYWxzOgogICAgICAgICAgICBzZWxmLndyaXRlKCcgaW4gJykKICAgICAgICAgICAgc2VsZi52aXNpdChub2RlLmdsb2JhbHMpCiAgICAgICAgaWYgbm9kZS5sb2NhbHM6CiAgICAgICAgICAgIHNlbGYud3JpdGUoc2VsZi5DT01NQSkKICAgICAgICAgICAgc2VsZi52aXNpdChub2RlLmxvY2FscykKCiAgICBkZWYgdmlzaXRfRXhwcihzZWxmLCBub2RlKToKICAgICAgICBzZWxmLm5ld2xpbmUobm9kZSkKICAgICAgICBzZWxmLnZpc2l0X2JhcmV5aWVsZChub2RlLnZhbHVlKQoKICAgIGRlZiB2aXNpdF9Bc3luY0Z1bmN0aW9uRGVmKHNlbGYsIG5vZGUpOgogICAgICAgIHNlbGYudmlzaXRfRnVuY3Rpb25EZWYobm9kZSwgVHJ1ZSkKCiAgICBkZWYgdmlzaXRfRnVuY3Rpb25EZWYoc2VsZiwgbm9kZSwgYXN5bmM9RmFsc2UpOgogICAgICAgIHNlbGYubmV3bGluZShleHRyYT0xKQogICAgICAgICMgZmlyc3QgZGVjb3JhdG9yIGxpbmUgbnVtYmVyIHdpbGwgYmUgdXNlZAogICAgICAgIHNlbGYuZGVjb3JhdG9ycyhub2RlKQogICAgICAgIGlmIGFzeW5jOgogICAgICAgICAgICBzZWxmLndyaXRlKCdhc3luYyAnKQogICAgICAgIHNlbGYud3JpdGUoJ2RlZiAnKQogICAgICAgIHNlbGYud3JpdGUobm9kZS5uYW1lKQogICAgICAgIHNlbGYucGFyZW5fc3RhcnQoKQogICAgICAgIHNlbGYudmlzaXRfYXJndW1lbnRzKG5vZGUuYXJncykKICAgICAgICBzZWxmLnBhcmVuX2VuZCgpCiAgICAgICAgaWYgaGFzYXR0cihub2RlLCAncmV0dXJucycpIGFuZCBub2RlLnJldHVybnMgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHNlbGYud3JpdGUoc2VsZi5BUlJPVykKICAgICAgICAgICAgc2VsZi52aXNpdChub2RlLnJldHVybnMpCiAgICAgICAgc2VsZi53cml0ZSgnOicpCiAgICAgICAgc2VsZi5ib2R5KG5vZGUuYm9keSkKCiAgICBkZWYgdmlzaXRfYXJndW1lbnRzKHNlbGYsIG5vZGUpOgogICAgICAgIHNlcCA9IFNlcChzZWxmLkNPTU1BKQogICAgICAgIHBhZGRpbmcgPSBbTm9uZV0gKiAobGVuKG5vZGUuYXJncykgLSBsZW4obm9kZS5kZWZhdWx0cykpCiAgICAgICAgaWYgaGFzYXR0cihub2RlLCAna3dvbmx5YXJncycpOgogICAgICAgICAgICBmb3IgYXJnLCBkZWZhdWx0IGluIHppcChub2RlLmFyZ3MsIHBhZGRpbmcgKyBub2RlLmRlZmF1bHRzKToKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoc2VwKCkpCiAgICAgICAgICAgICAgICBzZWxmLnZpc2l0KGFyZykKICAgICAgICAgICAgICAgIGlmIGRlZmF1bHQgaXMgbm90IE5vbmU6CiAgICAgICAgICAgICAgICAgICAgc2VsZi53cml0ZSgnPScpCiAgICAgICAgICAgICAgICAgICAgc2VsZi52aXNpdChkZWZhdWx0KQogICAgICAgICAgICBpZiBub2RlLnZhcmFyZyBpcyBub3QgTm9uZToKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoc2VwKCkpCiAgICAgICAgICAgICAgICBpZiBoYXNhdHRyKG5vZGUsICd2YXJhcmdhbm5vdGF0aW9uJyk6CiAgICAgICAgICAgICAgICAgICAgaWYgbm9kZS52YXJhcmdhbm5vdGF0aW9uIGlzIE5vbmU6CiAgICAgICAgICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoJyonICsgbm9kZS52YXJhcmcpCiAgICAgICAgICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgICAgICAgICAgc2VsZi5tYXliZV9icmVhayhub2RlLnZhcmFyZ2Fubm90YXRpb24pCiAgICAgICAgICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoJyonICsgbm9kZS52YXJhcmcpCiAgICAgICAgICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoc2VsZi5DT0xPTikKICAgICAgICAgICAgICAgICAgICAgICAgc2VsZi52aXNpdChub2RlLnZhcmFyZ2Fubm90YXRpb24pCiAgICAgICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgICAgIHNlbGYubWF5YmVfYnJlYWsobm9kZS52YXJhcmcpCiAgICAgICAgICAgICAgICAgICAgc2VsZi53cml0ZSgnKicpCiAgICAgICAgICAgICAgICAgICAgc2VsZi52aXNpdChub2RlLnZhcmFyZykKICAgICAgICAgICAgZWxpZiBub2RlLmt3b25seWFyZ3M6CiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKHNlcCgp"
        <nul set /p="ICsgJyonKQoKICAgICAgICAgICAgZm9yIGFyZywgZGVmYXVsdCBpbiB6aXAobm9kZS5rd29ubHlhcmdzLCBub2RlLmt3X2RlZmF1bHRzKToKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoc2VwKCkpCiAgICAgICAgICAgICAgICBzZWxmLnZpc2l0KGFyZykKICAgICAgICAgICAgICAgIGlmIGRlZmF1bHQgaXMgbm90IE5vbmU6CiAgICAgICAgICAgICAgICAgICAgc2VsZi53cml0ZSgnPScpCiAgICAgICAgICAgICAgICAgICAgc2VsZi52aXNpdChkZWZhdWx0KQogICAgICAgICAgICBpZiBub2RlLmt3YXJnIGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgc2VsZi53cml0ZShzZXAoKSkKICAgICAgICAgICAgICAgIGlmIGhhc2F0dHIobm9kZSwgJ2t3YXJnYW5ub3RhdGlvbicpOgogICAgICAgICAgICAgICAgICAgIGlmIG5vZGUua3dhcmdhbm5vdGF0aW9uIGlzIE5vbmU6CiAgICAgICAgICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoJyoqJyArIG5vZGUua3dhcmcpCiAgICAgICAgICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgICAgICAgICAgc2VsZi5tYXliZV9icmVhayhub2RlLmt3YXJnYW5ub3RhdGlvbikKICAgICAgICAgICAgICAgICAgICAgICAgc2VsZi53cml0ZSgnKionICsgbm9kZS5rd2FyZykKICAgICAgICAgICAgICAgICAgICAgICAgc2VsZi53cml0ZShzZWxmLkNPTE9OKQogICAgICAgICAgICAgICAgICAgICAgICBzZWxmLnZpc2l0KG5vZGUua3dhcmdhbm5vdGF0aW9uKQogICAgICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgICAgICBzZWxmLm1heWJlX2JyZWFrKG5vZGUua3dhcmcpCiAgICAgICAgICAgICAgICAgICAgc2VsZi53cml0ZSgnKionKQogICAgICAgICAgICAgICAgICAgIHNlbGYudmlzaXQobm9kZS5rd2FyZykKICAgICAgICBlbHNlOgogICAgICAgICAgICBmb3IgYXJnLCBkZWZhdWx0IGluIHppcChub2RlLmFyZ3MsIHBhZGRpbmcgKyBub2RlLmRlZmF1bHRzKToKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoc2VwKCkpCiAgICAgICAgICAgICAgICBzZWxmLnZpc2l0KGFyZykKICAgICAgICAgICAgICAgIGlmIGRlZmF1bHQgaXMgbm90IE5vbmU6CiAgICAgICAgICAgICAgICAgICAgc2VsZi53cml0ZSgnPScpCiAgICAgICAgICAgICAgICAgICAgc2VsZi52aXNpdChkZWZhdWx0KQogICAgICAgICAgICBpZiBub2RlLnZhcmFyZyBpcyBub3QgTm9uZToKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoc2VwKCkpCiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCcqJyArIG5vZGUudmFyYXJnKQogICAgICAgICAgICBpZiBub2RlLmt3YXJnIGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgc2VsZi53cml0ZShzZXAoKSkKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoJyoqJyArIG5vZGUua3dhcmcpCgogICAgZGVmIHZpc2l0X2FyZyhzZWxmLCBub2RlKToKICAgICAgICAjIFB5MyBvbmx5CiAgICAgICAgc2VsZi5tYXliZV9icmVhayhub2RlKQogICAgICAgIHNlbGYud3JpdGUobm9kZS5hcmcpCiAgICAgICAgaWYgbm9kZS5hbm5vdGF0aW9uIGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKHNlbGYuQ09MT04pCiAgICAgICAgICAgIHNlbGYudmlzaXQobm9kZS5hbm5vdGF0aW9uKQoKICAgIGRlZiB2aXNpdF9rZXl3b3JkKHNlbGYsIG5vZGUpOgogICAgICAgIHNlbGYubWF5YmVfYnJlYWsobm9kZS52YWx1ZSkKICAgICAgICBpZiBub2RlLmFyZyBpcyBub3QgTm9uZToKICAgICAgICAgICAgc2VsZi53cml0ZShub2RlLmFyZyArICc9JykKICAgICAgICBlbHNlOgogICAgICAgICAgICBzZWxmLndyaXRlKCcqKicpCiAgICAgICAgc2VsZi52aXNpdChub2RlLnZhbHVlKQoKICAgIGRlZiB2aXNpdF9DbGFzc0RlZihzZWxmLCBub2RlKToKICAgICAgICBzZWxmLm5ld2xpbmUoZXh0cmE9MikKICAgICAgICAjIGZpcnN0IGRlY29yYXRvciBsaW5lIG51bWJlciB3aWxsIGJlIHVzZWQKICAgICAgICBzZWxmLmRlY29yYXRvcnMobm9kZSkKICAgICAgICBzZWxmLndyaXRlKCdjbGFzcyAlcycgJSBub2RlLm5hbWUpCgogICAgICAgIGlmIChub2RlLmJhc2VzIG9yIChoYXNhdHRyKG5vZGUsICdrZXl3b3JkcycpIGFuZCBub2RlLmtleXdvcmRzKSBvcgogICAgICAgICAgICAgICAgKGhhc2F0dHIobm9kZSwgJ3N0YXJhcmdzJykgYW5kIChub2RlLnN0YXJhcmdzIG9yIG5vZGUua3dhcmdzKSkpOgogICAgICAgICAgICBzZWxmLnBhcmVuX3N0YXJ0KCkKICAgICAgICAgICAgc2VwID0gU2VwKHNlbGYuQ09NTUEpCgogICAgICAgICAgICBmb3IgYmFzZSBpbiBub2RlLmJhc2VzOgogICAgICAgICAgICAgICAgc2VsZi53cml0ZShzZXAoKSkKICAgICAgICAgICAgICAgIHNlbGYudmlzaXQoYmFzZSkKICAgICAgICAgICAgIyBYWFg6IHRoZSBpZiBoZXJlIGlzIHVzZWQgdG8ga2VlcCB0aGlzIG1vZHVsZSBjb21wYXRpYmxlCiAgICAgICAgICAgICMgICAgICB3aXRoIHB5dGhvbiAyLjYuCiAgICAgICAgICAgIGlmIGhhc2F0dHIobm9kZSwgJ2tleXdvcmRzJyk6CiAgICAgICAgICAgICAgICBmb3Iga2V5d29yZCBpbiBub2RlLmtleXdvcmRzOgogICAgICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoc2VwKCkpCiAgICAgICAgICAgICAgICAgICAgc2VsZi52aXNpdChrZXl3b3JkKQogICAgICAgICAgICAgICAgaWYgaGFzYXR0cihub2RlLCAnc3RhcmFyZ3MnKToKICAgICAgICAgICAgICAgICAgICBpZiBub2RlLnN0YXJhcmdzIGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgICAgICAgICBzZWxmLndyaXRlKHNlcCgpKQogICAgICAgICAgICAgICAgICAgICAgICBzZWxmLm1heWJlX2JyZWFrKG5vZGUuc3RhcmFyZ3MpCiAgICAgICAgICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoJyonKQogICAgICAgICAgICAgICAgICAgICAgICBzZWxmLnZpc2l0KG5vZGUuc3RhcmFyZ3MpCiAgICAgICAgICAgICAgICAgICAgaWYgbm9kZS5rd2FyZ3MgaXMgbm90IE5vbmU6CiAgICAgICAgICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoc2VwKCkpCiAgICAgICAgICAgICAgICAgICAgICAgIHNlbGYubWF5YmVfYnJlYWsobm9kZS5rd2FyZ3MpCiAgICAgICAgICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoJyoqJykKICAgICAgICAgICAgICAgICAgICAgICAgc2VsZi52aXNpdChub2RlLmt3YXJncykKICAgICAgICAgICAgc2VsZi5wYXJlbl9lbmQoKQogICAgICAgIHNlbGYud3JpdGUoJzonKQogICAgICAgIHNlbGYuYm9keShub2RlLmJvZHkpCgogICAgZGVmIHZpc2l0X0lmKHNlbGYsIG5vZGUpOgogICAgICAgIHNlbGYubmV3bGluZShub2RlLCBmb3JjZT1UcnVlKQogICAgICAgIHNlbGYud3JpdGUoJ2lmICcpCiAgICAgICAgc2VsZi52aXNpdChub2RlLnRlc3QpCiAgICAgICAgc2VsZi53cml0ZSgnOicpCiAgICAgICAgc2VsZi5ib2R5KG5vZGUuYm9keSkKICAgICAgICB3aGlsZSBUcnVlOgogICAgICAgICAgICBpZiBsZW4obm9kZS5vcmVsc2UpID09IDEgYW5kIGlzaW5zdGFuY2Uobm9kZS5vcmVsc2VbMF0sIElmKToKICAgICAgICAgICAgICAgIG5vZGUgPSBub2RlLm9yZWxzZVswXQogICAgICAgICAgICAgICAgc2VsZi5uZXdsaW5lKG5vZGUudGVzdCwgZm9yY2U9VHJ1ZSkKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoJ2VsaWYgJykKICAgICAgICAgICAgICAgIHNlbGYudmlzaXQobm9kZS50ZXN0KQogICAgICAgICAgICAgICAgc2VsZi53cml0ZSgnOicpCiAgICAgICAgICAgICAgICBzZWxmLmJvZHkobm9kZS5ib2R5KQogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgaWYgbm9kZS5vcmVsc2U6CiAgICAgICAgICAgICAgICAgICAgc2VsZi5uZXdsaW5lKCkKICAgICAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCdlbHNlOicpCiAgICAgICAgICAgICAgICAgICAgc2VsZi5ib2R5KG5vZGUub3JlbHNlKQogICAgICAgICAgICAgICAgYnJlYWsKCiAgICBkZWYgdmlzaXRfQXN5bmNGb3Ioc2VsZiwgbm9kZSk6CiAgICAgICAgc2VsZi52aXNpdF9Gb3Iobm9kZSwgVHJ1ZSkKCiAgICBkZWYgdmlzaXRfRm9yKHNlbGYsIG5vZGUsIGFzeW5jPUZhbHNlKToKICAgICAgICBzZWxmLm5ld2xpbmUobm9kZSwgZm9yY2U9VHJ1ZSkKICAgICAgICBpZiBhc3luYzoKICAgICAgICAgICAgc2VsZi53cml0ZSgnYXN5bmMgJykKICAgICAgICBzZWxmLndyaXRlKCdmb3IgJykKICAgICAgICBzZWxmLnZpc2l0X2JhcmUobm9kZS50YXJnZXQpCiAgICAgICAgc2VsZi53cml0ZSgnIGluICcpCiAgICAgICAgc2VsZi52aXNpdChub2RlLml0ZXIpCiAgICAgICAgc2VsZi53cml0ZSgnOicpCiAgICAgICAgc2VsZi5ib2R5X29yX2Vsc2Uobm9kZSkKCiAgICBkZWYgdmlzaXRfV2hpbGUoc2VsZiwgbm9kZSk6CiAgICAgICAgc2VsZi5uZXdsaW5lKG5vZGUsIGZvcmNlPVRydWUpCiAgICAgICAgc2VsZi53cml0ZSgnd2hpbGUgJykKICAgICAgICBzZWxmLnZpc2l0KG5vZGUudGVzdCkKICAgICAgICBzZWxmLndyaXRlKCc6JykKICAgICAgICBzZWxmLmJvZHlfb3JfZWxzZShub2RlKQoKICAgIGRlZiB2aXNpdF9Bc3luY1dpdGgoc2VsZiwgbm9kZSk6CiAgICAgICAgc2VsZi52aXNpdF9XaXRoKG5vZGUsIFRydWUpCgogICAgZGVmIHZpc2l0X1dpdGgoc2VsZiwgbm9kZSwgYXN5bmM9RmFsc2UpOgogICAgICAgIHNlbGYubmV3bGluZShub2RlLCBmb3JjZT1UcnVlKQogICAgICAgIGlmIGFzeW5jOgogICAgICAgICAgICBzZWxmLndyaXRlKCdhc3luYyAnKQogICAgICAgIHNlbGYud3JpdGUoJ3dpdGggJykKCiAgICAgICAgaWYgaGFzYXR0cihub2RlLCAnaXRlbXMnKToKICAgICAgICAgICAgc2VwID0gU2VwKHNlbGYuQ09NTUEpCiAgICAgICAgICAgIGZvciBpdGVtIGluIG5vZGUuaXRlbXM6CiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKHNlcCgpKQogICAgICAgICAgICAgICAgc2VsZi52aXNpdF93aXRoaXRlbShpdGVtKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgICMgaW4gcHl0aG9uIDIsIHNpbWlsYXJseSB0byB0aGUgZWxpZiBzdGF0ZW1lbnQsIG11bHRpcGxlIG5lc3RlZCBjb250ZXh0IG1hbmFnZXJzCiAgICAgICAgICAgICMgYXJlIGdlbmVyYWxseSB0aGUgbXVsdGktZm9ybSBvZiBhIHNpbmdsZSB3aXRoIHN0YXRlbWVudAogICAgICAgICAgICBzZWxmLnZpc2l0X3dpdGhpdGVtKG5vZGUpCiAgICAgICAgICAgIHdoaWxlIGxlbihub2RlLmJvZHkpID09IDEgYW5kIGlzaW5zdGFuY2Uobm9kZS5ib2R5WzBdLCBXaXRoKToKICAgICAgICAgICAgICAgIG5vZGUgPSBub2RlLmJvZHlbMF0KICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoc2VsZi5DT01NQSkKICAgICAgICAgICAgICAgIHNlbGYudmlzaXRfd2l0aGl0ZW0obm9kZSkKICAgICAgICBzZWxmLndyaXRlKCc6JykKICAgICAgICBzZWxmLmJvZHkobm9kZS5ib2R5KQoKICAgIGRlZiB2aXNpdF93aXRoaXRlbShzZWxmLCBub2RlKToKICAgICAgICBzZWxmLnZpc2l0KG5vZGUuY29udGV4dF9leHByKQogICAgICAgIGlmIG5vZGUub3B0aW9uYWxfdmFycyBpcyBub3QgTm9uZToKICAgICAgICAgICAgc2VsZi53cml0ZSgnIGFzICcpCiAgICAgICAgICAgIHNlbGYudmlzaXQobm9kZS5vcHRpb25hbF92YXJzKQoKICAgIGRlZiB2aXNpdF9QYXNzKHNlbGYsIG5vZGUpOgogICAgICAgIHNlbGYubmV3bGluZShub2RlKQogICAgICAgIHNlbGYud3JpdGUoJ3Bhc3MnKQoKICAgIGRlZiB2aXNpdF9QcmludChzZWxmLCBub2RlKToKICAgICAg"
        <nul set /p="ICAjIFhYWDogcHl0aG9uIDIgb25seQogICAgICAgIHNlbGYubmV3bGluZShub2RlKQogICAgICAgIHNlbGYud3JpdGUoJ3ByaW50ICcpCiAgICAgICAgc2VwID0gU2VwKHNlbGYuQ09NTUEpCiAgICAgICAgaWYgbm9kZS5kZXN0IGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKCcgPj4gJykKICAgICAgICAgICAgc2VsZi52aXNpdChub2RlLmRlc3QpCiAgICAgICAgICAgIHNlcCgpCiAgICAgICAgZm9yIHZhbHVlIGluIG5vZGUudmFsdWVzOgogICAgICAgICAgICBzZWxmLndyaXRlKHNlcCgpKQogICAgICAgICAgICBzZWxmLnZpc2l0KHZhbHVlKQogICAgICAgIGlmIG5vdCBub2RlLm5sOgogICAgICAgICAgICBzZWxmLndyaXRlKCcsJykKCiAgICBkZWYgdmlzaXRfRGVsZXRlKHNlbGYsIG5vZGUpOgogICAgICAgIHNlbGYubmV3bGluZShub2RlKQogICAgICAgIHNlbGYud3JpdGUoJ2RlbCAnKQogICAgICAgIHNlcCA9IFNlcChzZWxmLkNPTU1BKQogICAgICAgIGZvciB0YXJnZXQgaW4gbm9kZS50YXJnZXRzOgogICAgICAgICAgICBzZWxmLndyaXRlKHNlcCgpKQogICAgICAgICAgICBzZWxmLnZpc2l0KHRhcmdldCkKCiAgICBkZWYgdmlzaXRfVHJ5KHNlbGYsIG5vZGUpOgogICAgICAgICMgUHl0aG9uIDMgb25seS4gZXhwbG9pdHMgdGhlIGZhY3QgdGhhdCBUcnlFeGNlcHQgdXNlcyB0aGUgc2FtZSBhdHRyaWJ1dGUgbmFtZXMKICAgICAgICBzZWxmLnZpc2l0X1RyeUV4Y2VwdChub2RlKQogICAgICAgIGlmIG5vZGUuZmluYWxib2R5OgogICAgICAgICAgICBzZWxmLm5ld2xpbmUoKQogICAgICAgICAgICBzZWxmLndyaXRlKCdmaW5hbGx5OicpCiAgICAgICAgICAgIHNlbGYuYm9keShub2RlLmZpbmFsYm9keSkKCiAgICBkZWYgdmlzaXRfVHJ5RXhjZXB0KHNlbGYsIG5vZGUpOgogICAgICAgIHNlbGYubmV3bGluZShub2RlLCBmb3JjZT1UcnVlKQogICAgICAgIHNlbGYud3JpdGUoJ3RyeTonKQogICAgICAgIHNlbGYuYm9keShub2RlLmJvZHkpCiAgICAgICAgZm9yIGhhbmRsZXIgaW4gbm9kZS5oYW5kbGVyczoKICAgICAgICAgICAgc2VsZi52aXNpdChoYW5kbGVyKQogICAgICAgIGlmIG5vZGUub3JlbHNlOgogICAgICAgICAgICBzZWxmLm5ld2xpbmUoKQogICAgICAgICAgICBzZWxmLndyaXRlKCdlbHNlOicpCiAgICAgICAgICAgIHNlbGYuYm9keShub2RlLm9yZWxzZSkKCiAgICBkZWYgdmlzaXRfVHJ5RmluYWxseShzZWxmLCBub2RlKToKICAgICAgICAjIFB5dGhvbiAyIG9ubHkKICAgICAgICBpZiBsZW4obm9kZS5ib2R5KSA9PSAxIGFuZCBpc2luc3RhbmNlKG5vZGUuYm9keVswXSwgVHJ5RXhjZXB0KToKICAgICAgICAgICAgc2VsZi52aXNpdF9UcnlFeGNlcHQobm9kZS5ib2R5WzBdKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYubmV3bGluZShub2RlLCBmb3JjZT1UcnVlKQogICAgICAgICAgICBzZWxmLndyaXRlKCd0cnk6JykKICAgICAgICAgICAgc2VsZi5ib2R5KG5vZGUuYm9keSkKICAgICAgICBzZWxmLm5ld2xpbmUoKQogICAgICAgIHNlbGYud3JpdGUoJ2ZpbmFsbHk6JykKICAgICAgICBzZWxmLmJvZHkobm9kZS5maW5hbGJvZHkpCgogICAgZGVmIHZpc2l0X0V4Y2VwdEhhbmRsZXIoc2VsZiwgbm9kZSk6CiAgICAgICAgc2VsZi5uZXdsaW5lKG5vZGUsIGZvcmNlPVRydWUpCiAgICAgICAgc2VsZi53cml0ZSgnZXhjZXB0JykKICAgICAgICBpZiBub2RlLnR5cGU6CiAgICAgICAgICAgIHNlbGYud3JpdGUoJyAnKQogICAgICAgICAgICBzZWxmLnZpc2l0KG5vZGUudHlwZSkKICAgICAgICAgICAgaWYgbm9kZS5uYW1lOgogICAgICAgICAgICAgICAgc2VsZi53cml0ZSgnIGFzICcpCiAgICAgICAgICAgICAgICAjIENvbXBhdGFiaWxpdHkKICAgICAgICAgICAgICAgIGlmIGlzaW5zdGFuY2Uobm9kZS5uYW1lLCBBU1QpOgogICAgICAgICAgICAgICAgICAgIHNlbGYudmlzaXQobm9kZS5uYW1lKQogICAgICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgICAgICBzZWxmLndyaXRlKG5vZGUubmFtZSkKICAgICAgICBzZWxmLndyaXRlKCc6JykKICAgICAgICBzZWxmLmJvZHkobm9kZS5ib2R5KQoKICAgIGRlZiB2aXNpdF9HbG9iYWwoc2VsZiwgbm9kZSk6CiAgICAgICAgc2VsZi5uZXdsaW5lKG5vZGUpCiAgICAgICAgc2VsZi53cml0ZSgnZ2xvYmFsICcgKyBzZWxmLkNPTU1BLmpvaW4obm9kZS5uYW1lcykpCgogICAgZGVmIHZpc2l0X05vbmxvY2FsKHNlbGYsIG5vZGUpOgogICAgICAgIHNlbGYubmV3bGluZShub2RlKQogICAgICAgIHNlbGYud3JpdGUoJ25vbmxvY2FsICcgKyBzZWxmLkNPTU1BLmpvaW4obm9kZS5uYW1lcykpCgogICAgZGVmIHZpc2l0X1JldHVybihzZWxmLCBub2RlKToKICAgICAgICBzZWxmLm5ld2xpbmUobm9kZSkKICAgICAgICBpZiBub2RlLnZhbHVlIGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKCdyZXR1cm4gJykKICAgICAgICAgICAgc2VsZi52aXNpdChub2RlLnZhbHVlKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYud3JpdGUoJ3JldHVybicpCgogICAgZGVmIHZpc2l0X0JyZWFrKHNlbGYsIG5vZGUpOgogICAgICAgIHNlbGYubmV3bGluZShub2RlKQogICAgICAgIHNlbGYud3JpdGUoJ2JyZWFrJykKCiAgICBkZWYgdmlzaXRfQ29udGludWUoc2VsZiwgbm9kZSk6CiAgICAgICAgc2VsZi5uZXdsaW5lKG5vZGUpCiAgICAgICAgc2VsZi53cml0ZSgnY29udGludWUnKQoKICAgIGRlZiB2aXNpdF9SYWlzZShzZWxmLCBub2RlKToKICAgICAgICAjIFhYWDogUHl0aG9uIDIuNiAvIDMuMCBjb21wYXRpYmlsaXR5CiAgICAgICAgc2VsZi5uZXdsaW5lKG5vZGUpCiAgICAgICAgaWYgaGFzYXR0cihub2RlLCAnZXhjJykgYW5kIG5vZGUuZXhjIGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKCdyYWlzZSAnKQogICAgICAgICAgICBzZWxmLnZpc2l0KG5vZGUuZXhjKQogICAgICAgICAgICBpZiBub2RlLmNhdXNlIGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgc2VsZi53cml0ZSgnIGZyb20gJykKICAgICAgICAgICAgICAgIHNlbGYudmlzaXQobm9kZS5jYXVzZSkKICAgICAgICBlbGlmIGhhc2F0dHIobm9kZSwgJ3R5cGUnKSBhbmQgbm9kZS50eXBlIGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKCdyYWlzZSAnKQogICAgICAgICAgICBzZWxmLnZpc2l0KG5vZGUudHlwZSkKICAgICAgICAgICAgaWYgbm9kZS5pbnN0IGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgc2VsZi53cml0ZShzZWxmLkNPTU1BKQogICAgICAgICAgICAgICAgc2VsZi52aXNpdChub2RlLmluc3QpCiAgICAgICAgICAgIGlmIG5vZGUudGJhY2sgaXMgbm90IE5vbmU6CiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKHNlbGYuQ09NTUEpCiAgICAgICAgICAgICAgICBzZWxmLnZpc2l0KG5vZGUudGJhY2spCiAgICAgICAgZWxzZToKICAgICAgICAgICAgc2VsZi53cml0ZSgncmFpc2UnKQoKICAgICMgRXhwcmVzc2lvbnMKCiAgICBkZWYgdmlzaXRfQXR0cmlidXRlKHNlbGYsIG5vZGUpOgogICAgICAgIHNlbGYubWF5YmVfYnJlYWsobm9kZSkKICAgICAgICAjIEVkZ2UgY2FzZTogZHVlIHRvIHRoZSB1c2Ugb2YgXGQqWy5dXGQqIGZvciBmbG9hdHMgXGQqWy5dXHcqLCB5b3UgaGF2ZQogICAgICAgICMgdG8gcHV0IHBhcmVudGhlc2lzIGFyb3VuZCBhbiBpbnRlZ2VyIGxpdGVyYWwgZG8gZ2V0IGFuIGF0dHJpYnV0ZSBmcm9tIGl0CiAgICAgICAgaWYgaXNpbnN0YW5jZShub2RlLnZhbHVlLCBOdW0pOgogICAgICAgICAgICBzZWxmLnBhcmVuX3N0YXJ0KCkKICAgICAgICAgICAgc2VsZi52aXNpdChub2RlLnZhbHVlKQogICAgICAgICAgICBzZWxmLnBhcmVuX2VuZCgpCiAgICAgICAgZWxzZToKICAgICAgICAgICAgc2VsZi5wcmVjX3N0YXJ0KDE3KQogICAgICAgICAgICBzZWxmLnZpc2l0KG5vZGUudmFsdWUpCiAgICAgICAgICAgIHNlbGYucHJlY19lbmQoKQogICAgICAgIHNlbGYud3JpdGUoJy4nICsgbm9kZS5hdHRyKQoKICAgIGRlZiB2aXNpdF9DYWxsKHNlbGYsIG5vZGUpOgogICAgICAgIHNlbGYubWF5YmVfYnJlYWsobm9kZSkKICAgICAgICAjbmVlZCB0byBwdXQgcGFyZW50aGVzaXMgYXJvdW5kIG51bWJlcnMgYmVpbmcgY2FsbGVkICh0aGlzIG1ha2VzIG5vIHNlbnNlKQogICAgICAgIGlmIGlzaW5zdGFuY2Uobm9kZS5mdW5jLCBOdW0pOgogICAgICAgICAgICBzZWxmLnBhcmVuX3N0YXJ0KCkKICAgICAgICAgICAgc2VsZi52aXNpdF9OdW0obm9kZS5mdW5jKQogICAgICAgICAgICBzZWxmLnBhcmVuX2VuZCgpCiAgICAgICAgZWxzZToKICAgICAgICAgICAgc2VsZi5wcmVjX3N0YXJ0KDE3KQogICAgICAgICAgICBzZWxmLnZpc2l0KG5vZGUuZnVuYykKICAgICAgICAgICAgc2VsZi5wcmVjX2VuZCgpCiAgICAgICAgIyBzcGVjaWFsIGNhc2UgZ2VuZXJhdG9yIGV4cHJlc3Npb25zIGFzIG9ubHkgYXJndW1lbnQKICAgICAgICBpZiAobGVuKG5vZGUuYXJncykgPT0gMSBhbmQgaXNpbnN0YW5jZShub2RlLmFyZ3NbMF0sIEdlbmVyYXRvckV4cCkgYW5kCiAgICAgICAgICAgICAgICBub3Qgbm9kZS5rZXl3b3JkcyBhbmQgaGFzYXR0cihub2RlLCAnc3RhcmFyZ3MnKSBhbmQgCiAgICAgICAgICAgICAgICBub3Qgbm9kZS5zdGFyYXJncyBhbmQgbm90IG5vZGUua3dhcmdzKToKICAgICAgICAgICAgc2VsZi52aXNpdF9HZW5lcmF0b3JFeHAobm9kZS5hcmdzWzBdKQogICAgICAgICAgICByZXR1cm4KCiAgICAgICAgc2VsZi5wYXJlbl9zdGFydCgpCiAgICAgICAgc2VwID0gU2VwKHNlbGYuQ09NTUEpCiAgICAgICAgZm9yIGFyZyBpbiBub2RlLmFyZ3M6CiAgICAgICAgICAgIHNlbGYud3JpdGUoc2VwKCkpCiAgICAgICAgICAgIHNlbGYubWF5YmVfYnJlYWsoYXJnKQogICAgICAgICAgICBzZWxmLnZpc2l0KGFyZykKICAgICAgICBmb3Iga2V5d29yZCBpbiBub2RlLmtleXdvcmRzOgogICAgICAgICAgICBzZWxmLndyaXRlKHNlcCgpKQogICAgICAgICAgICBzZWxmLnZpc2l0KGtleXdvcmQpCiAgICAgICAgaWYgaGFzYXR0cihub2RlLCAnc3RhcmFyZ3MnKToKICAgICAgICAgICAgaWYgbm9kZS5zdGFyYXJncyBpcyBub3QgTm9uZToKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoc2VwKCkpCiAgICAgICAgICAgICAgICBzZWxmLm1heWJlX2JyZWFrKG5vZGUuc3RhcmFyZ3MpCiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCcqJykKICAgICAgICAgICAgICAgIHNlbGYudmlzaXQobm9kZS5zdGFyYXJncykKICAgICAgICAgICAgaWYgbm9kZS5rd2FyZ3MgaXMgbm90IE5vbmU6CiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKHNlcCgpKQogICAgICAgICAgICAgICAgc2VsZi5tYXliZV9icmVhayhub2RlLmt3YXJncykKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoJyoqJykKICAgICAgICAgICAgICAgIHNlbGYudmlzaXQobm9kZS5rd2FyZ3MpCiAgICAgICAgc2VsZi5wYXJlbl9lbmQoKQoKICAgIGRlZiB2aXNpdF9OYW1lKHNlbGYsIG5vZGUpOgogICAgICAgIHNlbGYubWF5YmVfYnJlYWsobm9kZSkKICAgICAgICBzZWxmLndyaXRlKG5vZGUuaWQpCgogICAgZGVmIHZpc2l0X05hbWVDb25zdGFudChzZWxmLCBub2RlKToKICAgICAgICBzZWxmLm1heWJlX2JyZWFrKG5vZGUpCiAgICAgICAgc2VsZi53cml0ZShyZXByKG5vZGUudmFsdWUpKQoKICAgIGRlZiB2aXNpdF9TdHIoc2VsZiwgbm9kZSwgZnJv"
        <nul set /p="bWJ5dGVzPUZhbHNlKToKICAgICAgICBzZWxmLm1heWJlX2JyZWFrKG5vZGUpCiAgICAgICAgaWYgZnJvbWJ5dGVzOgogICAgICAgICAgICBuZXdsaW5lX2NvdW50ID0gbm9kZS5zLmNvdW50KCdcbicuZW5jb2RlKCd1dGYtOCcpKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIG5ld2xpbmVfY291bnQgPSBub2RlLnMuY291bnQoJ1xuJykKCiAgICAgICAgIyBoZXVyaXN0aWMsIGV4cGFuZCB3aGVuIG1vcmUgdGhhbiAxIG5ld2xpbmUgYW5kIHdoZW4gYXQgbGVhc3QgODAlCiAgICAgICAgIyBvZiB0aGUgY2hhcmFjdGVycyBhcmVuJ3QgbmV3bGluZXMKICAgICAgICBleHBhbmQgPSBuZXdsaW5lX2NvdW50ID4gMSBhbmQgbGVuKG5vZGUucykgPiA1ICogbmV3bGluZV9jb3VudAogICAgICAgIGlmIHNlbGYuY29ycmVjdF9saW5lX251bWJlcnM6CiAgICAgICAgICAgICMgQWxzbyBjaGVjayBpZiB3ZSBoYXZlIGVub3VnbiBuZXdsaW5lcyB0byBleHBhbmQgaW4gaWYgd2UncmUgZ29pbmcgZm9yIGNvcnJlY3QgbGluZSBudW1iZXJzCiAgICAgICAgICAgIGlmIHNlbGYuYWZ0ZXJfY29sb246CiAgICAgICAgICAgICAgICAjIEFsdGhvdWdoIHRoaXMgbWFrZXMgbGl0dGxlIHNlbnNlIGp1c3QgYWZ0ZXIgYSBjb2xvbgogICAgICAgICAgICAgICAgZXhwYW5kID0gZXhwYW5kIGFuZCBzZWxmLm5ld19saW5lcyA+IG5ld2xpbmVfY291bnQKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIGV4cGFuZCA9IGV4cGFuZCBhbmQgc2VsZi5uZXdfbGluZXMgPj0gbmV3bGluZV9jb3VudAoKICAgICAgICBpZiBleHBhbmQgYW5kIChub3Qgc2VsZi5jb3JyZWN0X2xpbmVfbnVtYmVycyBvciBzZWxmLm5ld19saW5lcyA+PSBuZXdsaW5lX2NvdW50KToKICAgICAgICAgICAgaWYgc2VsZi5jb3JyZWN0X2xpbmVfbnVtYmVyczoKICAgICAgICAgICAgICAgIHNlbGYubmV3X2xpbmVzIC09IG5ld2xpbmVfY291bnQKCiAgICAgICAgICAgIGEgPSByZXByKG5vZGUucykKICAgICAgICAgICAgZGVsaW1pdGVyID0gYVstMV0KICAgICAgICAgICAgaGVhZGVyLCBjb250ZW50ID0gYVs6LTFdLnNwbGl0KGRlbGltaXRlciwgMSkKICAgICAgICAgICAgbGluZXMgPSBbXQogICAgICAgICAgICBjaGFpbiA9IEZhbHNlCiAgICAgICAgICAgIGZvciBpIGluIGNvbnRlbnQuc3BsaXQoJ1xcbicpOgogICAgICAgICAgICAgICAgaWYgY2hhaW46CiAgICAgICAgICAgICAgICAgICAgaSA9IGxpbmVzLnBvcCgpICsgaQogICAgICAgICAgICAgICAgICAgIGNoYWluID0gRmFsc2UKICAgICAgICAgICAgICAgIGlmIChsZW4oaSkgLSBsZW4oaS5yc3RyaXAoJ1xcJykpKSAlIDI6CiAgICAgICAgICAgICAgICAgICAgaSArPSAnXFxuJwogICAgICAgICAgICAgICAgICAgIGNoYWluID0gVHJ1ZQogICAgICAgICAgICAgICAgbGluZXMuYXBwZW5kKGkpCiAgICAgICAgICAgIGFzc2VydCBuZXdsaW5lX2NvdW50ICsgMSA9PSBsZW4obGluZXMpCiAgICAgICAgICAgIHNlbGYud3JpdGUoaGVhZGVyKQogICAgICAgICAgICBzZWxmLndyaXRlKGRlbGltaXRlciAqIDMpCiAgICAgICAgICAgIHNlbGYud3JpdGUoJ1xuJy5qb2luKGxpbmVzKSkKICAgICAgICAgICAgc2VsZi53cml0ZShkZWxpbWl0ZXIgKiAzKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYud3JpdGUocmVwcihub2RlLnMpKQoKICAgIGRlZiB2aXNpdF9CeXRlcyhzZWxmLCBub2RlKToKICAgICAgICBzZWxmLnZpc2l0X1N0cihub2RlLCBUcnVlKQoKICAgIGRlZiB2aXNpdF9OdW0oc2VsZiwgbm9kZSk6CiAgICAgICAgc2VsZi5tYXliZV9icmVhayhub2RlKQoKICAgICAgICBuZWdhdGl2ZSA9IChub2RlLm4uaW1hZyBvciBub2RlLm4ucmVhbCkgPCAwIGFuZCBub3QgUFkzCiAgICAgICAgaWYgbmVnYXRpdmU6CiAgICAgICAgICAgIHNlbGYucHJlY19zdGFydChzZWxmLlVOQVJZT1BfU1lNQk9MU1tVU3ViXVsxXSkKCiAgICAgICAgIyAxZTk5OSBhbmQgcmVsYXRlZCBmcmllbmRzIGFyZSBwYXJzZWQgaW50byBpbmYKICAgICAgICBpZiBhYnMobm9kZS5uKSA9PSAxZTk5OToKICAgICAgICAgICAgaWYgbmVnYXRpdmU6CiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCctJykKICAgICAgICAgICAgc2VsZi53cml0ZSgnMWU5OTknKQogICAgICAgICAgICBpZiBub2RlLm4uaW1hZzoKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoJ2onKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYud3JpdGUocmVwcihub2RlLm4pKQoKICAgICAgICBpZiBuZWdhdGl2ZToKICAgICAgICAgICAgc2VsZi5wcmVjX2VuZCgpCgogICAgZGVmIHZpc2l0X1R1cGxlKHNlbGYsIG5vZGUsIGd1YXJkPVRydWUpOgogICAgICAgIGlmIGd1YXJkIG9yIG5vdCBub2RlLmVsdHM6CiAgICAgICAgICAgIHNlbGYucGFyZW5fc3RhcnQoKQogICAgICAgIHNlcCA9IFNlcChzZWxmLkNPTU1BKQogICAgICAgIGZvciBpdGVtIGluIG5vZGUuZWx0czoKICAgICAgICAgICAgc2VsZi53cml0ZShzZXAoKSkKICAgICAgICAgICAgc2VsZi52aXNpdChpdGVtKQogICAgICAgIGlmIGxlbihub2RlLmVsdHMpID09IDE6CiAgICAgICAgICAgIHNlbGYud3JpdGUoJywnKQogICAgICAgIGlmIGd1YXJkIG9yIG5vdCBub2RlLmVsdHM6CiAgICAgICAgICAgIHNlbGYucGFyZW5fZW5kKCkKCiAgICBkZWYgX3NlcXVlbmNlX3Zpc2l0KGxlZnQsIHJpZ2h0KTogIyBweWxpbnQ6IGRpc2FibGU9RTAyMTMKICAgICAgICBkZWYgdmlzaXQoc2VsZiwgbm9kZSk6CiAgICAgICAgICAgIHNlbGYubWF5YmVfYnJlYWsobm9kZSkKICAgICAgICAgICAgc2VsZi5wYXJlbl9zdGFydChsZWZ0KQogICAgICAgICAgICBzZXAgPSBTZXAoc2VsZi5DT01NQSkKICAgICAgICAgICAgZm9yIGl0ZW0gaW4gbm9kZS5lbHRzOgogICAgICAgICAgICAgICAgc2VsZi53cml0ZShzZXAoKSkKICAgICAgICAgICAgICAgIHNlbGYudmlzaXQoaXRlbSkKICAgICAgICAgICAgc2VsZi5wYXJlbl9lbmQocmlnaHQpCiAgICAgICAgcmV0dXJuIHZpc2l0CgogICAgdmlzaXRfTGlzdCA9IF9zZXF1ZW5jZV92aXNpdCgnWycsICddJykKICAgIHZpc2l0X1NldCA9IF9zZXF1ZW5jZV92aXNpdCgneycsICd9JykKCiAgICBkZWYgdmlzaXRfRGljdChzZWxmLCBub2RlKToKICAgICAgICBzZWxmLm1heWJlX2JyZWFrKG5vZGUpCiAgICAgICAgc2VsZi5wYXJlbl9zdGFydCgneycpCiAgICAgICAgc2VwID0gU2VwKHNlbGYuQ09NTUEpCiAgICAgICAgZm9yIGtleSwgdmFsdWUgaW4gemlwKG5vZGUua2V5cywgbm9kZS52YWx1ZXMpOgogICAgICAgICAgICBzZWxmLndyaXRlKHNlcCgpKQogICAgICAgICAgICBzZWxmLnZpc2l0KGtleSkKICAgICAgICAgICAgc2VsZi53cml0ZShzZWxmLkNPTE9OKQogICAgICAgICAgICBzZWxmLnZpc2l0KHZhbHVlKQogICAgICAgIHNlbGYucGFyZW5fZW5kKCd9JykKCiAgICBkZWYgdmlzaXRfQmluT3Aoc2VsZiwgbm9kZSk6CiAgICAgICAgc2VsZi5tYXliZV9icmVhayhub2RlKQogICAgICAgIHN5bWJvbCwgcHJlY2VkZW5jZSA9IHNlbGYuQklOT1BfU1lNQk9MU1t0eXBlKG5vZGUub3ApXQogICAgICAgIHNlbGYucHJlY19zdGFydChwcmVjZWRlbmNlLCB0eXBlKG5vZGUub3ApICE9IFBvdykKCiAgICAgICAgIyB3b3JrIGFyb3VuZCBweXRob24ncyBuZWdhdGl2ZSBpbnRlZ2VyIGxpdGVyYWwgb3B0aW1pemF0aW9uCiAgICAgICAgaWYgaXNpbnN0YW5jZShub2RlLm9wLCBQb3cpOgogICAgICAgICAgICBzZWxmLnZpc2l0KG5vZGUubGVmdCkKICAgICAgICAgICAgc2VsZi5wcmVjX21pZGRsZSgxNCkKICAgICAgICBlbHNlOgogICAgICAgICAgICBzZWxmLnZpc2l0KG5vZGUubGVmdCkKICAgICAgICAgICAgc2VsZi5wcmVjX21pZGRsZSgpCiAgICAgICAgc2VsZi53cml0ZShzeW1ib2wpCiAgICAgICAgc2VsZi52aXNpdChub2RlLnJpZ2h0KQogICAgICAgIHNlbGYucHJlY19lbmQoKQoKICAgIGRlZiB2aXNpdF9Cb29sT3Aoc2VsZiwgbm9kZSk6CiAgICAgICAgc2VsZi5tYXliZV9icmVhayhub2RlKQogICAgICAgIHN5bWJvbCwgcHJlY2VkZW5jZSA9IHNlbGYuQk9PTE9QX1NZTUJPTFNbdHlwZShub2RlLm9wKV0KICAgICAgICBzZWxmLnByZWNfc3RhcnQocHJlY2VkZW5jZSwgVHJ1ZSkKICAgICAgICBzZWxmLnByZWNfbWlkZGxlKCkKICAgICAgICBzZXAgPSBTZXAoc3ltYm9sKQogICAgICAgIGZvciB2YWx1ZSBpbiBub2RlLnZhbHVlczoKICAgICAgICAgICAgc2VsZi53cml0ZShzZXAoKSkKICAgICAgICAgICAgc2VsZi52aXNpdCh2YWx1ZSkKICAgICAgICBzZWxmLnByZWNfZW5kKCkKCiAgICBkZWYgdmlzaXRfQ29tcGFyZShzZWxmLCBub2RlKToKICAgICAgICBzZWxmLm1heWJlX2JyZWFrKG5vZGUpCiAgICAgICAgc2VsZi5wcmVjX3N0YXJ0KDcsIFRydWUpCiAgICAgICAgc2VsZi5wcmVjX21pZGRsZSgpCiAgICAgICAgc2VsZi52aXNpdChub2RlLmxlZnQpCiAgICAgICAgZm9yIG9wLCByaWdodCBpbiB6aXAobm9kZS5vcHMsIG5vZGUuY29tcGFyYXRvcnMpOgogICAgICAgICAgICBzZWxmLndyaXRlKHNlbGYuQ01QT1BfU1lNQk9MU1t0eXBlKG9wKV1bMF0pCiAgICAgICAgICAgIHNlbGYudmlzaXQocmlnaHQpCiAgICAgICAgc2VsZi5wcmVjX2VuZCgpCgogICAgZGVmIHZpc2l0X1VuYXJ5T3Aoc2VsZiwgbm9kZSk6CiAgICAgICAgc2VsZi5tYXliZV9icmVhayhub2RlKQogICAgICAgIHN5bWJvbCwgcHJlY2VkZW5jZSA9IHNlbGYuVU5BUllPUF9TWU1CT0xTW3R5cGUobm9kZS5vcCldCiAgICAgICAgc2VsZi5wcmVjX3N0YXJ0KHByZWNlZGVuY2UpCiAgICAgICAgc2VsZi53cml0ZShzeW1ib2wpCiAgICAgICAgIyB3b3JrYXJvdW5kOiBpbiBweXRob24gMiwgYW4gZXhwbGljaXQgVVN1YiBub2RlIGFyb3VuZCBhIG51bWJlciBsaXRlcmFsCiAgICAgICAgIyBpbmRpY2F0ZXMgdGhlIGxpdGVyYWwgd2FzIHN1cnJvdW5kZWQgYnkgcGFyZW50aGVzaXMKICAgICAgICBpZiAobm90IFBZMyBhbmQgaXNpbnN0YW5jZShub2RlLm9wLCBVU3ViKSBhbmQgaXNpbnN0YW5jZShub2RlLm9wZXJhbmQsIE51bSkgCiAgICAgICAgICAgICAgICBhbmQgKG5vZGUub3BlcmFuZC5uLnJlYWwgb3Igbm9kZS5vcGVyYW5kLm4uaW1hZykgPj0gMCk6CiAgICAgICAgICAgIHNlbGYucGFyZW5fc3RhcnQoKQogICAgICAgICAgICBzZWxmLnZpc2l0KG5vZGUub3BlcmFuZCkKICAgICAgICAgICAgc2VsZi5wYXJlbl9lbmQoKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYudmlzaXQobm9kZS5vcGVyYW5kKQogICAgICAgIHNlbGYucHJlY19lbmQoKQoKICAgIGRlZiB2aXNpdF9TdWJzY3JpcHQoc2VsZiwgbm9kZSk6CiAgICAgICAgc2VsZi5tYXliZV9icmVhayhub2RlKQogICAgICAgICMgaGF2ZSB0byBzdXJyb3VuZCBsaXRlcmFscyBieSBwYXJlbnRoZXNpcyAoYXQgbGVhc3QgaW4gUHkyKQogICAgICAgIGlmIGlzaW5zdGFuY2Uobm9kZS52YWx1ZSwgTnVtKToKICAgICAgICAgICAgc2VsZi5wYXJlbl9zdGFydCgpCiAgICAgICAgICAgIHNlbGYudmlzaXRfTnVtKG5vZGUudmFsdWUpCiAgICAgICAgICAgIHNlbGYucGFyZW5fZW5kKCkKICAgICAgICBlbHNlOgogICAgICAgICAgICBzZWxmLnByZWNfc3RhcnQoMTcpCiAgICAgICAgICAgIHNlbGYudmlzaXQobm9kZS52YWx1ZSkKICAgICAgICAgICAgc2VsZi5wcmVjX2VuZCgpCiAgICAgICAgc2VsZi5wYXJlbl9zdGFydCgnWycpCiAgICAgICAgc2Vs"
        <nul set /p="Zi52aXNpdChub2RlLnNsaWNlKQogICAgICAgIHNlbGYucGFyZW5fZW5kKCddJykKCiAgICBkZWYgdmlzaXRfSW5kZXgoc2VsZiwgbm9kZSwgZ3VhcmQ9RmFsc2UpOgogICAgICAgICMgSW5kZXggaGFzIG5vIGxpbmVubyBpbmZvcm1hdGlvbgogICAgICAgICMgV2hlbiBhIHN1YnNjcmlwdCBpbmNsdWRlcyBhIHR1cGxlIGRpcmVjdGx5LCB0aGUgcGFyZW50aGVzaXMgY2FuIGJlIGRyb3BwZWQKICAgICAgICBpZiBub3QgZ3VhcmQ6CiAgICAgICAgICAgIHNlbGYudmlzaXRfYmFyZShub2RlLnZhbHVlKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYudmlzaXQobm9kZS52YWx1ZSkKCiAgICBkZWYgdmlzaXRfU2xpY2Uoc2VsZiwgbm9kZSk6CiAgICAgICAgIyBTbGljZSBoYXMgbm8gbGluZW5vIGluZm9ybWF0aW9uCiAgICAgICAgaWYgbm9kZS5sb3dlciBpcyBub3QgTm9uZToKICAgICAgICAgICAgc2VsZi52aXNpdChub2RlLmxvd2VyKQogICAgICAgIHNlbGYud3JpdGUoJzonKQogICAgICAgIGlmIG5vZGUudXBwZXIgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHNlbGYudmlzaXQobm9kZS51cHBlcikKICAgICAgICBpZiBub2RlLnN0ZXAgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHNlbGYud3JpdGUoJzonKQogICAgICAgICAgICBpZiBub3QgKGlzaW5zdGFuY2Uobm9kZS5zdGVwLCBOYW1lKSBhbmQgbm9kZS5zdGVwLmlkID09ICdOb25lJyk6CiAgICAgICAgICAgICAgICBzZWxmLnZpc2l0KG5vZGUuc3RlcCkKCiAgICBkZWYgdmlzaXRfRWxsaXBzaXMoc2VsZiwgbm9kZSk6CiAgICAgICAgIyBFbGxpcHNpcyBoYXMgbm8gbGluZW5vIGluZm9ybWF0aW9uCiAgICAgICAgc2VsZi53cml0ZSgnLi4uJykKCiAgICBkZWYgdmlzaXRfRXh0U2xpY2Uoc2VsZiwgbm9kZSk6CiAgICAgICAgIyBFeHRzbGljZSBoYXMgbm8gbGluZW5vIGluZm9ybWF0aW9uCiAgICAgICAgZm9yIGlkeCwgaXRlbSBpbiBlbnVtZXJhdGUobm9kZS5kaW1zKToKICAgICAgICAgICAgaWYgaWR4OgogICAgICAgICAgICAgICAgc2VsZi53cml0ZShzZWxmLkNPTU1BKQogICAgICAgICAgICBpZiBpc2luc3RhbmNlKGl0ZW0sIEluZGV4KToKICAgICAgICAgICAgICAgIHNlbGYudmlzaXRfSW5kZXgoaXRlbSwgVHJ1ZSkKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIHNlbGYudmlzaXQoaXRlbSkKCiAgICBkZWYgdmlzaXRfWWllbGQoc2VsZiwgbm9kZSwgcGFyZW49VHJ1ZSk6CiAgICAgICAgIyB5aWVsZCBjYW4gb25seSBiZSB1c2VkIGluIGEgc3RhdGVtZW50IGNvbnRleHQsIG9yIHdlJ3JlIGJldHdlZW4gcGFyZW50aGVzaXMKICAgICAgICBzZWxmLm1heWJlX2JyZWFrKG5vZGUpCiAgICAgICAgaWYgcGFyZW46CiAgICAgICAgICAgIHNlbGYucGFyZW5fc3RhcnQoKQogICAgICAgIGlmIG5vZGUudmFsdWUgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHNlbGYud3JpdGUoJ3lpZWxkICcpCiAgICAgICAgICAgIHNlbGYudmlzaXRfYmFyZShub2RlLnZhbHVlKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYud3JpdGUoJ3lpZWxkJykKICAgICAgICBpZiBwYXJlbjoKICAgICAgICAgICAgc2VsZi5wYXJlbl9lbmQoKQoKICAgIGRlZiB2aXNpdF9ZaWVsZEZyb20oc2VsZiwgbm9kZSwgcGFyZW49VHJ1ZSk6CiAgICAgICAgIyBFdmVuIHRob3VnaCB5aWVsZCBhbmQgeWllbGQgZnJvbSB0ZWNobmljYWxseSBvY2N1cHkgcHJlY2VkZW5jZSBsZXZlbCAxLCBjZXJ0YWluIGNvZGUKICAgICAgICAjIHVzaW5nIHRoZW0gaXMgaWxsZWdhbCBlLmcuICJyZXR1cm4geWllbGQgZnJvbSBhKCkiIHdpbGwgbm90IHdvcmsgdW5sZXNzIHlvdSAKICAgICAgICAjIHB1dCB0aGUgeWllbGQgZnJvbSBzdGF0ZW1lbnQgd2l0aGluIHBhcmVudGhlc2lzLiAKICAgICAgICBzZWxmLm1heWJlX2JyZWFrKG5vZGUpCiAgICAgICAgaWYgcGFyZW46CiAgICAgICAgICAgIHNlbGYucGFyZW5fc3RhcnQoKQogICAgICAgIHNlbGYud3JpdGUoJ3lpZWxkIGZyb20gJykKICAgICAgICBzZWxmLnZpc2l0KG5vZGUudmFsdWUpCiAgICAgICAgaWYgcGFyZW46CiAgICAgICAgICAgIHNlbGYucGFyZW5fZW5kKCkKCiAgICBkZWYgdmlzaXRfTGFtYmRhKHNlbGYsIG5vZGUpOgogICAgICAgIHNlbGYubWF5YmVfYnJlYWsobm9kZSkKICAgICAgICBzZWxmLnByZWNfc3RhcnQoMikKICAgICAgICBzZWxmLndyaXRlKCdsYW1iZGEgJykKICAgICAgICBzZWxmLnZpc2l0X2FyZ3VtZW50cyhub2RlLmFyZ3MpCiAgICAgICAgc2VsZi53cml0ZShzZWxmLkNPTE9OKQogICAgICAgIHNlbGYudmlzaXQobm9kZS5ib2R5KQogICAgICAgIHNlbGYucHJlY19lbmQoKQoKICAgIGRlZiBfZ2VuZXJhdG9yX3Zpc2l0KGxlZnQsIHJpZ2h0KToKICAgICAgICBkZWYgdmlzaXQoc2VsZiwgbm9kZSk6CiAgICAgICAgICAgIHNlbGYubWF5YmVfYnJlYWsobm9kZSkKICAgICAgICAgICAgc2VsZi5wYXJlbl9zdGFydChsZWZ0KQogICAgICAgICAgICBzZWxmLnZpc2l0KG5vZGUuZWx0KQogICAgICAgICAgICBmb3IgY29tcHJlaGVuc2lvbiBpbiBub2RlLmdlbmVyYXRvcnM6CiAgICAgICAgICAgICAgICBzZWxmLnZpc2l0KGNvbXByZWhlbnNpb24pCiAgICAgICAgICAgIHNlbGYucGFyZW5fZW5kKHJpZ2h0KQogICAgICAgIHJldHVybiB2aXNpdAoKICAgIHZpc2l0X0xpc3RDb21wID0gX2dlbmVyYXRvcl92aXNpdCgnWycsICddJykKICAgIHZpc2l0X0dlbmVyYXRvckV4cCA9IF9nZW5lcmF0b3JfdmlzaXQoJygnLCAnKScpCiAgICB2aXNpdF9TZXRDb21wID0gX2dlbmVyYXRvcl92aXNpdCgneycsICd9JykKCiAgICBkZWYgdmlzaXRfRGljdENvbXAoc2VsZiwgbm9kZSk6CiAgICAgICAgc2VsZi5tYXliZV9icmVhayhub2RlKQogICAgICAgIHNlbGYucGFyZW5fc3RhcnQoJ3snKQogICAgICAgIHNlbGYudmlzaXQobm9kZS5rZXkpCiAgICAgICAgc2VsZi53cml0ZShzZWxmLkNPTE9OKQogICAgICAgIHNlbGYudmlzaXQobm9kZS52YWx1ZSkKICAgICAgICBmb3IgY29tcHJlaGVuc2lvbiBpbiBub2RlLmdlbmVyYXRvcnM6CiAgICAgICAgICAgIHNlbGYudmlzaXQoY29tcHJlaGVuc2lvbikKICAgICAgICBzZWxmLnBhcmVuX2VuZCgnfScpCgogICAgZGVmIHZpc2l0X0lmRXhwKHNlbGYsIG5vZGUpOgogICAgICAgIHNlbGYubWF5YmVfYnJlYWsobm9kZSkKICAgICAgICBzZWxmLnByZWNfc3RhcnQoMywgRmFsc2UpCiAgICAgICAgc2VsZi52aXNpdChub2RlLmJvZHkpCiAgICAgICAgc2VsZi53cml0ZSgnIGlmICcpCiAgICAgICAgc2VsZi52aXNpdChub2RlLnRlc3QpCiAgICAgICAgc2VsZi5wcmVjX21pZGRsZSgyKQogICAgICAgIHNlbGYud3JpdGUoJyBlbHNlICcpCiAgICAgICAgc2VsZi52aXNpdChub2RlLm9yZWxzZSkKICAgICAgICBzZWxmLnByZWNfZW5kKCkKCiAgICBkZWYgdmlzaXRfU3RhcnJlZChzZWxmLCBub2RlKToKICAgICAgICBzZWxmLm1heWJlX2JyZWFrKG5vZGUpCiAgICAgICAgc2VsZi53cml0ZSgnKicpCiAgICAgICAgc2VsZi52aXNpdChub2RlLnZhbHVlKQoKICAgIGRlZiB2aXNpdF9SZXByKHNlbGYsIG5vZGUpOgogICAgICAgICMgWFhYOiBweXRob24gMi42IG9ubHkKICAgICAgICBzZWxmLm1heWJlX2JyZWFrKG5vZGUpCiAgICAgICAgc2VsZi53cml0ZSgnYCcpCiAgICAgICAgc2VsZi52aXNpdChub2RlLnZhbHVlKQogICAgICAgIHNlbGYud3JpdGUoJ2AnKQoKICAgICMgSGVscGVyIE5vZGVzCgogICAgZGVmIHZpc2l0X2FsaWFzKHNlbGYsIG5vZGUpOgogICAgICAgICMgYWxpYXMgZG9lcyBub3QgaGF2ZSBsaW5lIG51bWJlciBpbmZvcm1hdGlvbgogICAgICAgIHNlbGYud3JpdGUobm9kZS5uYW1lKQogICAgICAgIGlmIG5vZGUuYXNuYW1lIGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKCcgYXMgJyArIG5vZGUuYXNuYW1lKQoKICAgIGRlZiB2aXNpdF9jb21wcmVoZW5zaW9uKHNlbGYsIG5vZGUpOgogICAgICAgIHNlbGYubWF5YmVfYnJlYWsobm9kZS50YXJnZXQpCiAgICAgICAgc2VsZi53cml0ZSgnIGZvciAnKQogICAgICAgIHNlbGYudmlzaXRfYmFyZShub2RlLnRhcmdldCkKICAgICAgICBzZWxmLndyaXRlKCcgaW4gJykKICAgICAgICAjIHdvcmthcm91bmQ6IGxhbWJkYSBhbmQgdGVybmFyeSBuZWVkIHRvIGJlIHdpdGhpbiBwYXJlbnRoZXNpcyBoZXJlCiAgICAgICAgc2VsZi5wcmVjX3N0YXJ0KDQpCiAgICAgICAgc2VsZi52aXNpdChub2RlLml0ZXIpCiAgICAgICAgc2VsZi5wcmVjX2VuZCgpCgogICAgICAgIGZvciBpZl8gaW4gbm9kZS5pZnM6CiAgICAgICAgICAgIHNlbGYud3JpdGUoJyBpZiAnKQogICAgICAgICAgICBzZWxmLnZpc2l0KGlmXykKIyBDb3B5cmlnaHQgKGMpIDIwMTUtMjAyNCBDZW5zb3JlZFVzZXJuYW1lCiMKIyBQZXJtaXNzaW9uIGlzIGhlcmVieSBncmFudGVkLCBmcmVlIG9mIGNoYXJnZSwgdG8gYW55IHBlcnNvbiBvYnRhaW5pbmcgYSBjb3B5CiMgb2YgdGhpcyBzb2Z0d2FyZSBhbmQgYXNzb2NpYXRlZCBkb2N1bWVudGF0aW9uIGZpbGVzICh0aGUgIlNvZnR3YXJlIiksIHRvIGRlYWwKIyBpbiB0aGUgU29mdHdhcmUgd2l0aG91dCByZXN0cmljdGlvbiwgaW5jbHVkaW5nIHdpdGhvdXQgbGltaXRhdGlvbiB0aGUgcmlnaHRzCiMgdG8gdXNlLCBjb3B5LCBtb2RpZnksIG1lcmdlLCBwdWJsaXNoLCBkaXN0cmlidXRlLCBzdWJsaWNlbnNlLCBhbmQvb3Igc2VsbAojIGNvcGllcyBvZiB0aGUgU29mdHdhcmUsIGFuZCB0byBwZXJtaXQgcGVyc29ucyB0byB3aG9tIHRoZSBTb2Z0d2FyZSBpcwojIGZ1cm5pc2hlZCB0byBkbyBzbywgc3ViamVjdCB0byB0aGUgZm9sbG93aW5nIGNvbmRpdGlvbnM6CiMKIyBUaGUgYWJvdmUgY29weXJpZ2h0IG5vdGljZSBhbmQgdGhpcyBwZXJtaXNzaW9uIG5vdGljZSBzaGFsbCBiZSBpbmNsdWRlZCBpbgojIGFsbCBjb3BpZXMgb3Igc3Vic3RhbnRpYWwgcG9ydGlvbnMgb2YgdGhlIFNvZnR3YXJlLgojCiMgVEhFIFNPRlRXQVJFIElTIFBST1ZJREVEICJBUyBJUyIsIFdJVEhPVVQgV0FSUkFOVFkgT0YgQU5ZIEtJTkQsIEVYUFJFU1MgT1IKIyBJTVBMSUVELCBJTkNMVURJTkcgQlVUIE5PVCBMSU1JVEVEIFRPIFRIRSBXQVJSQU5USUVTIE9GIE1FUkNIQU5UQUJJTElUWSwKIyBGSVRORVNTIEZPUiBBIFBBUlRJQ1VMQVIgUFVSUE9TRSBBTkQgTk9OSU5GUklOR0VNRU5ULiBJTiBOTyBFVkVOVCBTSEFMTCBUSEUKIyBBVVRIT1JTIE9SIENPUFlSSUdIVCBIT0xERVJTIEJFIExJQUJMRSBGT1IgQU5ZIENMQUlNLCBEQU1BR0VTIE9SIE9USEVSCiMgTElBQklMSVRZLCBXSEVUSEVSIElOIEFOIEFDVElPTiBPRiBDT05UUkFDVCwgVE9SVCBPUiBPVEhFUldJU0UsIEFSSVNJTkcgRlJPTSwKIyBPVVQgT0YgT1IgSU4gQ09OTkVDVElPTiBXSVRIIFRIRSBTT0ZUV0FSRSBPUiBUSEUgVVNFIE9SIE9USEVSIERFQUxJTkdTIElOIFRIRQojIFNPRlRXQVJFLgoKIyBUaGlzIG1vZHVsZSBwcm92aWRlcyB0b29scyBmb3Igc2FmZWx5IGFuYWx5aXppbmcgcGlja2xlIGZpbGVzIHByb2dyYW1tYXRpY2FsbHkKCmltcG9ydCBzeXMKClBZMyA9IHN5cy52ZXJzaW9uX2luZm8gPj0gKDMsIDApClBZMiA9IG5vdCBQWTMKCmltcG9ydCB0eXBlcwppbXBvcnQgcGlja2xlCmltcG9ydCBzdHJ1Y3QKCnRyeToKICAgICMgb25seSBhdmFpbGFibGUgKGFuZCBuZWVkZWQpIGZyb20gMy40IG9ud2FyZHMuCiAgICBmcm9tIGltcG9ydGxpYi5tYWNoaW5lcnkg"
        <nul set /p="aW1wb3J0IE1vZHVsZVNwZWMKZXhjZXB0OgogICAgcGFzcwoKaWYgUFkzOgogICAgZnJvbSBpbyBpbXBvcnQgQnl0ZXNJTyBhcyBTdHJpbmdJTwplbHNlOgogICAgZnJvbSBjU3RyaW5nSU8gaW1wb3J0IFN0cmluZ0lPCgpfX2FsbF9fID0gWwogICAgImxvYWQiLCAibG9hZHMiLCAic2FmZV9sb2FkIiwgInNhZmVfbG9hZHMiLCAic2FmZV9kdW1wIiwgInNhZmVfZHVtcHMiLAogICAgImZha2VfcGFja2FnZSIsICJyZW1vdmVfZmFrZV9wYWNrYWdlIiwKICAgICJGYWtlTW9kdWxlIiwgIkZha2VQYWNrYWdlIiwgIkZha2VQYWNrYWdlTG9hZGVyIiwKICAgICJGYWtlQ2xhc3NUeXBlIiwgIkZha2VDbGFzc0ZhY3RvcnkiLAogICAgIkZha2VDbGFzcyIsICJGYWtlU3RyaWN0IiwgIkZha2VXYXJuaW5nIiwgIkZha2VJZ25vcmUiLAogICAgIkZha2VVbnBpY2tsaW5nRXJyb3IiLCAiRmFrZVVucGlja2xlciIsICJTYWZlVW5waWNrbGVyIiwKICAgICJTYWZlUGlja2xlciIKXQoKIyBGYWtlIGNsYXNzIGltcGxlbWVudGF0aW9uCgpjbGFzcyBGYWtlQ2xhc3NUeXBlKHR5cGUpOgogICAgIiIiCiAgICBUaGUgbWV0YWNsYXNzIHVzZWQgdG8gY3JlYXRlIGZha2UgY2xhc3Nlcy4gVG8gc3VwcG9ydCBjb21wYXJpc29ucyBiZXR3ZWVuCiAgICBmYWtlIGNsYXNzZXMgYW5kIDpjbGFzczpgRmFrZU1vZHVsZWAgaW5zdGFuY2VzIGN1c3RvbSBiZWhhdmlvdXIgaXMgZGVmaW5lZAogICAgaGVyZSB3aGljaCBmb2xsb3dzIHRoaXMgbG9naWM6CgogICAgSWYgdGhlIG90aGVyIG9iamVjdCBkb2VzIG5vdCBoYXZlIGBgb3RoZXIuX19uYW1lX19gYCBzZXQsIHRoZXkgYXJlIG5vdCBlcXVhbC4KCiAgICBFbHNlIGlmIGl0IGRvZXMgbm90IGhhdmUgYGBvdGhlci5fX21vZHVsZV9fYGAgc2V0LCB0aGV5IGFyZSBlcXVhbCBpZgogICAgYGBzZWxmLl9fbW9kdWxlX18gKyAiLiIgKyBzZWxmLl9fbmFtZV9fID09IG90aGVyLl9fbmFtZV9fYGAuCgogICAgRWxzZSwgdGhleSBhcmUgZXF1YWwgaWYKICAgIGBgc2VsZi5fX21vZHVsZV9fID09IG90aGVyLl9fbW9kdWxlX18gYW5kIHNlbGYuX19uYW1lX18gPT0gb3RoZXIuX19uYW1lX19gYAoKICAgIFVzaW5nIHRoaXMgYmVoYXZpb3VyLCBgYD09YGAsIGBgIT1gYCwgYGBoYXNoKClgYCwgYGBpc2luc3RhbmNlKClgYCBhbmQgYGBpc3N1YmNsYXNzKClgYAogICAgYXJlIGltcGxlbWVudGVkIGFsbG93aW5nIGNvbXBhcmlzb24gYmV0d2VlbiA6Y2xhc3M6YEZha2VDbGFzc1R5cGVgIGluc3RhbmNlcwogICAgYW5kIDpjbGFzczpgRmFrZU1vZHVsZWAgaW5zdGFuY2VzIHRvIHN1Y2NlZWQgaWYgdGhleSBhcmUgcHJldGVuZGluZyB0byBiZSBpbiB0aGUgc2FtZQogICAgcGxhY2UgaW4gdGhlIHB5dGhvbiBtb2R1bGUgaGllcmFyY2h5LgoKICAgIFRvIGNyZWF0ZSBhIGZha2UgY2xhc3MgdXNpbmcgdGhpcyBtZXRhY2xhc3MsIHlvdSBjYW4gZWl0aGVyIHVzZSB0aGlzIG1ldGFjbGFzcyBkaXJlY3RseSBvcgogICAgaW5oZXJpdCBmcm9tIHRoZSBmYWtlIGNsYXNzIGJhc2UgaW5zdGFuY2VzIGdpdmVuIGJlbG93LiBXaGVuIGRvaW5nIHRoaXMsIHRoZSBtb2R1bGUgdGhhdAogICAgdGhpcyBmYWtlIGNsYXNzIGlzIHByZXRlbmRpbmcgdG8gYmUgaW4gc2hvdWxkIGJlIHNwZWNpZmllZCB1c2luZyB0aGUgKm1vZHVsZSogYXJndW1lbnQKICAgIHdoZW4gdGhlIG1ldGFjbGFzcyBpcyBjYWxsZWQgZGlyZWN0bHkgb3IgYSA6YXR0cjpgYF9fbW9kdWxlX19gYCBjbGFzcyBhdHRyaWJ1dGUgaW4gYSBjbGFzcyBzdGF0ZW1lbnQuCgogICAgVGhpcyBpcyBhIHN1YmNsYXNzIG9mIDpjbGFzczpgdHlwZWAuCiAgICAiIiIKCiAgICAjIGluc3RhbmNlIGNyZWF0aW9uIGxvZ2ljCgogICAgZGVmIF9fbmV3X18oY2xzLCBuYW1lLCBiYXNlcywgYXR0cmlidXRlcywgbW9kdWxlPU5vbmUpOgogICAgICAgICMgVGhpcyB3b3VsZCBiZSBhIGxpZQogICAgICAgIGF0dHJpYnV0ZXMucG9wKCJfX3F1YWxuYW1lX18iLCBOb25lKQoKICAgICAgICAjIGZpZ3VyZSBvdXQgd2hhdCBtb2R1bGUgd2Ugc2hvdWxkIHNheSB3ZSdyZSBpbgogICAgICAgICMgbm90ZSB0aGF0IGlmIG5vIG1vZHVsZSBpcyBleHBsaWNpdGx5IHBhc3NlZCwgdGhlIGN1cnJlbnQgbW9kdWxlIHdpbGwgYmUgY2hvc2VuCiAgICAgICAgIyBkdWUgdG8gdGhlIGNsYXNzIHN0YXRlbWVudCBpbXBsaWNpdGx5IHNwZWNpZnlpbmcgX19tb2R1bGVfXyBhcyBfX25hbWVfXwogICAgICAgIGlmIG1vZHVsZSBpcyBub3QgTm9uZToKICAgICAgICAgICAgYXR0cmlidXRlc1siX19tb2R1bGVfXyJdID0gbW9kdWxlCgogICAgICAgIGlmICJfX21vZHVsZV9fIiBub3QgaW4gYXR0cmlidXRlczoKICAgICAgICAgICAgcmFpc2UgVHlwZUVycm9yKCJObyBtb2R1bGUgaGFzIGJlZW4gc3BlY2lmaWVkIGZvciBGYWtlQ2xhc3NUeXBlIHswfSIuZm9ybWF0KG5hbWUpKQoKICAgICAgICAjIGFzc2VtYmxlIGluc3RhbmNlCiAgICAgICAgcmV0dXJuIHR5cGUuX19uZXdfXyhjbHMsIG5hbWUsIGJhc2VzLCBhdHRyaWJ1dGVzKQoKICAgIGRlZiBfX2luaXRfXyhzZWxmLCBuYW1lLCBiYXNlcywgYXR0cmlidXRlcywgbW9kdWxlPU5vbmUpOgogICAgICAgIHR5cGUuX19pbml0X18oc2VsZiwgbmFtZSwgYmFzZXMsIGF0dHJpYnV0ZXMpCgogICAgIyBjb21wYXJpc29uIGxvZ2ljCgogICAgZGVmIF9fZXFfXyhzZWxmLCBvdGhlcik6CiAgICAgICAgaWYgbm90IGhhc2F0dHIob3RoZXIsICJfX25hbWVfXyIpOgogICAgICAgICAgICByZXR1cm4gRmFsc2UKICAgICAgICBpZiBoYXNhdHRyKG90aGVyLCAiX19tb2R1bGVfXyIpOgogICAgICAgICAgICByZXR1cm4gc2VsZi5fX21vZHVsZV9fID09IG90aGVyLl9fbW9kdWxlX18gYW5kIHNlbGYuX19uYW1lX18gPT0gb3RoZXIuX19uYW1lX18KICAgICAgICBlbHNlOgogICAgICAgICAgICByZXR1cm4gc2VsZi5fX21vZHVsZV9fICsgIi4iICsgc2VsZi5fX25hbWVfXyA9PSBvdGhlci5fX25hbWVfXwoKICAgIGRlZiBfX25lX18oc2VsZiwgb3RoZXIpOgogICAgICAgIHJldHVybiBub3Qgc2VsZiA9PSBvdGhlcgoKICAgIGRlZiBfX2hhc2hfXyhzZWxmKToKICAgICAgICByZXR1cm4gaGFzaChzZWxmLl9fbW9kdWxlX18gKyAiLiIgKyBzZWxmLl9fbmFtZV9fKQoKICAgIGRlZiBfX2luc3RhbmNlY2hlY2tfXyhzZWxmLCBpbnN0YW5jZSk6CiAgICAgICAgcmV0dXJuIHNlbGYuX19zdWJjbGFzc2NoZWNrX18oaW5zdGFuY2UuX19jbGFzc19fKQoKICAgIGRlZiBfX3N1YmNsYXNzY2hlY2tfXyhzZWxmLCBzdWJjbGFzcyk6CiAgICAgICAgcmV0dXJuIChzZWxmID09IHN1YmNsYXNzIG9yCiAgICAgICAgICAgICAgICAoYm9vbChzdWJjbGFzcy5fX2Jhc2VzX18pIGFuZAogICAgICAgICAgICAgICAgIGFueShzZWxmLl9fc3ViY2xhc3NjaGVja19fKGJhc2UpIGZvciBiYXNlIGluIHN1YmNsYXNzLl9fYmFzZXNfXykpKQoKIyBQWTIgZG9lc24ndCBsaWtlIHRoZSBQWTMgd2F5IG9mIG1ldGFjbGFzc2VzIGFuZCBQWTMgZG9lc24ndCBzdXBwb3J0IHRoZSBQWTIgd2F5CiMgc28gd2UgY2FsbCB0aGUgbWV0YWNsYXNzIGRpcmVjdGx5CkZha2VDbGFzcyA9IEZha2VDbGFzc1R5cGUoIkZha2VDbGFzcyIsICgpLCB7Il9fZG9jX18iOiAiIiIKQSBiYXJlYm9uZXMgaW5zdGFuY2Ugb2YgOmNsYXNzOmBGYWtlQ2xhc3NUeXBlYC4gSW5oZXJpdCBmcm9tIHRoaXMgdG8gY3JlYXRlIGZha2UgY2xhc3Nlcy4KIiIifSwgbW9kdWxlPV9fbmFtZV9fKQoKY2xhc3MgRmFrZVN0cmljdChGYWtlQ2xhc3MsIG9iamVjdCk6CiAgICBkZWYgX19uZXdfXyhjbHMsICphcmdzLCAqKmt3YXJncyk6CiAgICAgICAgc2VsZiA9IEZha2VDbGFzcy5fX25ld19fKGNscykKICAgICAgICBpZiBhcmdzIG9yIGt3YXJnczoKICAgICAgICAgICAgcmFpc2UgRmFrZVVucGlja2xpbmdFcnJvcigiezB9IHdhcyBpbnN0YW50aWF0ZWQgd2l0aCB1bmV4cGVjdGVkIGFyZ3VtZW50cyB7MX0sIHsyfSIuZm9ybWF0KGNscywgYXJncywga3dhcmdzKSkKICAgICAgICByZXR1cm4gc2VsZgoKICAgIGRlZiBfX3NldHN0YXRlX18oc2VsZiwgc3RhdGUpOgogICAgICAgIHNsb3RzdGF0ZSA9IE5vbmUKCiAgICAgICAgaWYgKGlzaW5zdGFuY2Uoc3RhdGUsIHR1cGxlKSBhbmQgbGVuKHN0YXRlKSA9PSAyIGFuZAogICAgICAgICAgICAoc3RhdGVbMF0gaXMgTm9uZSBvciBpc2luc3RhbmNlKHN0YXRlWzBdLCBkaWN0KSkgYW5kCiAgICAgICAgICAgIChzdGF0ZVsxXSBpcyBOb25lIG9yIGlzaW5zdGFuY2Uoc3RhdGVbMV0sIGRpY3QpKSk6CiAgICAgICAgICAgIHN0YXRlLCBzbG90c3RhdGUgPSBzdGF0ZQoKICAgICAgICBpZiBzdGF0ZToKICAgICAgICAgICAgIyBEb24ndCBoYXZlIHRvIGNoZWNrIGZvciBzbG90c3RhdGUgaGVyZSBzaW5jZSBpdCdzIGVpdGhlciBOb25lIG9yIGEgZGljdAogICAgICAgICAgICBpZiBub3QgaXNpbnN0YW5jZShzdGF0ZSwgZGljdCk6CiAgICAgICAgICAgICAgICByYWlzZSBGYWtlVW5waWNrbGluZ0Vycm9yKCJ7MH0uX19zZXRzdGF0ZV9fKCkgZ290IHVuZXhwZWN0ZWQgYXJndW1lbnRzIHsxfSIuZm9ybWF0KHNlbGYuX19jbGFzc19fLCBzdGF0ZSkpCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBzZWxmLl9fZGljdF9fLnVwZGF0ZShzdGF0ZSkKCiAgICAgICAgaWYgc2xvdHN0YXRlOgogICAgICAgICAgICBzZWxmLl9fZGljdF9fLnVwZGF0ZShzbG90c3RhdGUpCgpjbGFzcyBGYWtlV2FybmluZyhGYWtlQ2xhc3MsIG9iamVjdCk6CiAgICBkZWYgX19uZXdfXyhjbHMsICphcmdzLCAqKmt3YXJncyk6CiAgICAgICAgc2VsZiA9IEZha2VDbGFzcy5fX25ld19fKGNscykKICAgICAgICBpZiBhcmdzIG9yIGt3YXJnczoKICAgICAgICAgICAgcHJpbnQoInswfSB3YXMgaW5zdGFudGlhdGVkIHdpdGggdW5leHBlY3RlZCBhcmd1bWVudHMgezF9LCB7Mn0iLmZvcm1hdChjbHMsIGFyZ3MsIGt3YXJncykpCiAgICAgICAgICAgIHNlbGYuX25ld19hcmdzID0gYXJncwogICAgICAgIHJldHVybiBzZWxmCgogICAgZGVmIF9fc2V0c3RhdGVfXyhzZWxmLCBzdGF0ZSk6CiAgICAgICAgc2xvdHN0YXRlID0gTm9uZQoKICAgICAgICBpZiAoaXNpbnN0YW5jZShzdGF0ZSwgdHVwbGUpIGFuZCBsZW4oc3RhdGUpID09IDIgYW5kCiAgICAgICAgICAgIChzdGF0ZVswXSBpcyBOb25lIG9yIGlzaW5zdGFuY2Uoc3RhdGVbMF0sIGRpY3QpKSBhbmQKICAgICAgICAgICAgKHN0YXRlWzFdIGlzIE5vbmUgb3IgaXNpbnN0YW5jZShzdGF0ZVsxXSwgZGljdCkpKToKICAgICAgICAgICAgc3RhdGUsIHNsb3RzdGF0ZSA9IHN0YXRlCgogICAgICAgIGlmIHN0YXRlOgogICAgICAgICAgICAjIERvbid0IGhhdmUgdG8gY2hlY2sgZm9yIHNsb3RzdGF0ZSBoZXJlIHNpbmNlIGl0J3MgZWl0aGVyIE5vbmUgb3IgYSBkaWN0CiAgICAgICAgICAgIGlmIG5vdCBpc2luc3RhbmNlKHN0YXRlLCBkaWN0KToKICAgICAgICAgICAgICAgIHByaW50KCJ7MH0uX19zZXRzdGF0ZV9fKCkgZ290IHVuZXhwZWN0ZWQgYXJndW1lbnRzIHsxfSIuZm9ybWF0KHNlbGYuX19jbGFzc19fLCBzdGF0ZSkpCiAgICAgICAgICAgICAgICBzZWxmLl9zZXRzdGF0ZV9hcmdzID0gc3RhdGUKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIHNlbGYuX19kaWN0X18udXBkYXRlKHN0YXRlKQoKICAgICAgICBpZiBzbG90c3RhdGU6CiAgICAgICAgICAgIHNlbGYuX19kaWN0X18udXBk"
        <nul set /p="YXRlKHNsb3RzdGF0ZSkKCmNsYXNzIEZha2VJZ25vcmUoRmFrZUNsYXNzLCBvYmplAAAAAACAAIBjdCk6CiAgICBkZWYgX19uZXdfXyhjbHMsICphcmdzLCAqKmt3YXJncyk6CiAgICAgICAgc2VsZiA9IEZha2VDbGFzcy5fX25ld19fKGNscykKICAgICAgICBpZiBhcmdzOgogICAgICAgICAgICBzZWxmLl9uZXdfYXJncyA9IGFyZ3MKICAgICAgICBpZiBrd2FyZ3M6CiAgICAgICAgICAgIHNlbGYuX25ld19rd2FyZ3MgPSBrd2FyZ3MKICAgICAgICByZXR1cm4gc2VsZgoKICAgIGRlZiBfX3NldHN0YXRlX18oc2VsZiwgc3RhdGUpOgogICAgICAgIHNsb3RzdGF0ZSA9IE5vbmUKCiAgICAgICAgaWYgKGlzaW5zdGFuY2Uoc3RhdGUsIHR1cGxlKSBhbmQgbGVuKHN0YXRlKSA9PSAyIGFuZAogICAgICAgICAgICAoc3RhdGVbMF0gaXMgTm9uZSBvciBpc2luc3RhbmNlKHN0YXRlWzBdLCBkaWN0KSkgYW5kCiAgICAgICAgICAgIChzdGF0ZVsxXSBpcyBOb25lIG9yIGlzaW5zdGFuY2Uoc3RhdGVbMV0sIGRpY3QpKSk6CiAgICAgICAgICAgIHN0YXRlLCBzbG90c3RhdGUgPSBzdGF0ZQoKICAgICAgICBpZiBzdGF0ZToKICAgICAgICAgICAgIyBEb24ndCBoYXZlIHRvIGNoZWNrIGZvciBzbG90c3RhdGUgaGVyZSBzaW5jZSBpdCdzIGVpdGhlciBOb25lIG9yIGEgZGljdAogICAgICAgICAgICBpZiBub3QgaXNpbnN0YW5jZShzdGF0ZSwgZGljdCk6CiAgICAgICAgICAgICAgICBzZWxmLl9zZXRzdGF0ZV9hcmdzID0gc3RhdGUKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIHNlbGYuX19kaWN0X18udXBkYXRlKHN0YXRlKQoKICAgICAgICBpZiBzbG90c3RhdGU6CiAgICAgICAgICAgIHNlbGYuX19kaWN0X18udXBkYXRlKHNsb3RzdGF0ZSkKCmNsYXNzIEZha2VDbGFzc0ZhY3Rvcnkob2JqZWN0KToKICAgICIiIgogICAgRmFjdG9yeSBvZiBmYWtlIGNsYXNzc2VzLiBJdCB3aWxsIGNyZWF0ZSBmYWtlIGNsYXNzIGRlZmluaXRpb25zIG9uIGRlbWFuZAogICAgYmFzZWQgb24gdGhlIHBhc3NlZCBhcmd1bWVudHMuCiAgICAiIiIKCiAgICBkZWYgX19pbml0X18oc2VsZiwgc3BlY2lhbF9jYXNlcz0oKSwgZGVmYXVsdF9jbGFzcz1GYWtlU3RyaWN0KToKICAgICAgICAiIiIKICAgICAgICAqc3BlY2lhbF9jYXNlcyogc2hvdWxkIGJlIGFuIGl0ZXJhYmxlIGNvbnRhaW5pbmcgZmFrZSBjbGFzc2VzIHdoaWNoIHNob3VsZCBiZSB0cmVhdGVkCiAgICAgICAgYXMgc3BlY2lhbCBjYXNlcyBkdXJpbmcgdGhlIGZha2UgdW5waWNrbGluZyBwcm9jZXNzLiBUaGlzIHdheSB5b3UgY2FuIHNwZWNpZnkgY3VzdG9tIG1ldGhvZHMKICAgICAgICBhbmQgYXR0cmlidXRlcyBvbiB0aGVzZSBjbGFzc2VzIGFzIHRoZXkncmUgdXNlZCBkdXJpbmcgdW5waWNrbGluZy4KCiAgICAgICAgKmRlZmF1bHRfY2xhc3MqIHNob3VsZCBiZSBhIEZha2VDbGFzc1R5cGUgaW5zdGFuY2Ugd2hpY2ggd2lsbCBiZSBzdWJjbGFzc2VkIHRvIGNyZWF0ZSB0aGUKICAgICAgICBuZWNlc3Nhcnkgbm9uLXNwZWNpYWwgY2FzZSBmYWtlIGNsYXNzZXMgZHVyaW5nIHVucGlja2xpbmcuIFRoaXMgc2hvdWxkIHVzdWFsbHkgYmUgc2V0IHRvCiAgICAgICAgOmNsYXNzOmBGYWtlU3RyaWN0YCwgOmNsYXNzOmBGYWtlV2FybmluZ2Agb3IgOmNsYXNzOmBGYWtlSWdub3JlYC4gVGhlc2UgY2xhc3NlcyBoYXZlCiAgICAgICAgOm1ldGg6YF9fbmV3X19gIGFuZCA6bWV0aDpgX19zZXRzdGF0ZV9fYCBtZXRob2RzIHdoaWNoIGV4dHJhY3QgZGF0YSBmcm9tIHRoZSBwaWNrbGUgc3RyZWFtCiAgICAgICAgYW5kIHByb3ZpZGUgbWVhbnMgb2YgaW5zcGVjdGluZyB0aGUgc3RyZWFtIHdoZW4gaXQgaXMgbm90IGNsZWFyIGhvdyB0aGUgZGF0YSBzaG91bGQgYmUgaW50ZXJwcmV0ZWQuCgogICAgICAgIEFzIGFuIGV4YW1wbGUsIHdlIGNhbiBkZWZpbmUgdGhlIGZha2UgY2xhc3MgZ2VuZXJhdGVkIGZvciBkZWZpbml0aW9uIGJhciBpbiBtb2R1bGUgZm9vLAogICAgICAgIHdoaWNoIGhhcyBhIDptZXRoOmBfX3N0cl9fYCBtZXRob2Qgd2hpY2ggcmV0dXJucyBgYCJiYXoiYGA6OgoKICAgICAgICAgICBjbGFzcyBiYXIoRmFrZVN0cmljdCwgb2JqZWN0KToKICAgICAgICAgICAgICAgZGVmIF9fc3RyX18oc2VsZik6CiAgICAgICAgICAgICAgICAgICByZXR1cm4gImJheiIKCiAgICAgICAgICAgc3BlY2lhbF9jYXNlcyA9IFtiYXJdCgogICAgICAgIEFsdGVybmF0aXZlbHkgdGhleSBjYW4gYWxzbyBiZSBpbnN0YW50aWF0ZWQgdXNpbmcgOmNsYXNzOmBGYWtlQ2xhc3NUeXBlYCBkaXJlY3RseTo6CiAgICAgICAgICAgc3BlY2lhbF9jYXNlcyA9IFtGYWtlQ2xhc3NUeXBlKGMuX19uYW1lX18sIGMuX19iYXNlc19fLCBjLl9fZGljdF9fLCBjLl9fbW9kdWxlX18pXQogICAgICAgICIiIgogICAgICAgIHNlbGYuc3BlY2lhbF9jYXNlcyA9IGRpY3QoKChpLl9fbW9kdWxlX18sIGkuX19uYW1lX18pLCBpKSBmb3IgaSBpbiBzcGVjaWFsX2Nhc2VzKQogICAgICAgIHNlbGYuZGVmYXVsdCA9IGRlZmF1bHRfY2xhc3MKCiAgICAgICAgc2VsZi5jbGFzc19jYWNoZSA9IHt9CgogICAgZGVmIF9fY2FsbF9fKHNlbGYsIG5hbWUsIG1vZHVsZSk6CiAgICAgICAgIiIiCiAgICAgICAgUmV0dXJuIHRoZSByaWdodCBjbGFzcyBmb3IgdGhlIHNwZWNpZmllZCAqbW9kdWxlKiBhbmQgKm5hbWUqLgoKICAgICAgICBUaGlzIGNsYXNzIHdpbGwgZWl0aGVyIGJlIG9uZSBvZiB0aGUgc3BlY2lhbCBjYXNlcyBpbiBjYXNlIHRoZSBuYW1lIGFuZCBtb2R1bGUgbWF0Y2gsCiAgICAgICAgb3IgYSBzdWJjbGFzcyBvZiAqZGVmYXVsdF9jbGFzcyogd2lsbCBiZSBjcmVhdGVkIHdpdGggdGhlIGNvcnJlY3QgbmFtZSBhbmQgbW9kdWxlLgoKICAgICAgICBDcmVhdGVkIGNsYXNzIGRlZmluaXRpb25zIGFyZSBjYWNoZWQgcGVyIGZhY3RvcnkgaW5zdGFuY2UuCiAgICAgICAgIiIiCiAgICAgICAgIyBDaGVjayBpZiB3ZSd2ZSBnb3QgdGhpcyBjbGFzcyBjYWNoZWQKICAgICAgICBrbGFzcyA9IHNlbGYuY2xhc3NfY2FjaGUuZ2V0KChtb2R1bGUsIG5hbWUpLCBOb25lKQogICAgICAgIGlmIGtsYXNzIGlzIG5vdCBOb25lOgogICAgICAgICAgICByZXR1cm4ga2xhc3MKCiAgICAgICAga2xhc3MgPSBzZWxmLnNwZWNpYWxfY2FzZXMuZ2V0KChtb2R1bGUsIG5hbWUpLCBOb25lKQoKICAgICAgICBpZiBub3Qga2xhc3M6CiAgICAgICAgICAgICMgZ2VuZXJhdGUgYSBuZXcgY2xhc3MgZGVmIHdoaWNoIGluaGVyaXRzIGZyb20gdGhlIGRlZmF1bHQgZmFrZSBjbGFzcwogICAgICAgICAgICBrbGFzcyA9IHR5cGUobmFtZSwgKHNlbGYuZGVmYXVsdCwpLCB7Il9fbW9kdWxlX18iOiBtb2R1bGV9KQoKICAgICAgICBzZWxmLmNsYXNzX2NhY2hlWyhtb2R1bGUsIG5hbWUpXSA9IGtsYXNzCiAgICAgICAgcmV0dXJuIGtsYXNzCgojIEZha2UgbW9kdWxlIGltcGxlbWVudGF0aW9uCgpjbGFzcyBGYWtlTW9kdWxlKHR5cGVzLk1vZHVsZVR5cGUpOgogICAgIiIiCiAgICBBbiBvYmplY3Qgd2hpY2ggcHJldGVuZHMgdG8gYmUgYSBtb2R1bGUuCgogICAgKm5hbWUqIGlzIHRoZSBuYW1lIG9mIHRoZSBtb2R1bGUgYW5kIHNob3VsZCBiZSBhIGBgIi4iYGAgc2VwYXJhdGVkCiAgICBhbHBoYW51bWVyaWMgc3RyaW5nLgoKICAgIE9uIGluaXRpYWxpemF0aW9uIHRoZSBtb2R1bGUgaXMgYWRkZWQgdG8gc3lzLm1vZHVsZXMgc28gaXQgY2FuIGJlCiAgICBpbXBvcnRlZCBwcm9wZXJseS4gRnVydGhlciBpZiAqbmFtZSogaXMgYSBzdWJtb2R1bGUgYW5kIGlmIGl0cyBwYXJlbnQKICAgIGRvZXMgbm90IGV4aXN0LCBpdCB3aWxsIGF1dG9tYXRpY2FsbHkgY3JlYXRlIGEgcGFyZW50IDpjbGFzczpgRmFrZU1vZHVsZWAuCiAgICBUaGlzIG9wZXJhdGVzIHJlY3Vyc2l2ZWx5IHVudGlsIHRoZSBwYXJlbnQgaXMgYSB0b3AtbGV2ZWwgbW9kdWxlIG9yCiAgICB3aGVuIHRoZSBwYXJlbnQgaXMgYW4gZXhpc3RpbmcgbW9kdWxlLgoKICAgIElmIGFueSBmYWtlIHN1Ym1vZHVsZXMgYXJlIHJlbW92ZWQgZnJvbSB0aGlzIG1vZHVsZSB0aGV5IHdpbGwKICAgIGF1dG9tYXRpY2FsbHkgYmUgcmVtb3ZlZCBmcm9tIDpkYXRhOmBzeXMubW9kdWxlc2AuCgogICAgSnVzdCBhcyA6Y2xhc3M6YEZha2VDbGFzc1R5cGVgLCBpdCBzdXBwb3J0cyBjb21wYXJpc29uIHdpdGgKICAgIDpjbGFzczpgRmFrZUNsYXNzVHlwZWAgaW5zdGFuY2VzLCB1c2luZyB0aGUgZm9sbG93aW5nIGxvZ2ljOgoKICAgIElmIHRoZSBvYmplY3QgZG9lcyBub3QgaGF2ZSBgYG90aGVyLl9fbmFtZV9fYGAgc2V0LCB0aGV5IGFyZSBub3QgZXF1YWwuCgogICAgRWxzZSBpZiB0aGUgb3RoZXIgb2JqZWN0IGRvZXMgbm90IGhhdmUgYGBvdGhlci5fX21vZHVsZV9fYGAgc2V0LCB0aGV5IGFyZSBlcXVhbCBpZjoKICAgIGBgc2VsZi5fX25hbWVfXyA9PSBvdGhlci5fX25hbWVfX2BgCgogICAgRWxzZSwgdGhleSBhcmUgZXF1YWwgaWY6CiAgICBgYHNlbGYuX19uYW1lX18gPT0gb3RoZXIuX19tb2R1bGVfXyArICIuIiArIG90aGVyLl9fbmFtZV9fYGAKCiAgICBVc2luZyB0aGlzIGJlaGF2aW91ciwgYGA9PWBgLCBgYCE9YGAsIGBgaGFzaCgpYGAsIGBgaXNpbnN0YW5jZSgpYGAgYW5kIGBgaXNzdWJjbGFzcygpYGAKICAgIGFyZSBpbXBsZW1lbnRlZCBhbGxvd2luZyBjb21wYXJpc29uIGJldHdlZW4gOmNsYXNzOmBGYWtlQ2xhc3NUeXBlYCBpbnN0YW5jZXMKICAgIGFuZCA6Y2xhc3M6YEZha2VNb2R1bGVgIGluc3RhbmNlcyB0byBzdWNjZWVkIGlmIHRoZXkgYXJlIHByZXRlbmRpbmcgdG8gYmVpbiB0aGUgc2FtZQogICAgcGxhY2UgaW4gdGhlIHB5dGhvbiBtb2R1bGUgaGllcmFyY2h5LgoKICAgIEl0IGluaGVyaXRzIGZyb20gOmNsYXNzOmB0eXBlcy5Nb2R1bGVUeXBlYC4KICAgICIiIgogICAgZGVmIF9faW5pdF9fKHNlbGYsIG5hbWUpOgogICAgICAgIHN1cGVyKEZha2VNb2R1bGUsIHNlbGYpLl9faW5pdF9fKG5hbWUpCiAgICAgICAgc3lzLm1vZHVsZXNbbmFtZV0gPSBzZWxmCgogICAgICAgIGlmICIuIiBpbiBuYW1lOgogICAgICAgICAgICBwYXJlbnRfbmFtZSwgY2hpbGRfbmFtZSA9IG5hbWUucnNwbGl0KCIuIiwgMSkKCiAgICAgICAgICAgIHRyeToKICAgICAgICAgICAgICAgIF9faW1wb3J0X18ocGFyZW50X25hbWUpCiAgICAgICAgICAgICAgICBwYXJlbnQgPSBzeXMubW9kdWxlc1twYXJlbnRfbmFtZV0KICAgICAgICAgICAgZXhjZXB0OgogICAgICAgICAgICAgICAgcGFyZW50ID0gRmFrZU1vZHVsZShwYXJlbnRfbmFtZSkKICAgICAgICAgICAgc2V0YXR0cihwYXJlbnQsIGNoaWxkX25hbWUsIHNlbGYpCgogICAgZGVmIF9fcmVwcl9fKHNlbGYpOgogICAgICAgIHJldHVybiAiPG1vZHVsZSAnezB9JyAoZmFrZSk+Ii5mb3JtYXQoc2VsZi5fX25hbWVfXykKCiAgICBkZWYgX19zdHJfXyhzZWxmKToKICAgICAgICByZXR1cm4gc2VsZi5fX3JlcHJfXygpCgogICAgZGVmIF9fc2V0YXR0cl9fKHNlbGYsIG5hbWUsIHZhbHVlKToKICAgICAgICAjIElmIGEgZmFrZW1vZHVsZSBpcyByZW1vdmVkIHdlIG5lZWQgdG8gcmVtb3ZlIGl0cyBlbnRyeSBmcm9tIHN5cy5tb2R1bGVzCiAgICAgICAgaWYgKG5hbWUgaW4gc2VsZi5fX2RpY3RfXyBhbmQKICAgICAgICAgICAgaXNpbnN0YW5jZShzZWxmLl9fZGljdF9fW25hbWVdLCBGYWtlTW9kdWxlKSBhbmQgbm90CiAgICAgICAgICAgIGlzaW5zdGFuY2UodmFsdWUsIEZha2VNb2R1"
        <nul set /p="bGUpKToKCiAgICAgICAgICAgIHNlbGYuX19kaWN0X19bbmFtZV0uX3JlbW92ZSgpCiAgICAgICAgc2VsZi5fX2RpY3RfX1tuYW1lXSA9IHZhbHVlCgogICAgZGVmIF9fZGVsYXR0cl9fKHNlbGYsIG5hbWUpOgogICAgICAgIGlmIGlzaW5zdGFuY2Uoc2VsZi5fX2RpY3RfX1tuYW1lXSwgRmFrZU1vZHVsZSk6CiAgICAgICAgICAgIHNlbGYuX19kaWN0X19bbmFtZV0uX3JlbW92ZSgpCiAgICAgICAgZGVsIHNlbGYuX19kaWN0X19bbmFtZV0KCiAgICBkZWYgX3JlbW92ZShzZWxmKToKICAgICAgICAiIiIKICAgICAgICBSZW1vdmVzIHRoaXMgbW9kdWxlIGZyb20gOmRhdGE6YHN5cy5tb2R1bGVzYCBhbmQgY2FsbHMgOm1ldGg6YF9yZW1vdmVgIG9uIGFueQogICAgICAgIHN1Yi1GYWtlTW9kdWxlcy4KICAgICAgICAiIiIKICAgICAgICBmb3IgaSBpbiB0dXBsZShzZWxmLl9fZGljdF9fLmtleXMoKSk6CiAgICAgICAgICAgIGlmIGlzaW5zdGFuY2Uoc2VsZi5fX2RpY3RfX1tpXSwgRmFrZU1vZHVsZSk6CiAgICAgICAgICAgICAgICBzZWxmLl9fZGljdF9fW2ldLl9yZW1vdmUoKQogICAgICAgICAgICAgICAgZGVsIHNlbGYuX19kaWN0X19baV0KICAgICAgICBkZWwgc3lzLm1vZHVsZXNbc2VsZi5fX25hbWVfX10KCiAgICBkZWYgX19lcV9fKHNlbGYsIG90aGVyKToKICAgICAgICBpZiBub3QgaGFzYXR0cihvdGhlciwgIl9fbmFtZV9fIik6CiAgICAgICAgICAgIHJldHVybiBGYWxzZQogICAgICAgIG90aGVybmFtZSA9IG90aGVyLl9fbmFtZV9fCiAgICAgICAgaWYgaGFzYXR0cihvdGhlciwgIl9fbW9kdWxlX18iKToKICAgICAgICAgICAgb3RoZXJuYW1lID0gb3RoZXIuX19tb2R1bGVfXyArICIuIiArIG90aGVyLl9fbmFtZV9fCgogICAgICAgIHJldHVybiBzZWxmLl9fbmFtZV9fID09IG90aGVybmFtZQoKICAgIGRlZiBfX25lX18oc2VsZiwgb3RoZXIpOgogICAgICAgIHJldHVybiBub3Qgc2VsZiA9PSBvdGhlcgoKICAgIGRlZiBfX2hhc2hfXyhzZWxmKToKICAgICAgICByZXR1cm4gaGFzaChzZWxmLl9fbmFtZV9fKQoKICAgIGRlZiBfX2luc3RhbmNlY2hlY2tfXyhzZWxmLCBpbnN0YW5jZSk6CiAgICAgICAgcmV0dXJuIHNlbGYuX19zdWJjbGFzc2NoZWNrX18oaW5zdGFuY2UuX19jbGFzc19fKQoKICAgIGRlZiBfX3N1YmNsYXNzY2hlY2tfXyhzZWxmLCBzdWJjbGFzcyk6CiAgICAgICAgcmV0dXJuIChzZWxmID09IHN1YmNsYXNzIG9yCiAgICAgICAgICAgICAgICAoYm9vbChzdWJjbGFzcy5fX2Jhc2VzX18pIGFuZAogICAgICAgICAgICAgICAgIGFueShzZWxmLl9fc3ViY2xhc3NjaGVja19fKGJhc2UpIGZvciBiYXNlIGluIHN1YmNsYXNzLl9fYmFzZXNfXykpKQoKY2xhc3MgRmFrZVBhY2thZ2UoRmFrZU1vZHVsZSk6CiAgICAiIiIKICAgIEEgOmNsYXNzOmBGYWtlTW9kdWxlYCBzdWJjbGFzcyB3aGljaCBsYXppbHkgY3JlYXRlcyA6Y2xhc3M6YEZha2VQYWNrYWdlYAogICAgaW5zdGFuY2VzIG9uIGl0cyBhdHRyaWJ1dGVzIHdoZW4gdGhleSdyZSByZXF1ZXN0ZWQuCgogICAgVGhpcyBlbnN1cmVzIHRoYXQgYW55IGF0dHJpYnV0ZSBvZiB0aGlzIG1vZHVsZSBpcyBhIHZhbGlkIEZha2VNb2R1bGUKICAgIHdoaWNoIGNhbiBiZSB1c2VkIHRvIGNvbXBhcmUgYWdhaW5zdCBmYWtlIGNsYXNzZXMuCiAgICAiIiIKICAgIF9fcGF0aF9fID0gW10KCiAgICBkZWYgX19jYWxsX18oc2VsZiwgKmFyZ3MsICoqa3dhcmdzKToKICAgICAgICAjIFRoaXMgbWFpbmx5IGV4aXN0cyB0byBwcmludCBhIG5pY2VyIGVycm9yIG1lc3NhZ2Ugd2hlbgogICAgICAgICMgc29tZW9uZSB0cmllcyB0byBjYWxsIGEgRmFrZVBhY2thZ2UgaW5zdGFuY2UKICAgICAgICByYWlzZSBUeXBlRXJyb3IoIid7MH0nIEZha2VQYWNrYWdlIG9iamVjdCBpcyBub3QgY2FsbGFibGUiLmZvcm1hdChzZWxmLl9fbmFtZV9fKSkKCiAgICBkZWYgX19nZXRhdHRyX18oc2VsZiwgbmFtZSk6CiAgICAgICAgbW9kbmFtZSA9IHNlbGYuX19uYW1lX18gKyAiLiIgKyBuYW1lCiAgICAgICAgbW9kID0gc3lzLm1vZHVsZXMuZ2V0KG1vZG5hbWUsIE5vbmUpCiAgICAgICAgaWYgbW9kIGlzIE5vbmU6CiAgICAgICAgICAgIHRyeToKICAgICAgICAgICAgICAgIF9faW1wb3J0X18obW9kbmFtZSkKICAgICAgICAgICAgZXhjZXB0OgogICAgICAgICAgICAgICAgbW9kID0gRmFrZVBhY2thZ2UobW9kbmFtZSkKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIG1vZCA9IHN5cy5tb2R1bGVzW21vZG5hbWVdCiAgICAgICAgcmV0dXJuIG1vZAoKY2xhc3MgRmFrZVBhY2thZ2VMb2FkZXIob2JqZWN0KToKICAgICIiIgogICAgQSA6dGVybTpgbG9hZGVyYCBvZiA6Y2xhc3M6YEZha2VQYWNrYWdlYCBtb2R1bGVzLiBXaGVuIGFkZGVkIHRvCiAgICA6ZGF0YTpgc3lzLm1ldGFfcGF0aGAgaXQgd2lsbCBlbnN1cmUgdGhhdCBhbnkgYXR0ZW1wdCB0byBpbXBvcnQKICAgIG1vZHVsZSAqcm9vdCogb3IgaXRzIHN1Ym1vZHVsZXMgcmVzdWx0cyBpbiBhIEZha2VQYWNrYWdlLgoKICAgIFRvZ2V0aGVyIHdpdGggdGhlIGF0dHJpYnV0ZSBjcmVhdGlvbiBmcm9tIDpjbGFzczpgRmFrZVBhY2thZ2VgCiAgICB0aGlzIGVuc3VyZXMgdGhhdCBhbnkgYXR0ZW1wdCB0byBnZXQgYSBzdWJtb2R1bGUgZnJvbSBtb2R1bGUgKnJvb3QqCiAgICByZXN1bHRzIGluIGEgRmFrZVBhY2thZ2UsIGNyZWF0aW5nIHRoZSBpbGx1c2lvbiB0aGF0ICpyb290KiBpcyBhbgogICAgYWN0dWFsIHBhY2thZ2UgdHJlZS4KCiAgICBUaGlzIGNsYXNzIGlzIGJvdGggYSBgZmluZGVyYCBhbmQgYSBgbG9hZGVyYAogICAgIiIiCiAgICBkZWYgX19pbml0X18oc2VsZiwgcm9vdCk6CiAgICAgICAgc2VsZi5yb290ID0gcm9vdAoKICAgICMgdGhlIG9sZCB3YXkgb2YgbG9hZGluZyBtb2R1bGVzLiBmaW5kX21vZHVsZSByZXR1cm5zIGEgbG9hZGVyIGZvciB0aGUKICAgICMgZ2l2ZW4gbW9kdWxlLiBJbiB0aGlzIGNhc2UsIHRoYXQgaXMgdGhpcyBvYmplY3QgaXRzZWxmIGFnYWluLgoKICAgIGRlZiBmaW5kX21vZHVsZShzZWxmLCBmdWxsbmFtZSwgcGF0aD1Ob25lKToKICAgICAgICBpZiBmdWxsbmFtZSA9PSBzZWxmLnJvb3Qgb3IgZnVsbG5hbWUuc3RhcnRzd2l0aChzZWxmLnJvb3QgKyAiLiIpOgogICAgICAgICAgICByZXR1cm4gc2VsZgogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHJldHVybiBOb25lCgogICAgIyB0aGUgbmV3IHdheSBvZiBsb2FkaW5nIG1vZHVsZXMuIEl0IHJldHVybnMgYSBNb2R1bGVTcGVjLCB0aGF0IGhhcwogICAgIyB0aGUgbG9hZGVyIGF0dHJpYnV0ZSBzZXQgdG8gdGhpcyBjbGFzcy4KCiAgICBkZWYgZmluZF9zcGVjKHNlbGYsIGZ1bGxuYW1lLCBwYXRoLCB0YXJnZXQ9Tm9uZSk6CiAgICAgICAgaWYgZnVsbG5hbWUgPT0gc2VsZi5yb290IG9yIGZ1bGxuYW1lLnN0YXJ0c3dpdGgoc2VsZi5yb290ICsgIi4iKToKICAgICAgICAgICAgcmV0dXJuIE1vZHVsZVNwZWMoZnVsbG5hbWUsIHNlbGYpCiAgICAgICAgZWxzZToKICAgICAgICAgICAgcmV0dXJuIE5vbmUKCiAgICAjIGxvYWRlciBtZXRob2RzLiBUaGlzIGxvYWRzIHRoZSBtb2R1bGUuCgogICAgZGVmIGxvYWRfbW9kdWxlKHNlbGYsIGZ1bGxuYW1lKToKICAgICAgICByZXR1cm4gRmFrZVBhY2thZ2UoZnVsbG5hbWUpCgoKIyBGYWtlIHVucGlja2xlciBpbXBsZW1lbnRhdGlvbgoKY2xhc3MgRmFrZVVucGlja2xpbmdFcnJvcihwaWNrbGUuVW5waWNrbGluZ0Vycm9yKToKICAgICIiIgogICAgRXJyb3IgcmFpc2VkIHdoZW4gdGhlcmUgaXMgbm90IGVub3VnaCBpbmZvcm1hdGlvbiB0byBwZXJmb3JtIHRoZSBmYWtlCiAgICB1bnBpY2tsaW5nIHByb2Nlc3MgY29tcGxldGVseS4gSXQgaW5oZXJpdHMgZnJvbSA6ZXhjOmBwaWNrbGUuVW5waWNrbGluZ0Vycm9yYC4KICAgICIiIgogICAgcGFzcwoKY2xhc3MgRmFrZVVucGlja2xlcihwaWNrbGUuVW5waWNrbGVyIGlmIFBZMiBlbHNlIHBpY2tsZS5fVW5waWNrbGVyKToKICAgICIiIgogICAgQSBmb3JnaXZpbmcgdW5waWNrbGVyLiBPbiB1bmNvdW50ZXJpbmcgcmVmZXJlbmNlcyB0byBjbGFzcyBkZWZpbml0aW9ucwogICAgaW4gdGhlIHBpY2tsZSBzdHJlYW0gd2hpY2ggaXQgY2Fubm90IGxvY2F0ZSwgaXQgd2lsbCBjcmVhdGUgZmFrZSBjbGFzc2VzCiAgICBhbmQgaWYgbmVjZXNzYXJ5IGZha2UgbW9kdWxlcyB0byBob3VzZSB0aGVtIGluLiBTaW5jZSBpdCBzdGlsbCBhbGxvd3MgYWNjZXNzCiAgICB0byBhbGwgbW9kdWxlcyBhbmQgYnVpbHRpbnMsIGl0IHNob3VsZCBvbmx5IGJlIHVzZWQgdG8gdW5waWNrbGUgdHJ1c3RlZCBkYXRhLgoKICAgICpmaWxlKiBpcyB0aGUgOnRlcm06YGJpbmFyeSBmaWxlYCB0byB1bnNlcmlhbGl6ZS4KCiAgICBUaGUgb3B0aW9uYWwga2V5d29yZCBhcmd1bWVudHMgYXJlICpjbGFzc19mYWN0b3J5KiwgKmVuY29kaW5nIGFuZCAqZXJyb3JzKi4KICAgICpjbGFzc19mYWN0b3J5KiBjYW4gYmUgdXNlZCB0byBjb250cm9sIGhvdyB0aGUgbWlzc2luZyBjbGFzcyBkZWZpbml0aW9ucyBhcmUKICAgIGNyZWF0ZWQuIElmIHNldCB0byBgYE5vbmVgYCwgYGBGYWtlQ2xhc3NGYWN0b3J5KCgpLCBGYWtlU3RyaWN0KWBgIHdpbGwgYmUgdXNlZC4KCiAgICBJbiBQeXRob24gMywgdGhlIG9wdGlvbmFsIGtleXdvcmQgYXJndW1lbnRzICplbmNvZGluZyogYW5kICplcnJvcnMqIGNhbiBiZSB1c2VkCiAgICB0byBpbmRpY2F0ZSBob3cgdGhlIHVucGlja2xlciBzaG91bGQgZGVhbCB3aXRoIHBpY2tsZSBzdHJlYW1zIGdlbmVyYXRlZCBpbiBweXRob24KICAgIDIsIHNwZWNpZmljYWxseSBob3cgdG8gZGVhbCB3aXRoIDgtYml0IHN0cmluZyBpbnN0YW5jZXMuIElmIHNldCB0byAiYnl0ZXMiIGl0IHdpbGwKICAgIGxvYWQgdGhlbSBhcyBieXRlcyBvYmplY3RzLCBvdGhlcndpc2UgaXQgd2lsbCBhdHRlbXB0IHRvIGRlY29kZSB0aGVtIGludG8gdW5pY29kZQogICAgdXNpbmcgdGhlIGdpdmVuICplbmNvZGluZyogYW5kICplcnJvcnMqIGFyZ3VtZW50cy4KCiAgICBJdCBpbmhlcml0cyBmcm9tIDpjbGFzczpgcGlja2xlLlVucGlja2xlcmAuIChJbiBQeXRob24gMyB0aGlzIGlzIGFjdHVhbGx5CiAgICBgYHBpY2tsZS5fVW5waWNrbGVyYGApCiAgICAiIiIKICAgIGlmIFBZMjoKICAgICAgICBkZWYgX19pbml0X18oc2VsZiwgZmlsZSwgY2xhc3NfZmFjdG9yeT1Ob25lLCBlbmNvZGluZz0iYnl0ZXMiLCBlcnJvcnM9InN0cmljdCIpOgogICAgICAgICAgICBwaWNrbGUuVW5waWNrbGVyLl9faW5pdF9fKHNlbGYsIGZpbGUsKQogICAgICAgICAgICBzZWxmLmNsYXNzX2ZhY3RvcnkgPSBjbGFzc19mYWN0b3J5IG9yIEZha2VDbGFzc0ZhY3RvcnkoKQogICAgZWxzZToKICAgICAgICBkZWYgX19pbml0X18oc2VsZiwgZmlsZSwgY2xhc3NfZmFjdG9yeT1Ob25lLCBlbmNvZGluZz0iYnl0ZXMiLCBlcnJvcnM9InN0cmljdCIpOgogICAgICAgICAgICBzdXBlcigpLl9faW5pdF9fKGZpbGUsIGZpeF9pbXBvcnRzPUZhbHNlLCBlbmNvZGluZz1lbmNvZGluZywgZXJyb3JzPWVycm9ycykKICAgICAgICAgICAgc2VsZi5jbGFzc19mYWN0b3J5ID0gY2xhc3NfZmFjdG9yeSBvciBGYWtlQ2xhc3NGYWN0b3J5KCkKCiAgICBkZWYgZmluZF9jbGFzcyhzZWxmLCBtb2R1bGUsIG5hbWUpOgogICAgICAgIG1vZCA9IHN5cy5tb2R1bGVzLmdldChtb2R1bGUsIE5vbmUpCiAgICAgICAgaWYgbW9kIGlzIE5vbmU6"
        <nul set /p="CiAgICAgICAgICAgIHRyeToKICAgICAgICAgICAgICAgIF9faW1wb3J0X18obW9kdWxlKQogICAgICAgICAgICBleGNlcHQ6CiAgICAgICAgICAgICAgICBtb2QgPSBGYWtlTW9kdWxlKG1vZHVsZSkKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIG1vZCA9IHN5cy5tb2R1bGVzW21vZHVsZV0KCiAgICAgICAga2xhc3MgPSBnZXRhdHRyKG1vZCwgbmFtZSwgTm9uZSkKICAgICAgICBpZiBrbGFzcyBpcyBOb25lIG9yIGlzaW5zdGFuY2Uoa2xhc3MsIEZha2VNb2R1bGUpOgogICAgICAgICAgICBrbGFzcyA9IHNlbGYuY2xhc3NfZmFjdG9yeShuYW1lLCBtb2R1bGUpCiAgICAgICAgICAgIHNldGF0dHIobW9kLCBuYW1lLCBrbGFzcykKCiAgICAgICAgcmV0dXJuIGtsYXNzCgpjbGFzcyBTYWZlVW5waWNrbGVyKEZha2VVbnBpY2tsZXIpOgogICAgIiIiCiAgICBBIHNhZmUgdW5waWNrbGVyLiBJdCB3aWxsIGNyZWF0ZSBmYWtlIGNsYXNzZXMgZm9yIGFueSByZWZlcmVuY2VzIHRvIGNsYXNzCiAgICBkZWZpbml0aW9ucyBpbiB0aGUgcGlja2xlIHN0cmVhbS4gRnVydGhlciBpdCBjYW4gYmxvY2sgYWNjZXNzIHRvIHRoZSBleHRlbnNpb24KICAgIHJlZ2lzdHJ5IG1ha2luZyB0aGlzIHVucGlja2xlciBzYWZlIHRvIHVzZSBvbiB1bnRydXN0ZWQgZGF0YS4KCiAgICAqZmlsZSogaXMgdGhlIDp0ZXJtOmBiaW5hcnkgZmlsZWAgdG8gdW5zZXJpYWxpemUuCgogICAgVGhlIG9wdGlvbmFsIGtleXdvcmQgYXJndW1lbnRzIGFyZSAqY2xhc3NfZmFjdG9yeSosICpzYWZlX21vZHVsZXMqLCAqdXNlX2NvcHlyZWcqLAogICAgKmVuY29kaW5nKiBhbmQgKmVycm9ycyouICpjbGFzc19mYWN0b3J5KiBjYW4gYmUgdXNlZCB0byBjb250cm9sIGhvdyB0aGUgbWlzc2luZyBjbGFzcwogICAgZGVmaW5pdGlvbnMgYXJlIGNyZWF0ZWQuIElmIHNldCB0byBgYE5vbmVgYCwgYGBGYWtlQ2xhc3NGYWN0b3J5KCgpLCBGYWtlU3RyaWN0KWBgIHdpbGwgYmUKICAgIHVzZWQuICpzYWZlX21vZHVsZXMqIGNhbiBiZSBzZXQgdG8gYSBzZXQgb2Ygc3RyaW5ncyBvZiBtb2R1bGUgbmFtZXMsIHdoaWNoIHdpbGwgYmUKICAgIHJlZ2FyZGVkIGFzIHNhZmUgYnkgdGhlIHVucGlja2xpbmcgcHJvY2VzcywgbWVhbmluZyB0aGF0IGl0IHdpbGwgaW1wb3J0IG9iamVjdHMKICAgIGZyb20gdGhhdCBtb2R1bGUgaW5zdGVhZCBvZiBnZW5lcmF0aW5nIGZha2UgY2xhc3NlcyAodGhpcyBkb2VzIG5vdCBhcHBseSB0byBvYmplY3RzCiAgICBpbiBzdWJtb2R1bGVzKS4gKnVzZV9jb3B5cmVnKiBpcyBhIGJvb2xlYW4gdmFsdWUgaW5kaWNhdGluZyBpZiBpdCdzIGFsbG93ZWQgdG8KICAgIHVzZSBleHRlbnNpb25zIGZyb20gdGhlIHBpY2tsZSBleHRlbnNpb24gcmVnaXN0cnkgKGRvY3VtZW50ZWQgaW4gdGhlIDptb2Q6YGNvcHlyZWdgCiAgICBtb2R1bGUpLgoKICAgIEluIFB5dGhvbiAzLCB0aGUgb3B0aW9uYWwga2V5d29yZCBhcmd1bWVudHMgKmVuY29kaW5nKiBhbmQgKmVycm9ycyogY2FuIGJlIHVzZWQKICAgIHRvIGluZGljYXRlIGhvdyB0aGUgdW5waWNrbGVyIHNob3VsZCBkZWFsIHdpdGggcGlja2xlIHN0cmVhbXMgZ2VuZXJhdGVkIGluIHB5dGhvbgogICAgMiwgc3BlY2lmaWNhbGx5IGhvdyB0byBkZWFsIHdpdGggOC1iaXQgc3RyaW5nIGluc3RhbmNlcy4gSWYgc2V0IHRvICJieXRlcyIgaXQgd2lsbAogICAgbG9hZCB0aGVtIGFzIGJ5dGVzIG9iamVjdHMsIG90aGVyd2lzZSBpdCB3aWxsIGF0dGVtcHQgdG8gZGVjb2RlIHRoZW0gaW50byB1bmljb2RlCiAgICB1c2luZyB0aGUgZ2l2ZW4gKmVuY29kaW5nKiBhbmQgKmVycm9ycyogYXJndW1lbnRzLgoKICAgIFRoaXMgZnVuY3Rpb24gY2FuIGJlIHVzZWQgdG8gdW5waWNrbGUgdW50cnVzdGVkIGRhdGEgc2FmZWx5IHdpdGggdGhlIGRlZmF1bHQKICAgIGNsYXNzX2ZhY3Rvcnkgd2hlbiAqc2FmZV9tb2R1bGVzKiBpcyBlbXB0eSBhbmQgKnVzZV9jb3B5cmVnKiBpcyBGYWxzZS4KICAgIEl0IGluaGVyaXRzIGZyb20gOmNsYXNzOmBwaWNrbGUuVW5waWNrbGVyYC4gKEluIFB5dGhvbiAzIHRoaXMgaXMgYWN0dWFsbHkKICAgIGBgcGlja2xlLl9VbnBpY2tsZXJgYCkKCiAgICBJdCBzaG91bGQgYmUgbm90ZWQgdGhvdWdoIHRoYXQgd2hlbiB0aGUgdW5waWNrbGVyIHRyaWVzIHRvIGdldCBhIG5vbmV4aXN0ZW50CiAgICBhdHRyaWJ1dGUgb2YgYSBzYWZlIG1vZHVsZSwgYW4gOmV4YzpgQXR0cmlidXRlRXJyb3JgIHdpbGwgYmUgcmFpc2VkLgoKICAgIFRoaXMgaW5oZXJpdHMgZnJvbSA6Y2xhc3M6YEZha2VVbnBpY2tsZXJgCiAgICAiIiIKICAgIGRlZiBfX2luaXRfXyhzZWxmLCBmaWxlLCBjbGFzc19mYWN0b3J5PU5vbmUsIHNhZmVfbW9kdWxlcz0oKSwKICAgICAgICAgICAgICAgICB1c2VfY29weXJlZz1GYWxzZSwgZW5jb2Rpbmc9ImJ5dGVzIiwgZXJyb3JzPSJzdHJpY3QiKToKICAgICAgICBGYWtlVW5waWNrbGVyLl9faW5pdF9fKHNlbGYsIGZpbGUsIGNsYXNzX2ZhY3RvcnksIGVuY29kaW5nPWVuY29kaW5nLCBlcnJvcnM9ZXJyb3JzKQogICAgICAgICMgQSBzZXQgb2YgbW9kdWxlcyB3aGljaCBhcmUgc2FmZSB0byBsb2FkCiAgICAgICAgc2VsZi5zYWZlX21vZHVsZXMgPSBzZXQoc2FmZV9tb2R1bGVzKQogICAgICAgIHNlbGYudXNlX2NvcHlyZWcgPSB1c2VfY29weXJlZwoKICAgIGRlZiBmaW5kX2NsYXNzKHNlbGYsIG1vZHVsZSwgbmFtZSk6CiAgICAgICAgaWYgbW9kdWxlIGluIHNlbGYuc2FmZV9tb2R1bGVzOgogICAgICAgICAgICBfX2ltcG9ydF9fKG1vZHVsZSkKICAgICAgICAgICAgbW9kID0gc3lzLm1vZHVsZXNbbW9kdWxlXQogICAgICAgICAgICBpZiBub3QgaGFzYXR0cihtb2QsICJfX2FsbF9fIikgb3IgbmFtZSBpbiBtb2QuX19hbGxfXzoKICAgICAgICAgICAgICAgIGtsYXNzID0gZ2V0YXR0cihtb2QsIG5hbWUpCiAgICAgICAgICAgICAgICByZXR1cm4ga2xhc3MKCiAgICAgICAgcmV0dXJuIHNlbGYuY2xhc3NfZmFjdG9yeShuYW1lLCBtb2R1bGUpCgogICAgZGVmIGdldF9leHRlbnNpb24oc2VsZiwgY29kZSk6CiAgICAgICAgaWYgc2VsZi51c2VfY29weXJlZzoKICAgICAgICAgICAgcmV0dXJuIEZha2VVbnBpY2tsZXIuZ2V0X2V4dGVuc2lvbihzZWxmLCBjb2RlKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHJldHVybiBzZWxmLmNsYXNzX2ZhY3RvcnkoImV4dGVuc2lvbl9jb2RlX3swfSIuZm9ybWF0KGNvZGUpLCAiY29weXJlZyIpCgpjbGFzcyBTYWZlUGlja2xlcihwaWNrbGUuUGlja2xlciBpZiBQWTIgZWxzZSBwaWNrbGUuX1BpY2tsZXIpOgogICAgIiIiCiAgICBBIHBpY2tsZXIgd2hpY2ggY2FuIHJlcGlja2xlIG9iamVjdCBoaWVyYXJjaGllcyBjb250YWluaW5nIG9iamVjdHMgY3JlYXRlZCBieSBTYWZlVW5waWNrbGVyLgogICAgRHVlIHRvIHJlYXNvbnMgdW5rbm93biwgcHl0aG9ucyBwaWNrbGUgaW1wbGVtZW50YXRpb24gd2lsbCBub3JtYWxseSBjaGVjayBpZiBhIGdpdmVuIGNsYXNzCiAgICBhY3R1YWxseSBtYXRjaGVzIHdpdGggdGhlIG9iamVjdCBzcGVjaWZpZWQgYXQgdGhlIF9fbW9kdWxlX18gYW5kIF9fbmFtZV9fIG9mIHRoZSBjbGFzcy4gU2luY2UKICAgIHRoaXMgY2hlY2sgaXMgcGVyZm9ybWVkIHdpdGggb2JqZWN0IGlkZW50aXR5IGluc3RlYWQgb2Ygb2JqZWN0IGVxdWFsaXR5IHdlIGNhbm5vdCBmYWtlIHRoaXMgZnJvbQogICAgdGhlIGNsYXNzZXMgdGhlbXNlbHZlcywgYW5kIHdlIG5lZWQgdG8gb3ZlcnJpZGUgdGhlIG1ldGhvZCB1c2VkIGZvciBub3JtYWxseSBzYXZpbmcgY2xhc3Nlcy4KICAgICIiIgoKICAgIGRlZiBzYXZlX2dsb2JhbChzZWxmLCBvYmosIG5hbWU9Tm9uZSwgcGFjaz1Ob25lKToKICAgICAgICBpZiBpc2luc3RhbmNlKG9iaiwgRmFrZUNsYXNzVHlwZSk6CiAgICAgICAgICAgIGlmIFBZMjoKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUocGlja2xlLkdMT0JBTAogICAgICAgICAgICAgICAgICAgICAgICAgICArIG9iai5fX21vZHVsZV9fICsgJ1xuJyArIG9iai5fX25hbWVfXyArICdcbicpCiAgICAgICAgICAgIGVsaWYgc2VsZi5wcm90byA+PSA0OgogICAgICAgICAgICAgICAgc2VsZi5zYXZlKG9iai5fX21vZHVsZV9fKQogICAgICAgICAgICAgICAgc2VsZi5zYXZlKG9iai5fX25hbWVfXykKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUocGlja2xlLlNUQUNLX0dMT0JBTCkKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUocGlja2xlLkdMT0JBTAogICAgICAgICAgICAgICAgICAgICAgICAgICArIChvYmouX19tb2R1bGVfXyArICdcbicgKyBvYmouX19uYW1lX18gKyAnXG4nKS5kZWNvZGUoInV0Zi04IikpCiAgICAgICAgICAgIHNlbGYubWVtb2l6ZShvYmopCiAgICAgICAgICAgIHJldHVybgoKICAgICAgICBpZiBQWTI6CiAgICAgICAgICAgIHBpY2tsZS5QaWNrbGVyLnNhdmVfZ2xvYmFsKHNlbGYsIG9iaiwgbmFtZSkKICAgICAgICBlbHNlOgogICAgICAgICAgICBzdXBlcigpLnNhdmVfZ2xvYmFsKHNlbGYsIG9iaiwgbmFtZSkKCiMgdGhlIG1haW4gQVBJCgpkZWYgbG9hZChmaWxlLCBjbGFzc19mYWN0b3J5PU5vbmUsIGVuY29kaW5nPSJieXRlcyIsIGVycm9ycz0iZXJyb3JzIik6CiAgICAiIiIKICAgIFJlYWQgYSBwaWNrbGVkIG9iamVjdCByZXByZXNlbnRhdGlvbiBmcm9tIHRoZSBvcGVuIGJpbmFyeSA6dGVybTpgZmlsZSBvYmplY3RgICpmaWxlKgogICAgYW5kIHJldHVybiB0aGUgcmVjb25zdGl0dXRkZWQgb2JqZWN0IGhpZXJhcmNoeSBzcGVjaWZpZWQgdGhlcmVpbiwgZ2VuZXJhdGluZwogICAgYW55IG1pc3NpbmcgY2xhc3MgZGVmaW5pdGlvbnMgYXQgcnVudGltZS4gVGhpcyBpcyBlcXVpdmFsZW50IHRvCiAgICBgYEZha2VVbnBpY2tsZXIoZmlsZSkubG9hZCgpYGAuCgogICAgVGhlIG9wdGlvbmFsIGtleXdvcmQgYXJndW1lbnRzIGFyZSAqY2xhc3NfZmFjdG9yeSosICplbmNvZGluZyogYW5kICplcnJvcnMqLgogICAgKmNsYXNzX2ZhY3RvcnkqIGNhbiBiZSB1c2VkIHRvIGNvbnRyb2wgaG93IHRoZSBtaXNzaW5nIGNsYXNzIGRlZmluaXRpb25zIGFyZQogICAgY3JlYXRlZC4gSWYgc2V0IHRvIGBgTm9uZWBgLCBgYEZha2VDbGFzc0ZhY3Rvcnkoe30sICdzdHJpY3QnKWBgIHdpbGwgYmUgdXNlZC4KCiAgICBJbiBQeXRob24gMywgdGhlIG9wdGlvbmFsIGtleXdvcmQgYXJndW1lbnRzICplbmNvZGluZyogYW5kICplcnJvcnMqIGNhbiBiZSB1c2VkCiAgICB0byBpbmRpY2F0ZSBob3cgdGhlIHVucGlja2xlciBzaG91bGQgZGVhbCB3aXRoIHBpY2tsZSBzdHJlYW1zIGdlbmVyYXRlZCBpbiBweXRob24KICAgIDIsIHNwZWNpZmljYWxseSBob3cgdG8gZGVhbCB3aXRoIDgtYml0IHN0cmluZyBpbnN0YW5jZXMuIElmIHNldCB0byAiYnl0ZXMiIGl0IHdpbGwKICAgIGxvYWQgdGhlbSBhcyBieXRlcyBvYmplY3RzLCBvdGhlcndpc2UgaXQgd2lsbCBhdHRlbXB0IHRvIGRlY29kZSB0aGVtIGludG8gdW5pY29kZQogICAgdXNpbmcgdGhlIGdpdmVuICplbmNvZGluZyogYW5kICplcnJvcnMqIGFyZ3VtZW50cy4KCiAgICBUaGlzIGZ1bmN0aW9uIHNob3VsZCBvbmx5IGJlIHVzZWQgdG8gdW5waWNrbGUgdHJ1c3RlZCBkYXRhLgogICAgIiIiCiAgICByZXR1cm4gRmFrZVVucGlja2xlcihmaWxlLCBjbGFzc19mYWN0b3J5LCBlbmNvZGluZz1lbmNvZGluZywgZXJyb3JzPWVycm9ycykubG9hZCgp"
        <nul set /p="CgpkZWYgbG9hZHMoc3RyaW5nLCBjbGFzc19mYWN0b3J5PU5vbmUsIGVuY29kaW5nPSJieXRlcyIsIGVycm9ycz0iZXJyb3JzIik6CiAgICAiIiIKICAgIFNpbWppbGFyIHRvIDpmdW5jOmBsb2FkYCwgYnV0IHRha2VzIGFuIDgtYml0IHN0cmluZyAoYnl0ZXMgaW4gUHl0aG9uIDMsIHN0ciBpbiBQeXRob24gMikKICAgIGFzIGl0cyBmaXJzdCBhcmd1bWVudCBpbnN0ZWFkIG9mIGEgYmluYXJ5IDp0ZXJtOmBmaWxlIG9iamVjdGAuCiAgICAiIiIKICAgIHJldHVybiBGYWtlVW5waWNrbGVyKFN0cmluZ0lPKHN0cmluZyksIGNsYXNzX2ZhY3RvcnksCiAgICAgICAgICAgICAgICAgICAgICAgICBlbmNvZGluZz1lbmNvZGluZywgZXJyb3JzPWVycm9ycykubG9hZCgpCgpkZWYgc2FmZV9sb2FkKGZpbGUsIGNsYXNzX2ZhY3Rvcnk9Tm9uZSwgc2FmZV9tb2R1bGVzPSgpLCB1c2VfY29weXJlZz1GYWxzZSwKICAgICAgICAgICAgICBlbmNvZGluZz0iYnl0ZXMiLCBlcnJvcnM9ImVycm9ycyIpOgogICAgIiIiCiAgICBSZWFkIGEgcGlja2xlZCBvYmplY3QgcmVwcmVzZW50YXRpb24gZnJvbSB0aGUgb3BlbiBiaW5hcnkgOnRlcm06YGZpbGUgb2JqZWN0YCAqZmlsZSoKICAgIGFuZCByZXR1cm4gdGhlIHJlY29uc3RpdHV0ZGVkIG9iamVjdCBoaWVyYXJjaHkgc3BlY2lmaWVkIHRoZXJlaW4sIHN1YnN0aXR1dGluZyBhbnkKICAgIGNsYXNzIGRlZmluaXRpb25zIGJ5IGZha2UgY2xhc3NlcywgZW5zdXJpbmcgc2FmZXR5IGluIHRoZSB1bnBpY2tsaW5nIHByb2Nlc3MuCiAgICBUaGlzIGlzIGVxdWl2YWxlbnQgdG8gYGBTYWZlVW5waWNrbGVyKGZpbGUpLmxvYWQoKWBgLgoKICAgIFRoZSBvcHRpb25hbCBrZXl3b3JkIGFyZ3VtZW50cyBhcmUgKmNsYXNzX2ZhY3RvcnkqLCAqc2FmZV9tb2R1bGVzKiwgKnVzZV9jb3B5cmVnKiwKICAgICplbmNvZGluZyogYW5kICplcnJvcnMqLiAqY2xhc3NfZmFjdG9yeSogY2FuIGJlIHVzZWQgdG8gY29udHJvbCBob3cgdGhlIG1pc3NpbmcgY2xhc3MKICAgIGRlZmluaXRpb25zIGFyZSBjcmVhdGVkLiBJZiBzZXQgdG8gYGBOb25lYGAsIGBgRmFrZUNsYXNzRmFjdG9yeSh7fSwgJ3N0cmljdCcpYGAgd2lsbCBiZQogICAgdXNlZC4gKnNhZmVfbW9kdWxlcyogY2FuIGJlIHNldCB0byBhIHNldCBvZiBzdHJpbmdzIG9mIG1vZHVsZSBuYW1lcywgd2hpY2ggd2lsbCBiZQogICAgcmVnYXJkZWQgYXMgc2FmZSBieSB0aGUgdW5waWNrbGluZyBwcm9jZXNzLCBtZWFuaW5nIHRoYXQgaXQgd2lsbCBpbXBvcnQgb2JqZWN0cwogICAgZnJvbSB0aGF0IG1vZHVsZSBpbnN0ZWFkIG9mIGdlbmVyYXRpbmcgZmFrZSBjbGFzc2VzICh0aGlzIGRvZXMgbm90IGFwcGx5IHRvIG9iamVjdHMKICAgIGluIHN1Ym1vZHVsZXMpLiAqdXNlX2NvcHlyZWcqIGlzIGEgYm9vbGVhbiB2YWx1ZSBpbmRpY2F0aW5nIGlmIGl0J3MgYWxsb3dlZCB0bwogICAgdXNlIGV4dGVuc2lvbnMgZnJvbSB0aGUgcGlja2xlIGV4dGVuc2lvbiByZWdpc3RyeSAoZG9jdW1lbnRlZCBpbiB0aGUgOm1vZDpgY29weXJlZ2AKICAgIG1vZHVsZSkuCgogICAgSW4gUHl0aG9uIDMsIHRoZSBvcHRpb25hbCBrZXl3b3JkIGFyZ3VtZW50cyAqZW5jb2RpbmcqIGFuZCAqZXJyb3JzKiBjYW4gYmUgdXNlZAogICAgdG8gaW5kaWNhdGUgaG93IHRoZSB1bnBpY2tsZXIgc2hvdWxkIGRlYWwgd2l0aCBwaWNrbGUgc3RyZWFtcyBnZW5lcmF0ZWQgaW4gcHl0aG9uCiAgICAyLCBzcGVjaWZpY2FsbHkgaG93IHRvIGRlYWwgd2l0aCA4LWJpdCBzdHJpbmcgaW5zdGFuY2VzLiBJZiBzZXQgdG8gImJ5dGVzIiBpdCB3aWxsCiAgICBsb2FkIHRoZW0gYXMgYnl0ZXMgb2JqZWN0cywgb3RoZXJ3aXNlIGl0IHdpbGwgYXR0ZW1wdCB0byBkZWNvZGUgdGhlbSBpbnRvIHVuaWNvZGUKICAgIHVzaW5nIHRoZSBnaXZlbiAqZW5jb2RpbmcqIGFuZCAqZXJyb3JzKiBhcmd1bWVudHMuCgogICAgVGhpcyBmdW5jdGlvbiBjYW4gYmUgdXNlZCB0byB1bnBpY2tsZSB1bnRydXN0ZWQgZGF0YSBzYWZlbHkgd2l0aCB0aGUgZGVmYXVsdAogICAgY2xhc3NfZmFjdG9yeSB3aGVuICpzYWZlX21vZHVsZXMqIGlzIGVtcHR5IGFuZCAqdXNlX2NvcHlyZWcqIGlzIEZhbHNlLgogICAgIiIiCiAgICByZXR1cm4gU2FmZVVucGlja2xlcihmaWxlLCBjbGFzc19mYWN0b3J5LCBzYWZlX21vZHVsZXMsIHVzZV9jb3B5cmVnLAogICAgICAgICAgICAgICAgICAgICAgICAgZW5jb2Rpbmc9ZW5jb2RpbmcsIGVycm9ycz1lcnJvcnMpLmxvYWQoKQoKZGVmIHNhZmVfbG9hZHMoc3RyaW5nLCBjbGFzc19mYWN0b3J5PU5vbmUsIHNhZmVfbW9kdWxlcz0oKSwgdXNlX2NvcHlyZWc9RmFsc2UsCiAgICAgICAgICAgICAgIGVuY29kaW5nPSJieXRlcyIsIGVycm9ycz0iZXJyb3JzIik6CiAgICAiIiIKICAgIFNpbWlsYXIgdG8gOmZ1bmM6YHNhZmVfbG9hZGAsIGJ1dCB0YWtlcyBhbiA4LWJpdCBzdHJpbmcgKGJ5dGVzIGluIFB5dGhvbiAzLCBzdHIgaW4gUHl0aG9uIDIpCiAgICBhcyBpdHMgZmlyc3QgYXJndW1lbnQgaW5zdGVhZCBvZiBhIGJpbmFyeSA6dGVybTpgZmlsZSBvYmplY3RgLgogICAgIiIiCiAgICByZXR1cm4gU2FmZVVucGlja2xlcihTdHJpbmdJTyhzdHJpbmcpLCBjbGFzc19mYWN0b3J5LCBzYWZlX21vZHVsZXMsIHVzZV9jb3B5cmVnLAogICAgICAgICAgICAgICAgICAgICAgICAgZW5jb2Rpbmc9ZW5jb2RpbmcsIGVycm9ycz1lcnJvcnMpLmxvYWQoKQoKZGVmIHNhZmVfZHVtcChvYmosIGZpbGUsIHByb3RvY29sPXBpY2tsZS5ISUdIRVNUX1BST1RPQ09MKToKICAgICIiIgogICAgQSBjb252ZW5pZW5jZSBmdW5jdGlvbiB3cmFwcGluZyBTYWZlUGlja2xlci4gSXQgZnVuY3Rpb25zIHNpbWlsYXJseSB0byBwaWNrbGUuZHVtcAogICAgIiIiCiAgICBTYWZlUGlja2xlcihmaWxlLCBwcm90b2NvbCkuZHVtcChvYmopCgpkZWYgc2FmZV9kdW1wcyhvYmosIHByb3RvY29sPXBpY2tsZS5ISUdIRVNUX1BST1RPQ09MKToKICAgICIiIgogICAgQSBjb252ZW5pZW5jZSBmdW5jdGlvbiB3cmFwcGluZyBTYWZlUGlja2xlci4gSXQgZnVuY3Rpb25zIHNpbWlsYXJseSB0byBwaWNrbGUuZHVtcHMKICAgICIiIgogICAgZmlsZSA9IFN0cmluZ0lPKCkKICAgIFNhZmVQaWNrbGVyKGZpbGUsIHByb3RvY29sKS5kdW1wKG9iaikKICAgIHJldHVybiBmaWxlLmdldHZhbHVlKCkKCmRlZiBmYWtlX3BhY2thZ2UobmFtZSk6CiAgICAiIiIKICAgIE1vdW50cyBhIGZha2UgcGFja2FnZSB0cmVlIHdpdGggdGhlIG5hbWUgKm5hbWUqLiBUaGlzIGNhdXNlcyBhbnkgYXR0ZW1wdCB0byBpbXBvcnQKICAgIG1vZHVsZSAqbmFtZSosIGF0dHJpYnV0ZXMgb2YgdGhlIG1vZHVsZSBvciBzdWJtb2R1bGVzIHdpbGwgcmV0dXJuIGEgOmNsYXNzOmBGYWtlUGFja2FnZWAKICAgIGluc3RhbmNlIHdoaWNoIGltcGxlbWVudHMgdGhlIHNhbWUgYmVoYXZpb3VyLiBUaGVzZSA6Y2xhc3M6YEZha2VQYWNrYWdlYCBpbnN0YW5jZXMgY29tcGFyZQogICAgcHJvcGVybHkgd2l0aCA6Y2xhc3M6YEZha2VDbGFzc1R5cGVgIGluc3RhbmNlcyBhbGxvd2luZyB5b3UgdG8gY29kZSB1c2luZyBGYWtlUGFja2FnZXMgYXMKICAgIGlmIHRoZSBtb2R1bGVzIGFuZCB0aGVpciBhdHRyaWJ1dGVzIGFjdHVhbGx5IGV4aXN0ZWQuCgogICAgVGhpcyBpcyBpbXBsZW1lbnRlZCBieSBjcmVhdGluZyBhIDpjbGFzczpgRmFrZVBhY2thZ2VMb2FkZXJgIGluc3RhbmNlIHdpdGggcm9vdCAqbmFtZSoKICAgIGFuZCBpbnNlcnRpbmcgaXQgaW4gdGhlIGZpcnN0IHNwb3QgaW4gOmRhdGE6YHN5cy5tZXRhX3BhdGhgLiBUaGlzIGVuc3VyZXMgdGhhdCBpbXBvcnRpbmcgdGhlCiAgICBtb2R1bGUgYW5kIHN1Ym1vZHVsZXMgd2lsbCB3b3JrIHByb3Blcmx5LiBGdXJ0aGVyIHRoZSA6Y2xhc3M6YEZha2VQYWNrYWdlYCBpbnN0YW5jZXMgdGFrZQogICAgY2FyZSBvZiBnZW5lcmF0aW5nIHN1Ym1vZHVsZXMgYXMgYXR0cmlidXRlcyBvbiByZXF1ZXN0LgoKICAgIElmIGEgZmFrZSBwYWNrYWdlIHRyZWUgd2l0aCB0aGUgc2FtZSAqbmFtZSogaXMgYWxyZWFkeSByZWdpc3RlcmVkLCBubyBuZXcgZmFrZSBwYWNrYWdlCiAgICB0cmVlIHdpbGwgYmUgbW91bnRlZC4KCiAgICBUaGlzIHJldHVybnMgdGhlIDpjbGFzczpgRmFrZVBhY2thZ2VgIGluc3RhbmNlICpuYW1lKi4KICAgICIiIgogICAgaWYgbmFtZSBpbiBzeXMubW9kdWxlcyBhbmQgaXNpbnN0YW5jZShzeXMubW9kdWxlc1tuYW1lXSwgRmFrZVBhY2thZ2UpOgogICAgICAgIHJldHVybiBzeXMubW9kdWxlc1tuYW1lXQogICAgZWxzZToKICAgICAgICBsb2FkZXIgPSBGYWtlUGFja2FnZUxvYWRlcihuYW1lKQogICAgICAgIHN5cy5tZXRhX3BhdGguaW5zZXJ0KDAsIGxvYWRlcikKICAgICAgICByZXR1cm4gX19pbXBvcnRfXyhuYW1lKQoKZGVmIHJlbW92ZV9mYWtlX3BhY2thZ2UobmFtZSk6CiAgICAiIiIKICAgIFJlbW92ZXMgdGhlIGZha2UgcGFja2FnZSB0cmVlIG1vdW50ZWQgYXQgKm5hbWUqLgoKICAgIFRoaXMgd29ya3MgYnkgZmlyc3QgbG9va2luZyBmb3IgYW55IEZha2VQYWNrYWdlTG9hZGVycyBpbiA6ZGF0YTpgc3lzLnBhdGhgCiAgICB3aXRoIHRoZWlyIHJvb3Qgc2V0IHRvICpuYW1lKiBhbmQgcmVtb3ZpbmcgdGhlbSBmcm9tIHN5cy5wYXRoLiBOZXh0IGl0IHdpbGwKICAgIGZpbmQgdGhlIHRvcC1sZXZlbCA6Y2xhc3M6YEZha2VQYWNrYWdlYCBpbnN0YW5jZSAqbmFtZSogYW5kIGZyb20gdGhpcyBwb2ludAogICAgdHJhdmVyc2UgdGhlIHRyZWUgb2YgY3JlYXRlZCBzdWJtb2R1bGVzLCByZW1vdmluZyB0aGVtIGZyb20gOmRhdGE6YHN5cy5wYXRoYAogICAgYW5kIHJlbW92aW5nIHRoZWlyIGF0dHJpYnV0ZXMuIEFmdGVyIHRoaXMgdGhlIG1vZHVsZXMgYXJlIG5vdCByZWdpc3RlcmVkCiAgICBhbnltb3JlIGFuZCBpZiB0aGV5IGFyZSBub3QgcmVmZXJlbmNlZCBmcm9tIHVzZXIgY29kZSBhbnltb3JlIHRoZXkgd2lsbCBiZQogICAgZ2FyYmFnZSBjb2xsZWN0ZWQuCgogICAgSWYgbm8gZmFrZSBwYWNrYWdlIHRyZWUgKm5hbWUqIGV4aXN0cyBhIDpleGM6YFZhbHVlRXJyb3JgIHdpbGwgYmUgcmFpc2VkLgogICAgIiIiCgogICAgIyBHZXQgdGhlIHBhY2thZ2UgZW50cnkgdmlhIGl0cyBlbnRyeSBpbiBzeXMubW9kdWxlcwogICAgcGFja2FnZSA9IHN5cy5tb2R1bGVzLmdldChuYW1lLCBOb25lKQogICAgaWYgcGFja2FnZSBpcyBOb25lOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIk5vIGZha2UgcGFja2FnZSB3aXRoIHRoZSBuYW1lIHswfSBmb3VuZCIuZm9ybWF0KG5hbWUpKQoKICAgIGlmIG5vdCBpc2luc3RhbmNlKHBhY2thZ2UsIEZha2VQYWNrYWdlKToKICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCJUaGUgbW9kdWxlIHswfSBpcyBub3QgYSBmYWtlIHBhY2thZ2UiLmZvcm1hdChuYW1lKSkKCiAgICAjIEF0dGVtcHQgdG8gcmVtb3ZlIHRoZSBsb2FkZXIgZnJvbSBzeXMubWV0YV9wYXRoCgogICAgbG9hZGVycyA9IFtpIGZvciBpIGluIHN5cy5tZXRhX3BhdGggaWYgaXNpbnN0YW5jZShpLCBGYWtlUGFja2FnZUxvYWRlcikgYW5kIGkucm9vdCA9PSBuYW1lXQogICAgZm9yIGxvYWRlciBpbiBsb2FkZXJzOgogICAgICAgIHN5cy5tZXRhX3BhdGgucmVtb3ZlKGxvYWRlcikKCiAgICAjIFJlbW92ZSBhbGwgbW9kdWxlIGFuZCBzdWJtb2R1bGUgZW50cmllcyBmcm9tIHN5cy5tb2R1bGVzCiAgICBwYWNrYWdlLl9yZW1vdmUoKQoKICAgICMg"
        <nul set /p="SXQgaXMgaW1wb3NzaWJsZSB0byBraWxsIHJlZmVyZW5jZXMgdG8gdGhlIG1vZHVsZXMsIGJ1dCBhbGwgdHJhY2VzCiAgICAjIG9mIGl0IGhhdmUgYmVlbiByZW1vdmVkIGZyb20gdGhlIGltcG9ydCBtYWNoaW5lcnkgYW5kIHRoZSBzdWJtb2R1bGUKICAgICMgdHJlZSBzdHJ1Y3R1cmUgaGFzIGJlZW4gYnJva2VuIHVwLgojIENvcHlyaWdodCAoYykgMjAxNS0yMDI0IENlbnNvcmVkVXNlcm5hbWUKIwojIFBlcm1pc3Npb24gaXMgaGVyZWJ5IGdyYW50ZWQsIGZyZWUgb2YgY2hhcmdlLCB0byBhbnkgcGVyc29uIG9idGFpbmluZyBhIGNvcHkKIyBvZiB0aGlzIHNvZnR3YXJlIGFuZCBhc3NvY2lhdGVkIGRvY3VtZW50YXRpb24gZmlsZXMgKHRoZSAiU29mdHdhcmUiKSwgdG8gZGVhbAojIGluIHRoZSBTb2Z0d2FyZSB3aXRob3V0IHJlc3RyaWN0aW9uLCBpbmNsdWRpbmcgd2l0aG91dCBsaW1pdGF0aW9uIHRoZSByaWdodHMKIyB0byB1c2UsIGNvcHksIG1vZGlmeSwgbWVyZ2UsIHB1Ymxpc2gsIGRpc3RyaWJ1dGUsIHN1YmxpY2Vuc2UsIGFuZC9vciBzZWxsCiMgY29waWVzIG9mIHRoZSBTb2Z0d2FyZSwgYW5kIHRvIHBlcm1pdCBwZXJzb25zIHRvIHdob20gdGhlIFNvZnR3YXJlIGlzCiMgZnVybmlzaGVkIHRvIGRvIHNvLCBzdWJqZWN0IHRvIHRoZSBmb2xsb3dpbmcgY29uZGl0aW9uczoKIwojIFRoZSBhYm92ZSBjb3B5cmlnaHQgbm90aWNlIGFuZCB0aGlzIHBlcm1pc3Npb24gbm90aWNlIHNoYWxsIGJlIGluY2x1ZGVkIGluCiMgYWxsIGNvcGllcyBvciBzdWJzdGFudGlhbCBwb3J0aW9ucyBvZiB0aGUgU29mdHdhcmUuCiMKIyBUSEUgU09GVFdBUkUgSVMgUFJPVklERUQgIkFTIElTIiwgV0lUSE9VVCBXQVJSQU5UWSBPRiBBTlkgS0lORCwgRVhQUkVTUyBPUgojIElNUExJRUQsIElOQ0xVRElORyBCVVQgTk9UIExJTUlURUQgVE8gVEhFIFdBUlJBTlRJRVMgT0YgTUVSQ0hBTlRBQklMSVRZLAojIEZJVE5FU1MgRk9SIEEgUEFSVElDVUxBUiBQVVJQT1NFIEFORCBOT05JTkZSSU5HRU1FTlQuIElOIE5PIEVWRU5UIFNIQUxMIFRIRQojIEFVVEhPUlMgT1IgQ09QWVJJR0hUIEhPTERFUlMgQkUgTElBQkxFIEZPUiBBTlkgQ0xBSU0sIERBTUFHRVMgT1IgT1RIRVIKIyBMSUFCSUxJVFksIFdIRVRIRVIgSU4gQU4gQUNUSU9OIE9GIENPTlRSQUNULCBUT1JUIE9SIE9USEVSV0lTRSwgQVJJU0lORyBGUk9NLAojIE9VVCBPRiBPUiBJTiBDT05ORUNUSU9OIFdJVEggVEhFIFNPRlRXQVJFIE9SIFRIRSBVU0UgT1IgT1RIRVIgREVBTElOR1MgSU4gVEhFCiMgU09GVFdBUkUuCgojIFRoaXMgbW9kdWxlIGhvbGRzIHNvbWUgc3BlY2lhbCBjbGFzc2VzIGFuZCBzaG9ydGhhbmQgZnVuY3Rpb25zIGZvciBzdXBwb3J0IG9mIHJlbnB5IGNvbXBhdGlibGl0eS4KIyBUaGV5J3JlIHNlcGFyYXRlIHNvIHRoZXJlIHdpbGwgYmUgbGVzcyBjb2RlIGR1cGxpY2F0aW9uLCBzaW1wbGVyIGRlcGVuZGVuY2llcyBiZXR3ZWVuIGZpbGVzIGFuZAojIHRvIGF2b2lkIG1pZGRsZS1vZi1maWxlIGltcG9ydHMuCgppbXBvcnQgbWFnaWMKbWFnaWMuZmFrZV9wYWNrYWdlKCJyZW5weSIpCmltcG9ydCByZW5weSAgIyBub3FhCgoKIyB0aGVzZSBuYW1lZCBjbGFzc2VzIG5lZWQgc29tZSBzcGVjaWFsIGhhbmRsaW5nIGZvciB1cyB0byBiZSBhYmxlIHRvIHJlY29uc3RydWN0IHJlbidweSBBU1RzIGZyb20KIyBwaWNrbGVzClNQRUNJQUxfQ0xBU1NFUyA9IFtzZXQsIGZyb3plbnNldF0KCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIFB5RXhwcihtYWdpYy5GYWtlU3RyaWN0LCB1bmljb2RlKToKICAgIF9fbW9kdWxlX18gPSAicmVucHkuYXN0IgoKICAgIGRlZiBfX25ld19fKGNscywgcywgZmlsZW5hbWUsIGxpbmVudW1iZXIsIHB5PU5vbmUpOgogICAgICAgIHNlbGYgPSB1bmljb2RlLl9fbmV3X18oY2xzLCBzKQogICAgICAgIHNlbGYuZmlsZW5hbWUgPSBmaWxlbmFtZQogICAgICAgIHNlbGYubGluZW51bWJlciA9IGxpbmVudW1iZXIKICAgICAgICBzZWxmLnB5ID0gcHkKICAgICAgICByZXR1cm4gc2VsZgoKICAgIGRlZiBfX2dldG5ld2FyZ3NfXyhzZWxmKToKICAgICAgICBpZiBzZWxmLnB5IGlzIG5vdCBOb25lOgogICAgICAgICAgICByZXR1cm4gdW5pY29kZShzZWxmKSwgc2VsZi5maWxlbmFtZSwgc2VsZi5saW5lbnVtYmVyLCBzZWxmLnB5CiAgICAgICAgZWxzZToKICAgICAgICAgICAgcmV0dXJuIHVuaWNvZGUoc2VsZiksIHNlbGYuZmlsZW5hbWUsIHNlbGYubGluZW51bWJlcgoKCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIFB5Q29kZShtYWdpYy5GYWtlU3RyaWN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkuYXN0IgoKICAgIGRlZiBfX3NldHN0YXRlX18oc2VsZiwgc3RhdGUpOgogICAgICAgIGlmIGxlbihzdGF0ZSkgPT0gNDoKICAgICAgICAgICAgKF8sIHNlbGYuc291cmNlLCBzZWxmLmxvY2F0aW9uLCBzZWxmLm1vZGUpID0gc3RhdGUKICAgICAgICAgICAgc2VsZi5weSA9IE5vbmUKICAgICAgICBlbHNlOgogICAgICAgICAgICAoXywgc2VsZi5zb3VyY2UsIHNlbGYubG9jYXRpb24sIHNlbGYubW9kZSwgc2VsZi5weSkgPSBzdGF0ZQogICAgICAgIHNlbGYuYnl0ZWNvZGUgPSBOb25lCgoKQFNQRUNJQUxfQ0xBU1NFUy5hcHBlbmQKY2xhc3MgU2VudGluZWwobWFnaWMuRmFrZVN0cmljdCwgb2JqZWN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkub2JqZWN0IgoKICAgIGRlZiBfX25ld19fKGNscywgbmFtZSk6CiAgICAgICAgb2JqID0gb2JqZWN0Ll9fbmV3X18oY2xzKQogICAgICAgIG9iai5uYW1lID0gbmFtZQogICAgICAgIHJldHVybiBvYmoKCgojIFRoZXNlIHVzZWQgdG8gbGl2ZSBpbiByZW5weS5weXRob24uIFRoZXkgc3RhcnRlZCBhcHBlYXJpbmcgaW4gQVNUcyBhZnRlciByZW4ncHkgc3dpdGNoZWQgZnJvbQojIHB1dHRpbmcgdGhlIHVucGFyc2VkIGNvbnRlbnRzIG9mIGEgdXNlciBzdGF0ZW1lbnQgaW50byB0aGUgQVNUIHRvIHB1dHRpbmcgdGhlIHBhcnNlZCByZXN1bHQsCiMgb3Igd2hlbiBwZW9wbGUgZGVmaW5lIGN1c3RvbSBBU1Qgbm9kZXMgaW4gcmVuJ3B5IGZpbGVzLgpAU1BFQ0lBTF9DTEFTU0VTLmFwcGVuZApjbGFzcyBSZXZlcnRhYmxlTGlzdChtYWdpYy5GYWtlU3RyaWN0LCBsaXN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkucHl0aG9uIgogICAgZGVmIF9fbmV3X18oY2xzKToKICAgICAgICByZXR1cm4gbGlzdC5fX25ld19fKGNscykKCgpAU1BFQ0lBTF9DTEFTU0VTLmFwcGVuZApjbGFzcyBSZXZlcnRhYmxlRGljdChtYWdpYy5GYWtlU3RyaWN0LCBkaWN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkucHl0aG9uIgogICAgZGVmIF9fbmV3X18oY2xzKToKICAgICAgICByZXR1cm4gZGljdC5fX25ld19fKGNscykKCgpAU1BFQ0lBTF9DTEFTU0VTLmFwcGVuZApjbGFzcyBSZXZlcnRhYmxlU2V0KG1hZ2ljLkZha2VTdHJpY3QsIHNldCk6CiAgICBfX21vZHVsZV9fID0gInJlbnB5LnB5dGhvbiIKICAgIGRlZiBfX25ld19fKGNscyk6CiAgICAgICAgcmV0dXJuIHNldC5fX25ld19fKGNscykKCiAgICBkZWYgX19zZXRzdGF0ZV9fKHNlbGYsIHN0YXRlKToKICAgICAgICBpZiBpc2luc3RhbmNlKHN0YXRlLCB0dXBsZSk6CiAgICAgICAgICAgIHNlbGYudXBkYXRlKHN0YXRlWzBdLmtleXMoKSkKICAgICAgICBlbHNlOgogICAgICAgICAgICBzZWxmLnVwZGF0ZShzdGF0ZSkKCgojIEJ1dCBzaW5jZSA3LjUgdGhleSBsaXZlIGluIHJlbnB5LnJldmVydGFibGUsIHNvIHdlIGhhdmUgYm90aApAU1BFQ0lBTF9DTEFTU0VTLmFwcGVuZApjbGFzcyBSZXZlcnRhYmxlTGlzdChtYWdpYy5GYWtlU3RyaWN0LCBsaXN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkucmV2ZXJ0YWJsZSIKICAgIGRlZiBfX25ld19fKGNscyk6CiAgICAgICAgcmV0dXJuIGxpc3QuX19uZXdfXyhjbHMpCgoKQFNQRUNJQUxfQ0xBU1NFUy5hcHBlbmQKY2xhc3MgUmV2ZXJ0YWJsZURpY3QobWFnaWMuRmFrZVN0cmljdCwgZGljdCk6CiAgICBfX21vZHVsZV9fID0gInJlbnB5LnJldmVydGFibGUiCiAgICBkZWYgX19uZXdfXyhjbHMpOgogICAgICAgIHJldHVybiBkaWN0Ll9fbmV3X18oY2xzKQoKCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIFJldmVydGFibGVTZXQobWFnaWMuRmFrZVN0cmljdCwgc2V0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkucmV2ZXJ0YWJsZSIKICAgIGRlZiBfX25ld19fKGNscyk6CiAgICAgICAgcmV0dXJuIHNldC5fX25ld19fKGNscykKCiAgICBkZWYgX19zZXRzdGF0ZV9fKHNlbGYsIHN0YXRlKToKICAgICAgICBpZiBpc2luc3RhbmNlKHN0YXRlLCB0dXBsZSk6CiAgICAgICAgICAgIHNlbGYudXBkYXRlKHN0YXRlWzBdLmtleXMoKSkKICAgICAgICBlbHNlOgogICAgICAgICAgICBzZWxmLnVwZGF0ZShzdGF0ZSkKCgpDTEFTU19GQUNUT1JZID0gbWFnaWMuRmFrZUNsYXNzRmFjdG9yeShTUEVDSUFMX0NMQVNTRVMsIG1hZ2ljLkZha2VTdHJpY3QpCgoKZGVmIHBpY2tsZV9zYWZlX2xvYWRzKGJ1ZmZlcik6CiAgICByZXR1cm4gbWFnaWMuc2FmZV9sb2FkcyhidWZmZXIsIENMQVNTX0ZBQ1RPUlksIHsiX2FzdCIsICJjb2xsZWN0aW9ucyJ9KQoKCmRlZiBwaWNrbGVfc2FmZV9kdW1wcyhidWZmZXIpOgogICAgcmV0dXJuIG1hZ2ljLnNhZmVfZHVtcHMoYnVmZmVyKQoKCmRlZiBwaWNrbGVfc2FmZV9kdW1wKGJ1ZmZlciwgb3V0ZmlsZSk6CiAgICByZXR1cm4gbWFnaWMuc2FmZV9kdW1wKGJ1ZmZlciwgb3V0ZmlsZSkKCgpkZWYgcGlja2xlX2xvYWRzKGJ1ZmZlcik6CiAgICByZXR1cm4gbWFnaWMubG9hZHMoYnVmZmVyLCBDTEFTU19GQUNUT1JZKQojIENvcHlyaWdodCAoYykgMjAxNC0yMDI0IENlbnNvcmVkVXNlcm5hbWUKIwojIFBlcm1pc3Npb24gaXMgaGVyZWJ5IGdyYW50ZWQsIGZyZWUgb2YgY2hhcmdlLCB0byBhbnkgcGVyc29uIG9idGFpbmluZyBhIGNvcHkKIyBvZiB0aGlzIHNvZnR3YXJlIGFuZCBhc3NvY2lhdGVkIGRvY3VtZW50YXRpb24gZmlsZXMgKHRoZSAiU29mdHdhcmUiKSwgdG8gZGVhbAojIGluIHRoZSBTb2Z0d2FyZSB3aXRob3V0IHJlc3RyaWN0aW9uLCBpbmNsdWRpbmcgd2l0aG91dCBsaW1pdGF0aW9uIHRoZSByaWdodHMKIyB0byB1c2UsIGNvcHksIG1vZGlmeSwgbWVyZ2UsIHB1Ymxpc2gsIGRpc3RyaWJ1dGUsIHN1YmxpY2Vuc2UsIGFuZC9vciBzZWxsCiMgY29waWVzIG9mIHRoZSBTb2Z0d2FyZSwgYW5kIHRvIHBlcm1pdCBwZXJzb25zIHRvIHdob20gdGhlIFNvZnR3YXJlIGlzCiMgZnVybmlzaGVkIHRvIGRvIHNvLCBzdWJqZWN0IHRvIHRoZSBmb2xsb3dpbmcgY29uZGl0aW9uczoKIwojIFRoZSBhYm92ZSBjb3B5cmlnaHQgbm90aWNlIGFuZCB0aGlzIHBlcm1pc3Npb24gbm90aWNlIHNoYWxsIGJlIGluY2x1ZGVkIGluCiMgYWxsIGNvcGllcyBvciBzdWJzdGFudGlhbCBwb3J0aW9ucyBvZiB0aGUgU29mdHdhcmUuCiMKIyBUSEUgU09GVFdBUkUgSVMgUFJPVklERUQgIkFTIElTIiwgV0lUSE9VVCBXQVJSQU5UWSBPRiBBTlkgS0lORCwgRVhQUkVTUyBPUgojIElNUExJRUQsIElOQ0xVRElORyBCVVQgTk9UIExJTUlURUQgVE8gVEhFIFdBUlJBTlRJRVMgT0YgTUVSQ0hBTlRBQklMSVRZLAojIEZJVE5FU1MgRk9SIEEgUEFSVElDVUxBUiBQVVJQT1NFIEFORCBOT05JTkZSSU5HRU1FTlQuIElOIE5PIEVWRU5UIFNIQUxMIFRIRQojIEFVVEhPUlMgT1IgQ09QWVJJR0hUIEhPTERFUlMgQkUgTElB"
        <nul set /p="QkxFIEZPUiBBTlkgQ0xBSU0sIERBTUFHRVMgT1IgT1RIRVIKIyBMSUFCSUxJVFksIFdIRVRIRVIgSU4gQU4gQUNUSU9OIE9GIENPTlRSQUNULCBUT1JUIE9SIE9USEVSV0lTRSwgQVJJU0lORyBGUk9NLAojIE9VVCBPRiBPUiBJTiBDT05ORUNUSU9OIFdJVEggVEhFIFNPRlRXQVJFIE9SIFRIRSBVU0UgT1IgT1RIRVIgREVBTElOR1MgSU4gVEhFCiMgU09GVFdBUkUuCgpmcm9tIF9fZnV0dXJlX18gaW1wb3J0IHVuaWNvZGVfbGl0ZXJhbHMKCmltcG9ydCByZQppbXBvcnQgYXN0CmZyb20gb3BlcmF0b3IgaW1wb3J0IGl0ZW1nZXR0ZXIKZnJvbSBjb250ZXh0bGliIGltcG9ydCBjb250ZXh0bWFuYWdlcgoKZnJvbSB1dGlsIGltcG9ydCBEZWNvbXBpbGVyQmFzZSwgV29yZENvbmNhdGVuYXRvciwgcmVjb25zdHJ1Y3RfcGFyYW1pbmZvLCBcCiAgICAgICAgICAgICAgICAgc2ltcGxlX2V4cHJlc3Npb25fZ3VhcmQsIHNwbGl0X2xvZ2ljYWxfbGluZXMsIERpc3BhdGNoZXIKaW1wb3J0IGNvZGVnZW4KCiMgTWFpbiBBUEkKCmRlZiBwcHJpbnQob3V0X2ZpbGUsIGFzdCwgb3B0aW9ucywKICAgICAgICAgICBpbmRlbnRfbGV2ZWw9MCwgbGluZW51bWJlcj0xLCBza2lwX2luZGVudF91bnRpbF93cml0ZT1GYWxzZSk6CiAgICByZXR1cm4gU0xEZWNvbXBpbGVyKG91dF9maWxlLCBvcHRpb25zKS5kdW1wKAogICAgICAgICAgICAgICAgICAgICBhc3QsIGluZGVudF9sZXZlbCwgbGluZW51bWJlciwgc2tpcF9pbmRlbnRfdW50aWxfd3JpdGUpCgojIGltcGxlbWVudGF0aW9uCgpjbGFzcyBTTERlY29tcGlsZXIoRGVjb21waWxlckJhc2UpOgogICAgIiIiCiAgICBhbiBvYmplY3Qgd2hpY2ggaGFuZGxlcyB0aGUgZGVjb21waWxhdGlvbiBvZiByZW5weSBzY3JlZW4gbGFuZ3VhZ2UgMSBzY3JlZW5zIHRvIGEgZ2l2ZW4gc3RyZWFtCiAgICAiIiIKCiAgICAjIFRoaXMgZGljdGlvbmFyeSBpcyBhIG1hcHBpbmcgb2Ygc3RyaW5nOiB1bmJvdW5kX21ldGhvZCwgd2hpY2ggaXMgdXNlZCB0byBkZXRlcm1pbmUKICAgICMgd2hhdCBtZXRob2QgdG8gY2FsbCBmb3Igd2hpY2ggc3RhdGVtZW50CiAgICBkaXNwYXRjaCA9IERpc3BhdGNoZXIoKQoKICAgIGRlZiBfX2luaXRfXyhzZWxmLCBvdXRfZmlsZSwgb3B0aW9ucyk6CiAgICAgICAgc3VwZXIoU0xEZWNvbXBpbGVyLCBzZWxmKS5fX2luaXRfXyhvdXRfZmlsZSwgb3B0aW9ucykKICAgICAgICBzZWxmLnNob3VsZF9hZHZhbmNlX3RvX2xpbmUgPSBUcnVlCiAgICAgICAgc2VsZi5pc19yb290ID0gVHJ1ZQoKICAgIGRlZiBkdW1wKHNlbGYsIGFzdCwgaW5kZW50X2xldmVsPTAsIGxpbmVudW1iZXI9MSwgc2tpcF9pbmRlbnRfdW50aWxfd3JpdGU9RmFsc2UpOgogICAgICAgIHNlbGYuaW5kZW50X2xldmVsID0gaW5kZW50X2xldmVsCiAgICAgICAgc2VsZi5saW5lbnVtYmVyID0gbGluZW51bWJlcgogICAgICAgIHNlbGYuc2tpcF9pbmRlbnRfdW50aWxfd3JpdGUgPSBza2lwX2luZGVudF91bnRpbF93cml0ZQogICAgICAgIHNlbGYucHJpbnRfc2NyZWVuKGFzdCkKICAgICAgICByZXR1cm4gc2VsZi5saW5lbnVtYmVyCgogICAgZGVmIGFkdmFuY2VfdG9fbGluZShzZWxmLCBsaW5lbnVtYmVyKToKICAgICAgICBpZiBzZWxmLnNob3VsZF9hZHZhbmNlX3RvX2xpbmU6CiAgICAgICAgICAgIHN1cGVyKFNMRGVjb21waWxlciwgc2VsZikuYWR2YW5jZV90b19saW5lKGxpbmVudW1iZXIpCgogICAgZGVmIHNhdmVfc3RhdGUoc2VsZik6CiAgICAgICAgcmV0dXJuIChzdXBlcihTTERlY29tcGlsZXIsIHNlbGYpLnNhdmVfc3RhdGUoKSwKICAgICAgICAgICAgICAgIHNlbGYuc2hvdWxkX2FkdmFuY2VfdG9fbGluZSwgc2VsZi5pc19yb290KQoKICAgIGRlZiBjb21taXRfc3RhdGUoc2VsZiwgc3RhdGUpOgogICAgICAgIHN1cGVyKFNMRGVjb21waWxlciwgc2VsZikuY29tbWl0X3N0YXRlKHN0YXRlWzBdKQoKICAgIGRlZiByb2xsYmFja19zdGF0ZShzZWxmLCBzdGF0ZSk6CiAgICAgICAgc2VsZi5zaG91bGRfYWR2YW5jZV90b19saW5lID0gc3RhdGVbMV0KICAgICAgICBzZWxmLmlzX3Jvb3QgPSBzdGF0ZVsyXQogICAgICAgIHN1cGVyKFNMRGVjb21waWxlciwgc2VsZikucm9sbGJhY2tfc3RhdGUoc3RhdGVbMF0pCgogICAgZGVmIHRvX3NvdXJjZShzZWxmLCBub2RlKToKICAgICAgICByZXR1cm4gY29kZWdlbi50b19zb3VyY2Uobm9kZSwgc2VsZi5pbmRlbnRhdGlvbiwgRmFsc2UsIFRydWUpCgogICAgQGNvbnRleHRtYW5hZ2VyCiAgICBkZWYgbm90X3Jvb3Qoc2VsZik6CiAgICAgICAgIyBXaGVuZXZlciBhbnl0aGluZyBleGNlcHQgc2NyZWVuIGl0c2VsZiBwcmludHMgYW55IGNoaWxkIG5vZGVzLCBpdAogICAgICAgICMgc2hvdWxkIGJlIGluc2lkZSBhICJ3aXRoIHNlbGYubm90X3Jvb3QoKSIgYmxvY2suIEl0IGRvZXNuJ3QgbWF0dGVyIGlmCiAgICAgICAgIyB5b3UgY2F0Y2ggbW9yZSBpbnNpZGUgb2YgdGhlIHdpdGggYmxvY2sgdGhhbiB5b3UgbmVlZCwgYXMgbG9uZyBhcyB5b3UKICAgICAgICAjIGRvbid0IGZhbGwgYmFjayB0byBjYWxsaW5nIHByaW50X3B5dGhvbigpIGZyb20gaW5zaWRlIGl0LgogICAgICAgIGlzX3Jvb3QgPSBzZWxmLmlzX3Jvb3QKICAgICAgICBzZWxmLmlzX3Jvb3QgPSBGYWxzZQogICAgICAgIHRyeToKICAgICAgICAgICAgeWllbGQKICAgICAgICBmaW5hbGx5OgogICAgICAgICAgICBzZWxmLmlzX3Jvb3QgPSBpc19yb290CgogICAgIyBFbnRyeSBwb2ludCBmdW5jdGlvbnMKCiAgICBkZWYgcHJpbnRfc2NyZWVuKHNlbGYsIGFzdCk6CiAgICAgICAgIyBIZXJlIHdlIGRvIHRoZSBwcm9jZXNzaW5nIG9mIHRoZSBzY3JlZW4gc3RhdGVtZW50LCBhbmQgd2UKICAgICAgICAjIHN3aXRjaCBvdmVyIHRvIHBhcnNpbmcgb2YgdGhlIHB5dGhvbiBzdHJpbmcgcmVwcmVzZW50YXRpb24KCiAgICAgICAgIyBQcmludCB0aGUgc2NyZWVuIHN0YXRlbWVudCBhbmQgY3JlYXRlIHRoZSBibG9jawogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCJzY3JlZW4gJXMiICUgYXN0Lm5hbWUpCiAgICAgICAgIyBJZiB3ZSBoYXZlIHBhcmFtZXRlcnMsIHByaW50IHRoZW0uCiAgICAgICAgaWYgaGFzYXR0cihhc3QsICJwYXJhbWV0ZXJzIikgYW5kIGFzdC5wYXJhbWV0ZXJzOgogICAgICAgICAgICBzZWxmLndyaXRlKHJlY29uc3RydWN0X3BhcmFtaW5mbyhhc3QucGFyYW1ldGVycykpCgogICAgICAgIGlmIGFzdC50YWc6CiAgICAgICAgICAgIHNlbGYud3JpdGUoIiB0YWcgJXMiICUgYXN0LnRhZykKCiAgICAgICAga2V5d29yZHMgPSB7YXN0LmNvZGUubG9jYXRpb25bMV06IFdvcmRDb25jYXRlbmF0b3IoRmFsc2UsIFRydWUpfQogICAgICAgIGZvciBrZXkgaW4gKCdtb2RhbCcsICd6b3JkZXInLCAndmFyaWFudCcsICdwcmVkaWN0Jyk6CiAgICAgICAgICAgIHZhbHVlID0gZ2V0YXR0cihhc3QsIGtleSwgTm9uZSkKICAgICAgICAgICAgIyBOb24tVW5pY29kZSBzdHJpbmdzIGFyZSBkZWZhdWx0IHZhbHVlcyByYXRoZXIgdGhhbiB1c2VyLXN1cHBsaWVkCiAgICAgICAgICAgICMgdmFsdWVzLCBzbyB3ZSBkb24ndCBuZWVkIHRvIHdyaXRlIHRoZW0gb3V0LgogICAgICAgICAgICBpZiBpc2luc3RhbmNlKHZhbHVlLCB1bmljb2RlKToKICAgICAgICAgICAgICAgIGlmIHZhbHVlLmxpbmVudW1iZXIgbm90IGluIGtleXdvcmRzOgogICAgICAgICAgICAgICAgICAgIGtleXdvcmRzW3ZhbHVlLmxpbmVudW1iZXJdID0gV29yZENvbmNhdGVuYXRvcihGYWxzZSwgVHJ1ZSkKICAgICAgICAgICAgICAgIGtleXdvcmRzW3ZhbHVlLmxpbmVudW1iZXJdLmFwcGVuZCgiJXMgJXMiICUgKGtleSwgdmFsdWUpKQogICAgICAgIGtleXdvcmRzID0gc29ydGVkKFsoaywgdi5qb2luKCkpIGZvciBrLCB2IGluIGtleXdvcmRzLml0ZW1zKCldLAogICAgICAgICAgICAgICAgICAgICAgICAgIGtleT1pdGVtZ2V0dGVyKDApKSAjIHNvIHRoZSBmaXJzdCBvbmUgaXMgcmlnaHQKICAgICAgICBpZiBzZWxmLm9wdGlvbnMuZGVjb21waWxlX3B5dGhvbjoKICAgICAgICAgICAgc2VsZi5wcmludF9rZXl3b3Jkc19hbmRfbm9kZXMoa2V5d29yZHMsIE5vbmUsIFRydWUpCiAgICAgICAgICAgIHdpdGggc2VsZi5pbmNyZWFzZV9pbmRlbnQoKToKICAgICAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoInB5dGhvbjoiKQogICAgICAgICAgICAgICAgd2l0aCBzZWxmLmluY3JlYXNlX2luZGVudCgpOgogICAgICAgICAgICAgICAgICAgICMgVGhlIGZpcnN0IGxpbmUgaXMgYWx3YXlzICJfMSA9IChfbmFtZSwgMCkiLCB3aGljaCBnZXRzIGluY2x1ZGVkCiAgIAAAAAAAgACAICAgICAgICAgICAgICAgICAjIGV2ZW4gaWYgdGhlIHB5dGhvbjogYmxvY2sgaXMgdGhlIG9ubHkgdGhpbmcgaW4gdGhlIHNjcmVlbi4gRG9uJ3QKICAgICAgICAgICAgICAgICAgICAjIGluY2x1ZGUgb3Vycywgc2luY2UgaWYgd2UgZG8sIGl0J2xsIGJlIGluY2x1ZGVkIHR3aWNlIHdoZW4KICAgICAgICAgICAgICAgICAgICAjIHJlY29tcGlsZWQuCiAgICAgICAgICAgICAgICAgICAgc2VsZi53cml0ZV9saW5lcyhzZWxmLnRvX3NvdXJjZShhc3QuY29kZS5zb3VyY2UpLnNwbGl0bGluZXMoKVsxOl0pCiAgICAgICAgZWxzZToKICAgICAgICAgICAgc2VsZi5wcmludF9rZXl3b3Jkc19hbmRfbm9kZXMoa2V5d29yZHMsIGFzdC5jb2RlLnNvdXJjZS5ib2R5LCBGYWxzZSkKCiAgICBkZWYgc3BsaXRfbm9kZXNfYXRfaGVhZGVycyhzZWxmLCBub2Rlcyk6CiAgICAgICAgaWYgbm90IG5vZGVzOgogICAgICAgICAgICByZXR1cm4gW10KICAgICAgICBydiA9IFtub2Rlc1s6MV1dCiAgICAgICAgcGFyZW50X2lkID0gc2VsZi5wYXJzZV9oZWFkZXIobm9kZXNbMF0pCiAgICAgICAgaWYgcGFyZW50X2lkIGlzIE5vbmU6CiAgICAgICAgICAgIHJhaXNlIEV4Y2VwdGlvbigKICAgICAgICAgICAgICAgICJGaXJzdCBub2RlIHBhc3NlZCB0byBzcGxpdF9ub2Rlc19hdF9oZWFkZXJzIHdhcyBub3QgYSBoZWFkZXIiKQogICAgICAgIGZvciBpIGluIG5vZGVzWzE6XToKICAgICAgICAgICAgaWYgc2VsZi5wYXJzZV9oZWFkZXIoaSkgPT0gcGFyZW50X2lkOgogICAgICAgICAgICAgICAgcnYuYXBwZW5kKFtpXSkKICAgICAgICAgICAgICAgIGhlYWRlciA9IGkKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIHJ2Wy0xXS5hcHBlbmQoaSkKICAgICAgICByZXR1cm4gcnYKCiAgICBkZWYgcHJpbnRfbm9kZXMoc2VsZiwgbm9kZXMsIGV4dHJhX2luZGVudD0wLCBoYXNfYmxvY2s9RmFsc2UpOgogICAgICAgICMgUHJpbnQgYSBibG9jayBvZiBzdGF0ZW1lbnRzLCBzcGxpdHRpbmcgaXQgdXAgb24gb25lIGxldmVsLgogICAgICAgICMgVGhlIHNjcmVlbiBsYW5ndWFnZSBwYXJzZXIgZW1pdHMgbGluZXMgaW4gdGhlIHNoYXBlIF8wID0gKF8wLCAwKSBmcm9tIHdoaWNoIGluZGVudGF0aW9uIGNhbiBiZSByZXZlYWxlZC4KICAgICAgICAjIEl0IHRyYW5zbGF0ZXMgcm91Z2hseSB0byAiaWQgPSAocGFyZW50X2lkLCBpbmRleF9pbl9wYXJlbnRfY2hpbGRyZW4pIi4gV2hlbiBwYXJzaW5nIGEgYmxvY2sKICAgICAgICAjIHBhcnNlIHRoZSBmaXJzdCBoZWFkZXIgbGluZSB0byBmaW5kIHRoZSBwYXJlbnRfaWQsIGFuZCB0aGVuIHNwbGl0IGFyb3VuZCBoZWFkZXJzIHdpdGggdGhlIHNhbWUgcGFyZW50IGlkCiAgICAgICAgIyBp"
        <nul set /p="biB0aGlzIGJsb2NrLgogICAgICAgIGlmIGhhc19ibG9jayBhbmQgbm90IG5vZGVzOgogICAgICAgICAgICByYWlzZSBCYWRIYXNCbG9ja0V4Y2VwdGlvbigpCiAgICAgICAgc3BsaXQgPSBzZWxmLnNwbGl0X25vZGVzX2F0X2hlYWRlcnMobm9kZXMpCiAgICAgICAgd2l0aCBzZWxmLmluY3JlYXNlX2luZGVudChleHRyYV9pbmRlbnQpOgogICAgICAgICAgICBmb3IgaSBpbiBzcGxpdDoKICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfbm9kZShpWzBdLCBpWzE6XSwgaGFzX2Jsb2NrKQoKICAgIGRlZiBnZXRfZmlyc3RfbGluZShzZWxmLCBub2Rlcyk6CiAgICAgICAgaWYgc2VsZi5nZXRfZGlzcGF0Y2hfa2V5KG5vZGVzWzBdKToKICAgICAgICAgICAgcmV0dXJuIG5vZGVzWzBdLnZhbHVlLmxpbmVubwogICAgICAgIGVsaWYgc2VsZi5pc19yZW5weV9mb3Iobm9kZXMpOgogICAgICAgICAgICByZXR1cm4gbm9kZXNbMV0udGFyZ2V0LmxpbmVubwogICAgICAgIGVsaWYgc2VsZi5pc19yZW5weV9pZihub2Rlcyk6CiAgICAgICAgICAgIHJldHVybiBub2Rlc1swXS50ZXN0LmxpbmVubwogICAgICAgIGVsc2U6CiAgICAgICAgICAgICMgV2Ugc2hvdWxkIG5ldmVyIGdldCBoZXJlLCBidXQganVzdCBpbiBjYXNlLi4uCiAgICAgICAgICAgIHJldHVybiBub2Rlc1swXS5saW5lbm8KCiAgICBkZWYgbWFrZV9wcmludGFibGVfa2V5d29yZHMoc2VsZiwga2V5d29yZHMsIGxpbmVubyk6CiAgICAgICAga2V5d29yZHMgPSBbKGkuYXJnLCBzaW1wbGVfZXhwcmVzc2lvbl9ndWFyZChzZWxmLnRvX3NvdXJjZShpLnZhbHVlKSksCiAgICAgICAgICAgIGkudmFsdWUubGluZW5vKSBmb3IgaSBpbiBrZXl3b3JkcyBpZiBub3QgKGlzaW5zdGFuY2UoCiAgICAgICAgICAgIGkudmFsdWUsIGFzdC5OYW1lKSBhbmQgKAogICAgICAgICAgICAoaS5hcmcgPT0gJ2lkJyBhbmQgaS52YWx1ZS5pZC5zdGFydHN3aXRoKCdfJykpIG9yCiAgICAgICAgICAgIChpLmFyZyA9PSAnc2NvcGUnIGFuZCBpLnZhbHVlLmlkID09ICdfc2NvcGUnKSkpXQogICAgICAgICMgU29ydCB0aGUga2V5d29yZHMgYWNjb3JkaW5nIHRvIHdoYXQgbGluZSB0aGV5IGJlbG9uZyBvbgogICAgICAgICMgVGhlIGZpcnN0IGVsZW1lbnQgYWx3YXlzIGV4aXN0cyBmb3IgdGhlIGxpbmUgdGhlIGJsb2NrIHN0YXJ0cyBvbiwKICAgICAgICAjIGV2ZW4gaWYgdGhlcmUncyBubyBrZXl3b3JkcyB0aGF0IGdvIG9uIGl0CiAgICAgICAga2V5d29yZHNfYnlfbGluZSA9IFtdCiAgICAgICAgY3VycmVudF9saW5lID0gW10KICAgICAgICBmb3IgaSBpbiBrZXl3b3JkczoKICAgICAgICAgICAgaWYgaVsyXSA+IGxpbmVubzoKICAgICAgICAgICAgICAgIGtleXdvcmRzX2J5X2xpbmUuYXBwZW5kKChsaW5lbm8sICcgJy5qb2luKGN1cnJlbnRfbGluZSkpKQogICAgICAgICAgICAgICAgbGluZW5vID0gaVsyXQogICAgICAgICAgICAgICAgY3VycmVudF9saW5lID0gW10KICAgICAgICAgICAgY3VycmVudF9saW5lLmV4dGVuZChpWzoyXSkKICAgICAgICBrZXl3b3Jkc19ieV9saW5lLmFwcGVuZCgobGluZW5vLCAnICcuam9pbihjdXJyZW50X2xpbmUpKSkKICAgICAgICByZXR1cm4ga2V5d29yZHNfYnlfbGluZQoKICAgIGRlZiBwcmludF9rZXl3b3Jkc19hbmRfbm9kZXMoc2VsZiwga2V5d29yZHMsIG5vZGVzLCBuZWVkc19jb2xvbik6CiAgICAgICAgIyBLZXl3b3JkcyBhbmQgY2hpbGQgbm9kZXMgY2FuIGJlIG1peGVkIHdpdGggZWFjaCBvdGhlciwgc28gdGhleSBuZWVkCiAgICAgICAgIyB0byBiZSBwcmludGVkIGF0IHRoZSBzYW1lIHRpbWUuIFRoaXMgZnVuY3Rpb24gdGFrZXMgZWFjaCBsaXN0IGFuZAogICAgICAgICMgY29tYmluZXMgdGhlbSBpbnRvIG9uZSwgdGhlbiBwcmludHMgaXQuCiAgICAgICAgIwogICAgICAgICMgVGhpcyBmdW5jdGlvbiBhc3N1bWVzIGxpbmUgbnVtYmVycyBvZiBub2RlcyBiZWZvcmUga2V5d29yZHMgYXJlCiAgICAgICAgIyBjb3JyZWN0LCB3aGljaCBpcyB0aGUgY2FzZSBmb3IgdGhlICJzY3JlZW4iIHN0YXRlbWVudCBpdHNlbGYuCiAgICAgICAgaWYga2V5d29yZHM6CiAgICAgICAgICAgIGlmIGtleXdvcmRzWzBdWzFdOgogICAgICAgICAgICAgICAgc2VsZi53cml0ZSgiICVzIiAlIGtleXdvcmRzWzBdWzFdKQogICAgICAgICAgICBpZiBsZW4oa2V5d29yZHMpICE9IDE6CiAgICAgICAgICAgICAgICBuZWVkc19jb2xvbiA9IFRydWUKICAgICAgICBpZiBub2RlczoKICAgICAgICAgICAgbm9kZWxpc3RzID0gWyhzZWxmLmdldF9maXJzdF9saW5lKGlbMTpdKSwgaSkKICAgICAgICAgICAgICAgICAgICAgICAgIGZvciBpIGluIHNlbGYuc3BsaXRfbm9kZXNfYXRfaGVhZGVycyhub2RlcyldCiAgICAgICAgICAgIG5lZWRzX2NvbG9uID0gVHJ1ZQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIG5vZGVsaXN0cyA9IFtdCiAgICAgICAgaWYgbmVlZHNfY29sb246CiAgICAgICAgICAgIHNlbGYud3JpdGUoIjoiKQogICAgICAgIHN0dWZmX3RvX3ByaW50ID0gc29ydGVkKGtleXdvcmRzWzE6XSArIG5vZGVsaXN0cywga2V5PWl0ZW1nZXR0ZXIoMCkpCiAgICAgICAgd2l0aCBzZWxmLmluY3JlYXNlX2luZGVudCgpOgogICAgICAgICAgICBmb3IgaSBpbiBzdHVmZl90b19wcmludDoKICAgICAgICAgICAgICAgICMgTm9kZXMgYXJlIGxpc3RzLiBLZXl3b3JkcyBhcmUgcmVhZHktdG8tcHJpbnQgc3RyaW5ncy4KICAgICAgICAgICAgICAgIGlmIHR5cGUoaVsxXSkgPT0gbGlzdDoKICAgICAgICAgICAgICAgICAgICBzZWxmLnByaW50X25vZGUoaVsxXVswXSwgaVsxXVsxOl0pCiAgICAgICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgICAgIHNlbGYuYWR2YW5jZV90b19saW5lKGlbMF0pCiAgICAgICAgICAgICAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoaVsxXSkKCiAgICBkZWYgZ2V0X2xpbmVzX3VzZWRfYnlfbm9kZShzZWxmLCBub2RlKToKICAgICAgICBzdGF0ZSA9IHNlbGYuc2F2ZV9zdGF0ZSgpCiAgICAgICAgc2VsZi5wcmludF9ub2RlKG5vZGVbMF0sIG5vZGVbMTpdKQogICAgICAgIGxpbmVudW1iZXIgPSBzZWxmLmxpbmVudW1iZXIKICAgICAgICBzZWxmLnJvbGxiYWNrX3N0YXRlKHN0YXRlKQogICAgICAgIHJldHVybiBsaW5lbnVtYmVyIC0gc2VsZi5saW5lbnVtYmVyCgogICAgZGVmIHByaW50X2J1Z2d5X2tleXdvcmRzX2FuZF9ub2RlcyhzZWxmLCBrZXl3b3Jkcywgbm9kZXMsIG5lZWRzX2NvbG9uLCBoYXNfYmxvY2spOgogICAgICAgICMgS2V5d29yZHMgYW5kIGNoaWxkIG5vZGVzIGNhbiBiZSBtaXhlZCB3aXRoIGVhY2ggb3RoZXIsIHNvIHRoZXkgbmVlZAogICAgICAgICMgdG8gYmUgcHJpbnRlZCBhdCB0aGUgc2FtZSB0aW1lLiBUaGlzIGZ1bmN0aW9uIHRha2VzIGVhY2ggbGlzdCBhbmQKICAgICAgICAjIGNvbWJpbmVzIHRoZW0gaW50byBvbmUsIHRoZW4gcHJpbnRzIGl0LgogICAgICAgICMKICAgICAgICAjIFRoaXMgZnVuY3Rpb24gYXNzdW1lcyBsaW5lIG51bWJlcnMgb2Ygbm9kZXMgYmVmb3JlIGtleXdvcmRzIGFyZQogICAgICAgICMgaW5jb3JyZWN0LCB3aGljaCBpcyB0aGUgY2FzZSBmb3IgZXZlcnl0aGluZyBleGNlcHQgdGhlICJzY3JlZW4iCiAgICAgICAgIyBzdGF0ZW1lbnQgaXRzZWxmLgogICAgICAgIGxhc3Rfa2V5d29yZF9saW5lbm8gPSBOb25lCiAgICAgICAgaWYga2V5d29yZHM6CiAgICAgICAgICAgIGlmIGtleXdvcmRzWzBdWzFdOgogICAgICAgICAgICAgICAgc2VsZi53cml0ZSgiICVzIiAlIGtleXdvcmRzWzBdWzFdKQogICAgICAgICAgICByZW1haW5pbmdfa2V5d29yZHMgPSBrZXl3b3Jkc1sxOl0KICAgICAgICAgICAgaWYgcmVtYWluaW5nX2tleXdvcmRzOgogICAgICAgICAgICAgICAgbmVlZHNfY29sb24gPSBUcnVlCiAgICAgICAgICAgICAgICBsYXN0X2tleXdvcmRfbGluZW5vID0gcmVtYWluaW5nX2tleXdvcmRzWy0xXVswXQogICAgICAgIGlmIG5vZGVzOgogICAgICAgICAgICBub2RlbGlzdHMgPSBbKHNlbGYuZ2V0X2ZpcnN0X2xpbmUoaVsxOl0pLCBpKQogICAgICAgICAgICAgICAgICAgICAgICAgZm9yIGkgaW4gc2VsZi5zcGxpdF9ub2Rlc19hdF9oZWFkZXJzKG5vZGVzKV0KICAgICAgICBlbHNlOgogICAgICAgICAgICBub2RlbGlzdHMgPSBbXQogICAgICAgIGZvciBrZXksIHZhbHVlIGluIGVudW1lcmF0ZShub2RlbGlzdHMpOgogICAgICAgICAgICBpZiBsYXN0X2tleXdvcmRfbGluZW5vIGlzIE5vbmUgb3IgdmFsdWVbMF0gPiBsYXN0X2tleXdvcmRfbGluZW5vOgogICAgICAgICAgICAgICAgbm9kZXNfYmVmb3JlX2tleXdvcmRzID0gbm9kZWxpc3RzWzprZXldCiAgICAgICAgICAgICAgICBub2Rlc19hZnRlcl9rZXl3b3JkcyA9IG5vZGVsaXN0c1trZXk6XQogICAgICAgICAgICAgICAgYnJlYWsKICAgICAgICBlbHNlOgogICAgICAgICAgICBub2Rlc19iZWZvcmVfa2V5d29yZHMgPSBub2RlbGlzdHMKICAgICAgICAgICAgbm9kZXNfYWZ0ZXJfa2V5d29yZHMgPSBbXQogICAgICAgIGlmIG5vZGVzX2JlZm9yZV9rZXl3b3JkcyBvciAobm90IGhhc19ibG9jayBhbmQgbm9kZXNfYWZ0ZXJfa2V5d29yZHMpOgogICAgICAgICAgICBuZWVkc19jb2xvbiA9IFRydWUKICAgICAgICBpZiBuZWVkc19jb2xvbjoKICAgICAgICAgICAgc2VsZi53cml0ZSgiOiIpCiAgICAgICAgd2l0aCBzZWxmLmluY3JlYXNlX2luZGVudCgpOgogICAgICAgICAgICBzaG91bGRfYWR2YW5jZV90b19saW5lID0gc2VsZi5zaG91bGRfYWR2YW5jZV90b19saW5lCiAgICAgICAgICAgIHNlbGYuc2hvdWxkX2FkdmFuY2VfdG9fbGluZSA9IEZhbHNlCiAgICAgICAgICAgIHdoaWxlIG5vZGVzX2JlZm9yZV9rZXl3b3JkczoKICAgICAgICAgICAgICAgIGlmIG5vdCByZW1haW5pbmdfa2V5d29yZHM6CiAgICAgICAgICAgICAgICAgICAgIyBTb21ldGhpbmcgd2VudCB3cm9uZy4gV2UgYWxyZWFkeSBwcmludGVkIHRoZSBsYXN0IGtleXdvcmQsCiAgICAgICAgICAgICAgICAgICAgIyB5ZXQgdGhlcmUncyBzdGlsbCBub2RlcyBsZWZ0IHRoYXQgc2hvdWxkIGhhdmUgYmVlbiBwcmludGVkCiAgICAgICAgICAgICAgICAgICAgIyBiZWZvcmUgdGhlIGxhc3Qga2V5d29yZC4gSnVzdCBwcmludCB0aGVtIG5vdy4KICAgICAgICAgICAgICAgICAgICBmb3IgaSBpbiBub2Rlc19iZWZvcmVfa2V5d29yZHM6CiAgICAgICAgICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfbm9kZShpWzFdWzBdLCBpWzFdWzE6XSkKICAgICAgICAgICAgICAgICAgICBicmVhawogICAgICAgICAgICAgICAgIyBzdWJ0cmFjdCAxIGxpbmUgc2luY2UgLmluZGVudCgpIHVzZXMgMQogICAgICAgICAgICAgICAgbGluZXNfdG9fZ28gPSByZW1haW5pbmdfa2V5d29yZHNbMF1bMF0gLSBzZWxmLmxpbmVudW1iZXIgLSAxCiAgICAgICAgICAgICAgICBuZXh0X25vZGUgPSBub2Rlc19iZWZvcmVfa2V5d29yZHNbMF1bMV0KICAgICAgICAgICAgICAgIGlmIGxpbmVzX3RvX2dvID49IHNlbGYuZ2V0X2xpbmVzX3VzZWRfYnlfbm9kZShuZXh0X25vZGUpOgogICAgICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfbm9kZShuZXh0X25vZGVbMF0sIG5leHRfbm9kZVsxOl0pCiAgICAgICAgICAgICAgICAgICAgbm9kZXNfYmVmb3JlX2tleXdvcmRzLnBvcCgwKQogICAgICAgICAgICAgICAgZWxpZiBub3Qgc2hvdWxkX2FkdmFuY2VfdG9f"
        <nul set /p="bGluZSBvciBsaW5lc190b19nbyA8PSAwOgogICAgICAgICAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgICAgICAgICBzZWxmLndyaXRlKHJlbWFpbmluZ19rZXl3b3Jkcy5wb3AoMClbMV0pCiAgICAgICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoIlxuIiAqIGxpbmVzX3RvX2dvKQogICAgICAgICAgICBzZWxmLnNob3VsZF9hZHZhbmNlX3RvX2xpbmUgPSBzaG91bGRfYWR2YW5jZV90b19saW5lCiAgICAgICAgICAgIGZvciBpIGluIHJlbWFpbmluZ19rZXl3b3JkczoKICAgICAgICAgICAgICAgIHNlbGYuYWR2YW5jZV90b19saW5lKGlbMF0pCiAgICAgICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKGlbMV0pCiAgICAgICAgd2l0aCBzZWxmLmluY3JlYXNlX2luZGVudCgxIGlmIG5vdCBoYXNfYmxvY2sgZWxzZSAwKToKICAgICAgICAgICAgZm9yIGkgaW4gbm9kZXNfYWZ0ZXJfa2V5d29yZHM6CiAgICAgICAgICAgICAgICBzZWxmLnByaW50X25vZGUoaVsxXVswXSwgaVsxXVsxOl0pCgogICAgZGVmIGdldF9kaXNwYXRjaF9rZXkoc2VsZiwgbm9kZSk6CiAgICAgICAgaWYgKGlzaW5zdGFuY2Uobm9kZSwgYXN0LkV4cHIpIGFuZAogICAgICAgICAgICAgICAgaXNpbnN0YW5jZShub2RlLnZhbHVlLCBhc3QuQ2FsbCkgYW5kCiAgICAgICAgICAgICAgICBpc2luc3RhbmNlKG5vZGUudmFsdWUuZnVuYywgYXN0LkF0dHJpYnV0ZSkgYW5kCiAgICAgICAgICAgICAgICBpc2luc3RhbmNlKG5vZGUudmFsdWUuZnVuYy52YWx1ZSwgYXN0Lk5hbWUpKToKICAgICAgICAgICAgcmV0dXJuIG5vZGUudmFsdWUuZnVuYy52YWx1ZS5pZCwgbm9kZS52YWx1ZS5mdW5jLmF0dHIKICAgICAgICBlbHNlOgogICAgICAgICAgICByZXR1cm4gTm9uZQoKICAgIGRlZiBwcmludF9ub2RlKHNlbGYsIGhlYWRlciwgY29kZSwgaGFzX2Jsb2NrPUZhbHNlKToKICAgICAgICAjIEhlcmUgd2UgZGVyZXJtaW5lIGhvdyB0byBoYW5kbGUgYSBzdGF0ZW1lbnQuCiAgICAgICAgIyBUbyBkbyB0aGlzIHdlIGxvb2sgYXQgaG93IHRoZSBmaXJzdCBsaW5lIGluIHRoZSBzdGF0ZW1lbnQgY29kZSBzdGFydHMsIGFmdGVyIHRoZSBoZWFkZXIuCiAgICAgICAgIyBUaGVuIHdlIGNhbGwgdGhlIGFwcHJvcHJpYXRlIGZ1bmN0aW9uIGFzIHNwZWNpZmllZCBpbiB1aV9mdW5jdGlvbl9kaWN0LgogICAgICAgICMgSWYgdGhlIHN0YXRlbWVudCBpcyB1bmtub3duLCB3ZSBjYW4gc3RpbGwgZW1pdCB2YWxpZCBzY3JlZW4gY29kZSBieSBqdXN0CiAgICAgICAgIyBzdHVmZmluZyBpdCBpbnNpZGUgYSBweXRob24gYmxvY2suCgogICAgICAgICMgVGhlcmUncyAzIGNhdGVnb3JpZXMgb2YgdGhpbmdzIHRoYXQgd2UgY2FuIGNvbnZlcnQgdG8gc2NyZWVuY29kZToKICAgICAgICAjIGlmIHN0YXRlbWVudHMsIGZvciBzdGF0ZW1lbnRzLCBhbmQgZnVuY3Rpb24gY2FsbHMgb2YgdGhlCiAgICAgICAgIyBmb3JtICJmaXJzdC5zZWNvbmQoLi4uKSIuIEFueXRoaW5nIGVsc2UgZ2V0cyBjb252ZXJ0ZWQgdG8gUHl0aG9uLgogICAgICAgIGRpc3BhdGNoX2tleSA9IHNlbGYuZ2V0X2Rpc3BhdGNoX2tleShjb2RlWzBdKQogICAgICAgIGlmIGRpc3BhdGNoX2tleToKICAgICAgICAgICAgZnVuYyA9IHNlbGYuZGlzcGF0Y2guZ2V0KGRpc3BhdGNoX2tleSwgc2VsZi5wcmludF9weXRob24uX19mdW5jX18pCiAgICAgICAgICAgIGlmIGhhc19ibG9jazoKICAgICAgICAgICAgICAgIGlmIGZ1bmMgbm90IGluIChzZWxmLnByaW50X29uZWNoaWxkLl9fZnVuY19fLAogICAgICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfbWFueWNoaWxkcmVuLl9fZnVuY19fKToKICAgICAgICAgICAgICAgICAgICByYWlzZSBCYWRIYXNCbG9ja0V4Y2VwdGlvbigpCiAgICAgICAgICAgICAgICBmdW5jKHNlbGYsIGhlYWRlciwgY29kZSwgVHJ1ZSkKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIGZ1bmMoc2VsZiwgaGVhZGVyLCBjb2RlKQogICAgICAgIGVsaWYgaGFzX2Jsb2NrOgogICAgICAgICAgICByYWlzZSBCYWRIYXNCbG9ja0V4Y2VwdGlvbigpCiAgICAgICAgZWxpZiBzZWxmLmlzX3JlbnB5X2Zvcihjb2RlKToKICAgICAgICAgICAgc2VsZi5wcmludF9mb3IoaGVhZGVyLCBjb2RlKQogICAgICAgIGVsaWYgc2VsZi5pc19yZW5weV9pZihjb2RlKToKICAgICAgICAgICAgc2VsZi5wcmludF9pZihoZWFkZXIsIGNvZGUpCiAgICAgICAgZWxzZToKICAgICAgICAgICAgc2VsZi5wcmludF9weXRob24oaGVhZGVyLCBjb2RlKQogICAgIyBIZWxwZXIgcHJpbnRpbmcgZnVuY3Rpb25zCgogICAgZGVmIHByaW50X2FyZ3Moc2VsZiwgbm9kZSk6CiAgICAgICAgaWYgbm9kZS5hcmdzOgogICAgICAgICAgICBzZWxmLndyaXRlKCIgIiArICIgIi5qb2luKFtzaW1wbGVfZXhwcmVzc2lvbl9ndWFyZCgKICAgICAgICAgICAgICAgIHNlbGYudG9fc291cmNlKGkpKSBmb3IgaSBpbiBub2RlLmFyZ3NdKSkKCiAgICAjIE5vZGUgcHJpbnRpbmcgZnVuY3Rpb25zCgogICAgZGVmIHByaW50X3B5dGhvbihzZWxmLCBoZWFkZXIsIGNvZGUpOgogICAgICAgICMgVGhpcyBmdW5jdGlvbiBoYW5kbGVzIGFueSBzdGF0ZW1lbnQgd2hpY2ggaXMgYSBibG9jayBidXQgY291bGRuJ3QgbG9naWNhbGx5IGJlCiAgICAgICAgIyBUcmFuc2xhdGVkIHRvIGEgc2NyZWVuIHN0YXRlbWVudC4KICAgICAgICAjCiAgICAgICAgIyBSZW4nUHkncyBsaW5lIG51bWJlcnMgYXJlIHJlYWxseSwgcmVhbGx5IGJ1Z2d5LiBIZXJlJ3MgYSBzdW1tYXJ5OgogICAgICAgICMgSWYgd2UncmUgbm90IGRpcmVjdGx5IHVuZGVyIHRoZSByb290IHNjcmVlbiwgYW5kIGEga2V5d29yZCBmb3Igb3VyCiAgICAgICAgIyBwYXJlbnQgZm9sbG93cyB1cywgdGhlbiBhbGwgb2Ygb3VyIGxpbmUgbnVtYmVycyB3aWxsIGJlIGVxdWFsIHRvIHRoZQogICAgICAgICMgbGluZSBudW1iZXIgb2YgdGhhdCBrZXl3b3JkLgogICAgICAgICMgSWYgd2UncmUgbm90IGRpcmVjdGx5IHVuZGVyIHRoZSByb290IHNjcmVlbiwgYW5kIG5vIGtleXdvcmRzIGZvciBvdXIKICAgICAgICAjIHBhcmVudCBmb2xsb3cgdXMsIHRoZW4gaGVhZGVyLmxpbmVubyBpcyB0aGUgbGluZSBudW1iZXIgb2Ygd2hhdGV2ZXIKICAgICAgICAjIGl0IGlzIHRoYXQgcHJlY2VkZWQgdXMgKHdoaWNoIGlzIGNvbXBsZXRlbHkgdXNlbGVzcykuCiAgICAgICAgIyBJZiB3ZSdyZSBkaXJlY3RseSB1bmRlciB0aGUgcm9vdCAic2NyZWVuIiwgdGhlbiBoZWFkZXIubGluZW5vIGlzIHRoZQogICAgICAgICMgbGluZSB0aGF0ICIkIiBvciAicHl0aG9uOiIgYXBwZWFyZWQgb24uCiAgICAgICAgIyBJZiB3ZSdyZSBub3QgYSBjaGlsZCBmb2xsb3dlZCBieSBhIGtleXdvcmQsIGFuZCAiJCIgd2FzIHVzZWQsIHRoZW4KICAgICAgICAjIGNvZGVbMF0ubGluZW5vIGlzIHRoZSBsaW5lIHRoYXQgdGhlIGNvZGUgYWN0dWFsbHkgc3RhcnRzIG9uLCBidXQgaWYKICAgICAgICAjICJweXRob246IiB3YXMgdXNlZCwgdGhlbiBhbGwgb2YgY29kZSdzIGxpbmUgbnVtYmVycyB3aWxsIGJlIDEgZ3JlYXRlcgogICAgICAgICMgdGhhbiB0aGUgbGluZSBlYWNoIG9uZSBzaG91bGQgYmUuCiAgICAgICAgc291cmNlID0gc2VsZi50b19zb3VyY2UoYXN0Lk1vZHVsZShib2R5PWNvZGUsCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBsaW5lbm89Y29kZVswXS5saW5lbm8sCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBjb2xfb2Zmc2V0PTApKS5yc3RyaXAoKS5sc3RyaXAoJ1xuJykKICAgICAgICBsaW5lcyA9IHNvdXJjZS5zcGxpdGxpbmVzKCkKICAgICAgICBpZiBsZW4oc3BsaXRfbG9naWNhbF9saW5lcyhzb3VyY2UpKSA9PSAxIGFuZCAoCiAgICAgICAgICAgICAgICAobm90IHNlbGYuaXNfcm9vdCBhbmQgY29kZVswXS5saW5lbm8gPCBzZWxmLmxpbmVudW1iZXIgKyAzKSBvcgogICAgICAgICAgICAgICAgaGVhZGVyLmxpbmVubyA+PSBjb2RlWzBdLmxpbmVubyk6CiAgICAgICAgICAgICMgVGhpcyBpcyBvbmx5IG9uZSBsb2dpY2FsIGxpbmUsIHNvIGl0J3MgcG9zc2libGUgdGhhdCBpdCB3YXMgJCwKICAgICAgICAgICAgIyBhbmQgZWl0aGVyIGl0J3Mgbm90IGluIHRoZSByb290IChzbyB3ZSBkb24ndCBrbm93IHdoYXQgdGhlCiAgICAgICAgICAgICMgb3JpZ2luYWwgc291cmNlIHVzZWQpLCBvciBpdCBpcyBpbiB0aGUgcm9vdCBhbmQgd2Uga25vdyBpdCB1c2VkICQuCiAgICAgICAgICAgICMgQWxzbywgaWYgd2UgZG9uJ3Qga25vdyBmb3Igc3VyZSB3aGF0IHdhcyB1c2VkLCBidXQgd2UgaGF2ZSBlbm91Z2gKICAgICAgICAgICAgIyByb29tIHRvIHVzZSBhICJweXRob24iIGJsb2NrLCB0aGVuIHVzZSBpdCBpbnN0ZWFkLCBzaW5jZSBpdCdsbAogICAgICAgICAgICAjIHJlc3VsdCBpbiBldmVyeXRoaW5nIHRha2luZyB1cCBvbmUgZmV3ZXIgbGluZSAoc2luY2UgaXQnbGwgdXNlCiAgICAgICAgICAgICMgb25lIG1vcmUsIGJ1dCBzdGFydCB0d28gc29vbmVyKS4KICAgICAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2xpbmUoY29kZVswXS5saW5lbm8pCiAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgc2VsZi53cml0ZSgiJCAlcyIgJSBsaW5lc1swXSkKICAgICAgICAgICAgc2VsZi53cml0ZV9saW5lcyhsaW5lc1sxOl0pCiAgICAgICAgZWxzZToKICAgICAgICAgICAgIyBFaXRoZXIgdGhpcyBpcyBtb3JlIHRoYW4gb25lIGxvZ2ljYWwgbGluZSwgc28gaXQgaGFzIHRvIGJlIGEKICAgICAgICAgICAgIyBweXRob24gYmxvY2ssIG9yIGl0IHdhcyBpbiB0aGUgcm9vdCBhbmQgd2UgY2FuIHRlbGwgdGhhdCBpdCB3YXMKICAgICAgICAgICAgIyBvcmlnaW5hbGx5IGEgcHl0aG9uIGJsb2NrLgogICAgICAgICAgICBpZiBzZWxmLmlzX3Jvb3Q6CiAgICAgICAgICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShoZWFkZXIubGluZW5vKQogICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgIHNlbGYud3JpdGUoInB5dGhvbjoiKQogICAgICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShjb2RlWzBdLmxpbmVubyAtIDEpCiAgICAgICAgICAgIHdpdGggc2VsZi5pbmNyZWFzZV9pbmRlbnQoKToKICAgICAgICAgICAgICAgIHNlbGYud3JpdGVfbGluZXMobGluZXMpCgogICAgZGVmIGlzX3JlbnB5X2lmKHNlbGYsIG5vZGVzKToKICAgICAgICByZXR1cm4gbGVuKG5vZGVzKSA9PSAxIGFuZCBpc2luc3RhbmNlKG5vZGVzWzBdLCBhc3QuSWYpIGFuZCAoCiAgICAgICAgICAgIG5vZGVzWzBdLmJvZHkgYW5kIHNlbGYucGFyc2VfaGVhZGVyKG5vZGVzWzBdLmJvZHlbMF0pKSBhbmQgKAogICAgICAgICAgICAgICAgbm90IG5vZGVzWzBdLm9yZWxzZSBvciBzZWxmLmlzX3JlbnB5X2lmKG5vZGVzWzBdLm9yZWxzZSkgb3IKICAgICAgICAgICAgICAgIHNlbGYucGFyc2VfaGVhZGVyKG5vZGVzWzBdLm9yZWxzZVswXSkpCgogICAgZGVmIGlzX3JlbnB5X2ZvcihzZWxmLCBub2Rlcyk6CiAgICAgICAgcmV0dXJuIChsZW4obm9kZXMpID09IDIgYW5kIGlzaW5zdGFuY2Uobm9kZXNbMF0sIGFzdC5Bc3NpZ24pIGFuZAogICAgICAgICAgICBsZW4obm9kZXNbMF0udGFyZ2V0cykgPT0gMSBhbmQKICAgICAgICAgICAgaXNpbnN0YW5jZShub2Rlc1swXS50YXJnZXRz"
        <nul set /p="WzBdLCBhc3QuTmFtZSkgYW5kCiAgICAgICAgICAgIHJlLm1hdGNoKHIiX1swLTldKyQiLCBub2Rlc1swXS50YXJnZXRzWzBdLmlkKSBhbmQKICAgICAgICAgICAgaXNpbnN0YW5jZShub2Rlc1swXS52YWx1ZSwgYXN0Lk51bSkgYW5kIG5vZGVzWzBdLnZhbHVlLm4gPT0gMCBhbmQKICAgICAgICAgICAgaXNpbnN0YW5jZShub2Rlc1sxXSwgYXN0LkZvcikgYW5kIG5vdCBub2Rlc1sxXS5vcmVsc2UgYW5kCiAgICAgICAgICAgIG5vZGVzWzFdLmJvZHkgYW5kIHNlbGYucGFyc2VfaGVhZGVyKG5vZGVzWzFdLmJvZHlbMF0pIGFuZAogICAgICAgICAgICBpc2luc3RhbmNlKG5vZGVzWzFdLmJvZHlbLTFdLCBhc3QuQXVnQXNzaWduKSBhbmQKICAgICAgICAgICAgaXNpbnN0YW5jZShub2Rlc1sxXS5ib2R5Wy0xXS5vcCwgYXN0LkFkZCkgYW5kCiAgICAgICAgICAgIGlzaW5zdGFuY2Uobm9kZXNbMV0uYm9keVstMV0udGFyZ2V0LCBhc3QuTmFtZSkgYW5kCiAgICAgICAgICAgIHJlLm1hdGNoKHIiX1swLTldKyQiLCBub2Rlc1sxXS5ib2R5Wy0xXS50YXJnZXQuaWQpIGFuZAogICAgICAgICAgICBpc2luc3RhbmNlKG5vZGVzWzFdLmJvZHlbLTFdLnZhbHVlLCBhc3QuTnVtKSBhbmQKICAgICAgICAgICAgbm9kZXNbMV0uYm9keVstMV0udmFsdWUubiA9PSAxKQoKICAgIGRlZiBzdHJpcF9wYXJlbnMoc2VsZiwgdGV4dCk6CiAgICAgICAgaWYgdGV4dCBhbmQgdGV4dFswXSA9PSAnKCcgYW5kIHRleHRbLTFdID09ICcpJzoKICAgICAgICAgICAgcmV0dXJuIHRleHRbMTotMV0KICAgICAgICBlbHNlOgogICAgICAgICAgICByZXR1cm4gdGV4dAoKICAgIGRlZiBwcmludF9pZihzZWxmLCBoZWFkZXIsIGNvZGUpOgogICAgICAgICMgSGVyZSB3ZSBoYW5kbGUgdGhlIGlmIHN0YXRlbWVudC4gSXQgbWlnaHQgYmUgdmFsaWQgcHl0aG9uIGJ1dCB3ZSBjYW4gY2hlY2sgZm9yIHRoaXMgYnkKICAgICAgICAjIGNoZWNraW5nIGZvciB0aGUgaGVhZGVyIHRoYXQgc2hvdWxkIG5vcm1hbGx5IG9jY3VyIHdpdGhpbiB0aGUgaWYgc3RhdGVtZW50LgogICAgICAgICMgVGhlIGlmIHN0YXRlbWVudCBwYXJzZXIgbWlnaHQgYWxzbyBnZW5lcmF0ZSBhIHNlY29uZCBoZWFkZXIgaWYgdGhlcmUncyBtb3JlIHRoYW4gb25lIHNjcmVlbgogICAgICAgICMgc3RhdGVtZW50IGVuY2xvc2VkIGluIHRoZSBpZi9lbGlmL2Vsc2Ugc3RhdGVtZW50cy4gV2UnbGwgdGFrZSBjYXJlIG9mIHRoYXQgdG9vLgogICAgICAgIHNlbGYuYWR2YW5jZV90b19saW5lKHNlbGYuZ2V0X2ZpcnN0X2xpbmUoY29kZSkpCiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoImlmICVzOiIgJSBzZWxmLnN0cmlwX3BhcmVucyhzZWxmLnRvX3NvdXJjZShjb2RlWzBdLnRlc3QpKSkKICAgICAgICBpZiAobGVuKGNvZGVbMF0uYm9keSkgPj0gMiBhbmQgc2VsZi5wYXJzZV9oZWFkZXIoY29kZVswXS5ib2R5WzBdKSBhbmQKICAgICAgICAgICAgc2VsZi5wYXJzZV9oZWFkZXIoY29kZVswXS5ib2R5WzFdKSk6CiAgICAgICAgICAgIGJvZHkgPSBjb2RlWzBdLmJvZHlbMTpdCiAgICAgICAgZWxzZToKICAgICAgICAgICAgYm9keSA9IGNvZGVbMF0uYm9keQogICAgICAgIHdpdGggc2VsZi5ub3Rfcm9vdCgpOgogICAgICAgICAgICBzZWxmLnByaW50X25vZGVzKGJvZHksIDEpCiAgICAgICAgICAgIGlmIGNvZGVbMF0ub3JlbHNlOgogICAgICAgICAgICAgICAgaWYgc2VsZi5pc19yZW5weV9pZihjb2RlWzBdLm9yZWxzZSk6CiAgICAgICAgICAgICAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2xpbmUoY29kZVswXS5vcmVsc2VbMF0udGVzdC5saW5lbm8pCiAgICAgICAgICAgICAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoImVsIikgIyBiZWdpbm5pbmcgb2YgImVsaWYiCiAgICAgICAgICAgICAgICAgICAgc2VsZi5za2lwX2luZGVudF91bnRpbF93cml0ZSA9IFRydWUKICAgICAgICAgICAgICAgICAgICBzZWxmLnByaW50X2lmKGhlYWRlciwgY29kZVswXS5vcmVsc2UpCiAgICAgICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCJlbHNlOiIpCiAgICAgICAgICAgICAgICAgICAgaWYgKGxlbihjb2RlWzBdLm9yZWxzZSkgPj0gMiBhbmQKICAgICAgICAgICAgICAgICAgICAgICAgc2VsZi5wYXJzZV9oZWFkZXIoY29kZVswXS5vcmVsc2VbMF0pIGFuZAogICAgICAgICAgICAgICAgICAgICAgICBzZWxmLnBhcnNlX2hlYWRlcihjb2RlWzBdLm9yZWxzZVsxXSkpOgogICAgICAgICAgICAgICAgICAgICAgICBvcmVsc2UgPSBjb2RlWzBdLm9yZWxzZVsxOl0KICAgICAgICAgICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgICAgICAgICBvcmVsc2UgPSBjb2RlWzBdLm9yZWxzZQogICAgICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfbm9kZXMob3JlbHNlLCAxKQoKICAgIGRlZiBwcmludF9mb3Ioc2VsZiwgaGVhZGVyLCBjb2RlKToKICAgICAgICAjIEhlcmUgd2UgaGFuZGxlIHRoZSBmb3Igc3RhdGVtZW50LiBOb3RlIHRoYXQgdGhlIGZvciBzdGF0ZW1lbnQgZ2VuZXJhdGVzIHNvbWUgZXh0cmEgcHl0aG9uIGNvZGUgdG8KICAgICAgICAjIEtlZXAgdHJhY2sgb2YgaXQncyBoZWFkZXIgaW5kaWNlcy4gVGhlIGZpcnN0IG9uZSBpcyBpZ25vcmVkIGJ5IHRoZSBzdGF0ZW1lbnQgcGFyc2VyLAogICAgICAgICMgdGhlIHNlY29uZCBsaW5lIGlzIGp1c3QgaW5nb3JlZCBoZXJlLgogICAgICAgIGxpbmUgPSBjb2RlWzFdCiAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2xpbmUoc2VsZi5nZXRfZmlyc3RfbGluZShjb2RlKSkKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgiZm9yICVzIGluICVzOiIgJSAoCiAgICAgICAgICAgIHNlbGYuc3RyaXBfcGFyZW5zKHNlbGYudG9fc291cmNlKGxpbmUudGFyZ2V0KSksCiAgICAgICAgICAgIHNlbGYudG9fc291cmNlKGxpbmUuaXRlcikpKQogICAgICAgIGlmIChsZW4obGluZS5ib2R5KSA+PSAzIGFuZCBzZWxmLnBhcnNlX2hlYWRlcihsaW5lLmJvZHlbMF0pIGFuZAogICAgICAgICAgICBzZWxmLnBhcnNlX2hlYWRlcihsaW5lLmJvZHlbMV0pKToKICAgICAgICAgICAgYm9keSA9IGxpbmUuYm9keVsxOl0KICAgICAgICBlbHNlOgogICAgICAgICAgICBib2R5ID0gbGluZS5ib2R5CiAgICAgICAgd2l0aCBzZWxmLm5vdF9yb290KCk6CiAgICAgICAgICAgIHNlbGYucHJpbnRfbm9kZXMoYm9keVs6LTFdLCAxKQoKICAgIEBkaXNwYXRjaCgoJ3JlbnB5JywgJ3VzZV9zY3JlZW4nKSkKICAgIGRlZiBwcmludF91c2Uoc2VsZiwgaGVhZGVyLCBjb2RlKToKICAgICAgICAjIFRoaXMgZnVuY3Rpb24gaGFuZGxlcyB0aGUgdXNlIHN0YXRlbWVudCwgd2hpY2ggdHJhbnNsYXRlcyBpbnRvIGEgcHl0aG9uIGV4cHJlc3Npb24gInJlbnB5LnVzZV9zY3JlZW4iLgogICAgICAgICMgSXQgd291bGQgdGVjaG5pY2FsbHkgYmUgcG9zc2libGUgZm9yIHRoaXMgdG8gYmUgYSBweXRob24gc3RhdGVtZW50LCBidXQgdGhlIG9kZHMgb2YgdGhpcyBhcmUgdmVyeSBzbWFsbC4KICAgICAgICAjIHJlbnB5IGl0c2VsZiB3aWxsIGluc2VydCBzb21lIGt3YXJncywgd2UnbGwgZGVsZXRlIHRob3NlIGFuZCB0aGVuIHBhcnNlIHRoZSBjb21tYW5kIGhlcmUuCiAgICAgICAgaWYgKGxlbihjb2RlKSAhPSAxIG9yIG5vdCBjb2RlWzBdLnZhbHVlLmFyZ3Mgb3IKICAgICAgICAgICAgbm90IGlzaW5zdGFuY2UoY29kZVswXS52YWx1ZS5hcmdzWzBdLCBhc3QuU3RyKSk6CiAgICAgICAgICAgIHJldHVybiBzZWxmLnByaW50X3B5dGhvbihoZWFkZXIsIGNvZGUpCiAgICAgICAgYXJncywga3dhcmdzLCBleGFyZ3MsIGV4a3dhcmdzID0gc2VsZi5wYXJzZV9hcmdzKGNvZGVbMF0pCiAgICAgICAga3dhcmdzID0gWyhrZXksIHZhbHVlKSBmb3Iga2V5LCB2YWx1ZSBpbiBrd2FyZ3MgaWYgbm90CiAgICAgICAgICAgICAgICAgIChrZXkgPT0gJ19zY29wZScgb3Iga2V5ID09ICdfbmFtZScpXQoKICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShzZWxmLmdldF9maXJzdF9saW5lKGNvZGUpKQogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCJ1c2UgJXMiICUgY29kZVswXS52YWx1ZS5hcmdzWzBdLnMpCiAgICAgICAgYXJncy5wb3AoMCkKCiAgICAgICAgYXJnbGlzdCA9IFtdCiAgICAgICAgaWYgYXJncyBvciBrd2FyZ3Mgb3IgZXhhcmdzIG9yIGV4a3dhcmdzOgogICAgICAgICAgICBzZWxmLndyaXRlKCIoIikKICAgICAgICAgICAgYXJnbGlzdC5leHRlbmQoYXJncykKICAgICAgICAgICAgYXJnbGlzdC5leHRlbmQoIiVzPSVzIiAlIGkgZm9yIGkgaW4ga3dhcmdzKQogICAgICAgICAgICBpZiBleGFyZ3M6CiAgICAgICAgICAgICAgICBhcmdsaXN0LmFwcGVuZCgiKiVzIiAlIGV4YXJncykKICAgICAgICAgICAgaWYgZXhrd2FyZ3M6CiAgICAgICAgICAgICAgICBhcmdsaXN0LmFwcGVuZCgiKiolcyIgJSBleGt3YXJncykKICAgICAgICAgICAgc2VsZi53cml0ZSgiLCAiLmpvaW4oYXJnbGlzdCkpCiAgICAgICAgICAgIHNlbGYud3JpdGUoIikiKQoKICAgIEBkaXNwYXRjaCgoJ19zY29wZScsICdzZXRkZWZhdWx0JykpCiAgICBkZWYgcHJpbnRfZGVmYXVsdChzZWxmLCBoZWFkZXIsIGNvZGUpOgogICAgICAgIGlmIChsZW4oY29kZSkgIT0gMSBvciBjb2RlWzBdLnZhbHVlLmtleXdvcmRzIG9yIGNvZGVbMF0udmFsdWUua3dhcmdzIG9yCiAgICAgICAgICAgIGxlbihjb2RlWzBdLnZhbHVlLmFyZ3MpICE9IDIgb3IgY29kZVswXS52YWx1ZS5zdGFyYXJncyBvcgogICAgICAgICAgICBub3QgaXNpbnN0YW5jZShjb2RlWzBdLnZhbHVlLmFyZ3NbMF0sIGFzdC5TdHIpKToKICAgICAgICAgICAgcmV0dXJuIHNlbGYucHJpbnRfcHl0aG9uKGhlYWRlciwgY29kZSkKICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShzZWxmLmdldF9maXJzdF9saW5lKGNvZGUpKQogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCJkZWZhdWx0ICVzID0gJXMiICUKICAgICAgICAgICAgKGNvZGVbMF0udmFsdWUuYXJnc1swXS5zLCBzZWxmLnRvX3NvdXJjZShjb2RlWzBdLnZhbHVlLmFyZ3NbMV0pKSkKCiAgICAjIFRoZXNlIG5ldmVyIGhhdmUgYSB1aS5jbG9zZSgpIGF0IHRoZSBlbmQKICAgIEBkaXNwYXRjaCgoJ3VpJywgJ2FkZCcpKQogICAgQGRpc3BhdGNoKCgndWknLCAnaW1hZ2VidXR0b24nKSkKICAgIEBkaXNwYXRjaCgoJ3VpJywgJ2lucHV0JykpCiAgICBAZGlzcGF0Y2goKCd1aScsICdrZXknKSkKICAgIEBkaXNwYXRjaCgoJ3VpJywgJ2xhYmVsJykpCiAgICBAZGlzcGF0Y2goKCd1aScsICd0ZXh0JykpCiAgICBAZGlzcGF0Y2goKCd1aScsICdudWxsJykpCiAgICBAZGlzcGF0Y2goKCd1aScsICdtb3VzZWFyZWEnKSkKICAgIEBkaXNwYXRjaCgoJ3VpJywgJ3RleHRidXR0b24nKSkKICAgIEBkaXNwYXRjaCgoJ3VpJywgJ3RpbWVyJykpCiAgICBAZGlzcGF0Y2goKCd1aScsICdiYXInKSkKICAgIEBkaXNwYXRjaCgoJ3VpJywgJ3ZiYXInKSkKICAgIEBkaXNwYXRjaCgoJ3VpJywgJ2hvdGJhcicpKQogICAgQGRpc3BhdGNoKCgndWknLCAnb24nKSkKICAgIEBkaXNwYXRjaCgoJ3VpJywgJ2ltYWdlJykpCiAgICBkZWYgcHJpbnRfbm9jaGlsZChzZWxmLCBoZWFkZXIsIGNvZGUpOgogICAgICAgIGlm"
        <nul set /p="IGxlbihjb2RlKSAhPSAxOgogICAgICAgICAgICBzZWxmLnByaW50X3B5dGhvbihoZWFkZXIsIGNvZGUpCiAgICAgICAgICAgIHJldHVybgogICAgICAgIGxpbmUgPSBjb2RlWzBdCiAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2xpbmUoc2VsZi5nZXRfZmlyc3RfbGluZShjb2RlKSkKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZShsaW5lLnZhbHVlLmZ1bmMuYXR0cikKICAgICAgICBzZWxmLnByaW50X2FyZ3MobGluZS52YWx1ZSkKICAgICAgICB3aXRoIHNlbGYubm90X3Jvb3QoKToKICAgICAgICAgICAgc2VsZi5wcmludF9idWdneV9rZXl3b3Jkc19hbmRfbm9kZXMoCiAgICAgICAgICAgICAgICBzZWxmLm1ha2VfcHJpbnRhYmxlX2tleXdvcmRzKGxpbmUudmFsdWUua2V5d29yZHMsCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGxpbmUudmFsdWUubGluZW5vKSwKICAgICAgICAgICAgICAgIE5vbmUsIEZhbHNlLCBGYWxzZSkKCiAgICAjIFRoZXNlIGZ1bmN0aW9ucyB0aGVtc2VsdmVzIGRvbid0IGhhdmUgYSB1aS5jbG9zZSgpIGF0IHRoZSBlbmQsIGJ1dAogICAgIyB0aGV5J3JlIGFsd2F5cyBpbW1lZGlhdGVseSBmb2xsb3dlZCBieSBvbmUgdGhhdCBkb2VzICh1c3VhbGx5CiAgICAjIHVpLmNoaWxkX29yX2ZpeGVkKCksIGJ1dCBhbHNvIHBvc3NpYmx5IG9uZSBzZXQgd2l0aCAiaGFzIikKICAgIEBkaXNwYXRjaCgoJ3VpJywgJ2J1dHRvbicpKQogICAgQGRpc3BhdGNoKCgndWknLCAnZnJhbWUnKSkKICAgIEBkaXNwYXRjaCgoJ3VpJywgJ3RyYW5zZm9ybScpKQogICAgQGRpc3BhdGNoKCgndWknLCAndmlld3BvcnQnKSkKICAgIEBkaXNwYXRjaCgoJ3VpJywgJ3dpbmRvdycpKQogICAgQGRpc3BhdGNoKCgndWknLCAnZHJhZycpKQogICAgQGRpc3BhdGNoKCgndWknLCAnaG90c3BvdF93aXRoX2NoaWxkJykpCiAgICBkZWYgcHJpbnRfb25lY2hpbGQoc2VsZiwgaGVhZGVyLCBjb2RlLCBoYXNfYmxvY2s9RmFsc2UpOgogICAgICAgICMgV2UgZXhwZWN0IHRvIGhhdmUgYXQgbGVhc3Qgb3Vyc2VsZiwgb25lIGNoaWxkLCBhbmQgdWkuY2xvc2UoKQogICAgICAgIGlmIGxlbihjb2RlKSA8IDMgb3Igc2VsZi5nZXRfZGlzcGF0Y2hfa2V5KGNvZGVbLTFdKSAhPSAoJ3VpJywgJ2Nsb3NlJyk6CiAgICAgICAgICAgIGlmIGhhc19ibG9jazoKICAgICAgICAgICAgICAgIHJhaXNlIEJhZEhhc0Jsb2NrRXhjZXB0aW9uKCkKICAgICAgICAgICAgc2VsZi5wcmludF9weXRob24oaGVhZGVyLCBjb2RlKQogICAgICAgICAgICByZXR1cm4KICAgICAgICBsaW5lID0gY29kZVswXQogICAgICAgIG5hbWUgPSBsaW5lLnZhbHVlLmZ1bmMuYXR0cgogICAgICAgIGlmIG5hbWUgPT0gJ2hvdHNwb3Rfd2l0aF9jaGlsZCc6CiAgICAgICAgICAgIG5hbWUgPSAnaG90c3BvdCcKICAgICAgICBpZiBzZWxmLmdldF9kaXNwYXRjaF9rZXkoY29kZVsxXSkgIT0gKCd1aScsICdjaGlsZF9vcl9maXhlZCcpOgogICAgICAgICAgICAjIEhhbmRsZSB0aGUgY2FzZSB3aGVyZSBhICJoYXMiIHN0YXRlbWVudCB3YXMgdXNlZAogICAgICAgICAgICBpZiBoYXNfYmxvY2s6CiAgICAgICAgICAgICAgICAjIFJlbidQeSBsZXRzIHVzZXJzIG5lc3QgImhhcyIgYmxvY2tzIGZvciBzb21lIHJlYXNvbiwgYW5kIGl0CiAgICAgICAgICAgICAgICAjIHB1dHMgdGhlIHVpLmNsb3NlKCkgc3RhdGVtZW50IGluIHRoZSB3cm9uZyBwbGFjZSB3aGVuIHRoZXkgZG8uCiAgICAgICAgICAgICAgICAjIFNpbmNlIHdlIGNoZWNrZWQgZm9yIHVpLmNsb3NlKCkgYmVpbmcgaW4gdGhlIHJpZ2h0IHBsYWNlCiAgICAgICAgICAgICAgICAjIGJlZm9yZSwgdGhlIG9ubHkgd2F5IHdlIGNvdWxkIGV2ZXIgZ2V0IGhlcmUgaXMgaWYgYSB1c2VyIGFkZGVkCiAgICAgICAgICAgICAgICAjIG9uZSBpbnNpZGUgYSBweXRob24gYmxvY2sgYXQgdGhlIGVuZC4gSWYgdGhpcyBoYXBwZW5zLCB0dXJuCiAgICAgICAgICAgICAgICAjIHRoZSB3aG9sZSBvdXRlciBibG9jayBpbnRvIFB5dGhvbiBpbnN0ZWFkIG9mIHNjcmVlbmNvZGUuCiAgICAgICAgICAgICAgICByYWlzZSBCYWRIYXNCbG9ja0V4Y2VwdGlvbigpCiAgICAgICAgICAgIGlmIG5vdCBzZWxmLnBhcnNlX2hlYWRlcihjb2RlWzFdKToKICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfcHl0aG9uKGhlYWRlciwgY29kZSkKICAgICAgICAgICAgICAgIHJldHVybgogICAgICAgICAgICBibG9jayA9IGNvZGVbMTpdCiAgICAgICAgICAgIHN0YXRlID0gc2VsZi5zYXZlX3N0YXRlKCkKICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2xpbmUoc2VsZi5nZXRfZmlyc3RfbGluZShjb2RlKSkKICAgICAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUobmFtZSkKICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfYXJncyhsaW5lLnZhbHVlKQogICAgICAgICAgICAgICAgd2l0aCBzZWxmLm5vdF9yb290KCk6CiAgICAgICAgICAgICAgICAgICAgc2VsZi5wcmludF9idWdneV9rZXl3b3Jkc19hbmRfbm9kZXMoCiAgICAgICAgICAgICAgICAgICAgICAgIHNlbGYubWFrZV9wcmludGFibGVfa2V5d29yZHMobGluZS52YWx1ZS5rZXl3b3JkcywKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBsaW5lLnZhbHVlLmxpbmVubyksCiAgICAgICAgICAgICAgICAgICAgICAgIE5vbmUsIFRydWUsIEZhbHNlKQogICAgICAgICAgICAgICAgICAgIHdpdGggc2VsZi5pbmNyZWFzZV9pbmRlbnQoKToKICAgICAgICAgICAgICAgICAgICAgICAgaWYgbGVuKGJsb2NrKSA+IDEgYW5kIGlzaW5zdGFuY2UoYmxvY2tbMV0sIGFzdC5FeHByKToKICAgICAgICAgICAgICAgICAgICAgICAgICAgICMgSWYgdGhpcyBpc24ndCB0cnVlLCB3ZSdsbCBnZXQgYSBCYWRIYXNCbG9ja0V4Y2VwdGlvbgogICAgICAgICAgICAgICAgICAgICAgICAgICAgIyBsYXRlciBhbnl3YXkuIFRoaXMgY2hlY2sgaXMganVzdCB0byBrZWVwIGl0IGZyb20gYmVpbmcKICAgICAgICAgICAgICAgICAgICAgICAgICAgICMgYW4gZXhjZXB0aW9uIHRoYXQgd2UgY2FuJ3QgaGFuZGxlLgogICAgICAgICAgICAgICAgICAgICAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2xpbmUoYmxvY2tbMV0udmFsdWUubGluZW5vKQogICAgICAgICAgICAgICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoImhhcyAiKQogICAgICAgICAgICAgICAgICAgIHNlbGYuc2tpcF9pbmRlbnRfdW50aWxfd3JpdGUgPSBUcnVlCiAgICAgICAgICAgICAgICAgICAgc2VsZi5wcmludF9ub2RlcyhibG9jaywgMSwgVHJ1ZSkKICAgICAgICAgICAgZXhjZXB0IEJhZEhhc0Jsb2NrRXhjZXB0aW9uIGFzIGU6CiAgICAgICAgICAgICAgICBzZWxmLnJvbGxiYWNrX3N0YXRlKHN0YXRlKQogICAgICAgICAgICAgICAgc2VsZi5wcmludF9weXRob24oaGVhZGVyLCBjb2RlKQogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgc2VsZi5jb21taXRfc3RhdGUoc3RhdGUpCiAgICAgICAgZWxzZToKICAgICAgICAgICAgIyBSZW1vdmUgb3Vyc2VsZiwgdWkuY2hpbGRfb3JfZml4ZWQoKSwgYW5kIHVpLmNsb3NlKCkKICAgICAgICAgICAgYmxvY2sgPSBjb2RlWzI6LTFdCiAgICAgICAgICAgIGlmIGJsb2NrIGFuZCBub3Qgc2VsZi5wYXJzZV9oZWFkZXIoYmxvY2tbMF0pOgogICAgICAgICAgICAgICAgaWYgaGFzX2Jsb2NrOgogICAgICAgICAgICAgICAgICAgIHJhaXNlIEJhZEhhc0Jsb2NrRXhjZXB0aW9uKCkKICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfcHl0aG9uKGhlYWRlciwgY29kZSkKICAgICAgICAgICAgICAgIHJldHVybgogICAgICAgICAgICBpZiBub3QgaGFzX2Jsb2NrOgogICAgICAgICAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2xpbmUoc2VsZi5nZXRfZmlyc3RfbGluZShjb2RlKSkKICAgICAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgICAgICBzZWxmLndyaXRlKG5hbWUpCiAgICAgICAgICAgIHNlbGYucHJpbnRfYXJncyhsaW5lLnZhbHVlKQogICAgICAgICAgICB3aXRoIHNlbGYubm90X3Jvb3QoKToKICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfYnVnZ3lfa2V5d29yZHNfYW5kX25vZGVzKAogICAgICAgICAgICAgICAgICAgIHNlbGYubWFrZV9wcmludGFibGVfa2V5d29yZHMobGluZS52YWx1ZS5rZXl3b3JkcywKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGxpbmUudmFsdWUubGluZW5vKSwKICAgICAgICAgICAgICAgICAgICBibG9jaywgRmFsc2UsIGhhc19ibG9jaykKCiAgICAjIFRoZXNlIGFsd2F5cyBoYXZlIGEgdWkuY2xvc2UoKSBhdCB0aGUgZW5kCiAgICBAZGlzcGF0Y2goKCd1aScsICdmaXhlZCcpKQogICAgQGRpc3BhdGNoKCgndWknLCAnZ3JpZCcpKQogICAgQGRpc3BhdGNoKCgndWknLCAnaGJveCcpKQogICAgQGRpc3BhdGNoKCgndWknLCAnc2lkZScpKQogICAgQGRpc3BhdGNoKCgndWknLCAndmJveCcpKQogICAgQGRpc3BhdGNoKCgndWknLCAnaW1hZ2VtYXAnKSkKICAgIEBkaXNwYXRjaCgoJ3VpJywgJ2RyYWdncm91cCcpKQogICAgZGVmIHByaW50X21hbnljaGlsZHJlbihzZWxmLCBoZWFkZXIsIGNvZGUsIGhhc19ibG9jaz1GYWxzZSk6CiAgICAgICAgaWYgKHNlbGYuZ2V0X2Rpc3BhdGNoX2tleShjb2RlWy0xXSkgIT0gKCd1aScsICdjbG9zZScpIG9yCiAgICAgICAgICAgIChsZW4oY29kZSkgIT0gMiBhbmQgbm90IHNlbGYucGFyc2VfaGVhZGVyKGNvZGVbMV0pKSk6CiAgICAgICAgICAgIGlmIGhhc19ibG9jazoKICAgICAgICAgICAgICAgIHJhaXNlIEJhZEhhc0Jsb2NrRXhjZXB0aW9uKCkKICAgICAgICAgICAgc2VsZi5wcmludF9weXRob24oaGVhZGVyLCBjb2RlKQogICAgICAgICAgICByZXR1cm4KICAgICAgICBsaW5lID0gY29kZVswXQogICAgICAgIGJsb2NrID0gY29kZVsxOi0xXQogICAgICAgIGlmIG5vdCBoYXNfYmxvY2s6CiAgICAgICAgICAgIHNlbGYuYWR2YW5jZV90b19saW5lKHNlbGYuZ2V0X2ZpcnN0X2xpbmUoY29kZSkpCiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUobGluZS52YWx1ZS5mdW5jLmF0dHIpCiAgICAgICAgc2VsZi5wcmludF9hcmdzKGxpbmUudmFsdWUpCiAgICAgICAgd2l0aCBzZWxmLm5vdF9yb290KCk6CiAgICAgICAgICAgIHNlbGYucHJpbnRfYnVnZ3lfa2V5d29yZHNfYW5kX25vZGVzKAogICAgICAgICAgICAgICAgc2VsZi5tYWtlX3ByaW50YWJsZV9rZXl3b3JkcyhsaW5lLnZhbHVlLmtleXdvcmRzLAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBsaW5lLnZhbHVlLmxpbmVubyksCiAgICAgICAgICAgICAgICBibG9jaywgRmFsc2UsIGhhc19ibG9jaykKCiAgICAjIFBhcnNpbmcgZnVuY3Rpb25zCgogICAgZGVmIHBhcnNlX2hlYWRlcihzZWxmLCBoZWFkZXIpOgogICAgICAgICMgR2l2ZW4gYSBQeXRob24gQVNUIG5vZGUsIHJldHVybnMgdGhlIHBhcmVudCBJRCBpZiB0aGUgbm9kZSByZXByZXNlbnRzCiAgICAgICAgIyBhIGhlYWRlciwgb3IgTm9uZSBvdGhlcndpc2UuCiAgICAgICAgaWYgKGlzaW5zdGFuY2UoaGVhZGVyLCBhc3QuQXNzaWduKSBhbmQgbGVuKGhlYWRlci50YXJnZXRzKSA9PSAxIGFuZAogICAg"
        <nul set /p="ICAgICAgICAgICAgaXNpbnN0YW5jZShoZWFkZXIudGFyZ2V0c1swXSwgYXN0Lk5hbWUpIGFuZAogICAgICAgICAgICAgICAgcmUubWF0Y2gociJfWzAtOV0rJCIsIGhlYWRlci50YXJnZXRzWzBdLmlkKSBhbmQKICAgICAgICAgICAgICAgIGlzaW5zdGFuY2UoaGVhZGVyLnZhbHVlLCBhc3QuVHVwbGUpIGFuZAogICAgICAgICAgICAgICAgbGVuKGhlYWRlci52YWx1ZS5lbHRzKSA9PSAyIGFuZAogICAgICAgICAgICAgICAgaXNpbnN0YW5jZShoZWFkZXIudmFsdWUuZWx0c1swXSwgYXN0Lk5hbWUpKToKICAgICAgICAgICAgcGFyZW50X2lkID0gaGVhZGVyLnZhbHVlLmVsdHNbMF0uaWQKICAgICAgICAgICAgaW5kZXggPSBoZWFkZXIudmFsdWUuZWx0c1sxXQogICAgICAgICAgICBpZiByZS5tYXRjaChyIl8oWzAtOV0rfG5hbWUpJCIsIHBhcmVudF9pZCkgYW5kICgKICAgICAgICAgICAgICAgICAgICBpc2luc3RhbmNlKGluZGV4LCBhc3QuTnVtKSBvcgogICAgICAgICAgICAgICAgICAgIChpc2luc3RhbmNlKGluZGV4LCBhc3QuTmFtZSkgYW5kCiAgICAgICAgICAgICAgICAgICAgcmUubWF0Y2gociJfWzAtOV0rJCIsIGluZGV4LmlkKSkpOgogICAgICAgICAgICAgICAgcmV0dXJuIHBhcmVudF9pZAogICAgICAgIHJldHVybiBOb25lCgogICAgZGVmIHBhcnNlX2FyZ3Moc2VsZiwgbm9kZSk6CiAgICAgICAgcmV0dXJuIChbc2VsZi50b19zb3VyY2UoaSkgZm9yIGkgaW4gbm9kZS52YWx1ZS5hcmdzXSwKICAgICAgICAgICAgWyhpLmFyZywgc2VsZi50b19zb3VyY2UoaS52YWx1ZSkpIGZvciBpIGluIG5vZGUudmFsdWUua2V5d29yZHNdLAogICAgICAgICAgICBub2RlLnZhbHVlLnN0YXJhcmdzIGFuZCBzZWxmLnRvX3NvdXJjZShub2RlLnZhbHVlLnN0YXJhcmdzKSwKICAgICAgICAgICAgbm9kZS52YWx1ZS5rd2FyZ3MgYW5kIHNlbGYudG9fc291cmNlKG5vZGUudmFsdWUua3dhcmdzKSkKCmNsYXNzIEJhZEhhc0Jsb2NrRXhjZXB0aW9uKEV4Y2VwdGlvbik6CiAgICBwYXNzIyBDb3B5cmlnaHQgKGMpIDIwMTQtMjAyNCBDZW5zb3JlZFVzZXJuYW1lLCBKYWNrbWNiYXJuCiMKIyBQZXJtaXNzaW9uIGlzIGhlcmVieSBncmFudGVkLCBmcmVlIG9mIGNoYXJnZSwgdG8gYW55IHBlcnNvbiBvYnRhaW5pbmcgYSBjb3B5CiMgb2YgdGhpcyBzb2Z0d2FyZSBhbmQgYXNzb2NpYXRlZCBkb2N1bWVudGF0aW9uIGZpbGVzICh0aGUgIlNvZnR3YXJlIiksIHRvIGRlYWwKIyBpbiB0aGUgU29mdHdhcmUgd2l0aG91dCByZXN0cmljdGlvbiwgaW5jbHVkaW5nIHdpdGhvdXQgbGltaXRhdGlvbiB0aGUgcmlnaHRzCiMgdG8gdXNlLCBjb3B5LCBtb2RpZnksIG1lcmdlLCBwdWJsaXNoLCBkaXN0cmlidXRlLCBzdWJsaWNlbnNlLCBhbmQvb3Igc2VsbAojIGNvcGllcyBvZiB0aGUgU29mdHdhcmUsIGFuZCB0byBwZXJtaXQgcGVyc29ucyB0byB3aG9tIHRoZSBTb2Z0d2FyZSBpcwojIGZ1cm5pc2hlZCB0byBkbyBzbywgc3ViamVjdCB0byB0aGUgZm9sbG93aW5nIGNvbmRpdGlvbnM6CiMKIyBUaGUgYWJvdmUgY29weXJpZ2h0IG5vdGljZSBhbmQgdGhpcyBwZXJtaXNzaW9uIG5vdGljZSBzaGFsbCBiZSBpbmNsdWRlZCBpbgojIGFsbCBjb3BpZXMgb3Igc3Vic3RhbnRpYWwgcG9ydGlvbnMgb2YgdGhlIFNvZnR3YXJlLgojCiMgVEhFIFNPRlRXQVJFIElTIFBST1ZJREVEICJBUyBJUyIsIFdJVEhPVVQgV0FSUkFOVFkgT0YgQU5ZIEtJTkQsIEVYUFJFU1MgT1IKIyBJTVBMSUVELCBJTkNMVURJTkcgQlVUIE5PVCBMSU1JVEVEIFRPIFRIRSBXQVJSQU5USUVTIE9GIE1FUkNIQU5UQUJJTElUWSwKIyBGSVRORVNTIEZPUiBBIFBBUlRJQ1VMQVIgUFVSUE9TRSBBTkQgTk9OSU5GUklOR0VNRU5ULiBJTiBOTyBFVkVOVCBTSEFMTCBUSEUKIyBBVVRIT1JTIE9SIENPUFlSSUdIVCBIT0xERVJTIEJFIExJQUJMRSBGT1IgQU5ZIENMQUlNLCBEQU1BR0VTIE9SIE9USEVSCiMgTElBQklMSVRZLCBXSEVUSEVSIElOIEFOIEFDVElPTiBPRiBDT05UUkFDVCwgVE9SVCBPUiBPVEhFUldJU0UsIEFSSVNJTkcgRlJPTSwKIyBPVVQgT0YgT1IgSU4gQ09OTkVDVElPTiBXSVRIIFRIRSBTT0ZUV0FSRSBPUiBUSEUgVVNFIE9SIE9USEVSIERFQUxJTkdTIElOIFRIRQojIFNPRlRXQVJFLgoKZnJvbSBfX2Z1dHVyZV9fIGltcG9ydCB1bmljb2RlX2xpdGVyYWxzCmltcG9ydCBzeXMKZnJvbSBvcGVyYXRvciBpbXBvcnQgaXRlbWdldHRlcgoKZnJvbSB1dGlsIGltcG9ydCBEZWNvbXBpbGVyQmFzZSwgRmlyc3QsIHJlY29uc3RydWN0X3BhcmFtaW5mbywgXAogICAgICAgICAgICAgICAgIHJlY29uc3RydWN0X2FyZ2luZm8sIHNwbGl0X2xvZ2ljYWxfbGluZXMsIERpc3BhdGNoZXIKCmltcG9ydCBhdGxkZWNvbXBpbGVyCgpmcm9tIHJlbnB5IGltcG9ydCB1aSwgc2wyCmZyb20gcmVucHkuYXN0IGltcG9ydCBQeUV4cHIKZnJvbSByZW5weS50ZXh0IGltcG9ydCB0ZXh0CmZyb20gcmVucHkuc2wyIGltcG9ydCBzbGRpc3BsYXlhYmxlcyBhcyBzbGQKZnJvbSByZW5weS5kaXNwbGF5IGltcG9ydCBsYXlvdXQsIGJlaGF2aW9yLCBpbSwgbW90aW9uLCBkcmFnZHJvcCwgdHJhbnNmb3JtCgojIE1haW4gQVBJCgpkZWYgcHByaW50KG91dF9maWxlLCBhc3QsIG9wdGlvbnMsCiAgICAgICAgICAgaW5kZW50X2xldmVsPTAsIGxpbmVudW1iZXI9MSwgc2tpcF9pbmRlbnRfdW50aWxfd3JpdGU9RmFsc2UpOgogICAgcmV0dXJuIFNMMkRlY29tcGlsZXIob3V0X2ZpbGUsIG9wdGlvbnMpLmR1bXAoCiAgICAgICAgYXN0LCBpbmRlbnRfbGV2ZWwsIGxpbmVudW1iZXIsIHNraXBfaW5kZW50X3VudGlsX3dyaXRlKQoKIyBJbXBsZW1lbnRhdGlvbgoKY2xhc3MgU0wyRGVjb21waWxlcihEZWNvbXBpbGVyQmFzZSk6CiAgICAiIiIKICAgIEFuIG9iamVjdCB3aGljaCBoYW5kbGVzIHRoZSBkZWNvbXBpbGF0aW9uIG9mIHJlbnB5IHNjcmVlbiBsYW5ndWFnZSAyIHNjcmVlbnMgdG8gYSBnaXZlbiBzdHJlYW0KICAgICIiIgoKICAgIGRlZiBfX2luaXRfXyhzZWxmLCBvdXRfZmlsZSwgb3B0aW9ucyk6CiAgICAgICAgc3VwZXIoU0wyRGVjb21waWxlciwgc2VsZikuX19pbml0X18ob3V0X2ZpbGUsIG9wdGlvbnMpCgogICAgIyBUaGlzIGRpY3Rpb25hcnkgaXMgYSBtYXBwaW5nIG9mIENsYXNzOiB1bmJvdW5kX21ldGhvZCwgd2hpY2ggaXMgdXNlZCB0byBkZXRlcm1pbmUKICAgICMgd2hhdCBtZXRob2QgdG8gY2FsbCBmb3Igd2hpY2ggc2xhc3QgY2xhc3MKICAgIGRpc3BhdGNoID0gRGlzcGF0Y2hlcigpCgogICAgZGVmIHByaW50X25vZGUoc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShhc3QubG9jYXRpb25bMV0pCiAgICAgICAgc2VsZi5kaXNwYXRjaC5nZXQodHlwZShhc3QpLCB0eXBlKHNlbGYpLnByaW50X3Vua25vd24pKHNlbGYsIGFzdCkKCiAgICBAZGlzcGF0Y2goc2wyLnNsYXN0LlNMU2NyZWVuKQogICAgZGVmIHByaW50X3NjcmVlbihzZWxmLCBhc3QpOgoKICAgICAgICAjIFByaW50IHRoZSBzY3JlZW4gc3RhdGVtZW50IGFuZCBjcmVhdGUgdGhlIGJsb2NrCiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoInNjcmVlbiAlcyIgJSBhc3QubmFtZSkKICAgICAgICAjIElmIHdlIGhhdmUgcGFyYW1ldGVycywgcHJpbnQgdGhlbS4KICAgICAgICBpZiBhc3QucGFyYW1ldGVyczoKICAgICAgICAgICAgc2VsZi53cml0ZShyZWNvbnN0cnVjdF9wYXJhbWluZm8oYXN0LnBhcmFtZXRlcnMpKQoKICAgICAgICAjIHByaW50IGNvbnRlbnRzCiAgICAgICAgZmlyc3RfbGluZSwgb3RoZXJfbGluZXMgPSBzZWxmLnNvcnRfa2V5d29yZHNfYW5kX2NoaWxkcmVuKGFzdCkKCiAgICAgICAgIyBhcHBhcmVudGx5LCBzY3JlZW4gY29udGVudHMgYXJlIG9wdGlvbmFsLgogICAgICAgIHNlbGYucHJpbnRfa2V5d29yZF9vcl9jaGlsZChmaXJzdF9saW5lLCBmaXJzdF9saW5lPVRydWUsIGhhc19ibG9jaz1ib29sKG90aGVyX2xpbmVzKSkKICAgICAgICBpZiBvdGhlcl9saW5lczoKICAgICAgICAgICAgd2l0aCBzZWxmLmluY3JlYXNlX2luZGVudCgpOgogICAgICAgICAgICAgICAgZm9yIGxpbmUgaW4gb3RoZXJfbGluZXM6CiAgICAgICAgICAgICAgICAgICAgc2VsZi5wcmludF9rZXl3b3JkX29yX2NoaWxkKGxpbmUpCgogICAgQGRpc3BhdGNoKHNsMi5zbGFzdC5TTElmKQogICAgZGVmIHByaW50X2lmKHNlbGYsIGFzdCk6CiAgICAgICAgIyBpZiBhbmQgc2hvd2lmIHNoYXJlIGEgbG90IG9mIHRoZSBzYW1lIGluZnJhc3RydWN0dXJlCiAgICAgICAgc2VsZi5fcHJpbnRfaWYoYXN0LCAiaWYiKQoKICAgIEBkaXNwYXRjaChzbDIuc2xhc3QuU0xTaG93SWYpCiAgICBkZWYgcHJpbnRfc2hvd2lmKHNlbGYsIGFzdCk6CiAgICAgICAgIyBzbyBmb3IgaWYgYW5kIHNob3dpZiB3ZSBqdXN0IGNhbGwgYW4gdW5kZXJseWluZyBmdW5jdGlvbiB3aXRoIGFuIGV4dHJhIGFyZ3VtZW50CiAgICAgICAgc2VsZi5fcHJpbnRfaWYoYXN0LCAic2hvd2lmIikKCiAgICBkZWYgX3ByaW50X2lmKHNlbGYsIGFzdCwga2V5d29yZCk6CiAgICAgICAgIyB0aGUgZmlyc3QgY29uZGl0aW9uIGlzIG5hbWVkIGlmIG9yIHNob3dpZiwgdGhlIHJlc3QgZWxpZgogICAgICAgIGtleXdvcmQgPSBGaXJzdChrZXl3b3JkLCAiZWxpZiIpCiAgICAgICAgZm9yIGNvbmRpdGlvbiwgYmxvY2sgaW4gYXN0LmVudHJpZXM6CiAgICAgICAgICAgIHNlbGYuYWR2YW5jZV90b19saW5lKGJsb2NrLmxvY2F0aW9uWzFdKQogICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgICMgaWYgY29uZGl0aW9uIGlzIE5vbmUsIHRoaXMgaXMgdGhlIGVsc2UgY2xhdXNlCiAgICAgICAgICAgIGlmIGNvbmRpdGlvbiBpcyBOb25lOgogICAgICAgICAgICAgICAgc2VsZi53cml0ZSgiZWxzZSIpCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCIlcyAlcyIgJSAoa2V5d29yZCgpLCBjb25kaXRpb24pKQoKICAgICAgICAgICAgIyBFdmVyeSBjb25kaXRpb24gaGFzIGEgYmxvY2sgb2YgdHlwZSBzbGFzdC5TTEJsb2NrCiAgICAgICAgICAgIHNlbGYucHJpbnRfYmxvY2soYmxvY2ssIGltbWVkaWF0ZV9ibG9jaz1UcnVlKQoKICAgIGRlZiBwcmludF9ibG9jayhzZWxmLCBhc3QsIGltbWVkaWF0ZV9ibG9jaz1GYWxzZSk6CiAgICAgICAgIyByZXByZXNlbnRzIGFuIFNMQmxvY2sgbm9kZSwgd2hpY2ggaXMgYSBjb250YWluZXIgb2Yga2V5d29yZCBhcmd1bWVudHMgYW5kIGNoaWxkcmVuCiAgICAgICAgIwogICAgICAgICMgYmxvY2sgaXMgYSBjaGlsZCBvZiBzaG93aWYsIGlmLCB1c2UsIHVzZXItZGVmaW5lZCBkaXNwbGF5YWJsZXMuCiAgICAgICAgIyBmb3Igc2hvd2lmLCBpZiBhbmQgdXNlLCBubyBrZXl3b3JkIHByb3BlcnRpZXMgb24gdGhlIHNhbWUgbGluZSBhcmUgYWxsb3dlZAogICAgICAgICMgZm9yIGN1c3RvbSBkaXNwbGF5YWJsZXMsIHRoZXkgYXJlIGFsbG93ZWQuCiAgICAgICAgIwogICAgICAgICMgaW1tZWRpYXRlX2Jsb2NrOiBib29sZWFuLCBpbmRpY2F0ZXMgdGhhdCBubyBrZXl3b3JkIHByb3BlcnRpZXMgYXJlIGJlZm9yZSB0aGUgOiwgYW5kIHRoYXQKICAgICAgICAjIGEgYmxvY2sgaXMgcmVxdWlyZWQKICAgICAgICBmaXJzdF9saW5lLCBvdGhlcl9saW5lcyA9IHNlbGYuc29ydF9rZXl3b3Jkc19hbmRfY2hpbGRyZW4oYXN0LCBpbW1lZGlhdGVfYmxvY2s9aW1tZWRpYXRlX2Jsb2NrKQoKICAg"
        <nul set /p="ICAgICBoYXNfYmxvY2sgPSBpbW1lZGlhdGVfYmxvY2sgb3IgYm9vbChvdGhlcl9saW5lcykKCiAgICAgICAgc2VsZi5wcmludF9rZXl3b3JkX29yX2NoaWxkKGZpcnN0X2xpbmUsIGZpcnN0X2xpbmU9VHJ1ZSwgaGFzX2Jsb2NrPWhhc19ibG9jaykKCiAgICAgICAgaWYgb3RoZXJfbGluZXM6CiAgICAgICAgICAgIHdpdGggc2VsZi5pbmNyZWFzZV9pbmRlbnQoKToKICAgICAgICAgICAgICAgIGZvciBsaW5lIGluIG90aGVyX2xpbmVzOgogICAgICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfa2V5d29yZF9vcl9jaGlsZChsaW5lKQoKICAgICAgICAgICAgIyBzcGVjaWFsIGNhc2UsIGEgYmxvY2sgaXMgZm9yY2VkLCB3aGlsZSB0aGVyZSBpcyBubyBjb250ZW50CiAgICAgICAgZWxpZiBpbW1lZGlhdGVfYmxvY2s6CiAgICAgICAgICAgIHdpdGggc2VsZi5pbmNyZWFzZV9pbmRlbnQoKToKICAgICAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoInBhc3MiKQoKICAgIEBkaXNwYXRjaChzbDIuc2xhc3QuU0xGb3IpCiAgICBkZWYgcHJpbnRfZm9yKHNlbGYsIGFzdCk6CiAgICAgICAgIyBTaW5jZSB0dXBsZSB1bnBpY2tsaW5nIGlzIGhhcmQsIHJlbnB5IGp1c3QgZ2l2ZXMgdXAgYW5kIGluc2VydHMgYQogICAgICAgICMgJCBhLGIsYyA9IF9zbDJfaSBhZnRlciB0aGUgZm9yIHN0YXRlbWVudCBpZiBhbnkgdHVwbGUgdW5wYWNraW5nIHdhcwogICAgICAgICMgYXR0ZW1wdGVkIGluIHRoZSBmb3Igc3RhdGVtZW50LiBEZXRlY3QgdGhpcyBhbmQgaWdub3JlIHRoaXMgc2xhc3QuU0xQeXRob24gZW50cnkKICAgICAgICBpZiBhc3QudmFyaWFibGUgPT0gIl9zbDJfaSI6CiAgICAgICAgICAgIHZhcmlhYmxlID0gYXN0LmNoaWxkcmVuWzBdLmNvZGUuc291cmNlWzotOV0KICAgICAgICAgICAgY2hpbGRyZW4gPSBhc3QuY2hpbGRyZW5bMTpdCiAgICAgICAgZWxzZToKICAgICAgICAgICAgdmFyaWFibGUgPSBhc3QudmFyaWFibGUuc3RyaXAoKSArICIgIgogICAgICAgICAgICBjaGlsZHJlbiA9IGFzdC5jaGlsZHJlbgoKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgaWYgaGFzYXR0cihhc3QsICJpbmRleF9leHByZXNzaW9uIikgYW5kIGFzdC5pbmRleF9leHByZXNzaW9uIGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKCJmb3IgJXNpbmRleCAlcyBpbiAlczoiICUgKHZhcmlhYmxlLCBhc3QuaW5kZXhfZXhwcmVzc2lvbiwgYXN0LmV4cHJlc3Npb24pKQoKICAgICAgICBlbHNlOgogICAgICAgICAgICBzZWxmLndyaXRlKCJmb3IgJXNpbiAlczoiICUgKHZhcmlhYmxlLCBhc3QuZXhwcmVzc2lvbikpCgogICAgICAgICMgZm9yIGRvZXNuJ3QgY29udGFpbiBhIGJsb2NrLCBidXQganVzdCBhIGxpc3Qgb2YgY2hpbGQgbm9kZXMKICAgICAgICBzZWxmLnByaW50X25vZGVzKGNoaWxkcmVuLCAxKQoKICAgIEBkaXNwYXRjaChzbDIuc2xhc3QuU0xDb250aW51ZSkKICAgIGRlZiBwcmludF9jb250aW51ZShzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCJjb250aW51ZSIpCgogICAgQGRpc3BhdGNoKHNsMi5zbGFzdC5TTEJyZWFrKQogICAgZGVmIHByaW50X2JyZWFrKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoImJyZWFrIikKCiAgICBAZGlzcGF0Y2goc2wyLnNsYXN0LlNMUHl0aG9uKQogICAgZGVmIHByaW50X3B5dGhvbihzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKCiAgICAgICAgIyBFeHRyYWN0IHRoZSBzb3VyY2UgY29kZSBmcm9tIHRoZSBzbGFzdC5TTFB5dGhvbiBvYmplY3QuIElmIGl0IHN0YXJ0cyB3aXRoIGEKICAgICAgICAjIG5ld2xpbmUsIHByaW50IGl0IGFzIGEgcHl0aG9uIGJsb2NrLCBlbHNlLCBwcmludCBpdCBhcyBhICQgc3RhdGVtZW50CiAgICAgICAgY29kZSA9IGFzdC5jb2RlLnNvdXJjZQogICAgICAgIGlmIGNvZGUuc3RhcnRzd2l0aCgiXG4iKToKICAgICAgICAgICAgY29kZSA9IGNvZGVbMTpdCiAgICAgICAgICAgIHNlbGYud3JpdGUoInB5dGhvbjoiKQogICAgICAgICAgICB3aXRoIHNlbGYuaW5jcmVhc2VfaW5kZW50KCk6CiAgICAgICAgICAgICAgICBzZWxmLndyaXRlX2xpbmVzKHNwbGl0X2xvZ2ljYWxfbGluZXMoY29kZSkpCiAgICAgICAgZWxzZToKICAgICAgICAgICAgc2VsZi53cml0ZSgiJCAlcyIgJSBjb2RlKQoKICAgIEBkaXNwYXRjaChzbDIuc2xhc3QuU0xQYXNzKQogICAgZGVmIHByaW50X3Bhc3Moc2VsZiwgYXN0KToKICAgICAgICAjIEEgcGFzcyBzdGF0ZW1lbnQKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgicGFzcyIpCgogICAgQGRpc3BhdGNoKHNsMi5zbGFzdC5TTFVzZSkKICAgIGRlZiBwcmludF91c2Uoc2VsZiwgYXN0KToKICAgICAgICAjIEEgdXNlIHN0YXRlbWVudCByZXF1aXJlcyByZWNvbnN0cnVjdGluZyB0aGUgYXJndW1lbnRzIGl0IHdhbnRzIHRvIHBhc3MKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgidXNlICIpCiAgICAgICAgYXJncyA9IHJlY29uc3RydWN0X2FyZ2luZm8oYXN0LmFyZ3MpCiAgICAgICAgaWYgaXNpbnN0YW5jZShhc3QudGFyZ2V0LCBQeUV4cHIpOgogICAgICAgICAgICBzZWxmLndyaXRlKCJleHByZXNzaW9uICVzIiAlIGFzdC50YXJnZXQpCiAgICAgICAgICAgIGlmIGFyZ3M6CiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCIgcGFzcyAiKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYud3JpdGUoIiVzIiAlIGFzdC50YXJnZXQpCgogICAgICAgIHNlbGYud3JpdGUoIiVzIiAlIGFyZ3MpCiAgICAgICAgaWYgaGFzYXR0cihhc3QsICdpZCcpIGFuZCBhc3QuaWQgaXMgbm90IE5vbmU6CiAAAAAAAIAAgCAgICAgICAgICAgc2VsZi53cml0ZSgiIGlkICVzIiAlIGFzdC5pZCkKCiAgICAgICAgaWYgaGFzYXR0cihhc3QsICdibG9jaycpIGFuZCBhc3QuYmxvY2s6CiAgICAgICAgICAgIHNlbGYucHJpbnRfYmxvY2soYXN0LmJsb2NrKQoKICAgIEBkaXNwYXRjaChzbDIuc2xhc3QuU0xUcmFuc2NsdWRlKQogICAgZGVmIHByaW50X3RyYW5zY2x1ZGUoc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgidHJhbnNjbHVkZSIpCgogICAgQGRpc3BhdGNoKHNsMi5zbGFzdC5TTERlZmF1bHQpCiAgICBkZWYgcHJpbnRfZGVmYXVsdChzZWxmLCBhc3QpOgogICAgICAgICMgQSBkZWZhdWx0IHN0YXRlbWVudAogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCJkZWZhdWx0ICVzID0gJXMiICUgKGFzdC52YXJpYWJsZSwgYXN0LmV4cHJlc3Npb24pKQoKICAgIEBkaXNwYXRjaChzbDIuc2xhc3QuU0xEaXNwbGF5YWJsZSkKICAgIGRlZiBwcmludF9kaXNwbGF5YWJsZShzZWxmLCBhc3QsIGhhc19ibG9jaz1GYWxzZSk6CiAgICAgICAgIyBzbGFzdC5TTERpc3BsYXlhYmxlIHJlcHJlc2VudHMgYSB2YXJpZXR5IG9mIHN0YXRlbWVudHMuIFdlIGNhbiBmaWd1cmUgb3V0CiAgICAgICAgIyB3aGF0IHN0YXRlbWVudCBpdCByZXByZXNlbnRzIGJ5IGFuYWx5emluZyB0aGUgY2FsbGVkIGRpc3BsYXlhYmxlIGFuZCBzdHlsZQogICAgICAgICMgYXR0cmlidXRlcy4KICAgICAgICBrZXkgPSAoYXN0LmRpc3BsYXlhYmxlLCBhc3Quc3R5bGUpCiAgICAgICAgbmFtZUFuZENoaWxkcmVuID0gc2VsZi5kaXNwbGF5YWJsZV9uYW1lcy5nZXQoa2V5KQoKICAgICAgICBpZiBuYW1lQW5kQ2hpbGRyZW4gaXMgTm9uZSBhbmQgc2VsZi5vcHRpb25zLnNsX2N1c3RvbV9uYW1lczoKICAgICAgICAgICAgIyBjaGVjayBpZiB3ZSBoYXZlIGEgbmFtZSByZWdpc3RlcmVkIGZvciB0aGlzIGRpc3BsYXlhYmxlCiAgICAgICAgICAgIG5hbWVBbmRDaGlsZHJlbiA9IHNlbGYub3B0aW9ucy5zbF9jdXN0b21fbmFtZXMuZ2V0KGFzdC5kaXNwbGF5YWJsZS5fX25hbWVfXykKICAgICAgICAgICAgc2VsZi5wcmludF9kZWJ1ZygiU3Vic3RpdHV0ZWQgJ3t9JyBhcyB0aGUgbmFtZSBmb3IgZGlzcGxheWFibGUge30iLmZvcm1hdChuYW1lQW5kQ2hpbGRyZW5bMF0sIGFzdC5kaXNwbGF5YWJsZSkpCgogICAgICAgIGlmIG5hbWVBbmRDaGlsZHJlbiBpcyBOb25lOgogICAgICAgICAgICAjIFRoaXMgaXMgYSAodXNlci1kZWZpbmVkKSBkaXNwbGF5YWJsZSB3ZSBkb24ndCBrbm93IGFib3V0LgogICAgICAgICAgICAjIGZhbGxiYWNrOiBhc3N1bWUgdGhlIG5hbWUgb2YgdGhlIGRpc3BsYXlhYmxlIG1hdGNoZXMgdGhlIGdpdmVuIHN0eWxlCiAgICAgICAgICAgICMgdGhpcyBpcyByYXRoZXIgb2Z0ZW4gdGhlIGNhc2UuIEhvd2V2ZXIsIGFzIGl0IG1heSBiZSB3cm9uZyB3ZSBoYXZlIHRvCiAgICAgICAgICAgICMgcHJpbnQgYSBkZWJ1ZyBtZXNzYWdlCiAgICAgICAgICAgIG5hbWVBbmRDaGlsZHJlbiA9IChhc3Quc3R5bGUsICdtYW55JykKICAgICAgICAgICAgc2VsZi5wcmludF9kZWJ1ZygKICIiIldhcm5pbmc6IEVuY291bnRlcmVkIGEgdXNlci1kZWZpbmVkIGRpc3BsYXlhYmxlIG9mIHR5cGUgJ3t9Jy4KICAgIFVuZm9ydHVuYXRlbHksIHRoZSBuYW1lIG9mIHVzZXItZGVmaW5lZCBkaXNwbGF5YWJsZXMgaXMgbm90IHJlY29yZGVkIGluIHRoZSBjb21waWxlZCBmaWxlLgogICAgRm9yIG5vdyB0aGUgc3R5bGUgbmFtZSAne30nIHdpbGwgYmUgc3Vic3RpdHV0ZWQuCiAgICBUbyBjaGVjayBpZiB0aGlzIGlzIGNvcnJlY3QsIGZpbmQgdGhlIGNvcnJlc3BvbmRpbmcgcmVucHkucmVnaXN0ZXJfc2xfZGlzcGxheWFibGUgY2FsbC4iIiIuZm9ybWF0KAogICAgICAgICAgICAgICAgICAgIGFzdC5kaXNwbGF5YWJsZSwgYXN0LnN0eWxlCiAgICAgICAgICAgICAgICApCiAgICAgICAgICAgICkKCiAgICAgICAgKG5hbWUsIGNoaWxkcmVuKSA9IG5hbWVBbmRDaGlsZHJlbgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKG5hbWUpCiAgICAgICAgaWYgYXN0LnBvc2l0aW9uYWw6CiAgICAgICAgICAgIHNlbGYud3JpdGUoIiAiICsgIiAiLmpvaW4oYXN0LnBvc2l0aW9uYWwpKQoKICAgICAgICBhdGxfdHJhbnNmb3JtID0gZ2V0YXR0cihhc3QsICdhdGxfdHJhbnNmb3JtJywgTm9uZSkKICAgICAgICAjIFRoZSBBU1QgY29udGFpbnMgbm8gaW5kaWNhdGlvbiBvZiB3aGV0aGVyIG9yIG5vdCAiaGFzIiBibG9ja3MKICAgICAgICAjIHdlcmUgdXNlZC4gV2UnbGwgdXNlIG9uZSBhbnkgdGltZSBpdCdzIHBvc3NpYmxlIChleGNlcHQgZm9yCiAgICAgICAgIyBkaXJlY3RseSBuZXN0aW5nIHRoZW0sIG9yIGlmIHRoZXkgd291bGRuJ3QgY29udGFpbiBhbnkgY2hpbGRyZW4pLAogICAgICAgICMgc2luY2UgaXQgcmVzdWx0cyBpbiBjbGVhbmVyIGNvZGUuCgogICAgICAgICMgaWYgd2UncmUgbm90IGFscmVhZHkgaW4gYSBoYXMgYmxvY2ssIGFuZCBoYXZlIGEgc2luZ2xlIGNoaWxkIHRoYXQncyBhIGRpc3BsYXlhYmxlLAogICAgICAgICMgd2hpY2ggaXRzZWxmIGhhcyBjaGlsZHJlbiwgYW5kIHRoZSBsaW5lIG51bWJlciBvZiB0aGlzIGNoaWxkIGlzIGFmdGVyIGFueSBhdGwKICAgICAgICAjIHRyYW5zZm9ybSBvciBrZXl3b3JkIHdlIGNhbiBzYWZlbHkgdXNlIGEgaGFzIHN0YXRlbWVudAogICAgICAgIGlmIChub3QgaGFzX2Jsb2NrCiAgICAgICAgICAgICAgICBhbmQgY2hpbGRyZW4gPT0gMQogICAgICAg"
        <nul set /p="ICAgICAgICAgYW5kIGxlbihhc3QuY2hpbGRyZW4pID09IDEKICAgICAgICAgICAgICAgIGFuZCBpc2luc3RhbmNlKGFzdC5jaGlsZHJlblswXSwgc2wyLnNsYXN0LlNMRGlzcGxheWFibGUpCiAgICAgICAgICAgICAgICBhbmQgYXN0LmNoaWxkcmVuWzBdLmNoaWxkcmVuCiAgICAgICAgICAgICAgICBhbmQgKG5vdCBhc3Qua2V5d29yZAogICAgICAgICAgICAgICAgICAgICAjIHRoaXMgbGluZSBzaG91ZGxuJ3QgYmUgbmVjZXNzYXJ5LCBidXQgZ3VhcmRzIGFnYWluc3QgYnJva2VuIGtleXdvcmRzCiAgICAgICAgICAgICAgICAgICAgIG9yIChhc3Qua2V5d29yZFstMV1bMV0gaXMgbm90IE5vbmUgYW5kCiAgICAgICAgICAgICAgICAgICAgICAgICBhc3QuY2hpbGRyZW5bMF0ubG9jYXRpb25bMV0gPiBhc3Qua2V5d29yZFstMV1bMV0ubGluZW51bWJlcgogICAgICAgICAgICAgICAgICAgICkpCiAgICAgICAgICAgICAgICBhbmQgKGF0bF90cmFuc2Zvcm0gaXMgTm9uZQogICAgICAgICAgICAgICAgICAgIG9yIGFzdC5jaGlsZHJlblswXS5sb2NhdGlvblsxXSA+IGF0bF90cmFuc2Zvcm0ubG9jWzFdKSk6CgogICAgICAgICAgICBmaXJzdF9saW5lLCBvdGhlcl9saW5lcyA9IHNlbGYuc29ydF9rZXl3b3Jkc19hbmRfY2hpbGRyZW4oYXN0LCBpZ25vcmVfY2hpbGRyZW49VHJ1ZSkKICAgICAgICAgICAgc2VsZi5wcmludF9rZXl3b3JkX29yX2NoaWxkKGZpcnN0X2xpbmUsIGZpcnN0X2xpbmU9VHJ1ZSwgaGFzX2Jsb2NrPVRydWUpCgogICAgICAgICAgICB3aXRoIHNlbGYuaW5jcmVhc2VfaW5kZW50KCk6CiAgICAgICAgICAgICAgICBmb3IgbGluZSBpbiBvdGhlcl9saW5lczoKICAgICAgICAgICAgICAgICAgICBzZWxmLnByaW50X2tleXdvcmRfb3JfY2hpbGQobGluZSkKCiAgICAgICAgICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShhc3QuY2hpbGRyZW5bMF0ubG9jYXRpb25bMV0pCiAgICAgICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCJoYXMgIikKCiAgICAgICAgICAgICAgICBzZWxmLnNraXBfaW5kZW50X3VudGlsX3dyaXRlID0gVHJ1ZQogICAgICAgICAgICAgICAgc2VsZi5wcmludF9kaXNwbGF5YWJsZShhc3QuY2hpbGRyZW5bMF0sIFRydWUpCgogICAgICAgIGVsaWYgaGFzX2Jsb2NrOgogICAgICAgICAgICAjIGhhcyBibG9jazogZm9yIG5vdywgYXNzdW1lIG5vIGJsb2NrIG9mIGFueSBraW5kIHByZXNlbnQKICAgICAgICAgICAgZmlyc3RfbGluZSwgb3RoZXJfbGluZXMgPSBzZWxmLnNvcnRfa2V5d29yZHNfYW5kX2NoaWxkcmVuKGFzdCkKICAgICAgICAgICAgc2VsZi5wcmludF9rZXl3b3JkX29yX2NoaWxkKGZpcnN0X2xpbmUsIGZpcnN0X2xpbmU9VHJ1ZSwgaGFzX2Jsb2NrPUZhbHNlKQogICAgICAgICAgICBmb3IgbGluZSBpbiBvdGhlcl9saW5lczoKICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfa2V5d29yZF9vcl9jaGlsZChsaW5lKQoKICAgICAgICBlbHNlOgogICAgICAgICAgICBmaXJzdF9saW5lLCBvdGhlcl9saW5lcyA9IHNlbGYuc29ydF9rZXl3b3Jkc19hbmRfY2hpbGRyZW4oYXN0KQogICAgICAgICAgICBzZWxmLnByaW50X2tleXdvcmRfb3JfY2hpbGQoZmlyc3RfbGluZSwgZmlyc3RfbGluZT1UcnVlLCBoYXNfYmxvY2s9Ym9vbChvdGhlcl9saW5lcykpCgogICAgICAgICAgICB3aXRoIHNlbGYuaW5jcmVhc2VfaW5kZW50KCk6CiAgICAgICAgICAgICAgICBmb3IgbGluZSBpbiBvdGhlcl9saW5lczoKICAgICAgICAgICAgICAgICAgICBzZWxmLnByaW50X2tleXdvcmRfb3JfY2hpbGQobGluZSkKCiAgICBkaXNwbGF5YWJsZV9uYW1lcyA9IHsKICAgICAgICAoYmVoYXZpb3IuQXJlYVBpY2tlciwgImRlZmF1bHQiKTogICgiYXJlYXBpY2tlciIsIDEpLAogICAgICAgIChiZWhhdmlvci5CdXR0b24sICJidXR0b24iKTogICAgICAgKCJidXR0b24iLCAxKSwKICAgICAgICAoYmVoYXZpb3IuRGlzbWlzc0JlaGF2aW9yLCAiZGVmYXVsdCIpOiAoImRpc21pc3MiLCAwKSwKICAgICAgICAoYmVoYXZpb3IuSW5wdXQsICJpbnB1dCIpOiAgICAgICAgICgiaW5wdXQiLCAwKSwKICAgICAgICAoYmVoYXZpb3IuTW91c2VBcmVhLCAwKTogICAgICAgICAgICgibW91c2VhcmVhIiwgMCksCiAgICAgICAgKGJlaGF2aW9yLk1vdXNlQXJlYSwgTm9uZSk6ICAgICAgICAoIm1vdXNlYXJlYSIsIDApLAogICAgICAgIChiZWhhdmlvci5PbkV2ZW50LCAwKTogICAgICAgICAgICAgKCJvbiIsIDApLAogICAgICAgIChiZWhhdmlvci5PbkV2ZW50LCBOb25lKTogICAgICAgICAgKCJvbiIsIDApLAogICAgICAgIChiZWhhdmlvci5UaW1lciwgImRlZmF1bHQiKTogICAgICAgKCJ0aW1lciIsIDApLAogICAgICAgIChkcmFnZHJvcC5EcmFnLCAiZHJhZyIpOiAgICAgICAgICAgKCJkcmFnIiwgMSksCiAgICAgICAgKGRyYWdkcm9wLkRyYWcsIE5vbmUpOiAgICAgICAgICAgICAoImRyYWciLCAxKSwKICAgICAgICAoZHJhZ2Ryb3AuRHJhZ0dyb3VwLCBOb25lKTogICAgICAgICgiZHJhZ2dyb3VwIiwgJ21hbnknKSwKICAgICAgICAoaW0uaW1hZ2UsICJkZWZhdWx0Iik6ICAgICAgICAgICAgICgiaW1hZ2UiLCAwKSwKICAgICAgICAobGF5b3V0LkdyaWQsICJncmlkIik6ICAgICAgICAgICAgICgiZ3JpZCIsICdtYW55JyksCiAgICAgICAgKGxheW91dC5NdWx0aUJveCwgImZpeGVkIik6ICAgICAgICAoImZpeGVkIiwgJ21hbnknKSwKICAgICAgICAobGF5b3V0Lk11bHRpQm94LCAiaGJveCIpOiAgICAgICAgICgiaGJveCIsICdtYW55JyksCiAgICAgICAgKGxheW91dC5NdWx0aUJveCwgInZib3giKTogICAgICAgICAoInZib3giLCAnbWFueScpLAogICAgICAgIChsYXlvdXQuTmVhclJlY3QsICJkZWZhdWx0Iik6ICAgICAgKCJuZWFycmVjdCIsIDEpLAogICAgICAgIChsYXlvdXQuTnVsbCwgImRlZmF1bHQiKTogICAgICAgICAgKCJudWxsIiwgMCksCiAgICAgICAgKGxheW91dC5TaWRlLCAic2lkZSIpOiAgICAgICAgICAgICAoInNpZGUiLCAnbWFueScpLAogICAgICAgIChsYXlvdXQuV2luZG93LCAiZnJhbWUiKTogICAgICAgICAgKCJmcmFtZSIsIDEpLAogICAgICAgIChsYXlvdXQuV2luZG93LCAid2luZG93Iik6ICAgICAgICAgKCJ3aW5kb3ciLCAxKSwKICAgICAgICAobW90aW9uLlRyYW5zZm9ybSwgInRyYW5zZm9ybSIpOiAgICgidHJhbnNmb3JtIiwgMSksCiAgICAgICAgKHNsZC5zbDJhZGQsIE5vbmUpOiAgICAgICAgICAgICAgICAoImFkZCIsIDApLAogICAgICAgIChzbGQuc2wyYmFyLCBOb25lKTogICAgICAgICAgICAgICAgKCJiYXIiLCAwKSwKICAgICAgICAoc2xkLnNsMnZiYXIsIE5vbmUpOiAgICAgICAgICAgICAgICgidmJhciIsIDApLAogICAgICAgIChzbGQuc2wydmlld3BvcnQsICJ2aWV3cG9ydCIpOiAgICAgKCJ2aWV3cG9ydCIsIDEpLAogICAgICAgIChzbGQuc2wydnBncmlkLCAidnBncmlkIik6ICAgICAgICAgKCJ2cGdyaWQiLCAnbWFueScpLAogICAgICAgICh0ZXh0LlRleHQsICJ0ZXh0Iik6ICAgICAgICAgICAgICAgKCJ0ZXh0IiwgMCksCiAgICAgICAgKHRyYW5zZm9ybS5UcmFuc2Zvcm0sICJ0cmFuc2Zvcm0iKTooInRyYW5zZm9ybSIsIDEpLAogICAgICAgICh1aS5fYWRkLCBOb25lKTogICAgICAgICAgICAgICAgICAgKCJhZGQiLCAwKSwKICAgICAgICAodWkuX2hvdGJhciwgImhvdGJhciIpOiAgICAgICAgICAgICgiaG90YmFyIiwgMCksCiAgICAgICAgKHVpLl9ob3RzcG90LCAiaG90c3BvdCIpOiAgICAgICAgICAoImhvdHNwb3QiLCAxKSwKICAgICAgICAodWkuX2ltYWdlYnV0dG9uLCAiaW1hZ2VfYnV0dG9uIik6ICgiaW1hZ2VidXR0b24iLCAwKSwKICAgICAgICAodWkuX2ltYWdlbWFwLCAiaW1hZ2VtYXAiKTogICAgICAgICgiaW1hZ2VtYXAiLCAnbWFueScpLAogICAgICAgICh1aS5fa2V5LCBOb25lKTogICAgICAgICAgICAgICAgICAgKCJrZXkiLCAwKSwKICAgICAgICAodWkuX2xhYmVsLCAibGFiZWwiKTogICAgICAgICAgICAgICgibGFiZWwiLCAwKSwKICAgICAgICAodWkuX3RleHRidXR0b24sICJidXR0b24iKTogICAgICAgICgidGV4dGJ1dHRvbiIsIDApLAogICAgICAgICh1aS5fdGV4dGJ1dHRvbiwgMCk6ICAgICAgICAgICAgICAgKCJ0ZXh0YnV0dG9uIiwgMCksCiAgICB9CgogICAgZGVmIHNvcnRfa2V5d29yZHNfYW5kX2NoaWxkcmVuKHNlbGYsIG5vZGUsIGltbWVkaWF0ZV9ibG9jaz1GYWxzZSwgaWdub3JlX2NoaWxkcmVuPUZhbHNlKToKICAgICAgICAjIHNvcnRzIHRoZSBjb250ZW50cyBvZiBhIFNMIHN0YXRlbWVudCB0aGF0IGhhcyBrZXl3b3JkcyBhbmQgY2hpbGRyZW4KICAgICAgICAjIHJldHVybnMgYSBsaXN0IG9mIHNvcnRlZCBjb250ZW50cy4KICAgICAgICAjIAogICAgICAgICMgbm9kZSBpcyBlaXRoZXIgYSBTTERpc3BsYXlhYmxlLCBhIFNMU2NyZWVuIG9yIGEgU0xCbG9jawogICAgICAgICMgCiAgICAgICAgIyBiZWZvcmUgdGhpcyBwb2ludCwgdGhlIG5hbWUgYW5kIGFueSBwb3NpdGlvbmFsIGFyZ3VtZW50cyBvZiB0aGUgc3RhdGVtZW50IGhhdmUgYmVlbgogICAgICAgICMgZW1pdHRlZCwgYnV0IHRoZSBibG9jayBpdHNlbGYgaGFzIG5vdCBiZWVuIGNyZWF0ZWQgeWV0LgogICAgICAgICMgICBpbW1lZGlhdGVfYmxvY2s6IGJvb2wsIGlmIFRydWUsIG5vdGhpbmcgaXMgb24gdGhlIGZpcnN0IGxpbmUKICAgICAgICAjICAgaWdub3JlX2NoaWxkcmVuOiBEbyBub3QgaW5zcGVjdCBjaGlsZHJlbiwgdXNlZCB0byBpbXBsZW1lbnQgImhhcyIgc3RhdGVtZW50cwoKICAgICAgICAjIGdldCBhbGwgdGhlIGRhdGEgd2UgbmVlZCBmcm9tIHRoZSBub2RlCiAgICAgICAga2V5d29yZHMgPSBub2RlLmtleXdvcmQKICAgICAgICBjaGlsZHJlbiA9IFtdIGlmIGlnbm9yZV9jaGlsZHJlbiBlbHNlIG5vZGUuY2hpbGRyZW4KICAgICAgICAKICAgICAgICAjIGZpcnN0IGxpbmVudW1iZXIgd2hlcmUgd2UgY2FuIGluc2VydCBjb250ZW50IHRoYXQgZG9lc24ndCBoYXZlIGEgY2xlYXIgbGluZW5vCiAgICAgICAgYmxvY2tfbGluZW5vID0gbm9kZS5sb2NhdGlvblsxXQogICAgICAgIHN0YXJ0X2xpbmVubyA9IChibG9ja19saW5lbm8gKyAxKSBpZiBpbW1lZGlhdGVfYmxvY2sgZWxzZSBibG9ja19saW5lbm8KCiAgICAgICAgIyB0aGVzZSBvbmVzIGFyZSBvcHRpb25hbAogICAgICAgIGtleXdvcmRfdGFnID0gZ2V0YXR0cihub2RlLCAidGFnIiwgTm9uZSkgIyBvbmx5IHVzZWQgYnkgU0xTY3JlZW4KICAgICAgICBrZXl3b3JkX2FzID0gZ2V0YXR0cihub2RlLCAidmFyaWFibGUiLCBOb25lKSAjIG9ubHkgdXNlZCBieSBTTERpc3BsYXlhYmxlCiAgICAgICAgYXRsX3RyYW5zZm9ybSA9IGdldGF0dHIobm9kZSwgImF0bF90cmFuc2Zvcm0iLCBOb25lKSAjIGFsbCB0aHJlZSBjYW4gaGF2ZSBpdCwgYnV0IGl0IGlzIGFuIG9wdGlvbmFsIHByb3BlcnR5IGFueXdheQoKICAgICAgICAjIGtleXdvcmRzCiAgICAgICAgIyBwcmUgNy43LzguMjoga2V5d29yZHMgYXQgdGhlIGVuZCBvZiBhIGxpbmUgY291bGQgbm90IGhhdmUgYW4gYXJndW1lbnQgYW5kIHRoZSBwYXJzZXIgd2FzIG9rYXkgd2l0aCB0aGF0LgogICAgICAgIGtleXdvcmRzX2J5X2xpbmUgPSBbKHZhbHVlLmxpbmVudW1iZXIgaWYgdmFsdWUgZWxzZSBOb25lLCAia2V5d29yZCIgaWYgdmFsdWUgZWxzZSAiYnJva2VuIiwgKG5hbWUsIHZhbHVlKSkgZm9yIG5hbWUs"
        <nul set /p="IHZhbHVlIGluIGtleXdvcmRzXQoKICAgICAgICAjIGNoaWxkcmVuCiAgICAgICAgY2hpbGRyZW5fYnlfbGluZSA9IFsoY2hpbGQubG9jYXRpb25bMV0sICJjaGlsZCIsIGNoaWxkKSBmb3IgY2hpbGQgaW4gY2hpbGRyZW5dCgogICAgICAgICMgbm93IHdlIGhhdmUgdG8gZGV0ZXJtaW5lIHRoZSBvcmRlciBvZiBhbGwgdGhpbmdzLiBNdWx0aXBsZSBrZXl3b3JkcyBjYW4gZ28gb24gdGhlIHNhbWUgbGluZSwgYnV0IG5vdCBjaGlsZHJlbi4KICAgICAgICAjIHdlIGRvbid0IHdhbnQgdG8gY29tcGxldGVseSB0cnVzdCBsaW5lbm8ncywgZXZlbiBpZiB0aGV5J3JlIHV0dGVybHkgd3Jvbmcgd2Ugc3RpbGwgc2hvdWxkIHNwaXQgb3V0IGEgZGVjZW50IGZpbGUKICAgICAgICAjIGFsc28sIGtleXdvcmRzIGFuZCBjaGlsZHJlbiBhcmUgc3VwcG9zZWQgdG8gYmUgaW4gb3JkZXIgZnJvbSB0aGUgc3RhcnQsIHNvIHdlIHNob3VsZG4ndCBzY3JhbWJsZSB0aGF0LgoKICAgICAgICAjIG1lcmdlIGtleXdvcmRzIGFuZCBjaGlsZHJlbnMgaW50byBhIHNpbmdsZSBvcmRlcmVkIGxpc3QKICAgICAgICAjIGxpc3Qgb2YgbGluZW5vLCB0eXBlLCBjb250ZW50cwogICAgICAgIGNvbnRlbnRzX2luX29yZGVyID0gW10KICAgICAgICBrZXl3b3Jkc19ieV9saW5lLnJldmVyc2UoKQogICAgICAgIGNoaWxkcmVuX2J5X2xpbmUucmV2ZXJzZSgpCiAgICAgICAgd2hpbGUga2V5d29yZHNfYnlfbGluZSBhbmQgY2hpbGRyZW5fYnlfbGluZToKICAgICAgICAgICAgIyBicm9rZW4ga2V5d29yZHM6IGFsd2F5cyBlbWl0IGJlZm9yZSBhbnkgY2hpbGRyZW4sIHNvIHdlIGNhbiBtZXJnZSB0aGVtIHdpdGggdGhlIHByZXZpb3VzIGtleXdvcmRzIGVhc2lseQogICAgICAgICAgICBpZiBrZXl3b3Jkc19ieV9saW5lWy0xXVswXSBpcyBOb25lOgogICAgICAgICAgICAgICAgY29udGVudHNfaW5fb3JkZXIuYXBwZW5kKGtleXdvcmRzX2J5X2xpbmUucG9wKCkpCgogICAgICAgICAgICBlbGlmIGtleXdvcmRzX2J5X2xpbmVbLTFdWzBdIDwgY2hpbGRyZW5fYnlfbGluZVstMV1bMF06CiAgICAgICAgICAgICAgICBjb250ZW50c19pbl9vcmRlci5hcHBlbmQoa2V5d29yZHNfYnlfbGluZS5wb3AoKSkKCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBjb250ZW50c19pbl9vcmRlci5hcHBlbmQoY2hpbGRyZW5fYnlfbGluZS5wb3AoKSkKCiAgICAgICAgd2hpbGUga2V5d29yZHNfYnlfbGluZToKICAgICAgICAgICAgY29udGVudHNfaW5fb3JkZXIuYXBwZW5kKGtleXdvcmRzX2J5X2xpbmUucG9wKCkpCgogICAgICAgIHdoaWxlIGNoaWxkcmVuX2J5X2xpbmU6CiAgICAgICAgICAgIGNvbnRlbnRzX2luX29yZGVyLmFwcGVuZChjaGlsZHJlbl9ieV9saW5lLnBvcCgpKQoKICAgICAgICAjIG1lcmdlIGluIGF0IHRyYW5zZm9ybSBpZiBwcmVzZW50CiAgICAgICAgaWYgYXRsX3RyYW5zZm9ybSBpcyBub3QgTm9uZToKICAgICAgICAgICAgYXRsX2xpbmVubyA9IGF0bF90cmFuc2Zvcm0ubG9jWzFdCgogICAgICAgICAgICBmb3IgaSwgKGxpbmVubywgXywgXykgaW4gZW51bWVyYXRlKGNvbnRlbnRzX2luX29yZGVyKToKICAgICAgICAgICAgICAgIGlmIGxpbmVubyBpcyBub3QgTm9uZSBhbmQgYXRsX2xpbmVubyA8IGxpbmVubzoKICAgICAgICAgICAgICAgICAgICBpbmRleCA9IGkKICAgICAgICAgICAgICAgICAgICBicmVhawogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgaW5kZXggPSBsZW4oY29udGVudHNfaW5fb3JkZXIpCgogICAgICAgICAgICBjb250ZW50c19pbl9vcmRlci5pbnNlcnQoaW5kZXgsIChhdGxfbGluZW5vLCAiYXRsIiwgYXRsX3RyYW5zZm9ybSkpCgogICAgICAgICAgICAjIFRPRE86IGRvdWJsZSBjaGVjayB0aGF0IGFueSBhdGwgaXMgYWZ0ZXIgYW55ICJhdCIga2V5d29yZD8KCiAgICAgICAgIyBhIGxpbmUgY2FuIGJlIGVpdGhlciBvZiB0aGUgZm9sbG93aW5nCiAgICAgICAgIyBhIGNoaWxkCiAgICAgICAgIyBhIGJyb2tlbiBrZXl3b3JkCiAgICAgICAgIyBhIGxpc3Qgb2Yga2V5d29yZHMsIHBvdGVudGlhbGx5IGZvbGxvd2VkIGJ5IGFuIGF0bCB0cmFuc2Zvcm0KCiAgICAgICAgIyBhY2N1bXVsYXRvciBmb3IgYSBsaW5lIG9mIGtleXdvcmRzCiAgICAgICAgY3VycmVudF9rZXl3b3JkX2xpbmUgPSBOb25lCgogICAgICAgICMgZGF0YXN0cnVjdHVyZSBvZiAobGluZW5vLCB0eXBlLCBjb250ZW50cy4uLi4pCiAgICAgICAgIyBwb3NzaWJsZSB0eXBlcwogICAgICAgICMgImNoaWxkIgogICAgICAgICMgImtleXdvcmRzIgogICAgICAgICMgImtleXdvcmRzX2F0bCIKICAgICAgICAjICJrZXl3b3Jkc19icm9rZW4iCiAgICAgICAgY29udGVudHNfZ3JvdXBlZCA9IFtdCgogICAgICAgIGZvciAobGluZW5vLCB0eSwgY29udGVudCkgaW4gY29udGVudHNfaW5fb3JkZXI6CiAgICAgICAgICAgIGlmIGN1cnJlbnRfa2V5d29yZF9saW5lIGlzIE5vbmU6CiAgICAgICAgICAgICAgICBpZiB0eSA9PSAiY2hpbGQiOgogICAgICAgICAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWQuYXBwZW5kKChsaW5lbm8sICJjaGlsZCIsIGNvbnRlbnQpKQogICAgICAgICAgICAgICAgZWxpZiB0eSA9PSAia2V5d29yZCI6CiAgICAgICAgICAgICAgICAgICAgY3VycmVudF9rZXl3b3JkX2xpbmUgPSAobGluZW5vLCAia2V5d29yZHMiLCBbY29udGVudF0pCiAgICAgICAgICAgICAgICBlbGlmIHR5ID09ICJicm9rZW4iOgogICAgICAgICAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWQuYXBwZW5kKChsaW5lbm8sICJrZXl3b3Jkc19icm9rZW4iLCBbXSwgY29udGVudCkpCiAgICAgICAgICAgICAgICBlbGlmIHR5ID09ICJhdGwiOgogICAgICAgICAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWQuYXBwZW5kKChsaW5lbm8sICJrZXl3b3Jkc19hdGwiLCBbXSwgY29udGVudCkpCgogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgaWYgdHkgPT0gImNoaWxkIjoKICAgICAgICAgICAgICAgICAgICBjb250ZW50c19ncm91cGVkLmFwcGVuZChjdXJyZW50X2tleXdvcmRfbGluZSkKICAgICAgICAgICAgICAgICAgICBjdXJyZW50X2tleXdvcmRfbGluZSA9IE5vbmUKICAgICAgICAgICAgICAgICAgICBjb250ZW50c19ncm91cGVkLmFwcGVuZCgobGluZW5vLCAiY2hpbGQiLCBjb250ZW50KSkKCiAgICAgICAgICAgICAgICBlbGlmIHR5ID09ICJrZXl3b3JkIjoKICAgICAgICAgICAgICAgICAgICBpZiBjdXJyZW50X2tleXdvcmRfbGluZVswXSA9PSBsaW5lbm86CiAgICAgICAgICAgICAgICAgICAgICAgIGN1cnJlbnRfa2V5d29yZF9saW5lWzJdLmFwcGVuZChjb250ZW50KQoKICAgICAgICAgICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgICAgICAgICBjb250ZW50c19ncm91cGVkLmFwcGVuZChjdXJyZW50X2tleXdvcmRfbGluZSkKICAgICAgICAgICAgICAgICAgICAgICAgY3VycmVudF9rZXl3b3JkX2xpbmUgPSAobGluZW5vLCAia2V5d29yZHMiLCBbY29udGVudF0pCgogICAgICAgICAgICAgICAgZWxpZiB0eSA9PSAiYnJva2VuIjoKICAgICAgICAgICAgICAgICAgICBjb250ZW50c19ncm91cGVkLmFwcGVuZCgoY3VycmVudF9rZXl3b3JkX2xpbmVbMF0sICJrZXl3b3Jkc19icm9rZW4iLCBjdXJyZW50X2tleXdvcmRfbGluZVsyXSwgY29udGVudCkpCiAgICAgICAgICAgICAgICAgICAgY3VycmVudF9rZXl3b3JkX2xpbmUgPSBOb25lCgogICAgICAgICAgICAgICAgZWxpZiB0eSA9PSAiYXRsIjoKICAgICAgICAgICAgICAgICAgICBpZiBjdXJyZW50X2tleXdvcmRfbGluZVswXSA9PSBsaW5lbm86CiAgICAgICAgICAgICAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWQuYXBwZW5kKChsaW5lbm8sICJrZXl3b3Jkc19hdGwiLCBjdXJyZW50X2tleXdvcmRfbGluZVsyXSwgY29udGVudCkpCiAgICAgICAgICAgICAgICAgICAgICAgIGN1cnJlbnRfa2V5d29yZF9saW5lID0gTm9uZQogICAgICAgICAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWQuYXBwZW5kKGN1cnJlbnRfa2V5d29yZF9saW5lKQogICAgICAgICAgICAgICAgICAgICAgICBjdXJyZW50X2tleXdvcmRfbGluZSA9IE5vbmUKICAgICAgICAgICAgICAgICAgICAgICAgY29udGVudHNfZ3JvdXBlZC5hcHBlbmQoKGxpbmVubywgImtleXdvcmRzX2F0bCIsIFtdLCBjb250ZW50KSkKCiAgICAgICAgaWYgY3VycmVudF9rZXl3b3JkX2xpbmUgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWQuYXBwZW5kKGN1cnJlbnRfa2V5d29yZF9saW5lKQoKICAgICAgICAjIFdlIG5lZWQgdG8gYXNzaWduIGxpbmVub3MgdG8gYW55IGJyb2tlbiBrZXl3b3JkcyB0aGF0IGRvbid0IGhhdmUgdGhlbS4gQmVzdCBndWVzcyBpcyB0aGUgcHJldmlvdXMgbGluZW5vICsgMQogICAgICAgICMgdW5sZXNzIHRoYXQgZG9lc24ndCBleGlzdCwgaW4gd2hpY2ggY2FzZSBpdCdzIHRoZSBmaXJzdCBhdmFpbGFibGUgbGluZQogICAgICAgIGZvciBpIGluIHJhbmdlKGxlbihjb250ZW50c19ncm91cGVkKSk6CiAgICAgICAgICAgIGxpbmVubyA9IGNvbnRlbnRzX2dyb3VwZWRbaV1bMF0KICAgICAgICAgICAgdHkgPSBjb250ZW50c19ncm91cGVkW2ldWzFdCiAgICAgICAgICAgIGlmIHR5ID09ICJrZXl3b3Jkc19icm9rZW4iIGFuZCBsaW5lbm8gaXMgTm9uZToKICAgICAgICAgICAgICAgIGNvbnRlbnRzID0gY29udGVudHNfZ3JvdXBlZFtpXVszXQoKICAgICAgICAgICAgICAgIGlmIGkgIT0gMDoKICAgICAgICAgICAgICAgICAgICBsaW5lbm8gPSBjb250ZW50c19ncm91cGVkW2kgLSAxXVswXSArIDEKICAgICAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICAgICAgbGluZW5vID0gc3RhcnRfbGluZW5vCgogICAgICAgICAgICAgICAgY29udGVudHNfZ3JvdXBlZFtpXSA9IChsaW5lbm8sICJrZXl3b3Jkc19icm9rZW4iLCBbXSwgY29udGVudHMpCgogICAgICAgICMgdGhlc2UgdHdvIGtleXdvcmRzIGhhdmUgbm8gbGluZW5vIGluZm9ybWF0aW9uIHdpdGggdGhlbQogICAgICAgICMgYWRkaXRpb25hbGx5LCBzaW5jZSA3LjMgdXB3YXJkcywgdGFnIGNhbm5vdCBiZSBwbGFjZWQgb24gdGhlIHNhbWUgbGluZSBhcyBgc2NyZWVuYCBmb3IKICAgICAgICAjIHdoYXRldmVyIHJlYXNvbi4KICAgICAgICAjIGl0IGlzIGN1cnJlbnRseSBpbXBvc3NpYmxlIHRvIGhhdmUgYm90aCBhbiBgYXNgIGFuZCBhIGB0YWdgIGtleXdvcmQgaW4gdGhlIHNhbWUgZGlzcGxheWJsZQogICAgICAgICMgYGFzYCBpcyBvbmx5IHVzZWQgZm9yIGRpc3BsYXlhYmxlcywgYHRhZ2AgZm9yIHNjcmVlbnMuCiAgICAgICAgIyBzdHJhdGVnaWVzOgogICAgICAgICMgLSBpZiB0aGVyZSdzIHNldmVyYWwgZW1wdHkgbGluZXMgYmVmb3JlIGFueSBsaW5lLCB3ZSBjYW4gbWFrZSBzb21lIG5ldyBsaW5lcyBmb3IgdGhlbQogICAgICAgICMgLSBpZiB0aGUgZmlyc3QgbGluZSBpcyBhIGtleXdvcmQgbGluZSwgd2UgY2FuIG1lcmdlIHRoZW0gd2l0aCBpdAogICAgICAgICMgLSBmb3IgJ2FzJywgd2UgY2FuIHB1dCBpdCBvbiB0aGUgZmlyc3QgbGluZSBhcyB3ZWxsCiAgICAgICAgaWYga2V5d29yZF90YWc6CiAgICAgICAgICAgICMgaWYgdGFnX291dHNpZGVfYmxvY2sgaXMgYWN0aXZlLCB3ZSBzaG91bGQgcHV0IHRhZyBvbiB0aGUgc3RhcnQgbGlu"
        <nul set /p="ZQogICAgICAgICAgICBpZiBzZWxmLm9wdGlvbnMudGFnX291dHNpZGVfYmxvY2s6CiAgICAgICAgICAgICAgICAjIGlmIHRoZSBmaXJzdCBsaW5lIGlzIGVtcHR5LCBwdXQgaXQgdGhlcmUKICAgICAgICAgICAgICAgIGlmIG5vdCBjb250ZW50c19ncm91cGVkIG9yIGNvbnRlbnRzX2dyb3VwZWRbMF1bMF0gPiBzdGFydF9saW5lbm86CiAgICAgICAgICAgICAgICAgICAgY29udGVudHNfZ3JvdXBlZC5pbnNlcnQoMCwgKHN0YXJ0X2xpbmVubywgImtleXdvcmRzIiwgWygidGFnIiwga2V5d29yZF90YWcpXSkpCgogICAgICAgICAgICAgICAgIyBpZiB0aGUgZmlyc3QgbGluZSBpcyBrZXl3b3JkcyAod2hpY2ggaXQgc2hvdWxkIGJlKSwgd2UgY2FuIHB1dCBpdCBpbiB0aGVyZQogICAgICAgICAgICAgICAgZWxpZiBjb250ZW50c19ncm91cGVkWzBdWzBdID09IHN0YXJ0X2xpbmVubyBhbmQgY29udGVudHNfZ3JvdXBlZFswXVsxXS5zdGFydHN3aXRoKCJrZXl3b3JkcyIpOgogICAgICAgICAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWRbMF1bMl0uYXBwZW5kKCgidGFnIiwga2V5d29yZF90YWcpKQoKICAgICAgICAgICAgICAgICMgZmFsbGJhY2s6IGp1c3QgZm9yY2UgaXQgaW4gdGhlcmUKICAgICAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICAgICAgY29udGVudHNfZ3JvdXBlZC5pbnNlcnQoMCwgKHN0YXJ0X2xpbmVubywgImtleXdvcmRzIiwgWygidGFnIiwga2V5d29yZF90YWcpXSkpCgogICAgICAgICAgICAjIGlmIHRoZXJlJ3Mgbm8gY29udGVudCwgd2UgY2FuIChzdHJhbmdlbHkgZW5vdWdoKSBwdXQgaXQgb24gdGhlIGZpcnN0IGxpbmUsCiAgICAgICAgICAgICMgYmVjYXVzZSBhIHNjcmVlbiB3aXRob3V0IGNvbnRlbnQgZG9lc24ndCBzdGFydCBhIGJsb2NrLiBidXQgZm9yIHNhbml0eSBzYWtlCiAgICAgICAgICAgICMgd2UnbGwgcHV0IGl0IG9uIHRoZSBmaXJzdCBsaW5lIGFmdGVyd2FyZHMKICAgICAgICAgICAgZWxpZiBub3QgY29udGVudHNfZ3JvdXBlZDoKICAgICAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWQuYXBwZW5kKChibG9ja19saW5lbm8gKyAxLCAia2V5d29yZHMiLCBbKCJ0YWciLCBrZXl3b3JkX3RhZyldKSkKCiAgICAgICAgICAgICMgb3IgaWYgdGhlIGZpcnN0IGxpbmUgb2YgdGhlIGJsb2NrIGlzIGVtcHR5LCBwdXQgaXQgdGhlcmUKICAgICAgICAgICAgZWxpZiBjb250ZW50c19ncm91cGVkWzBdWzBdID4gYmxvY2tfbGluZW5vICsgMToKICAgICAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWQuaW5zZXJ0KDAsIChibG9ja19saW5lbm8gKyAxLCAia2V5d29yZHMiLCBbKCJ0YWciLCBrZXl3b3JkX3RhZyldKSkKCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICAjIHRyeSB0byBmaW5kIGEgbGluZSB3aXRoIGtleXdvcmRzIHRoYXQgd2UgY2FuIG1lcmdlIGl0IGludG8KICAgICAgICAgICAgICAgIGZvciBlbnRyeSBpbiBjb250ZW50c19ncm91cGVkOgogICAgICAgICAgICAgICAgICAgIGlmIGVudHJ5WzFdLnN0YXJ0c3dpdGgoImtleXdvcmRzIikgYW5kIGVudHJ5WzBdICE9IGJsb2NrX2xpbmVubzoKICAgICAgICAgICAgICAgICAgICAgICAgZW50cnlbMl0uYXBwZW5kKCgidGFnIiwga2V5d29yZF90YWcpKQogICAgICAgICAgICAgICAgICAgICAgICBicmVhawoKICAgICAgICAgICAgICAgICMganVzdCBmb3JjZSBpdCBpbiB0aGVyZS4gdGhpcyBtaWdodCBkaXN0dXJiIGxpbmVudW1iZXJzIGJ1dCBpdCdzCiAgICAgICAgICAgICAgICAjIHJlYWxseSBoYXJkIHRvIGtub3cgd2hlcmUgaW5iZXR3ZWVuIGNoaWxkcmVuIGl0J2QgYmUgc2FmZQogICAgICAgICAgICAgICAgIyB0byBwdXQgaXQgaW4KICAgICAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICAgICAgY29udGVudHNfZ3JvdXBlZC5pbnNlcnQoMCwgKGJsb2NrX2xpbmVubyArIDEsICJrZXl3b3JkcyIsIFsoInRhZyIsIGtleXdvcmRfdGFnKV0pKQoKICAgICAgICBpZiBrZXl3b3JkX2FzOgogICAgICAgICAgICAjIGlmIHRoZXJlJ3Mgbm8gY29udGVudCwgcHV0IGl0IG9uIHRoZSBmaXJzdCBhdmFpbGFibGUgbGluZQogICAgICAgICAgICBpZiBub3QgY29udGVudHNfZ3JvdXBlZDoKICAgICAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWQuYXBwZW5kKChzdGFydF9saW5lbm8sICJrZXl3b3JkcyIsIFsoImFzIiwga2V5d29yZF9hcyldKSkKCiAgICAgICAgICAgICMgb3IgaWYgdGhlIGZpcnN0IGxpbmUgb2YgdGhlIGJsb2NrIGlzIGVtcHR5LCBwdXQgaXQgdGhlcmUKICAgICAgICAgICAgZWxpZiBjb250ZW50c19ncm91cGVkWzBdWzBdID4gYmxvY2tfbGluZW5vICsgMToKICAgICAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWQuaW5zZXJ0KDAsIChibG9ja19saW5lbm8gKyAxLCAia2V5d29yZHMiLCBbKCJhcyIsIGtleXdvcmRfYXMpXSkpCgogICAgICAgICAgICAjIHdlIGNhbiBhbHNvIHB1dCBpdCBvbiB0aGUgc3RhcnQgbGluZSBpZiB0aGF0IG9uZSBpcyBhdmFpbGFibGUKICAgICAgICAgICAgZWxpZiBjb250ZW50c19ncm91cGVkWzBdWzBdID4gc3RhcnRfbGluZW5vOgogICAgICAgICAgICAgICAgY29udGVudHNfZ3JvdXBlZC5pbnNlcnQoMCwgKHN0YXJ0X2xpbmVubywgImtleXdvcmRzIiwgWygiYXMiLCBrZXl3b3JkX2FzKV0pKQoKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgICMgdHJ5IHRvIGZpbmQgYSBsaW5lIHdpdGgga2V5d29yZHMgdGhhdCB3ZSBjYW4gbWVyZ2UgaXQgaW50bwogICAgICAgICAgICAgICAgZm9yIGVudHJ5IGluIGNvbnRlbnRzX2dyb3VwZWQ6CiAgICAgICAgICAgICAgICAgICAgaWYgZW50cnlbMV0uc3RhcnRzd2l0aCgia2V5d29yZHMiKToKICAgICAgICAgICAgICAgICAgICAgICAgZW50cnlbMl0uYXBwZW5kKCgiYXMiLCBrZXl3b3JkX2FzKSkKICAgICAgICAgICAgICAgICAgICAgICAgYnJlYWsKCiAgICAgICAgICAgICAgICAjIGp1c3QgZm9yY2UgaXQgaW4gdGhlcmUuIHRoaXMgbWlnaHQgZGlzdHVyYiBsaW5lbnVtYmVycyBidXQgaXQncwogICAgICAgICAgICAgICAgIyByZWFsbHkgaGFyZCB0byBrbm93IHdoZXJlIGluYmV0d2VlbiBjaGlsZHJlbiBpdCdkIGJlIHNhZmUKICAgICAgICAgICAgICAgICMgdG8gcHV0IGl0IGluCiAgICAgICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWQuaW5zZXJ0KDAsIChzdGFydF9saW5lbm8sICJrZXl3b3JkcyIsIFsoImFzIiwga2V5d29yZF9hcyldKSkKCgoKICAgICAgICAjIGlmIHRoZXJlJ3Mgbm8gY29udGVudCBvbiB0aGUgZmlyc3QgbGluZSwgaW5zZXJ0IGFuIGVtcHR5IGxpbmUsIHRvIG1ha2UgcHJvY2Vzc2luZyBlYXNpZXIuCiAgICAgICAgaWYgaW1tZWRpYXRlX2Jsb2NrIG9yIG5vdCBjb250ZW50c19ncm91cGVkIG9yIGNvbnRlbnRzX2dyb3VwZWRbMF1bMF0gIT0gYmxvY2tfbGluZW5vOgogICAgICAgICAgICBjb250ZW50c19ncm91cGVkLmluc2VydCgwLCAoYmxvY2tfbGluZW5vLCAia2V5d29yZHMiLCBbXSkpCgogICAgICAgICMgcmV0dXJuIGZpcnN0X2xpbmVfY29udGVudCwgbGF0ZXJfY29udGVudHMKICAgICAgICByZXR1cm4gY29udGVudHNfZ3JvdXBlZFswXSwgY29udGVudHNfZ3JvdXBlZFsxOl0KCiAgICBkZWYgcHJpbnRfa2V5d29yZF9vcl9jaGlsZChzZWxmLCBpdGVtLCBmaXJzdF9saW5lPUZhbHNlLCBoYXNfYmxvY2s9RmFsc2UpOgogICAgICAgIHNlcCA9IEZpcnN0KCIgIiBpZiBmaXJzdF9saW5lIGVsc2UgIiIsICIgIikKCiAgICAgICAgbGluZW5vID0gaXRlbVswXQogICAgICAgIHR5ID0gaXRlbVsxXQoKICAgICAgICBpZiB0eSA9PSAiY2hpbGQiOgogICAgICAgICAgICBzZWxmLnByaW50X25vZGUoaXRlbVsyXSkKICAgICAgICAgICAgcmV0dXJuCgogICAgICAgIGlmIG5vdCBmaXJzdF9saW5lOgogICAgICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShsaW5lbm8pCiAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKCiAgICAgICAgZm9yIG5hbWUsIHZhbHVlIGluIGl0ZW1bMl06CiAgICAgICAgICAgIHNlbGYud3JpdGUoc2VwKCkpCiAgICAgICAgICAgIHNlbGYud3JpdGUoIiVzICVzIiAlIChuYW1lLCB2YWx1ZSkpCgogICAgICAgIGlmIHR5ID09ICJrZXl3b3Jkc19hdGwiOgogICAgICAgICAgICBhc3NlcnQgbm90IGhhc19ibG9jaywgImNhbm5vdCBzdGFydCBhIGJsb2NrIG9uIHRoZSBzYW1lIGxpbmUgYXMgYW4gYXQgdHJhbnNmb3JtIGJsb2NrIgogICAgICAgICAgICBzZWxmLndyaXRlKHNlcCgpKQogICAgICAgICAgICBzZWxmLndyaXRlKCJhdCB0cmFuc2Zvcm06IikKCiAgICAgICAgICAgIHNlbGYubGluZW51bWJlciA9IGF0bGRlY29tcGlsZXIucHByaW50KAogICAgICAgICAgICAgICAgc2VsZi5vdXRfZmlsZSwgaXRlbVszXSwgc2VsZi5vcHRpb25zLAogICAgICAgICAgICAgICAgc2VsZi5pbmRlbnRfbGV2ZWwsIHNlbGYubGluZW51bWJlciwgc2VsZi5za2lwX2luZGVudF91bnRpbF93cml0ZQogICAgICAgICAgICApCiAgICAgICAgICAgIHNlbGYuc2tpcF9pbmRlbnRfdW50aWxfd3JpdGUgPSBGYWxzZQogICAgICAgICAgICByZXR1cm4KCiAgICAgICAgaWYgdHkgPT0gImtleXdvcmRzX2Jyb2tlbiI6CiAgICAgICAgICAgIHNlbGYud3JpdGUoc2VwKCkpCiAgICAgICAgICAgIHNlbGYud3JpdGUoaXRlbVszXVswXSkKCiAgICAgICAgaWYgZmlyc3RfbGluZSBhbmQgaGFzX2Jsb2NrOgogICAgICAgICAgICBzZWxmLndyaXRlKCI6IikKIyBDb3B5cmlnaHQgKGMpIDIwMTYtMjAyNCBKYWNrbWNiYXJuLCBDZW5zb3JlZFVzZXJuYW1lCiMKIyBQZXJtaXNzaW9uIGlzIGhlcmVieSBncmFudGVkLCBmcmVlIG9mIGNoYXJnZSwgdG8gYW55IHBlcnNvbiBvYnRhaW5pbmcgYSBjb3B5CiMgb2YgdGhpcyBzb2Z0d2FyZSBhbmQgYXNzb2NpYXRlZCBkb2N1bWVudGF0aW9uIGZpbGVzICh0aGUgIlNvZnR3YXJlIiksIHRvIGRlYWwKIyBpbiB0aGUgU29mdHdhcmUgd2l0aG91dCByZXN0cmljdGlvbiwgaW5jbHVkaW5nIHdpdGhvdXQgbGltaXRhdGlvbiB0aGUgcmlnaHRzCiMgdG8gdXNlLCBjb3B5LCBtb2RpZnksIG1lcmdlLCBwdWJsaXNoLCBkaXN0cmlidXRlLCBzdWJsaWNlbnNlLCBhbmQvb3Igc2VsbAojIGNvcGllcyBvZiB0aGUgU29mdHdhcmUsIGFuZCB0byBwZXJtaXQgcGVyc29ucyB0byB3aG9tIHRoZSBTb2Z0d2FyZSBpcwojIGZ1cm5pc2hlZCB0byBkbyBzbywgc3ViamVjdCB0byB0aGUgZm9sbG93aW5nIGNvbmRpdGlvbnM6CiMKIyBUaGUgYWJvdmUgY29weXJpZ2h0IG5vdGljZSBhbmQgdGhpcyBwZXJtaXNzaW9uIG5vdGljZSBzaGFsbCBiZSBpbmNsdWRlZCBpbgojIGFsbCBjb3BpZXMgb3Igc3Vic3RhbnRpYWwgcG9ydGlvbnMgb2YgdGhlIFNvZnR3YXJlLgojCiMgVEhFIFNPRlRXQVJFIElTIFBST1ZJREVEICJBUyBJUyIsIFdJVEhPVVQgV0FSUkFOVFkgT0YgQU5ZIEtJTkQsIEVYUFJFU1MgT1IKIyBJTVBMSUVELCBJTkNMVURJTkcgQlVUIE5PVCBMSU1JVEVEIFRPIFRIRSBXQVJSQU5USUVTIE9GIE1FUkNIQU5UQUJJTElUWSwKIyBGSVRORVNTIEZPUiBBIFBBUlRJQ1VMQVIgUFVSUE9TRSBBTkQgTk9OSU5GUklOR0VNRU5ULiBJTiBOTyBFVkVOVCBTSEFMTCBUSEUKIyBBVVRIT1JTIE9SIENPUFlSSUdIVCBIT0xERVJTIEJFIExJQUJMRSBGT1IgQU5ZIENMQUlNLCBEQU1BR0VTIE9SIE9USEVSCiMgTElBQklMSVRZLCBXSEVU"
        <nul set /p="SEVSIElOIEFOIEFDVElPTiBPRiBDT05UUkFDVCwgVE9SVCBPUiBPVEhFUldJU0UsIEFSSVNJTkcgRlJPTSwKIyBPVVQgT0YgT1IgSU4gQ09OTkVDVElPTiBXSVRIIFRIRSBTT0ZUV0FSRSBPUiBUSEUgVVNFIE9SIE9USEVSIERFQUxJTkdTIElOIFRIRQojIFNPRlRXQVJFLgoKZnJvbSBfX2Z1dHVyZV9fIGltcG9ydCB1bmljb2RlX2xpdGVyYWxzCmZyb20gdXRpbCBpbXBvcnQgRGVjb21waWxlckJhc2UsIHNwbGl0X2xvZ2ljYWxfbGluZXMsIERpc3BhdGNoZXIsIHN0cmluZ19lc2NhcGUKZnJvbSByZW5weS50ZXN0IGltcG9ydCB0ZXN0YXN0CgojIE1haW4gQVBJCgpkZWYgcHByaW50KG91dF9maWxlLCBhc3QsIG9wdGlvbnMsCiAgICAgICAgICAgaW5kZW50X2xldmVsPTAsIGxpbmVudW1iZXI9MSwgc2tpcF9pbmRlbnRfdW50aWxfd3JpdGU9RmFsc2UpOgogICAgcmV0dXJuIFRlc3RjYXNlRGVjb21waWxlcihvdXRfZmlsZSwgb3B0aW9ucykuZHVtcCgKICAgICAgICBhc3QsIGluZGVudF9sZXZlbCwgbGluZW51bWJlciwgc2tpcF9pbmRlbnRfdW50aWxfd3JpdGUpCgojIEltcGxlbWVudGF0aW9uCgpjbGFzcyBUZXN0Y2FzZURlY29tcGlsZXIoRGVjb21waWxlckJhc2UpOgogICAgIiIiCiAgICBBbiBvYmplY3Qgd2hpY2ggaGFuZGxlcyB0aGUgZGVjb21waWxhdGlvbiBvZiByZW5weSB0ZXN0Y2FzZSBzdGF0ZW1lbnRzCiAgICAiIiIKCiAgICAjIFRoaXMgZGljdGlvbmFyeSBpcyBhIG1hcHBpbmcgb2YgQ2xhc3M6IHVuYm91bmRfbWV0aG9kLCB3aGljaCBpcyB1c2VkIHRvIGRldGVybWluZQogICAgIyB3aGF0IG1ldGhvZCB0byBjYWxsIGZvciB3aGljaCB0ZXN0YXN0IGNsYXNzCiAgICBkaXNwYXRjaCA9IERpc3BhdGNoZXIoKQoKICAgIGRlZiBwcmludF9ub2RlKHNlbGYsIGFzdCk6CiAgICAgICAgaWYgaGFzYXR0cihhc3QsICdsaW5lbnVtYmVyJyk6CiAgICAgICAgICAgIHNlbGYuYWR2YW5jZV90b19saW5lKGFzdC5saW5lbnVtYmVyKQogICAgICAgIHNlbGYuZGlzcGF0Y2guZ2V0KHR5cGUoYXN0KSwgdHlwZShzZWxmKS5wcmludF91bmtub3duKShzZWxmLCBhc3QpCgogICAgQGRpc3BhdGNoKHRlc3Rhc3QuUHl0aG9uKQogICAgZGVmIHByaW50X3B5dGhvbihzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBjb2RlID0gYXN0LmNvZGUuc291cmNlCiAgICAgICAgaWYgY29kZVswXSA9PSAnXG4nOgogICAgICAgICAgICBzZWxmLndyaXRlKCJweXRob246IikKICAgICAgICAgICAgd2l0aCBzZWxmLmluY3JlYXNlX2luZGVudCgpOgogICAgICAgICAgICAgICAgc2VsZi53cml0ZV9saW5lcyhzcGxpdF9sb2dpY2FsX2xpbmVzKGNvZGVbMTpdKSkKICAgICAgICBlbHNlOgogICAgICAgICAgICBzZWxmLndyaXRlKCIkICVzIiAlIGNvZGUpCgogICAgQGRpc3BhdGNoKHRlc3Rhc3QuQXNzZXJ0KQogICAgZGVmIHByaW50X2Fzc2VydChzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCdhc3NlcnQgJXMnICUgYXN0LmV4cHIpCgogICAgQGRpc3BhdGNoKHRlc3Rhc3QuSnVtcCkKICAgIGRlZiBwcmludF9qdW1wKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoJ2p1bXAgJXMnICUgYXN0LnRhcmdldCkKCiAgICBAZGlzcGF0Y2godGVzdGFzdC5DYWxsKQogICAgZGVmIHByaW50X2NhbGwoc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgnY2FsbCAlcycgJSBhc3QudGFyZ2V0KQoKICAgIEBkaXNwYXRjaCh0ZXN0YXN0LkFjdGlvbikKICAgIGRlZiBwcmludF9hY3Rpb24oc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgncnVuICVzJyAlIGFzdC5leHByKQoKICAgIEBkaXNwYXRjaCh0ZXN0YXN0LlBhdXNlKQogICAgZGVmIHByaW50X3BhdXNlKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoJ3BhdXNlICVzJyAlIGFzdC5leHByKQoKICAgIEBkaXNwYXRjaCh0ZXN0YXN0LkxhYmVsKQogICAgZGVmIHByaW50X2xhYmVsKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoJ2xhYmVsICVzJyAlIGFzdC5uYW1lKQoKICAgIEBkaXNwYXRjaCh0ZXN0YXN0LlR5cGUpCiAgICBkZWYgcHJpbnRfdHlwZShzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBpZiBsZW4oYXN0LmtleXNbMF0pID09IDE6CiAgICAgICAgICAgIHNlbGYud3JpdGUoJ3R5cGUgIiVzIicgJSBzdHJpbmdfZXNjYXBlKCcnLmpvaW4oYXN0LmtleXMpKSkKICAgICAgICBlbHNlOgogICAgICAgICAgICBzZWxmLndyaXRlKCd0eXBlICVzJyAlIGFzdC5rZXlzWzBdKQogICAgICAgIGlmIGFzdC5wYXR0ZXJuIGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKCcgcGF0dGVybiAiJXMiJyAlIHN0cmluZ19lc2NhcGUoYXN0LnBhdHRlcm4pKQogICAgICAgIGlmIGhhc2F0dHIoYXN0LCAncG9zaXRpb24nKSBhbmQgYXN0LnBvc2l0aW9uIGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKCcgcG9zICVzJyAlIGFzdC5wb3NpdGlvbikKCiAgICBAZGlzcGF0Y2godGVzdGFzdC5EcmFnKQogICAgZGVmIHByaW50X2RyYWcoc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgnZHJhZyAlcycgJSBhc3QucG9pbnRzKQogICAgICAgIGlmIGFzdC5idXR0b24gIT0gMToKICAgICAgICAgICAgc2VsZi53cml0ZSgnIGJ1dHRvbiAlZCcgJSBhc3QuYnV0dG9uKQogICAgICAgIGlmIGFzdC5wYXR0ZXJuIGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKCcgcGF0dGVybiAiJXMiJyAlIHN0cmluZ19lc2NhcGUoYXN0LnBhdHRlcm4pKQogICAgICAgIGlmIGFzdC5zdGVwcyAhPSAxMDoKICAgICAgICAgICAgc2VsZi53cml0ZSgnIHN0ZXBzICVkJyAlIGFzdC5zdGVwcykKCiAgICBAZGlzcGF0Y2godGVzdGFzdC5Nb3ZlKQogICAgZGVmIHByaW50X21vdmUoc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgnbW92ZSAlcycgJSBhc3QucG9zaXRpb24pCiAgICAgICAgaWYgYXN0LnBhdHRlcm4gaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHNlbGYud3JpdGUoJyBwYXR0ZXJuICIlcyInICUgc3RyaW5nX2VzY2FwZShhc3QucGF0dGVybikpCgogICAgQGRpc3BhdGNoKHRlc3Rhc3QuQ2xpY2spCiAgICBkZWYgcHJpbnRfY2xpY2soc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgaWYgYXN0LnBhdHRlcm4gaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHNlbGYud3JpdGUoJyIlcyInICUgc3RyaW5nX2VzY2FwZShhc3QucGF0dGVybikpCiAgICAgICAgZWxzZToKICAgICAgICAgICAgc2VsZi53cml0ZSgnY2xpY2snKQogICAgICAgIGlmIGhhc2F0dHIoYXN0LCAnYnV0dG9uJykgYW5kIGFzdC5idXR0b24gIT0gMToKICAgICAgICAgICAgc2VsZi53cml0ZSgnIGJ1dHRvbiAlZCcgJSBhc3QuYnV0dG9uKQogICAgICAgIGlmIGhhc2F0dHIoYXN0LCAncG9zaXRpb24nKSBhbmQgYXN0LnBvc2l0aW9uIGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKCcgcG9zICVzJyAlIGFzdC5wb3NpdGlvbikKICAgICAgICBpZiBoYXNhdHRyKGFzdCwgJ2Fsd2F5cycpIGFuZCBhc3QuYWx3YXlzOgogICAgICAgICAgICBzZWxmLndyaXRlKCcgYWx3YXlzJykKCiAgICBAZGlzcGF0Y2godGVzdGFzdC5TY3JvbGwpCiAgICBkZWYgcHJpbnRfc2Nyb2xsKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoJ3Njcm9sbCAiJXMiJyAlIHN0cmluZ19lc2NhcGUoYXN0LnBhdHRlcm4pKQoKICAgIEBkaXNwYXRjaCh0ZXN0YXN0LlVudGlsKQogICAgZGVmIHByaW50X3VudGlsKHNlbGYsIGFzdCk6CiAgICAgICAgaWYgaGFzYXR0cihhc3QucmlnaHQsICdsaW5lbnVtYmVyJyk6CiAgICAgICAgICAgICMgV2UgZG9uJ3QgaGF2ZSBvdXIgb3duIGxpbmUgbnVtYmVyLCBhbmQgaXQncyBub3QgZ3VhcmFudGVlZCB0aGF0IGxlZnQgaGFzIGEgbGluZSBudW1iZXIuCiAgICAgICAgICAgICMgR28gdG8gcmlnaHQncyBsaW5lIG51bWJlciBub3cgc2luY2Ugd2UgY2FuJ3QgZ28gdG8gaXQgYWZ0ZXIgd2UgcHJpbnQgbGVmdC4KICAgICAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2xpbmUoYXN0LnJpZ2h0LmxpbmVudW1iZXIpCiAgICAgICAgc2VsZi5wcmludF9ub2RlKGFzdC5sZWZ0KQogICAgICAgIHNlbGYud3JpdGUoJyB1bnRpbCAnKQogICAgICAgIHNlbGYuc2tpcF9pbmRlbnRfdW50aWxfd3JpdGUgPSBUcnVlCiAgICAgICAgc2VsZi5wcmludF9ub2RlKGFzdC5yaWdodCkjIENvcHlyaWdodCAoYykgMjAxNiBKYWNrbWNiYXJuCiMKIyBQZXJtaXNzaW9uIGlzIGhlcmVieSBncmFudGVkLCBmcmVlIG9mIGNoYXJnZSwgdG8gYW55IHBlcnNvbiBvYnRhaW5pbmcgYSBjb3B5CiMgb2YgdGhpcyBzb2Z0d2FyZSBhbmQgYXNzb2NpYXRlZCBkb2N1bWVudGF0aW9uIGZpbGVzICh0aGUgIlNvZnR3YXJlIiksIHRvIGRlYWwKIyBpbiB0aGUgU29mdHdhcmUgd2l0aG91dCByZXN0cmljdGlvbiwgaW5jbHVkaW5nIHdpdGhvdXQgbGltaXRhdGlvbiB0aGUgcmlnaHRzCiMgdG8gdXNlLCBjb3B5LCBtb2RpZnksIG1lcmdlLCBwdWJsaXNoLCBkaXN0cmlidXRlLCBzdWJsaWNlbnNlLCBhbmQvb3Igc2VsbAojIGNvcGllcyBvZiB0aGUgU29mdHdhcmUsIGFuZCB0byBwZXJtaXQgcGVyc29ucyB0byB3aG9tIHRoZSBTb2Z0d2FyZSBpcwojIGZ1cm5pc2hlZCB0byBkbyBzbywgc3ViamVjdCB0byB0aGUgZm9sbG93aW5nIGNvbmRpdGlvbnM6CiMKIyBUaGUgYWJvdmUgY29weXJpZ2h0IG5vdGljZSBhbmQgdGhpcyBwZXJtaXNzaW9uIG5vdGljZSBzaGFsbCBiZSBpbmNsdWRlZCBpbgojIGFsbCBjb3BpZXMgb3Igc3Vic3RhbnRpYWwgcG9ydGlvbnMgb2YgdGhlIFNvZnR3YXJlLgojCiMgVEhFIFNPRlRXQVJFIElTIFBST1ZJREVEICJBUyBJUyIsIFdJVEhPVVQgV0FSUkFOVFkgT0YgQU5ZIEtJTkQsIEVYUFJFU1MgT1IKIyBJTVBMSUVELCBJTkNMVURJTkcgQlVUIE5PVCBMSU1JVEVEIFRPIFRIRSBXQVJSQU5USUVTIE9GIE1FUkNIQU5UQUJJTElUWSwKIyBGSVRORVNTIEZPUiBBIFBBUlRJQ1VMQVIgUFVSUE9TRSBBTkQgTk9OSU5GUklOR0VNRU5ULiBJTiBOTyBFVkVOVCBTSEFMTCBUSEUKIyBBVVRIT1JTIE9SIENPUFlSSUdIVCBIT0xERVJTIEJFIExJQUJMRSBGT1IgQU5ZIENMQUlNLCBEQU1BR0VTIE9SIE9USEVSCiMgTElBQklMSVRZLCBXSEVUSEVSIElOIEFOIEFDVElPTiBPRiBDT05UUkFDVCwgVE9SVCBPUiBPVEhFUldJU0UsIEFSSVNJTkcgRlJPTSwKIyBPVVQgT0YgT1IgSU4gQ09OTkVDVElPTiBXSVRIIFRIRSBTT0ZUV0FSRSBPUiBUSEUgVVNFIE9SIE9USEVSIERFQUxJTkdTIElOIFRIRQojIFNPRlRXQVJFLgoKZnJvbSB1dGlsIGltcG9ydCBzYXlfZ2V0X2NvZGUKaW1wb3J0IHJlbnB5CgppbXBvcnQgaGFzaGxpYgppbXBvcnQgcmUKZnJvbSBjb3B5IGltcG9ydCBjb3B5CgpjbGFzcyBUcmFuc2xhdG9yKG9iamVjdCk6CiAgICBkZWYgX19pbml0X18oc2VsZiwgbGFuZ3VhZ2UsIHNhdmluZ190cmFuc2xhdGlvbnM9RmFsc2UpOgogICAgICAgIHNlbGYubGFuZ3Vh"
        <nul set /p="Z2UgPSBsYW5ndWFnZQogICAgICAgIHNlbGYuc2F2aW5nX3RyYW5zbGF0aW9ucyA9IHNhdmluZ190cmFuc2xhdGlvbnMKICAgICAgICBzZWxmLnN0cmluZ3MgPSB7fQogICAgICAgIHNlbGYuZGlhbG9ndWUgPSB7fQogICAgICAgIHNlbGYuaWRlbnRpZmllcnMgPSBzZXQoKQogICAgICAgIHNlbGYuYWx0ZXJuYXRlID0gTm9uZQoKICAgICMgQWRhcHRlZCBmcm9tIFJlbidQeSdzIFJlc3RydWN0dXJlci51bmlxdWVfaWRlbnRpZmllcgogICAgZGVmIHVuaXF1ZV9pZGVudGlmaWVyKHNlbGYsIGxhYmVsLCBkaWdlc3QpOgogICAgICAgIGlmIGxhYmVsIGlzIE5vbmU6CiAgICAgICAgICAgIGJhc2UgPSBkaWdlc3QKICAgICAgICBlbHNlOgogICAgICAgICAgICBiYXNlID0gbGFiZWwucmVwbGFjZSgiLiIsICJfIikgKyAiXyIgKyBkaWdlc3QKCiAgICAgICAgaSA9IDAKICAgICAgICBzdWZmaXggPSAiIgoKICAgICAgICB3aGlsZSBUcnVlOgoKICAgICAgICAgICAgaWRlbnRpZmllciA9IGJhc2UgKyBzdWZmaXgKCiAgICAgICAgICAgIGlmIGlkZW50aWZpZXIgbm90IGluIHNlbGYuaWRlbnRpZmllcnM6CiAgICAgICAgICAgICAgICBicmVhawoKICAgICAgICAgICAgaSArPSAxCiAgICAgICAgICAgIHN1ZmZpeCA9ICJfezB9Ii5mb3JtYXQoaSkKCiAgICAgICAgcmV0dXJuIGlkZW50aWZpZXIKCiAgICAjIEFkYXB0ZWQgZnJvbSBSZW4nUHkncyBSZXN0cnVjdHVyZXIuY3JlYXRlX3RyYW5zbGF0ZQogICAgZGVmIGNyZWF0ZV90cmFuc2xhdGUoc2VsZiwgYmxvY2spOgogICAgICAgIGlmIHNlbGYuc2F2aW5nX3RyYW5zbGF0aW9uczoKICAgICAgICAgICAgcmV0dXJuIFtdICMgRG9lc24ndCBtYXR0ZXIsIHNpbmNlIHdlJ3JlIHRocm93aW5nIHRoaXMgYXdheSBpbiB0aGlzIGNhc2UKCiAgICAgICAgbWQ1ID0gaGFzaGxpYi5tZDUoKQoKICAgICAgICBmb3IgaSBpbiBibG9jazoKICAgICAgICAgICAgaWYgaXNpbnN0YW5jZShpLCByZW5weS5hc3QuU2F5KToKICAgICAgICAgICAgICAgIGNvZGUgPSBzYXlfZ2V0X2NvZGUoaSkKICAgICAgICAgICAgZWxpZiBpc2luc3RhbmNlKGksIHJlbnB5LmFzdC5Vc2VyU3RhdGVtZW50KToKICAgICAgICAgICAgICAgIGNvZGUgPSBpLmxpbmUKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIHJhaXNlIEV4Y2VwdGlvbigiRG9uJ3Qga25vdyBob3cgdG8gZ2V0IGNhbm9uaWNhbCBjb2RlIGZvciBhICVzIiAlIHN0cih0eXBlKGkpKSkKICAgICAgICAgICAgbWQ1LnVwZGF0ZShjb2RlLmVuY29kZSgidXRmLTgiKSArIGIiXHJcbiIpCgogICAgICAgIGRpZ2VzdCA9IG1kNS5oZXhkaWdlc3QoKVs6OF0KCiAgICAgICAgaWRlbnRpZmllciA9IHNlbGYudW5pcXVlX2lkZW50aWZpZXIoc2VsZi5sYWJlbCwgZGlnZXN0KQogICAgICAgIHNlbGYuaWRlbnRpZmllcnMuYWRkKGlkZW50aWZpZXIpCgogICAgICAgIGlmIHNlbGYuYWx0ZXJuYXRlIGlzIG5vdCBOb25lOgogICAgICAgICAgICBhbHRlcm5hdGUgPSBzZWxmLnVuaXF1ZV9pZGVudGlmaWVyKHNlbGYuYWx0ZXJuYXRlLCBkaWdlc3QpCiAgICAgICAgICAgIHNlbGYuaWRlbnRpZmllcnMuYWRkKGFsdGVybmF0ZSkKICAgICAgICBlbHNlOgogICAgICAgICAgICBhbHRlcm5hdGUgPSBOb25lCgogICAgICAgIHRyYW5zbGF0ZWRfYmxvY2sgPSBzZWxmLmRpYWxvZ3VlLmdldChpZGVudGlmaWVyKQogICAgICAgIGlmICh0cmFuc2xhdGVkX2Jsb2NrIGlzIE5vbmUpIGFuZCBhbHRlcm5hdGU6CiAgICAgICAgICAgIHRyYW5zbGF0ZWRfYmxvY2sgPSBzZWxmLmRpYWxvZ3VlLmdldChhbHRlcm5hdGUpCiAgICAgICAgaWYgdHJhbnNsYXRlZF9ibG9jayBpcyBOb25lOgogICAgICAgICAgICByZXR1cm4gYmxvY2sKCiAgICAgICAgbmV3X2Jsb2NrID0gW10KICAgICAgICBvbGRfbGluZW51bWJlciA9IGJsb2NrWzBdLmxpbmVudW1iZXIKICAgICAgICBmb3IgYXN0IGluIHRyYW5zbGF0ZWRfYmxvY2s6CiAgICAgICAgICAgIG5ld19hc3QgPSBjb3B5KGFzdCkKICAgICAgICAgICAgbmV3X2FzdC5saW5lbnVtYmVyID0gb2xkX2xpbmVudW1iZXIKICAgICAgICAgICAgbmV3X2Jsb2NrLmFwcGVuZChuZXdfYXN0KQogICAgICAgIHJldHVybiBuZXdfYmxvY2sKCiAgICBkZWYgd2FsayhzZWxmLCBhc3QsIGYpOgogICAgICAgIGlmIGlzaW5zdGFuY2UoYXN0LCAocmVucHkuYXN0LkluaXQsIHJlbnB5LmFzdC5MYWJlbCwgcmVucHkuYXN0LldoaWxlLCByZW5weS5hc3QuVHJhbnNsYXRlLCByZW5weS5hc3QuVHJhbnNsYXRlQmxvY2spKToKICAgICAgICAgICAgZihhc3QuYmxvY2spCiAgICAgICAgZWxpZiBpc2luc3RhbmNlKGFzdCwgcmVucHkuYXN0Lk1lbnUpOgogICAgICAgICAgICBmb3IgaSBpbiBhc3QuaXRlbXM6CiAgICAgICAgICAgICAgICBpZiBpWzJdIGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgICAgIGYoaVsyXSkKICAgICAgICBlbGlmIGlzaW5zdGFuY2UoYXN0LCByZW5weS5hc3QuSWYpOgogICAgICAgICAgICBmb3IgaSBpbiBhc3QuZW50cmllczoKICAgICAgICAgICAgICAgIGYoaVsxXSkKCiAgICAjIEFkYXB0ZWQgZnJvbSBSZW4nUHkncyBSZXN0cnVjdHVyZXIuY2FsbGJhY2sKICAgIGRlZiB0cmFuc2xhdGVfZGlhbG9ndWUoc2VsZiwgY2hpbGRyZW4pOgogICAgICAgIG5ld19jaGlsZHJlbiA9IFsgXQogICAgICAgIGdyb3VwID0gWyBdCgogICAgICAgIGZvciBpIGluIGNoaWxkcmVuOgoKICAgICAgICAgICAgaWYgaXNpbnN0YW5jZShpLCByZW5weS5hc3QuTGFiZWwpOgogICAgICAgICAgICAgICAgaWYgbm90IChoYXNhdHRyKGksICdoaWRlJykgYW5kIGkuaGlkZSk6CiAgICAgICAgICAgICAgICAgICAgaWYgaS5uYW1lLnN0YXJ0c3dpdGgoIl8iKToKICAgICAgICAgICAgICAgICAgICAgICAgc2VsZi5hbHRlcm5hdGUgPSBpLm5hbWUKICAgICAgICAgICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgICAgICAgICBzZWxmLmxhYmVsID0gaS5uYW1lCiAgICAgICAgICAgICAgICAgICAgICAgIHNlbGYuYWx0ZXJuYXRlID0gTm9uZQoKICAgICAgICAgICAgaWYgc2VsZi5zYXZpbmdfdHJhbnNsYXRpb25zIGFuZCBpc2luc3RhbmNlKGksIHJlbnB5LmFzdC5UcmFuc2xhdGVTdHJpbmcpIGFuZCBpLmxhbmd1YWdlID09IHNlbGYubGFuZ3VhZ2U6CiAgICAgICAgICAgICAgICBzZWxmLnN0cmluZ3NbaS5vbGRdID0gaS5uZXcKCiAgICAgICAgICAgIGlmIG5vdCBpc2luc3RhbmNlKGksIHJlbnB5LmFzdC5UcmFuc2xhdGUpOgogICAgICAgICAgICAgICAgc2VsZi53YWxrKGksIHNlbGYudHJhbnNsYXRlX2RpYWxvZ3VlKQogICAgICAgICAgICBlbGlmIHNlbGYuc2F2aW5nX3RyYW5zbGF0aW9ucyBhbmQgaS5sYW5ndWFnZSA9PSBzZWxmLmxhbmd1YWdlOgogICAgICAgICAgICAgICAgc2VsZi5kaWFsb2d1ZVtpLmlkZW50aWZpZXJdID0gaS5ibG9jawogICAgICAgICAgICAgICAgaWYgaGFzYXR0cihpLCAnYWx0ZXJuYXRlJykgYW5kIGkuYWx0ZXJuYXRlIGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgICAgIHNlbGYuZGlhbG9ndWVbaS5hbHRlcm5hdGVdID0gaS5ibG9jawoKICAgICAgICAgICAgaWYgaXNpbnN0YW5jZShpLCByZW5weS5hc3QuU2F5KToKICAgICAgICAgICAgICAgIGdyb3VwLmFwcGVuZChpKQogICAgICAgICAgICAgICAgdGwgPSBzZWxmLmNyZWF0ZV90cmFuc2xhdGUoZ3JvdXApCiAgICAgICAgICAgICAgICBuZXdfY2hpbGRyZW4uZXh0ZW5kKHRsKQogICAgICAgICAgICAgICAgZ3JvdXAgPSBbIF0KCiAgICAgICAgICAgIGVsaWYgaGFzYXR0cihpLCAndHJhbnNsYXRhYmxlJykgYW5kIGkudHJhbnNsYXRhYmxlOgogICAgICAgICAgICAgICAgZ3JvdXAuYXBwZW5kKGkpCgogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgaWYgZ3JvdXA6CiAgICAgICAgICAgICAgICAgICAgdGwgPSBzZWxmLmNyZWF0ZV90cmFuc2xhdGUoZ3JvdXApCiAgICAgICAgICAgICAgICAgICAgbmV3X2NoaWxkcmVuLmV4dGVuZCh0bCkKICAgICAgICAgICAgICAgICAgICBncm91cCA9IFsgXQoKICAgICAgICAgICAgICAgIG5ld19jaGlsZHJlbi5hcHBlbmQoaSkKCiAgICAgICAgaWYgZ3JvdXA6CiAgICAgICAgICAgIG5vZGVzID0gc2VsZi5jcmVhdGVfdHJhbnNsYXRlKGdyb3VwKQogICAgICAgICAgICBuZXdfY2hpbGRyZW4uZXh0ZW5kKG5vZGVzKQogICAgICAgICAgICBncm91cCA9IFsgXQoKICAgICAgICBjaGlsZHJlbls6XSA9IG5ld19jaGlsZHJlbgojIENvcHlyaWdodCAoYykgMjAxNC0yMDI0IENlbnNvcmVkVXNlcm5hbWUsIEphY2ttY2Jhcm4KIwojIFBlcm1pc3Npb24gaXMgaGVyZWJ5IGdyYW50ZWQsIGZyZWUgb2YgY2hhcmdlLCB0byBhbnkgcGVyc29uIG9idGFpbmluZyBhIGNvcHkKIyBvZiB0aGlzIHNvZnR3YXJlIGFuZCBhc3NvY2lhdGVkIGRvY3VtZW50YXRpb24gZmlsZXMgKHRoZSAiU29mdHdhcmUiKSwgdG8gZGVhbAojIGluIHRoZSBTb2Z0d2FyZSB3aXRob3V0IHJlc3RyaWN0aW9uLCBpbmNsdWRpbmcgd2l0aG91dCBsaW1pdGF0aW9uIHRoZSByaWdodHMKIyB0byB1c2UsIGNvcHksIG1vZGlmeSwgbWVyZ2UsIHB1Ymxpc2gsIGRpc3RyaWJ1dGUsIHN1YmxpY2Vuc2UsIGFuZC9vciBzZWxsCiMgY29waWVzIG9mIHRoZSBTb2Z0d2FyZSwgYW5kIHRvIHBlcm1pdCBwZXJzb25zIHRvIHdob20gdGhlIFNvZnR3YXJlIGlzCiMgZnVybmlzaGVkIHRvIGRvIHNvLCBzdWJqZWN0IHRvIHRoZSBmb2xsb3dpbmcgY29uZGl0aW9uczoKIwojIFRoZSBhYm92ZSBjb3B5cmlnaHQgbm90aWNlIGFuZCB0aGlzIHBlcm1pc3Npb24gbm90aWNlIHNoYWxsIGJlIGluY2x1ZGVkIGluCiMgYWxsIGNvcGllcyBvciBzdWJzdGFudGlhbCBwb3J0aW9ucyBvZiB0aGUgU29mdHdhcmUuCiMKIyBUSEUgU09GVFdBUkUgSVMgUFJPVklERUQgIkFTIElTIiwgV0lUSE9VVCBXQVJSQU5UWSBPRiBBTlkgS0lORCwgRVhQUkVTUyBPUgojIElNUExJRUQsIElOQ0xVRElORyBCVVQgTk9UIExJTUlURUQgVE8gVEhFIFdBUlJBTlRJRVMgT0YgTUVSQ0hBTlRBQklMSVRZLAojIEZJVE5FU1MgRk9SIEEgUEFSVElDVUxBUiBQVVJQT1NFIEFORCBOT05JTkZSSU5HRU1FTlQuIElOIE5PIEVWRU5UIFNIQUxMIFRIRQojIEFVVEhPUlMgT1IgQ09QWVJJR0hUIEhPTERFUlMgQkUgTElBQkxFIEZPUiBBTlkgQ0xBSU0sIERBTUFHRVMgT1IgT1RIRVIKIyBMSUFCSUxJVFksIFdIRVRIRVIgSU4gQU4gQUNUSU9OIE9GIENPTlRSQUNULCBUT1JUIE9SIE9USEVSV0lTRSwgQVJJU0lORyBGUk9NLAojIE9VVCBPRiBPUiBJTiBDT05ORUNUSU9OIFdJVEggVEhFIFNPRlRXQVJFIE9SIFRIRSBVU0UgT1IgT1RIRVIgREVBTElOR1MgSU4gVEhFCiMgU09GVFdBUkUuCgpmcm9tIF9fZnV0dXJlX18gaW1wb3J0IHVuaWNvZGVfbGl0ZXJhbHMKaW1wb3J0IHN5cwppbXBvcnQgcmUKZnJvbSBTdHJpbmdJTyBpbXBvcnQgU3RyaW5nSU8KZnJvbSBjb250ZXh0bGliIGltcG9ydCBjb250ZXh0bWFuYWdlcgoKY2xhc3MgT3B0aW9uQmFzZShvYmplY3QpOgogICAgZGVmIF9faW5pdF9fKHNlbGYsIGluZGVudGF0aW9uPSIgICAgIiwgbG9nPU5vbmUpOgogICAgICAgIHNlbGYuaW5kZW50YXRpb24gPSBpbmRlbnRhdGlvbgogICAgICAgIHNlbGYubG9nID0gW10gaWYgbG9nIGlzIE5vbmUgZWxzZSBsb2cKCmNsYXNzIERlY29tcGlsZXJCYXNlKG9iamVjdCk6CiAgICBkZWYgX19pbml0X18oc2VsZiwgb3V0X2ZpbGU9Tm9u"
        <nul set /p="ZSwgb3B0aW9ucz1PcHRpb25CYXNlKCkpOgogICAgICAgICMgdGhlIGZpbGUgb2JqZWN0IHRoYXQgdGhlIGRlY29tcGlsZXIgb3V0cHV0cyB0bwogICAgICAgIHNlbGYub3V0X2ZpbGUgPSBvdXRfZmlsZSBvciBzeXMuc3Rkb3V0CiAgICAgICAgIyBEZWNvbXBpbGF0aW9uIG9wdGlvbnMKICAgICAgICBzZWxmLm9wdGlvbnMgPSBvcHRpb25zCiAgICAgICAgIyB0aGUgc3RyaW5nIHdlIHVzZSBmb3IgaW5kZW50YXRpb24KICAgICAgICBzZWxmLmluZGVudGF0aW9uID0gb3B0aW9ucy5pbmRlbnRhdGlvbgoKCiAgICAgICAgIyBwcm9wZXJ0aWVzIHVzZWQgZm9yIGtlZXBpbmcgdHJhY2sgb2Ygd2hlcmUgd2UgYXJlCiAgICAgICAgIyB0aGUgY3VycmVudCBsaW5lIHdlJ3JlIHdyaXRpbmcuCiAgICAgICAgc2VsZi5saW5lbnVtYmVyID0gMAogICAgICAgICMgdGhlIGluZGVudGF0aW9uIGxldmVsIHdlJ3JlIGF0CiAgICAgICAgc2VsZi5pbmRlbnRfbGV2ZWwgPSAwCiAgICAgICAgIyBhIGJvb2xlYW4gdGhhdCBjYW4gYmUgc2V0IHRvIG1ha2UgdGhlIG5leHQgY2FsbCB0byBpbmRlbnQoKSBub3QgaW5zZXJ0IGEgbmV3bGluZSBhbmQgaW5kZW50CiAgICAgICAgIyB1c2VmdWwgd2hlbiBhIGNoaWxkIG5vZGUgY2FuIGNvbnRpbnVlIG9uIHRoZSBzYW1lIGxpbmUgYXMgdGhlIHBhcmVudCBub2RlCiAgICAgICAgIyBhZHZhbmNlX3RvX2xpbmUgd2lsbCBhbHNvIGNhbmNlbCB0aGlzIGlmIGl0IGNoYW5nZXMgdGhlIGxpbmVubwogICAgICAgIHNlbGYuc2tpcF9pbmRlbnRfdW50aWxfd3JpdGUgPSBGYWxzZQoKICAgICAgICAjIHByb3BlcnRpZXMgdXNlZCBmb3Iga2VlcGluZyB0cmFjayB3aGF0IGxldmVsIG9mIGJsb2NrIHdlJ3JlIGluCiAgICAgICAgc2VsZi5ibG9ja19zdGFjayA9IFtdCiAgICAgICAgc2VsZi5pbmRleF9zdGFjayA9IFtdCgogICAgICAgICMgc3RvcmFnZSBmb3IgYW55IHN0dWZmIHRoYXQgY2FuIGJlIGVtaXR0ZWQgd2hlbmV2ZXIgd2UgaGF2ZSBhIGJsYW5rIGxpbmUKICAgICAgICBzZWxmLmJsYW5rX2xpbmVfcXVldWUgPSBbXQoKICAgIGRlZiBkdW1wKHNlbGYsIGFzdCwgaW5kZW50X2xldmVsPTAsIGxpbmVudW1iZXI9MSwgc2tpcF9pbmRlbnRfdW50aWxfd3JpdGU9RmFsc2UpOgogICAgICAgICIiIgogICAgICAgIFdyaXRlIHRoZSBkZWNvbXBpbGVkIHJlcHJlc2VudGF0aW9uIG9mIGBhc3RgIGludG8gdGhlIG9wZW5lZCBmaWxlIGdpdmVuIGluIHRoZSBjb25zdHJ1Y3RvcgogICAgICAgICIiIgogICAgICAgIHNlbGYuaW5kZW50X2xldmVsID0gaW5kZW50X2xldmVsCiAgICAgICAgc2VsZi5saW5lbnVtYmVyID0gbGluZW51bWJlcgogICAgICAgIHNlbGYuc2tpcF9pbmRlbnRfdW50aWxfd3JpdGUgPSBza2lwX2luZGVudF91bnRpbF93cml0ZQogICAgICAgIGlmIG5vdCBpc2luc3RhbmNlKGFzdCwgKHR1cGxlLCBsaXN0KSk6CiAgICAgICAgICAgIGFzdCA9IFthc3RdCiAgICAgICAgc2VsAAAAAD9KP0pmLnByaW50X25vZGVzKGFzdCkKICAgICAgICByZXR1cm4gc2VsZi5saW5lbnVtYmVyCgogICAgQGNvbnRleHRtYW5hZ2VyCiAgICBkZWYgaW5jcmVhc2VfaW5kZW50KHNlbGYsIGFtb3VudD0xKToKICAgICAgICBzZWxmLmluZGVudF9sZXZlbCArPSBhbW91bnQKICAgICAgICB0cnk6CiAgICAgICAgICAgIHlpZWxkCiAgICAgICAgZmluYWxseToKICAgICAgICAgICAgc2VsZi5pbmRlbnRfbGV2ZWwgLT0gYW1vdW50CgogICAgZGVmIHdyaXRlKHNlbGYsIHN0cmluZyk6CiAgICAgICAgIiIiCiAgICAgICAgU2hvcnRoYW5kIG1ldGhvZCBmb3Igd3JpdGluZyBgc3RyaW5nYCB0byB0aGUgZmlsZQogICAgICAgICIiIgogICAgICAgIHN0cmluZyA9IHVuaWNvZGUoc3RyaW5nKQogICAgICAgIHNlbGYubGluZW51bWJlciArPSBzdHJpbmcuY291bnQoJ1xuJykKICAgICAgICBzZWxmLnNraXBfaW5kZW50X3VudGlsX3dyaXRlID0gRmFsc2UKICAgICAgICBzZWxmLm91dF9maWxlLndyaXRlKHN0cmluZykKCiAgICBkZWYgd3JpdGVfbGluZXMoc2VsZiwgbGluZXMpOgogICAgICAgICIiIgogICAgICAgIFdyaXRlIGVhY2ggbGluZSBpbiBsaW5lcyB0byB0aGUgZmlsZSB3aXRob3V0IHdyaXRpbmcgd2hpdGVzcGFjZS1vbmx5IGxpbmVzCiAgICAgICAgIiIiCiAgICAgICAgZm9yIGxpbmUgaW4gbGluZXM6CiAgICAgICAgICAgIGlmIGxpbmUgPT0gJyc6CiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCdcbicpCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKGxpbmUpCgogICAgZGVmIHNhdmVfc3RhdGUoc2VsZik6CiAgICAgICAgIiIiCiAgICAgICAgU2F2ZSBvdXIgY3VycmVudCBzdGF0ZS4KICAgICAgICAiIiIKICAgICAgICBzdGF0ZSA9IChzZWxmLm91dF9maWxlLCBzZWxmLnNraXBfaW5kZW50X3VudGlsX3dyaXRlLCBzZWxmLmxpbmVudW1iZXIsCiAgICAgICAgICAgIHNlbGYuYmxvY2tfc3RhY2ssIHNlbGYuaW5kZXhfc3RhY2ssIHNlbGYuaW5kZW50X2xldmVsLCBzZWxmLmJsYW5rX2xpbmVfcXVldWUpCiAgICAgICAgc2VsZi5vdXRfZmlsZSA9IFN0cmluZ0lPKCkKICAgICAgICByZXR1cm4gc3RhdGUKCiAgICBkZWYgY29tbWl0X3N0YXRlKHNlbGYsIHN0YXRlKToKICAgICAgICAiIiIKICAgICAgICBDb21taXQgY2hhbmdlcyBzaW5jZSBhIHNhdmVkIHN0YXRlLgogICAgICAgICIiIgogICAgICAgIG91dF9maWxlID0gc3RhdGVbMF0KICAgICAgICBvdXRfZmlsZS53cml0ZShzZWxmLm91dF9maWxlLmdldHZhbHVlKCkpCiAgICAgICAgc2VsZi5vdXRfZmlsZSA9IG91dF9maWxlCgogICAgZGVmIHJvbGxiYWNrX3N0YXRlKHNlbGYsIHN0YXRlKToKICAgICAgICAiIiIKICAgICAgICBSb2xsIGJhY2sgdG8gYSBzYXZlZCBzdGF0ZS4KICAgICAgICAiIiIKICAgICAgICAoc2VsZi5vdXRfZmlsZSwgc2VsZi5za2lwX2luZGVudF91bnRpbF93cml0ZSwgc2VsZi5saW5lbnVtYmVyLAogICAgICAgICAgICBzZWxmLmJsb2NrX3N0YWNrLCBzZWxmLmluZGV4X3N0YWNrLCBzZWxmLmluZGVudF9sZXZlbCwgc2VsZi5ibGFua19saW5lX3F1ZXVlKSA9IHN0YXRlCgogICAgZGVmIGFkdmFuY2VfdG9fbGluZShzZWxmLCBsaW5lbnVtYmVyKToKICAgICAgICAjIElmIHRoZXJlIHdhcyBhbnl0aGluZyB0aGF0IHdlIHdhbnRlZCB0byBkbyBhcyBzb29uIGFzIHdlIGZvdW5kIGEgYmxhbmsgbGluZSwKICAgICAgICAjIHRyeSB0byBkbyBpdCBub3cuCiAgICAgICAgc2VsZi5ibGFua19saW5lX3F1ZXVlID0gZmlsdGVyKGxhbWJkYSBtOiBtKGxpbmVudW1iZXIpLCBzZWxmLmJsYW5rX2xpbmVfcXVldWUpCiAgICAgICAgaWYgc2VsZi5saW5lbnVtYmVyIDwgbGluZW51bWJlcjoKICAgICAgICAgICAgIyBTdG9wIG9uZSBsaW5lIHNob3J0LCBzaW5jZSB0aGUgY2FsbCB0byBpbmRlbnQoKSB3aWxsIGFkdmFuY2UgdGhlIGxhc3QgbGluZS4KICAgICAgICAgICAgIyBOb3RlIHRoYXQgaWYgc2VsZi5saW5lbnVtYmVyID09IGxpbmVudW1iZXIgLSAxLCB0aGlzIHdpbGwgd3JpdGUgdGhlIGVtcHR5IHN0cmluZy4KICAgICAgICAgICAgIyBUaGlzIGlzIHRvIG1ha2Ugc3VyZSB0aGF0IHNraXBfaW5kZW50X3VudGlsX3dyaXRlIGlzIGNsZWFyZWQgaW4gdGhhdCBjYXNlLgogICAgICAgICAgICBzZWxmLndyaXRlKCJcbiIgKiAobGluZW51bWJlciAtIHNlbGYubGluZW51bWJlciAtIDEpKQoKICAgIGRlZiBkb193aGVuX2JsYW5rX2xpbmUoc2VsZiwgbSk6CiAgICAgICAgIiIiCiAgICAgICAgRG8gc29tZXRoaW5nIHRoZSBuZXh0IHRpbWUgd2UgZmluZCBhIGJsYW5rIGxpbmUuIG0gc2hvdWxkIGJlIGEgbWV0aG9kIHRoYXQgdGFrZXMgb25lCiAgICAgICAgcGFyYW1ldGVyICh0aGUgbGluZSB3ZSdyZSBhZHZhbmNpbmcgdG8pLCBhbmQgcmV0dXJucyB3aGV0aGVyIG9yIG5vdCBpdCBuZWVkcyB0byBydW4KICAgICAgICBhZ2Fpbi4KICAgICAgICAiIiIKICAgICAgICBzZWxmLmJsYW5rX2xpbmVfcXVldWUuYXBwZW5kKG0pCgogICAgZGVmIGluZGVudChzZWxmKToKICAgICAgICAiIiIKICAgICAgICBTaG9ydGhhbmQgbWV0aG9kIGZvciBwdXNoaW5nIGEgbmV3bGluZSBhbmQgaW5kZW50aW5nIHRvIHRoZSBwcm9wZXIgaW5kZW50IGxldmVsCiAgICAgICAgU2V0dGluZyBza2lwX2luZGVudF91bnRpbF93cml0ZSBjYXVzZXMgY2FsbHMgdG8gdGhpcyBtZXRob2QgdG8gYmUgaWdub3JlZCB1bnRpbCBzb21ldGhpbmcKICAgICAgICBjYWxscyB0aGUgd3JpdGUgbWV0aG9kCiAgICAgICAgIiIiCiAgICAgICAgaWYgbm90IHNlbGYuc2tpcF9pbmRlbnRfdW50aWxfd3JpdGU6CiAgICAgICAgICAgIHNlbGYud3JpdGUoJ1xuJyArIHNlbGYuaW5kZW50YXRpb24gKiBzZWxmLmluZGVudF9sZXZlbCkKCiAgICBkZWYgcHJpbnRfbm9kZXMoc2VsZiwgYXN0LCBleHRyYV9pbmRlbnQ9MCk6CiAgICAgICAgIyBUaGlzIG5vZGUgaXMgYSBsaXN0IG9mIG5vZGVzCiAgICAgICAgIyBQcmludCBldmVyeSBub2RlCiAgICAgICAgd2l0aCBzZWxmLmluY3JlYXNlX2luZGVudChleHRyYV9pbmRlbnQpOgogICAgICAgICAgICBzZWxmLmJsb2NrX3N0YWNrLmFwcGVuZChhc3QpCiAgICAgICAgICAgIHNlbGYuaW5kZXhfc3RhY2suYXBwZW5kKDApCgogICAgICAgICAgICBmb3IgaSwgbm9kZSBpbiBlbnVtZXJhdGUoYXN0KToKICAgICAgICAgICAgICAgIHNlbGYuaW5kZXhfc3RhY2tbLTFdID0gaQogICAgICAgICAgICAgICAgc2VsZi5wcmludF9ub2RlKG5vZGUpCgogICAgICAgICAgICBzZWxmLmJsb2NrX3N0YWNrLnBvcCgpCiAgICAgICAgICAgIHNlbGYuaW5kZXhfc3RhY2sucG9wKCkKCiAgICBAcHJvcGVydHkKICAgIGRlZiBibG9jayhzZWxmKToKICAgICAgICByZXR1cm4gc2VsZi5ibG9ja19zdGFja1stMV0KCiAgICBAcHJvcGVydHkKICAgIGRlZiBpbmRleChzZWxmKToKICAgICAgICByZXR1cm4gc2VsZi5pbmRleF9zdGFja1stMV0KCiAgICBAcHJvcGVydHkKICAgIGRlZiBwYXJlbnQoc2VsZik6CiAgICAgICAgaWYgbGVuKHNlbGYuYmxvY2tfc3RhY2spIDwgMjoKICAgICAgICAgICAgcmV0dXJuIE5vbmUKICAgICAgICByZXR1cm4gc2VsZi5ibG9ja19zdGFja1stMl1bc2VsZi5pbmRleF9zdGFja1stMl1dCgogICAgZGVmIHByaW50X2RlYnVnKHNlbGYsIG1lc3NhZ2UpOgogICAgICAgIHNlbGYub3B0aW9ucy5sb2cuYXBwZW5kKG1lc3NhZ2UpCgogICAgZGVmIHdyaXRlX2ZhaWx1cmUoc2VsZiwgbWVzc2FnZSk6CiAgICAgICAgc2VsZi5wcmludF9kZWJ1ZyhtZXNzYWdlKQogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCJwYXNzICMgPDw8Q09VTEQgTk9UIERFQ09NUElMRTogJXM+Pj4iICUgbWVzc2FnZSkKCiAgICBkZWYgcHJpbnRfdW5rbm93bihzZWxmLCBhc3QpOgogICAgICAgICMgSWYgd2UgZW5jb3VudGVyIGEgcGxhY2Vob2xkZXIgbm90ZSwgcHJpbnQgYSB3YXJuaW5nIGFuZCBpbnNlcnQgYSBwbGFjZWhvbGRlcgogICAgICAgIHNlbGYud3JpdGVfZmFpbHVyZSgiVW5rbm93biBBU1Qgbm9kZTogJXMiICUgc3RyKHR5cGUoYXN0KSkpCgogICAgZGVmIHByaW50X25vZGUoc2VsZiwgYXN0KToKICAgICAgICByYWlzZSBOb3RJbXBsZW1lbnRlZEVycm9yKCkKCmNsYXNzIEZpcnN0KG9iamVjdCk6CiAgICAjIEFuIG9mdGVuIHVzZWQgcGF0dGVybiBpcyB0aGF0IG9uIHRo"
        <nul set /p="ZSBmaXJzdCBpdGVtCiAgICAjIG9mIGEgbG9vcCBzb21ldGhpbmcgc3BlY2lhbCBoYXMgdG8gYmUgZG9uZS4gVGhpcyBjbGFzcwogICAgIyBwcm92aWRlcyBhbiBlYXN5IG9iamVjdCB3aGljaCBvbiB0aGUgZmlyc3QgYWNjZXNzCiAgICAjIHdpbGwgcmV0dXJuIFRydWUsIGJ1dCBhbnkgc3Vic2VxdWVudCBhY2Nlc3NlcyBGYWxzZQogICAgZGVmIF9faW5pdF9fKHNlbGYsIHllc192YWx1ZT1UcnVlLCBub192YWx1ZT1GYWxzZSk6CiAgICAgICAgc2VsZi55ZXNfdmFsdWUgPSB5ZXNfdmFsdWUKICAgICAgICBzZWxmLm5vX3ZhbHVlID0gbm9fdmFsdWUKICAgICAgICBzZWxmLmZpcnN0ID0gVHJ1ZQoKICAgIGRlZiBfX2NhbGxfXyhzZWxmKToKICAgICAgICBpZiBzZWxmLmZpcnN0OgogICAgICAgICAgICBzZWxmLmZpcnN0ID0gRmFsc2UKICAgICAgICAgICAgcmV0dXJuIHNlbGYueWVzX3ZhbHVlCiAgICAgICAgZWxzZToKICAgICAgICAgICAgcmV0dXJuIHNlbGYubm9fdmFsdWUKCmRlZiByZWNvbnN0cnVjdF9wYXJhbWluZm8ocGFyYW1pbmZvKToKICAgIGlmIHBhcmFtaW5mbyBpcyBOb25lOgogICAgICAgIHJldHVybiAiIgoKICAgIHJ2ID0gWyIoIl0KICAgIHNlcCA9IEZpcnN0KCIiLCAiLCAiKQoKICAgIGlmIGhhc2F0dHIocGFyYW1pbmZvLCAicG9zaXRpb25hbF9vbmx5Iik6CiAgICAgICAgIyByZW4ncHkgNy41LTcuNiBhbmQgOC4wLTguMSwgYSBzbGlnaHRseSBjaGFuZ2VkIHZhcmlhbnQgb2YgNy40IGFuZCBiZWZvcmUKCiAgICAgICAgYWxyZWFkeV9hY2NvdW50ZWQgPSBzZXQobmFtZSBmb3IgbmFtZSwgZGVmYXVsdCBpbiBwYXJhbWluZm8ucG9zaXRpb25hbF9vbmx5KQogICAgICAgIGFscmVhZHlfYWNjb3VudGVkLnVwZGF0ZShuYW1lIGZvciBuYW1lLCBkZWZhdWx0IGluIHBhcmFtaW5mby5rZXl3b3JkX29ubHkpCiAgICAgICAgb3RoZXIgPSBbKG5hbWUsIGRlZmF1bHQpIGZvciBuYW1lLCBkZWZhdWx0IGluIHBhcmFtaW5mby5wYXJhbWV0ZXJzIGlmIG5hbWUgbm90IGluIGFscmVhZHlfYWNjb3VudGVkXQoKICAgICAgICBmb3IgbmFtZSwgZGVmYXVsdCBpbiBwYXJhbWluZm8ucG9zaXRpb25hbF9vbmx5OgogICAgICAgICAgICBydi5hcHBlbmQoc2VwKCkpCiAgICAgICAgICAgIHJ2LmFwcGVuZChuYW1lKQogICAgICAgICAgICBpZiBkZWZhdWx0IGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgcnYuYXBwZW5kKCI9IikKICAgICAgICAgICAgICAgIHJ2LmFwcGVuZChkZWZhdWx0KQoKICAgICAgICBpZiBwYXJhbWluZm8ucG9zaXRpb25hbF9vbmx5OgogICAgICAgICAgICBydi5hcHBlbmQoc2VwKCkpCiAgICAgICAgICAgIHJ2LmFwcGVuZCgnLycpCgogICAgICAgIGZvciBuYW1lLCBkZWZhdWx0IGluIG90aGVyOgogICAgICAgICAgICBydi5hcHBlbmQoc2VwKCkpCiAgICAgICAgICAgIHJ2LmFwcGVuZChuYW1lKQogICAgICAgICAgICBpZiBkZWZhdWx0IGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgcnYuYXBwZW5kKCI9IikKICAgICAgICAgICAgICAgIHJ2LmFwcGVuZChkZWZhdWx0KQoKICAgICAgICBpZiBwYXJhbWluZm8uZXh0cmFwb3M6CiAgICAgICAgICAgIHJ2LmFwcGVuZChzZXAoKSkKICAgICAgICAgICAgcnYuYXBwZW5kKCIqIikKICAgICAgICAgICAgcnYuYXBwZW5kKHBhcmFtaW5mby5leHRyYXBvcykKICAgICAgICBlbGlmIHBhcmFtaW5mby5rZXl3b3JkX29ubHk6CiAgICAgICAgICAgIHJ2LmFwcGVuZChzZXAoKSkKICAgICAgICAgICAgcnYuYXBwZW5kKCIqIikKCiAgICAgICAgZm9yIG5hbWUsIGRlZmF1bHQgaW4gcGFyYW1pbmZvLmtleXdvcmRfb25seToKICAgICAgICAgICAgcnYuYXBwZW5kKHNlcCgpKQogICAgICAgICAgICBydi5hcHBlbmQobmFtZSkKICAgICAgICAgICAgaWYgZGVmYXVsdCBpcyBub3QgTm9uZToKICAgICAgICAgICAgICAgIHJ2LmFwcGVuZCgiPSIpCiAgICAgICAgICAgICAgICBydi5hcHBlbmQoZGVmYXVsdCkKCiAgICAgICAgaWYgcGFyYW1pbmZvLmV4dHJha3c6CiAgICAgICAgICAgIHJ2LmFwcGVuZChzZXAoKSkKICAgICAgICAgICAgcnYuYXBwZW5kKCIqKiIpCiAgICAgICAgICAgIHJ2LmFwcGVuZChwYXJhbWluZm8uZXh0cmFrdykKCiAgICBlbGlmIGhhc2F0dHIocGFyYW1pbmZvLCAiZXh0cmFwb3MiKToKICAgICAgICAjIHJlbidweSA3LjQgYW5kIGJlbG93LCBweXRob24gMiBzdHlsZQogICAgICAgIHBvc2l0aW9uYWwgPSBbaSBmb3IgaSBpbiBwYXJhbWluZm8ucGFyYW1ldGVycyBpZiBpWzBdIGluIHBhcmFtaW5mby5wb3NpdGlvbmFsXQogICAgICAgIG5hbWVvbmx5ID0gW2kgZm9yIGkgaW4gcGFyYW1pbmZvLnBhcmFtZXRlcnMgaWYgaSBub3QgaW4gcG9zaXRpb25hbF0KICAgICAgICBmb3IgcGFyYW1ldGVyIGluIHBvc2l0aW9uYWw6CiAgICAgICAgICAgIHJ2LmFwcGVuZChzZXAoKSkKICAgICAgICAgICAgcnYuYXBwZW5kKHBhcmFtZXRlclswXSkKICAgICAgICAgICAgaWYgcGFyYW1ldGVyWzFdIGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgcnYuYXBwZW5kKCI9JXMiICUgcGFyYW1ldGVyWzFdKQogICAgICAgIGlmIHBhcmFtaW5mby5leHRyYXBvczoKICAgICAgICAgICAgcnYuYXBwZW5kKHNlcCgpKQogICAgICAgICAgICBydi5hcHBlbmQoIiolcyIgJSBwYXJhbWluZm8uZXh0cmFwb3MpCiAgICAgICAgaWYgbmFtZW9ubHk6CiAgICAgICAgICAgIGlmIG5vdCBwYXJhbWluZm8uZXh0cmFwb3M6CiAgICAgICAgICAgICAgICBydi5hcHBlbmQoc2VwKCkpCiAgICAgICAgICAgICAgICBydi5hcHBlbmQoIioiKQogICAgICAgICAgICBmb3IgcGFyYW1ldGVyIGluIG5hbWVvbmx5OgogICAgICAgICAgICAgICAgcnYuYXBwZW5kKHNlcCgpKQogICAgICAgICAgICAgICAgcnYuYXBwZW5kKHBhcmFtZXRlclswXSkKICAgICAgICAgICAgICAgIGlmIHBhcmFtZXRlclsxXSBpcyBub3QgTm9uZToKICAgICAgICAgICAgICAgICAgICBydi5hcHBlbmQoIj0lcyIgJSBwYXJhbWV0ZXJbMV0pCiAgICAgICAgaWYgcGFyYW1pbmZvLmV4dHJha3c6CiAgICAgICAgICAgIHJ2LmFwcGVuZChzZXAoKSkKICAgICAgICAgICAgcnYuYXBwZW5kKCIqKiVzIiAlIHBhcmFtaW5mby5leHRyYWt3KQoKICAgIGVsc2U6CiAgICAgICAgIyByZW4ncHkgNy43LzguMiBhbmQgYWJvdmUuCiAgICAgICAgIyBwb3NpdGlvbmFsIG9ubHksIC8sIHBvc2l0aW9uYWwgb3Iga2V5d29yZCwgKiwga2V5d29yZCBvbmx5LCAqKioKICAgICAgICAjIHByZXNjZW5jZSBvZiB0aGUgLyBpcyBpbmRpY2F0ZWQgYnkgcG9zaXRpb25hbCBvbmx5IGFyZ3VtZW50cyBiZWluZyBwcmVzZW50CiAgICAgICAgIyBwcmVzY2VuY2Ugb2YgdGhlICogKGlmIG5vICphcmdzKSBhcmUgcHJlc2VudCBpcyBpbmRpY2F0ZWQgYnkga2V5d29yZCBvbmx5IGFyZ3MgYmVpbmcgcHJlc2VudC4KICAgICAgICBzdGF0ZSA9IDEgIyAoMCA9IHBvc2l0aW9uYWwgb25seSwgMSA9IHBvcy9rZXksIDIgPSBrZXl3b3JkIG9ubHkpCgogICAgICAgIGZvciBwYXJhbWV0ZXIgaW4gcGFyYW1pbmZvLnBhcmFtZXRlcnMudmFsdWVzKCk6CiAgICAgICAgICAgIHJ2LmFwcGVuZChzZXAoKSkKICAgICAgICAgICAgaWYgcGFyYW1ldGVyLmtpbmQgPT0gMDoKICAgICAgICAgICAgICAgICMgcG9zaXRpb25hbCBvbmx5CiAgICAgICAgICAgICAgICBzdGF0ZSA9IDAKCiAgICAgICAgICAgICAgICBydi5hcHBlbmQocGFyYW1ldGVyLm5hbWUpCiAgICAgICAgICAgICAgICBpZiBwYXJhbWV0ZXIuZGVmYXVsdCBpcyBub3QgTm9uZToKICAgICAgICAgICAgICAgICAgICBydi5hcHBlbmQoIj0lcyIgJSBwYXJhbWV0ZXIuZGVmYXVsdCkKCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBpZiBzdGF0ZSA9PSAwOgogICAgICAgICAgICAgICAgICAgICMgaW5zZXJ0IHRoZSAvIGlmIHdlIGhhZCBhIHBvc2l0aW9uYWwgb25seSBhcmd1bWVudCBiZWZvcmUuCiAgICAgICAgICAgICAgICAgICAgc3RhdGUgPSAxCiAgICAgICAgICAgICAgICAgICAgcnYuYXBwZW5kKCIvIikKICAgICAgICAgICAgICAgICAgICBydi5hcHBlbmQoc2VwKCkpCgogICAgICAgICAgICAgICAgaWYgcGFyYW1ldGVyLmtpbmQgPT0gMToKICAgICAgICAgICAgICAgICAgICAjIHBvc2l0aW9uYWwgb3Iga2V5d29yZAogICAgICAgICAgICAgICAgICAgIHJ2LmFwcGVuZChwYXJhbWV0ZXIubmFtZSkKICAgICAgICAgICAgICAgICAgICBpZiBwYXJhbWV0ZXIuZGVmYXVsdCBpcyBub3QgTm9uZToKICAgICAgICAgICAgICAgICAgICAgICAgcnYuYXBwZW5kKCI9JXMiICUgcGFyYW1ldGVyLmRlZmF1bHQpCgogICAgICAgICAgICAgICAgZWxpZiBwYXJhbWV0ZXIua2luZCA9PSAyOgogICAgICAgICAgICAgICAgICAgICMgKnBvc2l0aW9uYWwKICAgICAgICAgICAgICAgICAgICBzdGF0ZSA9IDIKICAgICAgICAgICAgICAgICAgICBydi5hcHBlbmQoIiolcyIgJSBwYXJhbWV0ZXIubmFtZSkKCiAgICAgICAgICAgICAgICBlbGlmIHBhcmFtZXRlci5raW5kID09IDM6CiAgICAgICAgICAgICAgICAgICAgIyBrZXl3b3JkIG9ubHkKICAgICAgICAgICAgICAgICAgICBpZiBzdGF0ZSA9PSAxOgogICAgICAgICAgICAgICAgICAgICAgICAjIGluc2VydCB0aGUgKiBpZiB3ZSBkaWRuJ3QgaGF2ZSBhICphcmdzIGJlZm9yZQogICAgICAgICAgICAgICAgICAgICAgICBzdGF0ZSA9IDIKICAgICAgICAgICAgICAgICAgICAgICAgcnYuYXBwZW5kKCIqIikKICAgICAgICAgICAgICAgICAgICAgICAgcnYuYXBwZW5kKHNlcCgpKQoKICAgICAgICAgICAgICAgICAgICBydi5hcHBlbmQocGFyYW1ldGVyLm5hbWUpCiAgICAgICAgICAgICAgICAgICAgaWYgcGFyYW1ldGVyLmRlZmF1bHQgaXMgbm90IE5vbmU6CiAgICAgICAgICAgICAgICAgICAgICAgIHJ2LmFwcGVuZCgiPSVzIiAlIHBhcmFtZXRlci5kZWZhdWx0KQoKICAgICAgICAgICAgICAgIGVsaWYgcGFyYW1ldGVyLmtpbmQgPT0gNDoKICAgICAgICAgICAgICAgICAgICAjICoqa2V5d29yZAogICAgICAgICAgICAgICAgICAgIHN0YXRlID0gMwogICAgICAgICAgICAgICAgICAgIHJ2LmFwcGVuZCgiKiolcyIgJSBwYXJhbWV0ZXIubmFtZSkKCiAgICBydi5hcHBlbmQoIikiKQoKICAgIHJldHVybiAiIi5qb2luKHJ2KQoKZGVmIHJlY29uc3RydWN0X2FyZ2luZm8oYXJnaW5mbyk6CiAgICBpZiBhcmdpbmZvIGlzIE5vbmU6CiAgICAgICAgcmV0dXJuICIiCgogICAgcnYgPSBbIigiXQogICAgc2VwID0gRmlyc3QoIiIsICIsICIpCiAgICBpZiBoYXNhdHRyKGFyZ2luZm8sICJzdGFycmVkX2luZGV4ZXMiKToKICAgICAgICAjIHJlbidweSA3LjUgYW5kIGFib3ZlLCBQRVAgNDQ4IGNvbXBsaWFudAogICAgICAgIGZvciBpLCAobmFtZSwgdmFsKSBpbiBlbnVtZXJhdGUoYXJnaW5mby5hcmd1bWVudHMpOgogICAgICAgICAgICBydi5hcHBlbmQoc2VwKCkpCiAgICAgICAgICAgIGlmIG5hbWUgaXMgbm90IE5vbmU6CiAgICAgICAgICAgICAgICBydi5hcHBlbmQoIiVzPSIgJSBuYW1lKQogICAgICAgICAgICBlbGlmIGkgaW4gYXJnaW5mby5zdGFycmVkX2luZGV4ZXM6CiAgICAgICAgICAgICAgICBydi5hcHBlbmQoIioiKQogICAgICAgICAgICBlbGlmIGkgaW4gYXJnaW5mby5kb3VibGVzdGFycmVkX2luZGV4ZXM6CiAgICAgICAgICAgICAgICBydi5hcHBlbmQoIioqIikKICAgICAgICAgICAgcnYuYXBwZW5kKHZhbCkKICAgIGVsc2U6CiAgICAgICAg"
        <nul set /p="IyByZW4ncHkgNy40IGFuZCBiZWxvdywgcHl0aG9uIDIgc3R5bGUKICAgICAgICBmb3IgKG5hbWUsIHZhbCkgaW4gYXJnaW5mby5hcmd1bWVudHM6CiAgICAgICAgICAgIHJ2LmFwcGVuZChzZXAoKSkKICAgICAgICAgICAgaWYgbmFtZSBpcyBub3QgTm9uZToKICAgICAgICAgICAgICAgIHJ2LmFwcGVuZCgiJXM9IiAlIG5hbWUpCiAgICAgICAgICAgIHJ2LmFwcGVuZCh2YWwpCiAgICAgICAgaWYgYXJnaW5mby5leHRyYXBvczoKICAgICAgICAgICAgcnYuYXBwZW5kKHNlcCgpKQogICAgICAgICAgICBydi5hcHBlbmQoIiolcyIgJSBhcmdpbmZvLmV4dHJhcG9zKQogICAgICAgIGlmIGFyZ2luZm8uZXh0cmFrdzoKICAgICAgICAgICAgcnYuYXBwZW5kKHNlcCgpKQogICAgICAgICAgICBydi5hcHBlbmQoIioqJXMiICUgYXJnaW5mby5leHRyYWt3KQogICAgcnYuYXBwZW5kKCIpIikKCiAgICByZXR1cm4gIiIuam9pbihydikKCmRlZiBzdHJpbmdfZXNjYXBlKHMpOiAjIFRPRE8gc2VlIGlmIHRoaXMgbmVlZHMgdG8gd29yayBsaWtlIGVuY29kZV9zYXlfc3RyaW5nIGVsc2V3aGVyZQogICAgcyA9IHMucmVwbGFjZSgnXFwnLCAnXFxcXCcpCiAgICBzID0gcy5yZXBsYWNlKCciJywgJ1xcIicpCiAgICBzID0gcy5yZXBsYWNlKCdcbicsICdcXG4nKQogICAgcyA9IHMucmVwbGFjZSgnXHQnLCAnXFx0JykKICAgIHJldHVybiBzCgojIGtleXdvcmRzIHVzZWQgYnkgcmVuJ3B5J3MgcGFyc2VyCktFWVdPUkRTID0gc2V0KFsnJCcsICdhcycsICdhdCcsICdiZWhpbmQnLCAnY2FsbCcsICdleHByZXNzaW9uJywgJ2hpZGUnLAogICAgICAgICAgICAgICAgJ2lmJywgJ2luJywgJ2ltYWdlJywgJ2luaXQnLCAnanVtcCcsICdtZW51JywgJ29ubGF5ZXInLAogICAgICAgICAgICAgICAgJ3B5dGhvbicsICdyZXR1cm4nLCAnc2NlbmUnLCAnc2V0JywgJ3Nob3cnLCAnd2l0aCcsCiAgICAgICAgICAgICAgICAnd2hpbGUnLCAnem9yZGVyJywgJ3RyYW5zZm9ybSddKQoKd29yZF9yZWdleHAgPSAnW2EtekEtWl9cdTAwYTAtXHVmZmZkXVswLTlhLXpBLVpfXHUwMGEwLVx1ZmZmZF0qJwoKZGVmIHNpbXBsZV9leHByZXNzaW9uX2d1YXJkKHMpOgogICAgIyBTb21lIHRoaW5ncyB3ZSBkZWFsIHdpdGggYXJlIHN1cHBvc2VkIHRvIGJlIHBhcnNlZCBieQogICAgIyByZW4ncHkncyBMZXhlci5zaW1wbGVfZXhwcmVzc2lvbiBidXQgYWN0dWFsbHkgY2Fubm90CiAgICAjIGJlIHBhcnNlZCBieSBpdC4gZmlndXJlIG91dCBpZiB0aGlzIGlzIHRoZSBjYXNlCiAgICAjIGEgc2xpZ2h0bHkgbW9yZSBuYWl2ZSBhcHByb2FjaCB3b3VkbCBiZSB0byBjaGVjawogICAgIyBmb3Igc3BhY2VzIGluIGl0IGFuZCBzdXJyb3VuZCBpdCB3aXRoICgpIGlmIG5lY2Vzc2FyeQogICAgIyBidXQgd2UncmUgbm90IG5haXZlCiAgICBzID0gcy5zdHJpcCgpCgogICAgaWYgTGV4ZXIocykuc2ltcGxlX2V4cHJlc3Npb24oKToKICAgICAgICByZXR1cm4gcwogICAgZWxzZToKICAgICAgICByZXR1cm4gIiglcykiICUgcwoKZGVmIHNwbGl0X2xvZ2ljYWxfbGluZXMocyk6CiAgICByZXR1cm4gTGV4ZXIocykuc3BsaXRfbG9naWNhbF9saW5lcygpCgpjbGFzcyBMZXhlcihvYmplY3QpOgogICAgIyBzcGVjaWFsIGxleGVyIGZvciBzaW1wbGVfZXhwcmVzc2lvbnMgdGhlIHJlbidweSB3YXkKICAgICMgZmFsc2UgbmVnYXRpdmVzIGFyZW4ndCBkYW5nZXJvdXMuIGJ1dCBmYWxzZSBwb3NpdGl2ZXMgYXJlCiAgICBkZWYgX19pbml0X18oc2VsZiwgc3RyaW5nKToKICAgICAgICBzZWxmLnBvcyA9IDAKICAgICAgICBzZWxmLmxlbmd0aCA9IGxlbihzdHJpbmcpCiAgICAgICAgc2VsZi5zdHJpbmcgPSBzdHJpbmcKCiAgICBkZWYgcmUoc2VsZiwgcmVnZXhwKToKICAgICAgICAjIHNlZSBpZiByZWdleHAgbWF0Y2hlcyBhdCBzZWxmLnN0cmluZ1tzZWxmLnBvc10uCiAgICAgICAgIyBpZiBpdCBkb2VzLCBpbmNyZW1lbnQgc2VsZi5wb3MKICAgICAgICBpZiBzZWxmLmxlbmd0aCA9PSBzZWxmLnBvczoKICAgICAgICAgICAgcmV0dXJuIE5vbmUKCiAgICAgICAgbWF0Y2ggPSByZS5jb21waWxlKHJlZ2V4cCwgcmUuRE9UQUxMKS5tYXRjaChzZWxmLnN0cmluZywgc2VsZi5wb3MpCiAgICAgICAgaWYgbm90IG1hdGNoOgogICAgICAgICAgICByZXR1cm4gTm9uZQoKICAgICAgICBzZWxmLnBvcyA9IG1hdGNoLmVuZCgpCiAgICAgICAgcmV0dXJuIG1hdGNoLmdyb3VwKDApCgogICAgZGVmIGVvbChzZWxmKToKICAgICAgICAjIGVhdCB0aGUgbmV4dCB3aGl0ZXNwYWNlIGFuZCBjaGVjayBmb3IgdGhlIGVuZCBvZiB0aGlzIHNpbXBsZV9leHByZXNzaW9uCiAgICAgICAgc2VsZi5yZShyIihccyt8XFxcbikrIikKICAgICAgICByZXR1cm4gc2VsZi5wb3MgPj0gc2VsZi5sZW5ndGgKCiAgICBkZWYgbWF0Y2goc2VsZiwgcmVnZXhwKToKICAgICAgICAjIHN0cmlwIHdoaXRlc3BhY2UgYW5kIG1hdGNoIHJlZ2V4cAogICAgICAgIHNlbGYucmUociIoXHMrfFxcXG4pKyIpCiAgICAgICAgcmV0dXJuIHNlbGYucmUocmVnZXhwKQoKICAgIGRlZiBweXRob25fc3RyaW5nKHNlbGYsIGNsZWFyX3doaXRlc3BhY2U9VHJ1ZSk6CiAgICAgICAgIyBwYXJzZSBzdHJpbmdzIHRoZSByZW4ncHkgd2F5IChkb24ndCBwYXJzZSBkb2NzdHJpbmdzLCBubyBiL3IgaW4gZnJvbnQgYWxsb3dlZCkKICAgICAgICAjIGVkaXQ6IG5vdyBwYXJzZXMgZG9jc3RyaW5ncyBjb3JyZWN0bHkuIFRoZXJlIHdhcyBhIGRlZ2VuZXJhdGUgY2FzZSB3aGVyZSAnJydzdHJpbmcnc3RyaW5nJycnIHdvdWxkCiAgICAgICAgIyByZXN1bHQgaW4gaXNzdWVzCiAgICAgICAgaWYgY2xlYXJfd2hpdGVzcGFjZToKICAgICAgICAgICAgcmV0dXJuIHNlbGYubWF0Y2gociIiIih1Pyg/UDxhPiIoPzoiIik/fCcoPzonJyk/KS4qPyg/PD1bXlxcXSkoPzpcXFxcKSooP1A9YSkpIiIiKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHJldHVybiBzZWxmLnJlKHIiIiIodT8oP1A8YT4iKD86IiIpP3wnKD86JycpPykuKj8oPzw9W15cXF0pKD86XFxcXCkqKD9QPWEpKSIiIikKCgogICAgZGVmIGNvbnRhaW5lcihzZWxmKToKICAgICAgICAjIHBhcnNlcyBzb21ldGhpbmcgZW5jbG9zZWQgYnkgW10sICgpIG9yIHt9J3MuIGtleXdvcmQgc29tZXRoaW5nCiAgICAgICAgY29udGFpbmVycyA9IHsieyI6ICJ9IiwgIlsiOiAiXSIsICIoIjogIikifQogICAgICAgIGlmIHNlbGYuZW9sKCk6CiAgICAgICAgICAgIHJldHVybiBOb25lCgogICAgICAgIGMgPSBzZWxmLnN0cmluZ1tzZWxmLnBvc10KICAgICAgICBpZiBjIG5vdCBpbiBjb250YWluZXJzOgogICAgICAgICAgICByZXR1cm4gTm9uZQogICAgICAgIHNlbGYucG9zICs9IDEKCiAgICAgICAgYyA9IGNvbnRhaW5lcnNbY10KCiAgICAgICAgd2hpbGUgbm90IHNlbGYuZW9sKCk6CiAgICAgICAgICAgIGlmIGMgPT0gc2VsZi5zdHJpbmdbc2VsZi5wb3NdOgogICAgICAgICAgICAgICAgc2VsZi5wb3MgKz0gMQogICAgICAgICAgICAgICAgcmV0dXJuIFRydWUKCiAgICAgICAgICAgIGlmIHNlbGYucHl0aG9uX3N0cmluZygpIG9yIHNlbGYuY29udGFpbmVyKCk6CiAgICAgICAgICAgICAgICBjb250aW51ZQoKICAgICAgICAgICAgc2VsZi5wb3MgKz0gMQoKICAgICAgICByZXR1cm4gTm9uZQoKICAgIGRlZiBudW1iZXIoc2VsZik6CiAgICAgICAgIyBwYXJzZXMgYSBudW1iZXIsIGZsb2F0IG9yIGludCAoYnV0IG5vdCBmb3JjZWQgbG9uZykKICAgICAgICByZXR1cm4gc2VsZi5tYXRjaChyJyhcK3xcLSk/KFxkK1wuP1xkKnxcLlxkKykoPzpbZUVdWy0rXT9cZCspPycpCgogICAgZGVmIHdvcmQoc2VsZik6CiAgICAgICAgIyBwYXJzZXMgYSB3b3JkCiAgICAgICAgcmV0dXJuIHNlbGYubWF0Y2god29yZF9yZWdleHApCgogICAgZGVmIG5hbWUoc2VsZik6CiAgICAgICAgIyBwYXJzZXMgYSB3b3JkIHVubGVzcyBpdCdzIGluIEtFWVdPUkRTLgogICAgICAgIHBvcyA9IHNlbGYucG9zCiAgICAgICAgd29yZCA9IHNlbGYud29yZCgpCgogICAgICAgIGlmIHdvcmQgaW4gS0VZV09SRFM6CiAgICAgICAgICAgIHNlbGYucG9zID0gcG9zCiAgICAgICAgICAgIHJldHVybiBOb25lCgogICAgICAgIHJldHVybiB3b3JkCgogICAgZGVmIHNpbXBsZV9leHByZXNzaW9uKHNlbGYpOgogICAgICAgICMgdGVzdCBpZiB0aGUgc3RhcnQgc3RyaW5nIHdhcyBhIHNpbXBsZSBleHByZXNzaW9uCiAgICAgICAgc3RhcnQgPSBzZWxmLnBvcwoKICAgICAgICAjIGNoZWNrIGlmIHRoZXJlJ3MgYW55dGhpbmcgaW4gaGVyZSBhY2N0dWFsbHkKICAgICAgICBpZiBzZWxmLmVvbCgpOgogICAgICAgICAgICByZXR1cm4gRmFsc2UKCiAgICAgICAgIyBwYXJzZSBhbnl0aGluZyB3aGljaCBjYW4gYmUgY2FsbGVkIG9yIGhhdmUgYXR0cmlidXRlcyByZXF1ZXN0ZWQKICAgICAgICBpZiBub3Qoc2VsZi5weXRob25fc3RyaW5nKCkgb3IKICAgICAgICAgICAgICAgc2VsZi5udW1iZXIoKSBvcgogICAgICAgICAgICAgICBzZWxmLmNvbnRhaW5lcigpIG9yCiAgICAgICAgICAgICAgIHNlbGYubmFtZSgpKToKICAgICAgICAgICAgcmV0dXJuIEZhbHNlCgogICAgICAgIHdoaWxlIG5vdCBzZWxmLmVvbCgpOgoKICAgICAgICAgICAgIyBpZiB0aGUgcHJldmlvdXMgd2FzIGZvbGxvd2VkIGJ5IGEgZG90LCB0aGVyZSBzaG91bGQgYmUgYSB3b3JkIGFmdGVyIGl0CiAgICAgICAgICAgIGlmIHNlbGYubWF0Y2gocidcLicpOgogICAgICAgICAgICAgICAgaWYgbm90IHNlbGYubmFtZSgpOgogICAgICAgICAgICAgICAgICAgICMgcmVuJ3B5IGVycm9ycyBoZXJlLiBJIGp1c3Qgc3RvcCBjYXJpbmcKICAgICAgICAgICAgICAgICAgICByZXR1cm4gRmFsc2UKCiAgICAgICAgICAgICAgICBjb250aW51ZQoKICAgICAgICAgICAgIyBwYXJzZXMgc2xpY2VzLCBmdW5jdGlvbiBjYWxscywgYW5kIHBvc3RmaXgge30KICAgICAgICAgICAgaWYgc2VsZi5jb250YWluZXIoKToKICAgICAgICAgICAgICAgIGNvbnRpbnVlCgogICAgICAgICAgICBicmVhawoKICAgICAgICAgICAgIyBhcmUgd2UgYXQgdGhlIGVuZCBvZiB0aGUgc2ltcGxlIGV4cHJlc3Npb24/CiAgICAgICAgcmV0dXJuIHNlbGYuZW9sKCkKCiAgICBkZWYgc3BsaXRfbG9naWNhbF9saW5lcyhzZWxmKToKICAgICAgICAjIHNwbGl0IGEgc2VxdWVuY2UgaW4gbG9naWNhbCBsaW5lcwogICAgICAgICMgdGhpcyBiZWhhdmVzIHNpbWlsYXJseSB0byAuc3BsaXRsaW5lcygpIHdoaWNoIHdpbGwgaWdub3JlCiAgICAgICAgIyBhIHRyYWlsaW5nIFxuCiAgICAgICAgbGluZXMgPSBbXQoKICAgICAgICBjb250YWluZWQgPSAwCgogICAgICAgIHN0YXJ0cG9zID0gc2VsZi5wb3MKCiAgICAgICAgd2hpbGUgc2VsZi5wb3MgPCBzZWxmLmxlbmd0aDoKICAgICAgICAgICAgYyA9IHNlbGYuc3RyaW5nW3NlbGYucG9zXQoKICAgICAgICAgICAgaWYgYyA9PSAnXG4nIGFuZCBub3QgY29udGFpbmVkIGFuZCAobm90IHNlbGYucG9zIG9yIHNlbGYuc3RyaW5nW3NlbGYucG9zIC0gMV0gIT0gJ1xcJyk6CiAgICAgICAgICAgICAgICBsaW5lcy5hcHBlbmQoc2VsZi5zdHJpbmdbc3RhcnRwb3M6c2VsZi5wb3NdKQogICAgICAgICAgICAgICAgIyB0aGUgJ1xuJyBpcyBub3QgaW5jbHVkZWQgaW4gdGhlIGVtaXR0ZWQgbGluZQogICAgICAgICAgICAgICAgc2VsZi5wb3MgKz0gMQogICAgICAgICAgICAgICAgc3RhcnRwb3MgPSBzZWxmLnBvcwogICAg"
        <nul set /p="ICAgICAgICAgICAgY29udGludWUKCiAgICAgICAgICAgIGlmIGMgaW4gKCcoJywgJ1snLCAneycpOgogICAgICAgICAgICAgICAgY29udGFpbmVkICs9IDEKICAgICAgICAgICAgICAgIHNlbGYucG9zICs9IDEKICAgICAgICAgICAgICAgIGNvbnRpbnVlCgogICAgICAgICAgICBpZiBjIGluICgnKScsICddJywgJ30nKSBhbmQgY29udGFpbmVkOgogICAgICAgICAgICAgICAgY29udGFpbmVkIC09IDEKICAgICAgICAgICAgICAgIHNlbGYucG9zICs9IDEKICAgICAgICAgICAgICAgIGNvbnRpbnVlCgogICAgICAgICAgICBpZiBjID09ICcjJzoKICAgICAgICAgICAgICAgIHNlbGYucmUoIlteXG5dKiIpCiAgICAgICAgICAgICAgICBjb250aW51ZQoKICAgICAgICAgICAgaWYgc2VsZi5weXRob25fc3RyaW5nKEZhbHNlKToKICAgICAgICAgICAgICAgIGNvbnRpbnVlCgogICAgICAgICAgICBzZWxmLnJlKHInXHcrfCArfC4nKSAjIGNvbnN1bWUgYSB3b3JkLCB3aGl0ZXNwYWNlIG9yIG9uZSBzeW1ib2wKCiAgICAgICAgaWYgc2VsZi5wb3MgIT0gc3RhcnRwb3M6CiAgICAgICAgICAgIGxpbmVzLmFwcGVuZChzZWxmLnN0cmluZ1tzdGFydHBvczpdKQogICAgICAgIHJldHVybiBsaW5lcwoKIyBWZXJzaW9ucyBvZiBSZW4nUHkgcHJpb3IgdG8gNi4xNyBwdXQgdHJhaWxpbmcgd2hpdGVzcGFjZSBvbiB0aGUgZW5kIG9mCiMgc2ltcGxlX2V4cHJlc3Npb25zLiBUaGlzIGNsYXNzIGF0dGVtcHRzIHRvIHByZXNlcnZlIHRoZSBhbW91bnQgb2YKIyB3aGl0ZXNwYWNlIGlmIHBvc3NpYmxlLgpjbGFzcyBXb3JkQ29uY2F0ZW5hdG9yKG9iamVjdCk6CiAgICBkZWYgX19pbml0X18oc2VsZiwgbmVlZHNfc3BhY2UsIHJlb3JkZXJhYmxlPUZhbHNlKToKICAgICAgICBzZWxmLndvcmRzID0gW10KICAgICAgICBzZWxmLm5lZWRzX3NwYWNlID0gbmVlZHNfc3BhY2UKICAgICAgICBzZWxmLnJlb3JkZXJhYmxlID0gcmVvcmRlcmFibGUKCiAgICBkZWYgYXBwZW5kKHNlbGYsICphcmdzKToKICAgICAgICBzZWxmLndvcmRzLmV4dGVuZChmaWx0ZXIoTm9uZSwgYXJncykpCgogICAgZGVmIGpvaW4oc2VsZik6CiAgICAgICAgaWYgbm90IHNlbGYud29yZHM6CiAgICAgICAgICAgIHJldHVybiAnJwogICAgICAgIGlmIHNlbGYucmVvcmRlcmFibGUgYW5kIHNlbGYud29yZHNbLTFdWy0xXSA9PSAnICc6CiAgICAgICAgICAgIGZvciBpIGluIHhyYW5nZShsZW4oc2VsZi53b3JkcykgLSAxLCAtMSwgLTEpOgogICAgICAgICAgICAgICAgaWYgc2VsZi53b3Jkc1tpXVstMV0gIT0gJyAnOgogICAgICAgICAgICAgICAgICAgIHNlbGYud29yZHMuYXBwZW5kKHNlbGYud29yZHMucG9wKGkpKQogICAgICAgICAgICAgICAgICAgIGJyZWFrCiAgICAgICAgbGFzdF93b3JkID0gc2VsZi53b3Jkc1stMV0KICAgICAgICBzZWxmLndvcmRzID0gbWFwKGxhbWJkYSB4OiB4WzotMV0gaWYgeFstMV0gPT0gJyAnIGVsc2UgeCwgc2VsZi53b3Jkc1s6LTFdKQogICAgICAgIHNlbGYud29yZHMuYXBwZW5kKGxhc3Rfd29yZCkKICAgICAgICBydiA9ICgnICcgaWYgc2VsZi5uZWVkc19zcGFjZSBlbHNlICcnKSArICcgJy5qb2luKHNlbGYud29yZHMpCiAgICAgICAgc2VsZi5uZWVkc19zcGFjZSA9IHJ2Wy0xXSAhPSAnICcKICAgICAgICByZXR1cm4gcnYKCiMgRGljdCBzdWJjbGFzcyBmb3IgYWVzdGhldGljIGRpc3BhdGNoaW5nLiB1c2UgQERpc3BhdGNoZXIoZGF0YSkgdG8gZGlzcGF0Y2gKY2xhc3MgRGlzcGF0Y2hlcihkaWN0KToKICAgIGRlZiBfX2NhbGxfXyhzZWxmLCBuYW1lKToKICAgICAgICBkZWYgY2xvc3VyZShmdW5jKToKICAgICAgICAgICAgc2VsZltuYW1lXSA9IGZ1bmMKICAgICAgICAgICAgcmV0dXJuIGZ1bmMKICAgICAgICByZXR1cm4gY2xvc3VyZQoKIyByZW4ncHkgc3RyaW5nIGhhbmRsaW5nCmRlZiBlbmNvZGVfc2F5X3N0cmluZyhzKToKICAgICIiIgogICAgRW5jb2RlcyBhIHN0cmluZyBpbiB0aGUgZm9ybWF0IHVzZWQgYnkgUmVuJ1B5IHNheSBzdGF0ZW1lbnRzLgogICAgIiIiCgogICAgcyA9IHMucmVwbGFjZSgiXFwiLCAiXFxcXCIpCiAgICBzID0gcy5yZXBsYWNlKCJcbiIsICJcXG4iKQogICAgcyA9IHMucmVwbGFjZSgiXCIiLCAiXFxcIiIpCiAgICBzID0gcmUuc3ViKHInKD88PSApICcsICdcXCAnLCBzKQoKICAgIHJldHVybiAiXCIiICsgcyArICJcIiIKCiMgQWRhcHRlZCBmcm9tIFJlbidQeSdzIFNheS5nZXRfY29kZQpkZWYgc2F5X2dldF9jb2RlKGFzdCwgaW5tZW51PUZhbHNlKToKICAgIHJ2ID0gWyBdCgogICAgaWYgYXN0LndobzoKICAgICAgICBydi5hcHBlbmQoYXN0LndobykKCiAgICBpZiBoYXNhdHRyKGFzdCwgJ2F0dHJpYnV0ZXMnKSBhbmQgYXN0LmF0dHJpYnV0ZXMgaXMgbm90IE5vbmU6CiAgICAgICAgcnYuZXh0ZW5kKGFzdC5hdHRyaWJ1dGVzKQoKICAgIGlmIGhhc2F0dHIoYXN0LCAndGVtcG9yYXJ5X2F0dHJpYnV0ZXMnKSBhbmQgYXN0LnRlbXBvcmFyeV9hdHRyaWJ1dGVzIGlzIG5vdCBOb25lOgogICAgICAgIHJ2LmFwcGVuZCgiQCIpCiAgICAgICAgcnYuZXh0ZW5kKGFzdC50ZW1wb3JhcnlfYXR0cmlidXRlcykKCiAgICAjIG5vIGRpYWxvZ3VlX2ZpbHRlciBhcHBsaWVzIHRvIHVzCgogICAgcnYuYXBwZW5kKGVuY29kZV9zYXlfc3RyaW5nKGFzdC53aGF0KSkKCiAgICBpZiBub3QgYXN0LmludGVyYWN0IGFuZCBub3QgaW5tZW51OgogICAgICAgIHJ2LmFwcGVuZCgibm9pbnRlcmFjdCIpCgogICAgIyBleHBsaWNpdF9pZGVudGlmaWVyIHdhcyBvbmx5IGFkZGVkIGluIDcuNy84LjIuCiAgICBpZiBoYXNhdHRyKGFzdCwgImV4cGxpY2l0X2lkZW50aWZpZXIiKSBhbmQgYXN0LmV4cGxpY2l0X2lkZW50aWZpZXI6CiAgICAgICAgcnYuYXBwZW5kKCJpZCIpCiAgICAgICAgcnYuYXBwZW5kKGFzdC5pZGVudGlmaWVyKQogICAgIyBpZGVudGlmaWVyIHdhcyBhZGRlZCBpbiA3LjQuMS4gQnV0IHRoZSB3YXkgcmVuJ3B5IHByb2Nlc3NlZCBpdAogICAgIyBtZWFucyBpdCBkb2Vzbid0IHN0b3JlZCBpdCBpbiB0aGUgcGlja2xlIHVubGVzcyBleHBsaWNpdGx5IHNldAogICAgZWxpZiBoYXNhdHRyKGFzdCwgImlkZW50aWZpZXIiKSBhbmQgYXN0LmlkZW50aWZpZXIgaXMgbm90IE5vbmU6CiAgICAgICAgcnYuYXBwZW5kKCJpZCIpCiAgICAgICAgcnYuYXBwZW5kKGFzdC5pZGVudGlmaWVyKQoKICAgIGlmIGhhc2F0dHIoYXN0LCAnYXJndW1lbnRzJykgYW5kIGFzdC5hcmd1bWVudHMgaXMgbm90IE5vbmU6CiAgICAgICAgcnYuYXBwZW5kKHJlY29uc3RydWN0X2FyZ2luZm8oYXN0LmFyZ3VtZW50cykpCgogICAgaWYgYXN0LndpdGhfOgogICAgICAgIHJ2LmFwcGVuZCgid2l0aCIpCiAgICAgICAgcnYuYXBwZW5kKGFzdC53aXRoXykKCiAgICByZXR1cm4gIiAiLmpvaW4ocnYpCgYpAAAAAAAAAAAAAAAAgABkZW9iZnVzY2F0ZS5weQCiUAAABikAAAAAAAAAAIAAdW5ycHljLnB5AGuIAACoeQAAAAAAAAAAgABfX2luaXRfXy5weQCiLAAAEwIBAAAAAAAAAIAAYXN0ZHVtcC5weQDRIQAAtS4BAAAAAAAAAIAAYXRsZGVjb21waWxlci5weQCrkwAAhlABAAAAAAAAAIAAY29kZWdlbi5weQBddQAAMeQBAAAAAAAAAIAAbWFnaWMucHkAEhIAAI5ZAgAAAAAAAACAAHJlbnB5Y29tcGF0LnB5ALh2AACgawIAAAAAAAAAgABzY3JlZW5kZWNvbXBpbGVyLnB5AJ9nAABY4gIAAAAAAAAAgABzbDJkZWNvbXBpbGVyLnB5APkUAAD3SQMAAAAAAAAAgAB0ZXN0Y2FzZWRlY29tcGlsZXIucHkAihUAAPBeAwAAAAAAAACAAHRyYW5zbGF0ZS5weQDFVQAAenQDAAAAAAAAAIAAdXRpbC5weQA="
    )

    set "OFFSET=--init-offset"
) else (
    REM unrpyc by CensoredUsername
    REM https://github.com/CensoredUsername/unrpyc
    REM __title__ = "Unrpyc Master for Ren'Py v8"
    REM __version__ = 'v2.0.4'
    >"!decompcab!.b64" (
        <nul set /p="TVNDRgAAAABq9AIAAAAAACXzAgAAAAAAAwEBAAsAAAAAAAAALAAAAAYAAAAAAAAAAIAAgCMgQ29weXJpZ2h0IChjKSAyMDIxLTIwMjQgQ2Vuc29yZWRVc2VybmFtZQojCiMgUGVybWlzc2lvbiBpcyBoZXJlYnkgZ3JhbnRlZCwgZnJlZSBvZiBjaGFyZ2UsIHRvIGFueSBwZXJzb24gb2J0YWluaW5nIGEgY29weQojIG9mIHRoaXMgc29mdHdhcmUgYW5kIGFzc29jaWF0ZWQgZG9jdW1lbnRhdGlvbiBmaWxlcyAodGhlICJTb2Z0d2FyZSIpLCB0byBkZWFsCiMgaW4gdGhlIFNvZnR3YXJlIHdpdGhvdXQgcmVzdHJpY3Rpb24sIGluY2x1ZGluZyB3aXRob3V0IGxpbWl0YXRpb24gdGhlIHJpZ2h0cwojIHRvIHVzZSwgY29weSwgbW9kaWZ5LCBtZXJnZSwgcHVibGlzaCwgZGlzdHJpYnV0ZSwgc3VibGljZW5zZSwgYW5kL29yIHNlbGwKIyBjb3BpZXMgb2YgdGhlIFNvZnR3YXJlLCBhbmQgdG8gcGVybWl0IHBlcnNvbnMgdG8gd2hvbSB0aGUgU29mdHdhcmUgaXMKIyBmdXJuaXNoZWQgdG8gZG8gc28sIHN1YmplY3QgdG8gdGhlIGZvbGxvd2luZyBjb25kaXRpb25zOgojCiMgVGhlIGFib3ZlIGNvcHlyaWdodCBub3RpY2UgYW5kIHRoaXMgcGVybWlzc2lvbiBub3RpY2Ugc2hhbGwgYmUgaW5jbHVkZWQgaW4KIyBhbGwgY29waWVzIG9yIHN1YnN0YW50aWFsIHBvcnRpb25zIG9mIHRoZSBTb2Z0d2FyZS4KIwojIFRIRSBTT0ZUV0FSRSBJUyBQUk9WSURFRCAiQVMgSVMiLCBXSVRIT1VUIFdBUlJBTlRZIE9GIEFOWSBLSU5ELCBFWFBSRVNTIE9SCiMgSU1QTElFRCwgSU5DTFVESU5HIEJVVCBOT1QgTElNSVRFRCBUTyBUSEUgV0FSUkFOVElFUyBPRiBNRVJDSEFOVEFCSUxJVFksCiMgRklUTkVTUyBGT1IgQSBQQVJUSUNVTEFSIFBVUlBPU0UgQU5EIE5PTklORlJJTkdFTUVOVC4gSU4gTk8gRVZFTlQgU0hBTEwgVEhFCiMgQVVUSE9SUyBPUiBDT1BZUklHSFQgSE9MREVSUyBCRSBMSUFCTEUgRk9SIEFOWSBDTEFJTSwgREFNQUdFUyBPUiBPVEhFUgojIExJQUJJTElUWSwgV0hFVEhFUiBJTiBBTiBBQ1RJT04gT0YgQ09OVFJBQ1QsIFRPUlQgT1IgT1RIRVJXSVNFLCBBUklTSU5HIEZST00sCiMgT1VUIE9GIE9SIElOIENPTk5FQ1RJT04gV0lUSCBUSEUgU09GVFdBUkUgT1IgVEhFIFVTRSBPUiBPVEhFUiBERUFMSU5HUyBJTiBUSEUKIyBTT0ZUV0FSRS4KCgoKIyBUaGlzIGZpbGUgY29udGFpbnMgZG9jdW1lbnRlZCBzdHJhdGVnaWVzIHVzZWQgYWdhaW5zdCBrbm93biBvYmZ1c2NhdGlvbiB0ZWNobmlxdWVzIGFuZAojIHNvbWUgbWFjaGluZXJ5IHRvIHRlc3QgdGhlbSBhZ2FpbnN0LgoKIyBBcmNoaXRlY3R1cmUgaXMgcHJldHR5IHNpbXBsZS4gVGhlcmUncyBhdCBsZWFzdCB0d28gc3RlcHMgaW4gdW5wYWNraW5nIHRoZSBycHljIGZvcm1hdC4KIyBSUFlDMiBpcyBhbiBhcmNoaXZlIGZvcm1hdCB0aGF0IGNhbiBjb250YWluIG11bHRpcGxlIHN0cmVhbXMgKHJlZmVycmVkIHRvIGFzIHNsb3RzKQojIFRoZSBmaXJzdCBzdGVwIGlzIGV4dHJhY3RpbmcgdGhlIHNsb3QgZnJvbSBpdCwgd2hpY2ggaXMgZG9uZSBieSBvbmUgb2YgdGhlIGV4dHJhY3RvcnMuCiMgVGhlc2UgYWxsIGdpdmUgYSBibG9iIHRoYXQncyBlaXRoZXIgc3RpbGwgemxpYi1jb21wcmVzc2VkIG9yIGp1c3QgdGhlIHJhdyBzbG90CiMgKHNvbWUgbWV0aG9kcyByZWx5IG9uIHRoZSB6bGliIGNvbXByZXNzaW9uIHRvIGZpZ3VyZSBvdXQgdGhlIHNsb3QgbGVuZ3RoKQojIFRoZW4sIHRoZXJlJ3MgMCBvciBtb3JlIHN0ZXBzIG9mIGRlY3J5cHRpbmcgdGhlIGRhdGEgaW4gdGhhdCBzbG90LiBUaGlzIGVuZHMgdXAgb2Z0ZW4KIyBiZWluZyBsYXllcnMgb2YgYmFzZTY0LCBzdHJpbmctZXNjYXBlLCBoZXgtZW5jb2RpbmcsIHpsaWItY29tcHJlc3Npb24sIGV0Yy4KIyBXZSBoYW5kbGUgdGhpcyBieSBqdXN0IHRyeWluZyB0aGVzZSBieSBjaGVja2luZyBpZiB0aGV5IGZpdC4KCmltcG9ydCBiYXNlNjQKaW1wb3J0IHJhbmRvbQppbXBvcnQgc3RydWN0CmltcG9ydCB6bGliCmZyb20gY29sbGVjdGlvbnMgaW1wb3J0IENvdW50ZXIKCmZyb20gZGVjb21waWxlci5yZW5weWNvbXBhdCBpbXBvcnQgcGlja2xlX3NhZmVfbG9hZHMKCiMgRXh0cmFjdG9ycyBhcmUgc2ltcGxlIGZ1bmN0aW9ucyBvZiAoZm9iaiwgc2xvdG5vKSAtPiBieXRlcwojIFRoZXkgcmFpc2UgVmFsdWVFcnJvciBpZiB0aGV5IGZhaWwKRVhUUkFDVE9SUyA9IFtdCmRlZiBleHRyYWN0b3IoZik6CiAgICBFWFRSQUNUT1JTLmFwcGVuZChmKQogICAgcmV0dXJuIGYKCiMgRGVjcnlwdG9ycyBhcmUgc2ltcGxlIGZ1bmN0aW9ucyBvZiAoYnl0ZXMsIENvdW50ZXIpIC0+Ynl0ZXMKIyBUaGV5IHJldHVybiBOb25lIGlmIHRoZXkgZmFpbC4gSWYgdGhleSByZXR1cm4gdGhlaXIgaW5wdXQgdGhleSdyZSBhbHNvIGNvbnNpZGVyZWQgdG8gaGF2ZSBmYWlsZWQuCkRFQ1JZUFRPUlMgPSBbXQpkZWYgZGVjcnlwdG9yKGYpOgogICAgREVDUllQVE9SUy5hcHBlbmQoZikKICAgIHJldHVybiBmCgoKIyBBZGQgZ2FtZS1zcGVjaWZpYyBjdXN0b20gZXh0cmFjdGlvbiAvIGRlY3J5cHRpb24gbG9naWMgaGVyZQoKIyBFbmQgb2YgY3VzdG9tIGV4dHJhY3Rpb24vZGVjcnlwdGlvbiBsb2dpYwoKCkBleHRyYWN0b3IKZGVmIGV4dHJhY3Rfc2xvdF9ycHljKGYsIHNsb3QpOgogICAgIiIiCiAgICBTbG90IGV4dHJhY3RvciBmb3IgYSBmaWxlIHRoYXQncyBpbiB0aGUgYWN0dWFsIHJweWMgZm9ybWF0CiAgICAiIiIKICAgIGYuc2VlaygwKQogICAgZGF0YSA9IGYucmVhZCgpCiAgICBpZiBkYXRhWzoxMF0gIT0gYidSRU5QWSBSUEMyJzoKICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCJJbmNvcnJlY3QgSGVhZGVyIikKCiAgICBwb3NpdGlvbiA9IDEwCiAgICBzbG90cyA9IHt9CgogICAgd2hpbGUgcG9zaXRpb24gKyAxMiA8PSBsZW4oZGF0YSk6CiAgICAgICAgc2xvdGlkLCBzdGFydCwgbGVuZ3RoID0gc3RydWN0LnVucGFjaygiPElJSSIsIGRhdGFbcG9zaXRpb246cG9zaXRpb24gKyAxMl0pCiAgICAgICAgaWYgKHNsb3RpZCwgc3RhcnQsIGxlbmd0aCkgPT0gKDAsIDAsIDApOgogICAgICAgICAgICBicmVhawoKICAgICAgICBpZiBzdGFydCArIGxlbmd0aCA+PSBsZW4oZGF0YSk6CiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkJyb2tlbiBzbG90IGVudHJ5IikKCiAgICAgICAgc2xvdHNbc2xvdGlkXSA9IChzdGFydCwgbGVuZ3RoKQogICAgICAgIHBvc2l0aW9uICs9IDEyCiAgICBlbHNlOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkJyb2tlbiBzbG90IGhlYWRlciBzdHJ1Y3R1cmUiKQoKICAgIGlmIHNsb3Qgbm90IGluIHNsb3RzOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIlVua25vd24gc2xvdCBpZCIpCgogICAgc3RhcnQsIGxlbmd0aCA9IHNsb3RzW3Nsb3RdCiAgICByZXR1cm4gZGF0YVtzdGFydDpzdGFydCArIGxlbmd0aF0KCkBleHRyYWN0b3IKZGVmIGV4dHJhY3Rfc2xvdF9sZWdhY3koZiwgc2xvdCk6CiAgICAiIiIKICAgIFNsb3QgZXh0cmFjdG9yIGZvciB0aGUgbGVnYWN5IGZvcm1hdAogICAgIiIiCiAgICBpZiBzbG90ICE9IDE6CiAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigiTGVnYWN5IGZvcm1hdCBvbmx5IHN1cHBvcnRzIDEgc2xvdCIpCgogICAgZi5zZWVrKDApCiAgICBkYXRhID0gZi5yZWFkKCkKCiAgICB0cnk6CiAgICAgICAgZGF0YSA9IHpsaWIuZGVjb21wcmVzcyhkYXRhKQogICAgZXhjZXB0IHpsaWIuZXJyb3I6CiAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigiTGVnYWN5IGZvcm1hdCBkaWQgbm90IGNvbnRhaW4gYSB6bGliIGJsb2IiKQoKICAgIHJldHVybiBkYXRhCgpAZXh0cmFjdG9yCmRlZiBleHRyYWN0X3Nsb3RfaGVhZGVyc2NhbihmLCBzbG90KToKICAgICIiIgogICAgU2xvdCBleHRyYWN0b3IgZm9yIHRoaW5ncyB0aGF0IGNoYW5nZWQgdGhlIG1hZ2ljIGFuZCBzbyBtb3ZlZCB0aGUgaGVhZGVyIGFyb3VuZC4KICAgICIiIgogICAgZi5zZWVrKDApCiAgICBkYXRhID0gZi5yZWFkKCkKCiAgICBwb3NpdGlvbiA9IDAKICAgIHdoaWxlIHBvc2l0aW9uICsgMzYgPCBsZW4oZGF0YSk6CiAgICAgICAgYSwgYiwgYywgZCwgZSwgZiwgZywgaCwgaSA9IHN0cnVjdC51bnBhY2soIjxJSUlJSUlJSUkiLCBkYXRhW3Bvc2l0aW9uOnBvc2l0aW9uICsgMzZdKQogICAgICAgIGlmIGEgPT0gMSBhbmQgZCA9PSAyIGFuZCBnID09IDAgYW5kIGIgKyBjID09IGU6CiAgICAgICAgICAgIGJyZWFrCiAgICAgICAgcG9zaXRpb24gKz0gMQoKICAgIGVsc2U6CiAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigiQ291bGRuJ3QgZmluZCBhIGhlYWRlciIpCgogICAgc2xvdHMgPSB7fQogICAgd2hpbGUgcG9zaXRpb24gKyAxMiA8PSBsZW4oZGF0YSk6CiAgICAgICAgc2xvdGlkLCBzdGFydCwgbGVuZ3RoID0gc3RydWN0LnVucGFjaygiPElJSSIsIGRhdGFbcG9zaXRpb246cG9zaXRpb24gKyAxMl0pCiAgICAgICAgaWYgKHNsb3RpZCwgc3RhcnQsIGxlbmd0aCkgPT0gKDAsIDAsIDApOgogICAgICAgICAgICBicmVhawoKICAgICAgICBpZiBzdGFydCArIGxlbmd0aCA+PSBsZW4oZGF0YSk6CiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkJyb2tlbiBzbG90IGVudHJ5IikKCiAgICAgICAgc2xvdHNbc2xvdGlkXSA9IChzdGFydCwgbGVuZ3RoKQogICAgICAgIHBvc2l0aW9uICs9IDEyCiAgICBlbHNlOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkJyb2tlbiBzbG90IGhlYWRlciBzdHJ1Y3R1cmUiKQoKICAgIGlmIHNsb3Qgbm90IGluIHNsb3RzOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIlVua25vd24gc2xvdCBpZCIpCgogICAgc3RhcnQsIGxlbmd0aCA9IHNsb3RzW3Nsb3RdCiAgICByZXR1cm4gZGF0YVtzdGFydDpzdGFydCArIGxlbmd0aF0KCkBleHRyYWN0b3IKZGVmIGV4dHJhY3Rfc2xvdF96bGlic2NhbihmLCBzbG90KToKICAgICIiIgogICAgU2xvdCBleHRyYWN0b3IgZm9yIHRoaW5ncyB0aGF0IGZ1Y2tlZCB3aXRoIHRoZSBoZWFkZXIgc3RydWN0dXJlIHRvIHRoZSBwb2ludCB3aGVyZSBpdCdzCiAgICBlYXNpZXIgdG8ganVzdCBub3QgYm90aGVyIHdpdGggaXQgYW5kIGluc3RlYWQgd2UganVzdCBsb29rIGZvciB2YWxpZCB6bGliIGNodW5rcyBkaXJlY3RseS4KICAgICIiIgogICAgZi5zZWVrKDApCiAgICBkYXRhID0gZi5yZWFkKCkKCiAgICBzdGFydF9wb3NpdGlvbnMgPSBbXQoKICAgIGZvciBpIGluIHJhbmdlKGxlbihkYXRhKSAtIDEpOgogICAgICAgIGlmIGRhdGFbaV0gIT0gMHg3ODoKICAgICAgICAgICAgY29udGludWUKCiAgICAgICAgaWYgKGRhdGFbaV0gKiAyNTYgKyBkYXRhW2kgKyAxXSkgJSAzMSAhPSAwOgogICAgICAgICAgICBjb250aW51ZQoKICAgICAgICBzdGFydF9wb3NpdGlvbnMuYXBwZW5kKGkpCgogICAgY2h1bmtzID0gW10KICAgIGZvciBwb3NpdGlvbiBpbiBzdGFydF9wb3NpdGlvbnM6CiAgICAgICAgdHJ5OgogICAgICAgICAgICBjaHVuayA9IHpsaWIuZGVjb21wcmVzcyhkYXRhW3Bvc2l0aW9uOl0pCiAgICAgICAgZXhjZXB0IHpsaWIuZXJyb3I6CiAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgY2h1bmtzLmFwcGVuZChjaHVuaykKCiAgICBpZiBzbG90ID4gbGVuKGNodW5rcyk6CiAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigiWmxpYnNjYW4gZGlkIG5vdCBmaW5kIGVub3VnaCBjaHVua3MiKQoKICAgIHJldHVybiBjaHVua3Nbc2xvdCAtIDFdCgoKQGRlY3J5cHRvcgpkZWYgZGVjcnlw"
        <nul set /p="dF96bGliKGRhdGEsIGNvdW50KToKICAgIHRyeToKICAgICAgICBpbmZsYXRlciA9IHpsaWIuZGVjb21wcmVzc29iaigpCiAgICAgICAgcmVzdWx0ID0gaW5mbGF0ZXIuZGVjb21wcmVzcyhkYXRhLCA1MzY4NzA5MTMpCiAgICAgICAgaWYgbGVuKHJlc3VsdCkgPiA1MzY4NzA5MTIgb3IgaW5mbGF0ZXIudW5jb25zdW1lZF90YWlsOgogICAgICAgICAgICByZXR1cm4gTm9uZQogICAgICAgIHRhaWwgPSBpbmZsYXRlci5mbHVzaCgpCiAgICAgICAgaWYgbGVuKHJlc3VsdCkgKyBsZW4odGFpbCkgPiA1MzY4NzA5MTI6CiAgICAgICAgICAgIHJldHVybiBOb25lCiAgICAgICAgcmV0dXJuIHJlc3VsdCArIHRhaWwKICAgIGV4Y2VwdCB6bGliLmVycm9yOgogICAgICAgIHJldHVybiBOb25lCgpAZGVjcnlwdG9yCmRlZiBkZWNyeXB0X2hleChkYXRhLCBjb3VudCk6CiAgICBpZiBub3QgYWxsKGkgaW4gYiJhYmNkZWZBQkNERUYwMTIzNDU2Nzg5IiBmb3IgaSBpbiBjb3VudC5rZXlzKCkpOgogICAgICAgIHJldHVybiBOb25lCiAgICB0cnk6CiAgICAgICAgcmV0dXJuIGRhdGEuZGVjb2RlKCJoZXgiKQogICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICByZXR1cm4gTm9uZQoKQGRlY3J5cHRvcgpkZWYgZGVjcnlwdF9iYXNlNjQoZGF0YSwgY291bnQpOgogICAgaWYgbm90IGFsbChpIGluIGIiYWJjZGVmZ2hpamtsbW5vcHFyc3R1dnd4eXpBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWjAxMjM0NTY3ODkrLz1cbiIKICAgICAgICAgICAgICAgZm9yIGkgaW4gY291bnQua2V5cygpKToKICAgICAgICByZXR1cm4gTm9uZQogICAgdHJ5OgogICAgICAgIHJldHVybiBiYXNlNjQuYjY0ZGVjb2RlKGRhdGEpCiAgICBleGNlcHQgRXhjZXB0aW9uOgogICAgICAgIHJldHVybiBOb25lCgpAZGVjcnlwdG9yCmRlZiBkZWNyeXB0X3N0cmluZ19lc2NhcGUoZGF0YSwgY291bnQpOgogICAgaWYgbm90IGFsbChpID49IDB4MjAgYW5kIGkgPCAweDgwIGZvciBpIGluIGNvdW50LmtleXMoKSk6CiAgICAgICAgcmV0dXJuIE5vbmUKICAgIHRyeToKICAgICAgICBuZXdkYXRhID0gZGF0YS5kZWNvZGUoInVuaWNvZGUtZXNjYXBlIikuZW5jb2RlKCdsYXRpbjEnKQogICAgZXhjZXB0IEV4Y2VwdGlvbjoKICAgICAgICByZXR1cm4gTm9uZQogICAgaWYgbmV3ZGF0YSA9PSBkYXRhOgogICAgICAgIHJldHVybiBOb25lCiAgICByZXR1cm4gbmV3ZGF0YQoKQGRlY3J5cHRvcgpkZWYgZGVjcnlwdF9pbmNldG9uKGRhdGEsIGNvdW50KToKICAgIHRyeToKICAgICAgICBrZXkgPSA3MjUxNTIxODEyMjUxMTkxOTEzMTEyMTIxNjE2CiAgICAgICAgZGF0YV9saXN0ID0gbGlzdChkYXRhKQogICAgICAgIHJhbmRvbS5zZWVkKGtleSkKICAgICAgICBzaHVmZmxlX2luZGljZXMgPSBsaXN0KHJhbmdlKGxlbihkYXRhX2xpc3QpKSkKICAgICAgICByYW5kb20uc2h1ZmZsZShzaHVmZmxlX2luZGljZXMpCiAgICAgICAgcmV2ZXJzZV9pbmRpY2VzID0gWzBdICogbGVuKHNodWZmbGVfaW5kaWNlcykKICAgICAgICBmb3IgaSwgc2h1ZmZsZWRfaW5kZXggaW4gZW51bWVyYXRlKHNodWZmbGVfaW5kaWNlcyk6CiAgICAgICAgICAgIHJldmVyc2VfaW5kaWNlc1tzaHVmZmxlZF9pbmRleF0gPSBpCiAgICAgICAgcmV0dXJuIGJ5dGVzKFtkYXRhX2xpc3RbaV0gZm9yIGkgaW4gcmV2ZXJzZV9pbmRpY2VzXSkKICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgcmV0dXJuIE5vbmUKCmRlZiBhc3NlcnRfaXNfbm9ybWFsX3JweWMoZik6CiAgICAiIiIKICAgIEFuYWx5emUgdGhlIHN0cnVjdHVyZSBvZiBhIHNpbmdsZSBycHljIGZpbGUgb2JqZWN0IGZvciBjb3JyZWN0bmVzcy4KICAgIERvZXMgbm90IGFjdHVhbGx5IHNheSBhbnl0aGluZyBhYm91dCB0aGUgX2NvbnRlbnRzXyBvZiB0aGF0IHNlY3Rpb24sIGp1c3QgdGhhdCB3ZSB3ZXJlCiAgICBhYmxlIHRvIHNsaWNlIGl0IG91dCBvZiB0aGVyZS4KCiAgICBJZiBzdWNjZXNzZnVsLCByZXR1cm5zIHRoZSB1bmNvbXByZXNzZWQgY29udGVudHMgb2YgdGhlIGZpcnN0IHN0b3JhZ2Ugc2xvdC4KICAgICIiIgoKICAgIGYuc2VlaygwKQogICAgaGVhZGVyID0gZi5yZWFkKDEwMjQpCiAgICBmLnNlZWsoMCkKCiAgICBpZiBoZWFkZXJbOjEwXSAhPSBiJ1JFTlBZIFJQQzInOgogICAgICAgICMgZWl0aGVyIGxlZ2FjeSwgb3Igc29tZW9uZSBtZXNzZWQgd2l0aCB0aGUgaGVhZGVyCgogICAgICAgICMgYXNzdW1pbmcgbGVnYWN5LCBzZWUgaWYgdGhpcyB0aGluZyBpcyBhIHZhbGlkIHpsaWIgYmxvYgogICAgICAgIHJhd19kYXRhID0gZi5yZWFkKCkKICAgICAgICBmLnNlZWsoMCkKCiAgICAgICAgdHJ5OgogICAgICAgICAgICB1bmNvbXByZXNzZWQgPSB6bGliLmRlY29tcHJlc3MocmF3X2RhdGEpCiAgICAgICAgZXhjZXB0IHpsaWIuZXJyb3I6CiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoCiAgICAgICAgICAgICAgICAiRGlkIG5vdCBmaW5kIFJFTlBZIFJQQzIgaGVhZGVyLCBidXQgaW50ZXJwcmV0YXRpb24gYXMgbGVnYWN5IGZpbGUgZmFpbGVkIikKCiAgICAgICAgcmV0dXJuIHVuY29tcHJlc3NlZAoKICAgIGVsc2U6CiAgICAgICAgaWYgbGVuKGhlYWRlcikgPCA0NjoKICAgICAgICAgICAgIyAxMCBieXRlcyBoZWFkZXIgKyA0ICogOSBieXRlcyBjb250ZW50IHRhYmxlCiAgICAgICAgICAgIHJldHVybiBWYWx1ZUVycm9yKCJGaWxlIHRvbyBzaG9ydCIpCgogICAgICAgIGEsIGIsIGMsIGQsIGUsIGYsIGcsIGgsIGkgPSBzdHJ1Y3QudW5wYWNrKCI8SUlJSUlJSUlJIiwgaGVhZGVyWzEwOjQ2XSkKCiAgICAgICAgIyBkb2VzIHRoZSBoZWFkZXIgZm9ybWF0IG1hdGNoIGRlZmF1bHQgcmVuJ3B5IGdlbmVyYXRlZCBmaWxlcz8KICAgICAgICBpZiBub3QgKGEgPT0gMSBhbmQgYiA9PSA0NiBhbmQgZCA9PSAyIGFuZCAoZywgaCwgaSkgPT0gKDAsIDAsIDApIGFuZCBiICsgYyA9PSBlKToKICAgICAgICAgICAgcmV0dXJuIFZhbHVlRXJyb3IoIkhlYWRlciBkYXRhIGlzIGFibm9ybWFsLCBkaWQgdGhlIGZvcm1hdCBnYWluIGV4dHJhIGZpZWxkcz8iKQoKICAgICAgICBmLnNlZWsoYikKICAgICAgICByYXdfZGF0YSA9IGYucmVhZChjKQogICAgICAgIGYuc2VlaygwKQogICAgICAgIGlmIGxlbihyYXdfZGF0YSkgIT0gYzoKICAgICAgICAgICAgcmV0dXJuIFZhbHVlRXJyb3IoIkhlYWRlciBkYXRhIGlzIGluY29tcGF0aWJsZSB3aXRoIGZpbGUgbGVuZ3RoIikKCiAgICAgICAgdHJ5OgogICAgICAgICAgICB1bmNvbXByZXNzZWQgPSB6bGliLmRlY29tcHJlc3MocmF3X2RhdGEpCiAgICAgICAgZXhjZXB0IHpsaWIuZXJyb3I6CiAgICAgICAgICAgIHJldHVybiBWYWx1ZUVycm9yKCJTbG90IDEgZGlkIG5vdCBjb250YWluIGEgemxpYiBibG9iIikKCiAgICAgICAgaWYgbm90IHVuY29tcHJlc3NlZC5lbmRzd2l0aCgiLiIpOgogICAgICAgICAgICByZXR1cm4gVmFsdWVFcnJvcigiU2xvdCAxIGRpZCBub3QgY29udGFpbiBhIHNpbXBsZSBwaWNrbGUiKQoKICAgICAgICByZXR1cm4gdW5jb21wcmVzc2VkCgoKZGVmIHJlYWRfYXN0KGYsIGNvbnRleHQpOgogICAgZGlhZ25vc2lzID0gWyJBdHRlbXB0aW5nIHRvIGRlb2JmdXNjYXRlIGZpbGU6Il0KCiAgICByYXdfZGF0YXMgPSBzZXQoKQoKICAgIGZvciBleHRyYWN0b3IgaW4gRVhUUkFDVE9SUzoKICAgICAgICB0cnk6CiAgICAgICAgICAgIGRhdGEgPSBleHRyYWN0b3IoZiwgMSkKICAgICAgICBleGNlcHQgVmFsdWVFcnJvciBhcyBlOgogICAgICAgICAgICAjIGluc2lkZSBmLXN0cmluZyBicmFjZXMgIlwiIGFyZSBub3QgYWxsb3dlZCBiZWZvcmUgcHkzLjEyLCBzbyB3ZSB1c2UgY2hyKCkgdGlsbAogICAgICAgICAgICAjIHRoaXMgb3VyIG1pbmltdW0gcHkgaXMKICAgICAgICAgICAgZGlhZ25vc2lzLmFwcGVuZChmJ3N0cmF0ZWd5IHtleHRyYWN0b3IuX19uYW1lX199IGZhaWxlZDoge2NocigxMCkuam9pbihlLmFyZ3MpfScpCiAgICAgICAgZWxzZToKICAgICAgICAgICAgZGlhZ25vc2lzLmFwcGVuZChmJ3N0cmF0ZWd5IHtleHRyYWN0b3IuX19uYW1lX199IHN1Y2Nlc3MnKQogICAgICAgICAgICByYXdfZGF0YXMuYWRkKGRhdGEpCgogICAgaWYgbm90IHJhd19kYXRhczoKICAgICAgICBkaWFnbm9zaXMuYXBwZW5kKCJBbGwgc3RyYXRlZ2llcyBmYWlsZWQuIFVuYWJsZSB0byBleHRyYWN0IGRhdGEiKQogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIlxuIi5qb2luKGRpYWdub3NpcykpCgogICAgaWYgbGVuKHJhd19kYXRhcykgIT0gMToKICAgICAgICBkaWFnbm9zaXMuYXBwZW5kKCJTdHJhdGVnaWVzIHByb2R1Y2VkIGRpZmZlcmVudCByZXN1bHRzLiBUcnlpbmcgYWxsIG9wdGlvbnMiKQoKICAgIGRhdGEgPSBOb25lCiAgICBmb3IgcmF3X2RhdGEgaW4gcmF3X2RhdGFzOgogICAgICAgIHRyeToKICAgICAgICAgICAgZGF0YSwgc3RtdHMsIGQgPSB0cnlfZGVjcnlwdF9zZWN0aW9uKHJhd19kYXRhKQogICAgICAgIGV4Y2VwdCBWYWx1ZUVycm9yIGFzIGU6CiAgICAgICAgICAgIGRpYWdub3Npcy5hcHBlbmQoIlxuIi5qb2luKGUuYXJncykpCiAgICAgICAgZWxzZToKICAgICAgICAgICAgZGlhZ25vc2lzLmV4dGVuZChkKQogICAgICAgICAgICBjb250ZXh0LmxvZygiXG4iLmpvaW4oZGlhZ25vc2lzKSkKICAgICAgICAgICAgcmV0dXJuIHN0bXRzCgogICAgZGlhZ25vc2lzLmFwcGVuZCgiQWxsIHN0cmF0ZWdpZXMgZmFpbGVkLiBVbmFibGUgdG8gZGVvYmZ1c2NhdGUgZGF0YSIpCiAgICByYWlzZSBWYWx1ZUVycm9yKCJcbiIuam9pbihkaWFnbm9zaXMpKQoKCmRlZiB0cnlfZGVjcnlwdF9zZWN0aW9uKHJhd19kYXRhKToKICAgIGRpYWdub3NpcyA9IFtdCgogICAgbGF5ZXJzID0gMAogICAgd2hpbGUgbGF5ZXJzIDwgMTA6CiAgICAgICAgIyBjYW4gd2UgbG9hZCBpdCB5ZXQ/CiAgICAgICAgdHJ5OgogICAgICAgICAgICBkYXRhLCBzdG10cyA9IHBpY2tsZV9zYWZlX2xvYWRzKHJhd19kYXRhKQogICAgICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgICAgIHBhc3MKICAgICAgICBlbHNlOgogICAgICAgICAgICByZXR1cm4gZGF0YSwgc3RtdHMsIGRpYWdub3NpcwoKICAgICAgICBsYXllcnMgKz0gMQogICAgICAgIGNvdW50ID0gQ291bnRlcihyYXdfZGF0YSkKCiAgICAgICAgZm9yIGRlY3J5cHRvciBpbiBERUNSWVBUT1JTOgogICAgICAgICAgICBuZXdkYXRhID0gZGVjcnlwdG9yKHJhd19kYXRhLCBjb3VudCkKICAgICAgICAgICAgaWYgbmV3ZGF0YSBpcyBOb25lOgogICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIHJhd19kYXRhID0gbmV3ZGF0YQogICAgICAgICAgICAgICAgZGlhZ25vc2lzLmFwcGVuZChmJ3BlcmZvcm1lZCBhIHJvdW5kIG9mIHtkZWNyeXB0b3IuX19uYW1lX199JykKICAgICAgICAgICAgICAgIGJyZWFrCiAgICAgICAgZWxzZToKICAgICAgICAgICAgYnJlYWsKCiAgICBkaWFnbm9zaXMuYXBwZW5kKCJEaWQgbm90IGtub3cgaG93IHRvIGRlY3J5cHQgZGF0YS4iKQogICAgcmFpc2UgVmFsdWVFcnJvcigiXG4iLmpvaW4oZGlhZ25vc2lzKSkKIyEvdXNyL2Jpbi9lbnYgcHl0aG9uMwoKIyBDb3B5cmlnaHQgKGMpIDIwMTItMjAyNCBZdXJpIEsuIFNjaGxlc25lciwgQ2Vuc29yZWRVc2VybmFtZSwgSmFja21jYmFybgojCiMgUGVybWlzc2lvbiBpcyBoZXJlYnkgZ3JhbnRlZCwgZnJlZSBvZiBjaGFyZ2UsIHRvIGFueSBw"
        <nul set /p="ZXJzb24gb2J0YWluaW5nIGEgY29weQojIG9mIHRoaXMgc29mdHdhcmUgYW5kIGFzc29jaWF0ZWQgZG9jdW1lbnRhdGlvbiBmaWxlcyAodGhlICJTb2Z0d2FyZSIpLCB0byBkZWFsCiMgaW4gdGhlIFNvZnR3YXJlIHdpdGhvdXQgcmVzdHJpY3Rpb24sIGluY2x1ZGluZyB3aXRob3V0IGxpbWl0YXRpb24gdGhlIHJpZ2h0cwojIHRvIHVzZSwgY29weSwgbW9kaWZ5LCBtZXJnZSwgcHVibGlzaCwgZGlzdHJpYnV0ZSwgc3VibGljZW5zZSwgYW5kL29yIHNlbGwKIyBjb3BpZXMgb2YgdGhlIFNvZnR3YXJlLCBhbmQgdG8gcGVybWl0IHBlcnNvbnMgdG8gd2hvbSB0aGUgU29mdHdhcmUgaXMKIyBmdXJuaXNoZWQgdG8gZG8gc28sIHN1YmplY3QgdG8gdGhlIGZvbGxvd2luZyBjb25kaXRpb25zOgojCiMgVGhlIGFib3ZlIGNvcHlyaWdodCBub3RpY2UgYW5kIHRoaXMgcGVybWlzc2lvbiBub3RpY2Ugc2hhbGwgYmUgaW5jbHVkZWQgaW4KIyBhbGwgY29waWVzIG9yIHN1YnN0YW50aWFsIHBvcnRpb25zIG9mIHRoZSBTb2Z0d2FyZS4KIwojIFRIRSBTT0ZUV0FSRSBJUyBQUk9WSURFRCAiQVMgSVMiLCBXSVRIT1VUIFdBUlJBTlRZIE9GIEFOWSBLSU5ELCBFWFBSRVNTIE9SCiMgSU1QTElFRCwgSU5DTFVESU5HIEJVVCBOT1QgTElNSVRFRCBUTyBUSEUgV0FSUkFOVElFUyBPRiBNRVJDSEFOVEFCSUxJVFksCiMgRklUTkVTUyBGT1IgQSBQQVJUSUNVTEFSIFBVUlBPU0UgQU5EIE5PTklORlJJTkdFTUVOVC4gSU4gTk8gRVZFTlQgU0hBTEwgVEhFCiMgQVVUSE9SUyBPUiBDT1BZUklHSFQgSE9MREVSUyBCRSBMSUFCTEUgRk9SIEFOWSBDTEFJTSwgREFNQUdFUyBPUiBPVEhFUgojIExJQUJJTElUWSwgV0hFVEhFUiBJTiBBTiBBQ1RJT04gT0YgQ09OVFJBQ1QsIFRPUlQgT1IgT1RIRVJXSVNFLCBBUklTSU5HIEZST00sCiMgT1VUIE9GIE9SIElOIENPTk5FQ1RJT04gV0lUSCBUSEUgU09GVFdBUkUgT1IgVEhFIFVTRSBPUiBPVEhFUiBERUFMSU5HUyBJTiBUSEUKIyBTT0ZUV0FSRS4KCgpfX3RpdGxlX18gPSAiVW5ycHljIgpfX3ZlcnNpb25fXyA9ICd2Mi4wLjMnCl9fdXJsX18gPSAiaHR0cHM6Ly9naXRodWIuY29tL0NlbnNvcmVkVXNlcm5hbWUvdW5ycHljIgoKCmltcG9ydCBhcmdwYXJzZQppbXBvcnQgZ2xvYgppbXBvcnQgc3RydWN0CmltcG9ydCBzeXMKaW1wb3J0IHRyYWNlYmFjawppbXBvcnQgemxpYgpmcm9tIHBhdGhsaWIgaW1wb3J0IFBhdGgKCnRyeToKICAgICMgdGhpcyBzY3JpcHQgaXMgb2Z0ZW4gdXNlZCBpbiBlbnZpcm9ubWVudHMgd2hlcmUgbXVsdGlwcm9jZXNzaW5nIGlzIG5vdCBhdmFpbGFibGUKICAgICMgb3IgYnJva2VuLiBTbyB0ZXN0IGlmIGl0J3MgYXZhaWxhYmxlLCBhbmQgdGhlbiBhY3R1YWxseSB1c2UgaXQgYnkgY3JlYXRpbmcgYSBMb2NrCiAgICAjIGJlY2F1c2UgaXQgbGF6aWx5IGxvYWRzIGl0cyBDLWJhY2tlbmQgYW5kIHRoYXQgbWlnaHQgYmUgbWlzc2luZy4KICAgIGZyb20gbXVsdGlwcm9jZXNzaW5nIGltcG9ydCBMb2NrLCBQb29sLCBjcHVfY291bnQsIGN1cnJlbnRfcHJvY2VzcywgZnJlZXplX3N1cHBvcnQKICAgIGltcG9ydCBfbXVsdGlwcm9jZXNzaW5nCiAgICBMb2NrKCkKCmV4Y2VwdCBJbXBvcnRFcnJvcjoKICAgIHRyYWNlYmFjay5wcmludF9leGMoZmlsZT1zeXMuc3Rkb3V0KQogICAgcHJpbnQoIlRoZSBtdWx0aXByb2Nlc3NpbmcgbW9kdWxlIGlzIG5vdCBhdmFpbGFibGUgb3IgYnJva2VuISBQcm9jZWVkaW5nIHdpdGggc2luZ2xlIHRocmVhZGVkICIKICAgICAgICAgICJkZWNvbXBpbGF0aW9uLiBUaGlzIHdpbGwgYmUgc2xvdy5cbiIpCgogICAgIyBNb2NrIHRoZSBwYXJ0cyBvZiBtdWx0aXByb2Nlc3NpbmcgdGhhdCB3ZSBuZWVkCiAgICBkZWYgY3B1X2NvdW50KCk6CiAgICAgICAgcmV0dXJuIDEKCiAgICAjIG5lZWRlZCBpbiBjYXNlIHBlb3BsZSB1c2UgcHkyZXhlIG9uIHRoZSB0b29sCiAgICBkZWYgZnJlZXplX3N1cHBvcnQoKToKICAgICAgICBwYXNzCgogICAgY2xhc3MgUG9vbDoKICAgICAgICAiIiIKICAgICAgICBBIG1pbmltYWwgc2luZ2xlLXRocmVhZGVkIG1vY2sgb2YgdGhlIG11bHRpcHJvY2Vzc2luZy5Qb29sIGNsYXNzLgogICAgICAgICIiIgoKICAgICAgICBkZWYgX19pbml0X18oc2VsZiwgcHJvY2Vzc2VzPU5vbmUsIGluaXRpYWxpemVyPU5vbmUsIGluaXRhcmdzPU5vbmUpOgogICAgICAgICAgICBwYXNzCgogICAgICAgIGRlZiBpbWFwKHNlbGYsIGZ1bmMsIGl0ZXJhYmxlLCBjaHVua3NpemU9MSk6CiAgICAgICAgICAgICMgSW4gUHl0aG9uIDMsIHRoZSBidWlsdC1pbiBtYXAoKSByZXR1cm5zIGEgbGF6eSBpdGVyYXRvciwKICAgICAgICAgICAgIyB3aGljaCBpcyBleGFjdGx5IHdoYXQgaXMgbmVlZGVkIHRvIG1pbWljIHBvb2wuaW1hcC4KICAgICAgICAgICAgcmV0dXJuIG1hcChmdW5jLCBpdGVyYWJsZSkKCiAgICAgICAgZGVmIGNsb3NlKHNlbGYpOgogICAgICAgICAgICBwYXNzCgogICAgICAgIGRlZiBqb2luKHNlbGYpOgogICAgICAgICAgICBwYXNzCgogICAgICAgIGRlZiBfX2VudGVyX18oc2VsZik6CiAgICAgICAgICAgIHJldHVybiBzZWxmCgogICAgICAgIGRlZiBfX2V4aXRfXyhzZWxmLCBleGNfdHlwZSwgZXhjX3ZhbCwgZXhjX3RiKToKICAgICAgICAgICAgcGFzcwoKaW1wb3J0IGRlY29tcGlsZXIKaW1wb3J0IGRlb2JmdXNjYXRlCmZyb20gZGVjb21waWxlciBpbXBvcnQgYXN0ZHVtcCwgdHJhbnNsYXRlCmZyb20gZGVjb21waWxlci5yZW5weWNvbXBhdCBpbXBvcnQgKHBpY2tsZV9zYWZlX2xvYWRzLCBwaWNrbGVfc2FmZV9kdW1wcywgcGlja2xlX2xvYWRzLAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBwaWNrbGVfZGV0ZWN0X3B5dGhvbjIpCgoKY2xhc3MgQ29udGV4dDoKICAgIGRlZiBfX2luaXRfXyhzZWxmKToKICAgICAgICAjIGxpc3Qgb2YgbG9nIGxpbmVzIHRvIHByaW50CiAgICAgICAgc2VsZi5sb2dfY29udGVudHMgPSBbXQoKICAgICAgICAjIGFueSBleGNlcHRpb24gdGhhdCBvY2N1cnJlZAogICAgICAgIHNlbGYuZXJyb3IgPSBOb25lCgogICAgICAgICMgc3RhdGUgb2Ygd2hhdCBjYXNlIHdhcyBlbmNvdW50ZXJlZAogICAgICAgICMgb3B0aW9uczoKICAgICAgICAjICAgICBlcnJvcjogICAgICAoZGVmYXVsdCkgYW4gdW5leHBlY3RlZCBleGNlcHRpb24gd2FzIHJhaXNlZAogICAgICAgICMgICAgIG9rOiAgICAgICAgIHRoZSBwcm9jZXNzIGNvbmNsdWRlZCBzdWNjZXNzZnVsbHkKICAgICAgICAjICAgICBiYWRfaGVhZGVyOiB0aGUgZ2l2ZW4gZmlsZSBjYW5ub3QgYmUgcGFyc2VkIGFzIGEgbm9ybWFsIHJweWMgZmlsZQogICAgICAgICMgICAgIHNraXA6ICAgICAgIHRoZSBnaXZlbiBmaWxlIHdhcyBza2lwcGVkIGR1ZSB0byBhIHByZWV4aXN0aW5nIG91dHB1dCBmaWxlCiAgICAgICAgc2VsZi5zdGF0ZSA9ICJlcnJvciIKCiAgICAgICAgIyByZXR1cm4gdmFsdWUgZnJvbSB0aGUgd29ya2VyLCBpZiBhbnkKICAgICAgICBzZWxmLnZhbHVlID0gTm9uZQoKICAgIGRlZiBsb2coc2VsZiwgbWVzc2FnZSk6CiAgICAgICAgc2VsZi5sb2dfY29udGVudHMuYXBwZW5kKG1lc3NhZ2UpCgogICAgZGVmIHNldF9lcnJvcihzZWxmLCBlcnJvcik6CiAgICAgICAgc2VsZi5lcnJvciA9IGVycm9yCgogICAgZGVmIHNldF9yZXN1bHQoc2VsZiwgdmFsdWUpOgogICAgICAgIHNlbGYudmFsdWUgPSB2YWx1ZQoKICAgIGRlZiBzZXRfc3RhdGUoc2VsZiwgc3RhdGUpOgogICAgICAgIHNlbGYuc3RhdGUgPSBzdGF0ZQoKCmNsYXNzIEJhZFJweWNFeGNlcHRpb24oRXhjZXB0aW9uKToKICAgICIiIkV4Y2VwdGlvbiByYWlzZWQgd2hlbiB3ZSBjb3VsZG4ndCBwYXJzZSB0aGUgcnB5YyBhcmNoaXZlIGZvcm1hdCIiIgogICAgcGFzcwoKCiMgQVBJCgpkZWYgcmVhZF9hc3RfZnJvbV9maWxlKGluX2ZpbGUsIGNvbnRleHQpOgogICAgIyBSZWFkcyBycHljIHYxIG9yIHYyIGZpbGUKICAgICMgdjEgZmlsZXMgYXJlIGp1c3QgYSB6bGliIGNvbXByZXNzZWQgcGlja2xlIGJsb2IgY29udGFpbmluZyBzb21lIGRhdGEgYW5kIHRoZSBhc3QKICAgICMgdjIgZmlsZXMgY29udGFpbiBhIGJhc2ljIGFyY2hpdmUgc3RydWN0dXJlIHRoYXQgY2FuIGJlIHBhcnNlZCB0byBmaW5kIHRoZSBzYW1lIGJsb2IKICAgIHJhd19jb250ZW50cyA9IGluX2ZpbGUucmVhZCgpCiAgICBmaWxlX3N0YXJ0ID0gcmF3X2NvbnRlbnRzWzo1MF0KICAgIGlzX3JweWNfdjEgPSBGYWxzZQoKICAgIGlmIG5vdCByYXdfY29udGVudHMuc3RhcnRzd2l0aChiIlJFTlBZIFJQQzIiKToKICAgICAgICAjIGlmIHRoZSBoZWFkZXIgaXNuJ3QgcHJlc2VudCwgaXQgc2hvdWxkIGJlIGEgUlBZQyBWMSBmaWxlLCB3aGljaCBpcyBqdXN0IHRoZSBibG9iCiAgICAgICAgY29udGVudHMgPSByYXdfY29udGVudHMKICAgICAgICBpc19ycHljX3YxID0gVHJ1ZQoKICAgIGVsc2U6CiAgICAgICAgIyBwYXJzZSB0aGUgYXJjaGl2ZSBzdHJ1Y3R1cmUKICAgICAgICBwb3NpdGlvbiA9IDEwCiAgICAgICAgY2h1bmtzID0ge30KICAgICAgICBoYXZlX2Vycm9yZWQgPSBGYWxzZQoKICAgICAgICBmb3IgZXhwZWN0ZWRfc2xvdCBpbiByYW5nZSgxLCAweEZGRkZGRkZGKToKICAgICAgICAgICAgc2xvdCwgc3RhcnQsIGxlbmd0aCA9IHN0cnVjdC51bnBhY2soIklJSSIsIHJhd19jb250ZW50c1twb3NpdGlvbjogcG9zaXRpb24gKyAxMl0pCgogICAgICAgICAgICBpZiBzbG90ID09IDA6CiAgICAgICAgICAgICAgICBicmVhawoKICAgICAgICAgICAgaWYgc2xvdCAhPSBleHBlY3RlZF9zbG90IGFuZCBub3QgaGF2ZV9lcnJvcmVkOgogICAgICAgICAgICAgICAgaGF2ZV9lcnJvcmVkID0gVHJ1ZQoKICAgICAgICAgICAgICAgIGNvbnRleHQubG9nKAogICAgICAgICAgICAgICAgICAgICJXYXJuaW5nOiBFbmNvdW50ZXJlZCBhbiB1bmV4cGVjdGVkIHNsb3Qgc3RydWN0dXJlLiBJdCBpcyBwb3NzaWJsZSB0aGUgXG4iCiAgICAgICAgICAgICAgICAgICAgIiAgICBmaWxlIGhlYWRlciBzdHJ1Y3R1cmUgaGFzIGJlZW4gY2hhbmdlZC4iKQoKICAgICAgICAgICAgcG9zaXRpb24gKz0gMTIKCiAgICAgICAgICAgIGNodW5rc1tzbG90XSA9IHJhd19jb250ZW50c1tzdGFydDogc3RhcnQgKyBsZW5ndGhdCgogICAgICAgIGlmIDEgbm90IGluIGNodW5rczoKICAgICAgICAgICAgY29udGV4dC5zZXRfc3RhdGUoJ2JhZF9oZWFkZXInKQogICAgICAgICAgICByYWlzZSBCYWRScHljRXhjZXB0aW9uKAogICAgICAgICAgICAgICAgIlVuYWJsZSB0byBmaW5kIHRoZSByaWdodCBzbG90IHRvIGxvYWQgZnJvbSB0aGUgcnB5YyBmaWxlLiBUaGUgZmlsZSBoZWFkZXIgIgogICAgICAgICAgICAgICAgZiJzdHJ1Y3R1cmUgaGFzIGJlZW4gY2hhbmdlZC4gRmlsZSBoZWFkZXI6IHtmaWxlX3N0YXJ0fSIpCgogICAgICAgIGNvbnRlbnRzID0gY2h1bmtzWzFdCgogICAgdHJ5OgogICAgICAgIGluZmxhdGVyID0gemxpYi5kZWNvbXByZXNzb2JqKCkKICAgICAgICBleHBhbmRlZCA9IGluZmxhdGVyLmRlY29tcHJlc3MoY29udGVudHMsIDUzNjg3MDkxMykKICAgICAgICBpZiBsZW4oZXhwYW5kZWQpID4gNTM2ODcwOTEyIG9yIGluZmxhdGVyLnVuY29uc3VtZWRfdGFpbDoKICAgICAgICAgICAgcmFpc2UgemxpYi5lcnJvcignZGVjb21wcmVzc2VkIFJQWUMgZGF0YSBleGNlZWRzIDUxMiBNaUIgc2FmZXR5IGxpbWl0JykKICAgICAgICB0YWlsID0g"
        <nul set /p="aW5mbGF0ZXIuZmx1c2goKQogICAgICAgIGlmIGxlbihleHBhbmRlZCkgKyBsZW4odGFpbCkgPiA1MzY4NzA5MTI6CiAgICAgICAgICAgIHJhaXNlIHpsaWIuZXJyb3IoJ2RlY29tcHJlc3NlZCBSUFlDIGRhdGEgZXhjZWVkcyA1MTIgTWlCIHNhZmV0eSBsaW1pdCcpCiAgICAgICAgY29udGVudHMgPSBleHBhbmRlZCArIHRhaWwKICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgY29udGV4dC5zZXRfc3RhdGUoJ2JhZF9oZWFkZXInKQogICAgICAgIHJhaXNlIEJhZFJweWNFeGNlcHRpb24oCiAgICAgICAgICAgICJEaWQgbm90IGZpbmQgYSB6bGliIGNvbXByZXNzZWQgYmxvYiB3aGVyZSBpdCB3YXMgZXhwZWN0ZWQuIEVpdGhlciB0aGUgaGVhZGVyIGhhcyBiZWVuICIKICAgICAgICAgICAgZiJtb2RpZmllZCBvciB0aGUgZmlsZSBzdHJ1Y3R1cmUgaGFzIGJlZW4gY2hhbmdlZC4gRmlsZSBoZWFkZXI6IHtmaWxlX3N0YXJ0fSIpIGZyb20gTm9uZQoKICAgICMgYWRkIHNvbWUgZGV0ZWN0aW9uIG9mIHJlbidweSA3IGZpbGVzCiAgICBpZiBpc19ycHljX3YxIG9yIHBpY2tsZV9kZXRlY3RfcHl0aG9uMihjb250ZW50cyk6CiAgICAgICAgdmVyc2lvbiA9ICI2IiBpZiBpc19ycHljX3YxIGVsc2UgIjciCgogICAgICAgIGNvbnRleHQubG9nKAogICAgICAgICAgICAiV2FybmluZzogYW5hbHlzaXMgZm91bmQgc2lnbnMgdGhhdCB0aGlzIC5ycHljIGZpbGUgd2FzIGdlbmVyYXRlZCBieSByZW4ncHkgXG4iCiAgICAgICAgICAgZicgICAgdmVyc2lvbiB7dmVyc2lvbn0gb3IgYmVsb3csIHdoaWxlIHRoaXMgdW5ycHljIHZlcnNpb24gdGFyZ2V0cyByZW5cJ3B5IFxuJwogICAgICAgICAgICAiICAgIHZlcnNpb24gOC4gRGVjb21waWxhdGlvbiB3aWxsIHN0aWxsIGJlIGF0dGVtcHRlZCwgYnV0IGVycm9ycyBvciBpbmNvcnJlY3QgXG4iCiAgICAgICAgICAgICIgICAgZGVjb21waWxhdGlvbiBtaWdodCBvY2N1ci4gIikKCiAgICBfLCBzdG10cyA9IHBpY2tsZV9zYWZlX2xvYWRzKGNvbnRlbnRzKQogICAgcmV0dXJuIHN0bXRzCgoKZGVmIGdldF9hc3QoaW5fZmlsZSwgdHJ5X2hhcmRlciwgY29udGV4dCk6CiAgICAiIiIKICAgIE9wZW5zIHRoZSBycHljIGZpbGUgYXQgcGF0aCBpbl9maWxlIHRvIGxvYWQgdGhlIGNvbnRhaW5lZCBBU1QuCiAgICBJZiB0cnlfaGFyZGVyIGlzIFRydWUsIGFuIGF0dGVtcHQgd2lsbCBiZSBtYWRlIHRvIHdvcmsgYXJvdW5kIG9iZnVzY2F0aW9uIHRlY2huaXF1ZXMuCiAgICBFbHNlLCBpdCBpcyBsb2FkZWQgYXMgYSBub3JtYWwgcnB5YyBmaWxlLgogICAgIiIiCiAgICB3aXRoIGluX2ZpbGUub3BlbigncmInKSBhcyBpbl9maWxlOgogICAgICAgIGlmIHRyeV9oYXJkZXI6CiAgICAgICAgICAgIGFzdCA9IGRlb2JmdXNjYXRlLnJlYWRfYXN0KGluX2ZpbGUsIGNvbnRleHQpCiAgICAgICAgZWxzZToKICAgICAgICAgICAgYXN0ID0gcmVhZF9hc3RfZnJvbV9maWxlKGluX2ZpbGUsIGNvbnRleHQpCiAgICByZXR1cm4gYXN0CgoKZGVmIGRlY29tcGlsZV9ycHljKGlucHV0X2ZpbGVuYW1lLCBjb250ZXh0LCBvdmVyd3JpdGU9RmFsc2UsIHRyeV9oYXJkZXI9RmFsc2UsIGR1bXA9RmFsc2UsCiAgICAgICAgICAgICAgICAgICBjb21wYXJhYmxlPUZhbHNlLCBub19weWV4cHI9RmFsc2UsIHRyYW5zbGF0b3I9Tm9uZSwgaW5pdF9vZmZzZXQ9RmFsc2UsCiAgICAgICAgICAgICAgICAgICBzbF9jdXN0b21fbmFtZXM9Tm9uZSk6CgogICAgIyBPdXRwdXQgZmlsZW5hbWUgaXMgaW5wdXQgZmlsZW5hbWUgYnV0IHdpdGggLnJweSBleHRlbnNpb24KICAgIGlmIGR1bXA6CiAgICAgICAgZXh0ID0gJy50eHQnCiAgICBlbGlmIGlucHV0X2ZpbGVuYW1lLnN1ZmZpeCA9PSAoJy5ycHljJyk6CiAgICAgICAgZXh0ID0gJy5ycHknCiAgICBlbGlmIGlucHV0X2ZpbGVuYW1lLnN1ZmZpeCA9PSAoJy5ycHltYycpOgogICAgICAgIGV4dCA9ICcucnB5bScKICAgIG91dF9maWxlbmFtZSA9IGlucHV0X2ZpbGVuYW1lLndpdGhfc3VmZml4KGV4dCkKCgogICAgaWYgbm90IG92ZXJ3cml0ZSBhbmQgb3V0X2ZpbGVuYW1lLmV4aXN0cygpOgogICAgICAgIGNvbnRleHQubG9nKGYnU2tpcHBpbmcge2lucHV0X2ZpbGVuYW1lfS4ge291dF9maWxlbmFtZS5uYW1lfSBhbHJlYWR5IGV4aXN0cy4nKQogICAgICAgIGNvbnRleHQuc2V0X3N0YXRlKCdza2lwJykKICAgICAgICByZXR1cm4KCiAgICBjb250ZXh0LmxvZyhmJ0RlY29tcGlsaW5nIHtpbnB1dF9maWxlbmFtZX0gdG8ge291dF9maWxlbmFtZS5uYW1lfSAuLi4nKQogICAgYXN0ID0gZ2V0X2FzdChpbnB1dF9maWxlbmFtZSwgdHJ5X2hhcmRlciwgY29udGV4dCkKCiAgICB3aXRoIG91dF9maWxlbmFtZS5vcGVuKCd3JywgZW5jb2Rpbmc9J3V0Zi04JykgYXMgb3V0X2ZpbGU6CiAgICAgICAgaWYgZHVtcDoKICAgICAgICAgICAgYXN0ZHVtcC5wcHJpbnQob3V0X2ZpbGUsIGFzdCwgY29tcGFyYWJsZT1jb21wYXJhYmxlLCBub19weWV4cHI9bm9fcHlleHByKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIG9wdGlvbnMgPSBkZWNvbXBpbGVyLk9wdGlvbnMobG9nPWNvbnRleHQubG9nX2NvbnRlbnRzLCB0cmFuc2xhdG9yPXRyYW5zbGF0b3IsCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgaW5pdF9vZmZzZXQ9aW5pdF9vZmZzZXQsIHNsX2N1c3RvbV9uYW1lcz1zbF9jdXN0b21fbmFtZXMpCgogICAgICAgICAgICBkZWNvbXBpbGVyLnBwcmludChvdXRfZmlsZSwgYXN0LCBvcHRpb25zKQoKICAgIGNvbnRleHQuc2V0X3N0YXRlKCdvaycpCgoKZGVmIHdvcmtlcl90bChhcmdfdHVwKToKICAgICIiIgogICAgVGhpcyBmaWxlIGltcGxlbWVudHMgdGhlIGZpcnN0IHBhc3Mgb2YgdGhlIHRyYW5zbGF0aW9uIGZlYXR1cmUuIEl0IGdhdGhlcnMgVEwtZGF0YSBmcm9tIHRoZQogICAgZ2l2ZW4gcnB5YyBmaWxlcywgdG8gYmUgdXNlZCBieSB0aGUgY29tbW9uIHdvcmtlciB0byB0cmFuc2xhdGUgd2hpbGUgZGVjb21waWxpbmcuCiAgICBhcmdfdHVwIGlzIChhcmdzLCBmaWxlbmFtZSkuIFJldHVybnMgdGhlIGdhdGhlcmVkIFRMIGRhdGEgaW4gdGhlIGNvbnRleHQuCiAgICAiIiIKICAgIGFyZ3MsIGZpbGVuYW1lID0gYXJnX3R1cAogICAgY29udGV4dCA9IENvbnRleHQoKQoKICAgIHRyeToKICAgICAgICBjb250ZXh0LmxvZyhmJ0V4dHJhY3RpbmcgdHJhbnNsYXRpb25zIGZyb20ge2ZpbGVuYW1lfS4uLicpCiAgICAgICAgYXN0ID0gZ2V0X2FzdChmaWxlbmFtZSwgYXJncy50cnlfaGFyZGVyLCBjb250ZXh0KQoKICAgICAgICB0bF9pbnN0ID0gdHJhbnNsYXRlLlRyYW5zbGF0b3IoYXJncy50cmFuc2xhdGUsIFRydWUpCiAgICAgICAgdGxfaW5zdC50cmFuc2xhdGVfZGlhbG9ndWUoYXN0KQoKICAgICAgICAjIHRoaXMgb2JqZWN0IGhhcyB0byBiZSBzZW50IGJhY2sgdG8gdGhlIG1haW4gcHJvY2VzcywgZm9yIHdoaWNoIGl0IG5lZWRzIHRvIGJlIHBpY2tsZWQuCiAgICAgICAgIyB0aGUgZGVmYXVsdCBwaWNrbGVyIGNhbm5vdCBwaWNrbGUgZmFrZSBjbGFzc2VzIGNvcnJlY3RseSwgc28gbWFudWFsbHkgaGFuZGxlIHRoYXQgaGVyZS4KICAgICAgICBjb250ZXh0LnNldF9yZXN1bHQocGlja2xlX3NhZmVfZHVtcHMoKHRsX2luc3QuZGlhbG9ndWUsIHRsX2luc3Quc3RyaW5ncykpKQogICAgICAgIGNvbnRleHQuc2V0X3N0YXRlKCJvayIpCgogICAgZXhjZXB0IEV4Y2VwdGlvbiBhcyBlOgogICAgICAgIGNvbnRleHQuc2V0X2Vycm9yKGUpCiAgICAgICAgY29udGV4dC5sb2coZidFcnJvciB3aGlsZSBleHRyYWN0aW5nIHRyYW5zbGF0aW9ucyBmcm9tIHtmaWxlbmFtZX06JykKICAgICAgICBjb250ZXh0LmxvZyh0cmFjZWJhY2suZm9ybWF0X2V4YygpKQoKICAgIHJldHVybiBjb250ZXh0CgoKZGVmIHdvcmtlcl9jb21tb24oYXJnX3R1cCk6CiAgICAiIiIKICAgIFRoZSBjb3JlIG9mIHVucnB5Yy4gYXJnX3R1cCBpcyAoYXJncywgZmlsZW5hbWUpLiBUaGlzIHdvcmtlciB3aWxsIHVucGFjayB0aGUgZmlsZSBhdCBmaWxlbmFtZSwKICAgIGRlY29tcGlsZSBpdCwgYW5kIHdyaXRlIHRoZSBvdXRwdXQgdG8gaXQncyBjb3JyZXNwb25kaW5nIHJweSBmaWxlLgogICAgIiIiCgogICAgYXJncywgZmlsZW5hbWUgPSBhcmdfdHVwCiAgICBjb250ZXh0ID0gQ29udGV4dCgpCgogICAgaWYgYXJncy50cmFuc2xhdG9yOgogICAgICAgIGFyZ3MudHJhbnNsYXRvciA9IHBpY2tsZV9sb2FkcyhhcmdzLnRyYW5zbGF0b3IpCgogICAgdHJ5OgogICAgICAgIGRlY29tcGlsZV9ycHljKAogICAgICAgICAgICBmaWxlbmFtZSwgY29udGV4dCwgb3ZlcndyaXRlPWFyZ3MuY2xvYmJlciwgdHJ5X2hhcmRlcj1hcmdzLnRyeV9oYXJkZXIsCiAgICAgICAgICAgIGR1bXA9YXJncy5kdW1wLCBub19weWV4cHI9YXJncy5ub19weWV4cHIsIGNvbXBhcmFibGU9YXJncy5jb21wYXJhYmxlLAogICAgICAgICAgICBpbml0X29mZnNldD1hcmdzLmluaXRfb2Zmc2V0LCBzbF9jdXN0b21fbmFtZXM9YXJncy5zbF9jdXN0b21fbmFtZXMsCiAgICAgICAgICAgIHRyYW5zbGF0b3I9YXJncy50cmFuc2xhdG9yKQoKICAgIGV4Y2VwdCBFeGNlcHRpb24gYXMgZToKICAgICAgICBjb250ZXh0LnNldF9lcnJvcihlKQogICAgICAgIGNvbnRleHQubG9nKGYnRXJyb3Igd2hpbGUgZGVjb21waWxpbmcge2ZpbGVuYW1lfTonKQogICAgICAgIGNvbnRleHQubG9nKHRyYWNlYmFjay5mb3JtYXRfZXhjKCkpCgogICAgcmV0dXJuIGNvbnRleHQKCgpkZWYgcnVuX3dvcmtlcnMod29ya2VyLCBjb21tb25fYXJncywgcHJpdmF0ZV9hcmdzLCBwYXJhbGxlbGlzbSk6CiAgICAiIiIKICAgIFJ1bnMgd29ya2VyIGluIHBhcmFsbGVsIHVzaW5nIG11bHRpcHJvY2Vzc2luZywgd2l0aCBhIG1heCBvZiBgcGFyYWxsZWxpc21gIHByb2Nlc3Nlcy4KICAgIFdvcmtlcnMgYXJlIGNhbGxlZCBhcyB3b3JrZXIoKGNvbW1vbl9hcmdzLCBwcml2YXRlX2FyZ3NbaV0pKS4KICAgIFdvcmtlcnMgc2hvdWxkIHJldHVybiBhbiBpbnN0YW5jZSBvZiBgQ29udGV4dGAgYXMgcmV0dXJuIHZhbHVlLgogICAgIiIiCgogICAgd29ya2VyX2FyZ3MgPSAoKGNvbW1vbl9hcmdzLCB4KSBmb3IgeCBpbiBwcml2YXRlX2FyZ3MpCgogICAgcmVzdWx0cyA9IFtdCiAgICBpZiBwYXJhbGxlbGlzbSA+IDE6CiAgICAgICAgd2l0aCBQb29sKHBhcmFsbGVsaXNtKSBhcyBwb29sOgogICAgICAgICAgICBmb3IgcmVzdWx0IGluIHBvb2wuaW1hcCh3b3JrZXIsIHdvcmtlcl9hcmdzLCAxKToKICAgICAgICAgICAgICAgIHJlc3VsdHMuYXBwZW5kKHJlc3VsdCkKICAgICAgICAgICAgICAgIGZvciBsaW5lIGluIHJlc3VsdC5sb2dfY29udGVudHM6CiAgICAgICAgICAgICAgICAgICAgcHJpbnQobGluZSkKICAgICAgICAgICAgICAgIHByaW50KCIiKQogICAgZWxzZToKICAgICAgICBmb3IgcmVzdWx0IGluIG1hcCh3b3JrZXIsIHdvcmtlcl9hcmdzKToKICAgICAgICAgICAgcmVzdWx0cy5hcHBlbmQocmVzdWx0KQogICAgICAgICAgICBmb3IgbGluZSBpbiByZXN1bHQubG9nX2NvbnRlbnRzOgogICAgICAgICAgICAgICAgcHJpbnQobGluZSkKICAgICAgICAgICAgcHJpbnQoIiIpCgogICAgcmV0dXJuIHJlc3VsdHMKCgpkZWYgcGFyc2Vfc2xfY3VzdG9tX25hbWVzKHVucGFyc2VkX2FyZ3VtZW50cyk6CiAgICAjIHBhcnNlIGEgbGlzdCBvZiBzdHJpbmdzIGluIHRoZSBmb3JtYXQKICAgICMgY2xh"
        <nul set /p="c3NuYW1lPW5hbWUtbmNoaWxkcmVuIGludG8ge2NsYXNzbmFtZTogKG5hbWUsIG5jaGlsZHJlbil9CiAgICBwYXJzZWRfYXJndW1lbnRzID0ge30KICAgIGZvciBhcmd1bWVudCBpbiB1bnBhcnNlZF9hcmd1bWVudHM6CiAgICAgICAgY29udGVudCA9IGFyZ3VtZW50LnNwbGl0KCI9IikKICAgICAgICBpZiBsZW4oY29udGVudCkgIT0gMjoKICAgICAgICAgICAgcmFpc2UgRXhjZXB0aW9uKGYnQmFkIGZvcm1hdCBpbiBjdXN0b20gc2wgZGlzcGxheWFibGUgcmVnaXN0cmF0aW9uOiAie2FyZ3VtZW50fSInKQoKICAgICAgICBjbGFzc25hbWUsIG5hbWUgPSBjb250ZW50CiAgICAgICAgc3BsaXQgPSBuYW1lLnNwbGl0KCItIikKICAgICAgICBpZiBsZW4oc3BsaXQpID09IDE6CiAgICAgICAgICAgIGFtb3VudCA9ICJtYW55IgoKICAgICAgICBlbGlmIGxlbihzcGxpdCkgPT0gMjoKICAgICAgICAgICAgbmFtZSwgYW1vdW50ID0gc3BsaXQKICAgICAgICAgICAgaWYgYW1vdW50ID09ICIwIjoKICAgICAgICAgICAgICAgIGFtb3VudCA9IDAKICAgICAgICAgICAgZWxpZiBhbW91bnQgPT0gIjEiOgogICAgICAgICAgICAgICAgYW1vdW50ID0gMQogICAgICAgICAgICBlbGlmIGFtb3VudCA9PSAibWFueSI6CiAgICAgICAgICAgICAgICBwYXNzCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICByYWlzZSBFeGNlcHRpb24oCiAgICAgICAgICAgICAgICAgICAgZidCYWQgY2hpbGQgbm9kZSBjb3VudCBpbiBjdXN0b20gc2wgZGlzcGxheWFibGUgcmVnaXN0cmF0aW9uOiAie2FyZ3VtZW50fSInKQoKICAgICAgICBlbHNlOgogICAgICAgICAgICByYWlzZSBFeGNlcHRpb24oCiAgICAgICAgICAgICAgICBmJ0JhZCBmb3JtYXQgaW4gY3VzdG9tIHNsIGRpc3BsYXlhYmxlIHJlZ2lzdHJhdGlvbjogInthcmd1bWVudH0iJykKCiAgICAgICAgcGFyc2VkX2FyZ3VtZW50c1tjbGFzc25hbWVdID0gKG5hbWUsIGFtb3VudCkKCiAgICByZXR1cm4gcGFyc2VkX2FyZ3VtZW50cwoKCmRlZiBwbHVyYWxfcyhuLCB1bml0KToKICAgICIiIkNvcnJlY3RseSB1c2VzIHRoZSBwbHVyYWwgZm9ybSBvZiAndW5pdCcgd2hlbiAnbicgaXMgbm90IG9uZSIiIgogICAgcmV0dXJuIGYiMSB7dW5pdH0iIGlmIG4gPT0gMSBlbHNlIGYie259IHt1bml0fXMiCgoKZGVmIG1haW4oKToKICAgIGlmIG5vdCBzeXMudmVyc2lvbl9pbmZvWzoyXSA+PSAoMywgOSk6CiAgICAgICAgcmFpc2UgRXhjZXB0aW9uKAogICAgICAgICAgICBmIid7X190aXRsZV9ffSB7X192ZXJzaW9uX199JyBtdXN0IGJlIGV4ZWN1dGVkIHdpdGggUHl0aG9uIDMuOSBvciBsYXRlci5cbiIKICAgICAgICAgICAgZiJZb3UgYXJlIHJ1bm5pbmcge3N5cy52ZXJzaW9ufSIpCgogICAgIyBhcmdwYXJzZSB1c2FnZTogcHl0aG9uMyB1bnJweWMucHkgWy1jXSBbLS10cnktaGFyZGVyXSBbLWRdIFstcF0gZmlsZSBbZmlsZSAuLi5dCiAgICBjY19udW0gPSBjcHVfY291bnQoKQogICAgYXAgPSBhcmdwYXJzZS5Bcmd1bWVudFBhcnNlcihkZXNjcmlwdGlvbj0iRGVjb21waWxlIC5ycHljLy5ycHltYyBmaWxlcyIpCgogICAgYXAuYWRkX2FyZ3VtZW50KAogICAgICAgICdmaWxlJywKICAgICAgICB0eXBlPXN0ciwKICAgICAgICBuYXJncz0nKycsCiAgICAgICAgaGVscD0iVGhlIGZpbGVuYW1lcyB0byBkZWNvbXBpbGUuICIKICAgICAgICAiQWxsIC5ycHljIGZpbGVzIGluIGFueSBzdWItL2RpcmVjdG9yaWVzIHBhc3NlZCB3aWxsIGFsc28gYmUgZGVjb21waWxlZC4iKQoKICAgIGFwLmFkZF9hcmd1bWVudCgKICAgICAgICAnLWMnLAogICAgICAgICctLWNsb2JiZXInLAogICAgICAgIGRlc3Q9J2Nsb2JiZXInLAogICAgICAgIGFjdGlvbj0nc3RvcmVfdHJ1ZScsCiAgICAgICAgaGVscD0iT3ZlcndyaXRlcyBvdXRwdXQgZmlsZXMgaWYgdGhleSBhbHJlYWR5IGV4aXN0LiIpCgogICAgYXAuYWRkX2FyZ3VtZW50KAogICAgICAgICctLXRyeS1oYXJkZXInLAogICAgICAgIGRlc3Q9InRyeV9oYXJkZXIiLAogICAgICAgIGFjdGlvbj0ic3RvcmVfdHJ1ZSIsCiAgICAgICAgaGVscD0iVHJpZXMgc29tZSB3b3JrYXJvdW5kcyBhZ2FpbnN0IGNvbW1vbiBvYmZ1c2NhdGlvbiBtZXRob2RzLiBUaGlzIGlzIGEgbG90IHNsb3dlci4iKQoKICAgIGFwLmFkZF9hcmd1bWVudCgKICAgICAgICAnLXAnLAogICAgICAgICctLXByb2Nlc3NlcycsCiAgICAgICAgZGVzdD0ncHJvY2Vzc2VzJywKICAgICAgICBhY3Rpb249J3N0b3JlJywKICAgICAgICB0eXBlPWludCwKICAgICAgICBjaG9pY2VzPWxpc3QocmFuZ2UoMSwgY2NfbnVtKSksCiAgICAgICAgZGVmYXVsdD1jY19udW0gLSAxIGlmIGNjX251bSA+IDIgZWxzZSAxLAogICAgICAgIGhlbHA9IlVzZSB0aGUgc3BlY2lmaWVkIG51bWJlciBvciBwcm9jZXNzZXMgdG8gZGVjb21waWxlLiAiCiAgICAgICAgIkRlZmF1bHRzIHRvIHRoZSBhbW91bnQgb2YgaHcgdGhyZWFkcyBhdmFpbGFibGUgbWludXMgb25lLCBkaXNhYmxlZCB3aGVuIG11bHRpcHJvY2Vzc2luZyBpcyAiCiAgICAgICAgInVuYXZhaWxhYmxlLiIpCgogICAgYXN0ZHVtcCA9IGFwLmFkZF9hcmd1bWVudF9ncm91cCgnYXN0ZHVtcCBvcHRpb25zJywgJ0FsbCB1bnJweWMgb3B0aW9ucyByZWxhdGVkIHRvIGFzdC1kdW1waW5nLicpCiAgICBhc3RkdW1wLmFkZF9hcmd1bWVudCgKICAgICAgICAnLWQnLAogICAgICAgICctLWR1bXAnLAogICAgICAgIGRlc3Q9J2R1bXAnLAogICAgICAgIGFjdGlvbj0nc3RvcmVfdHJ1ZScsCiAgICAgICAgaGVscD0iSW5zdGVhZCBvZiBkZWNvbXBpbGluZywgcHJldHR5IHByaW50IHRoZSBhc3QgdG8gYSBmaWxlIikKCiAgICBhc3RkdW1wLmFkZF9hcmd1bWVudCgKICAgICAgICAnLS1jb21wYXJhYmxlJywKICAgICAgICBkZXN0PSdjb21wYXJhYmxlJywKICAgICAgICBhY3Rpb249J3N0b3JlX3RydWUnLAogICAgICAgIGhlbHA9Ik9ubHkgZm9yIGR1bXBpbmcsIHJlbW92ZSBzZXZlcmFsIGZhbHNlIGRpZmZlcmVuY2VzIHdoZW4gY29tcGFyaW5nIGR1bXBzLiAiCiAgICAgICAgIlRoaXMgc3VwcHJlc3NlcyBhdHRyaWJ1dGVzIHRoYXQgYXJlIGRpZmZlcmVudCBldmVuIHdoZW4gdGhlIGNvZGUgaXMgaWRlbnRpY2FsLCBzdWNoIGFzICIKICAgICAgICAiZmlsZSBtb2RpZmljYXRpb24gdGltZXMuICIpCgogICAgYXN0ZHVtcC5hZGRfYXJndW1lbnQoCiAgICAgICAgJy0tbm8tcHlleHByJywKICAgICAgICBkZXN0PSdub19weWV4cHInLAogICAgICAgIGFjdGlvbj0nc3RvcmVfdHJ1ZScsCiAgICAgICAgaGVscD0iT25seSBmb3IgZHVtcGluZywgZGlzYWJsZSBzcGVjaWFsIGhhbmRsaW5nIG9mIFB5RXhwciBvYmplY3RzLCBpbnN0ZWFkIHByaW50aW5nIHRoZW0gIgogICAgICAgICJhcyBzdHJpbmdzLiBUaGlzIGlzIHVzZWZ1bCB3aGVuIGNvbXBhcmluZyBkdW1wcyBmcm9tIGRpZmZlcmVudCB2ZXJzaW9ucyBvZiBSZW4nUHkuIEl0ICIKICAgICAgICAic2hvdWxkIG9ubHkgYmUgdXNlZCBpZiBuZWNlc3NhcnksIHNpbmNlIGl0IHdpbGwgY2F1c2UgbG9zcyBvZiBpbmZvcm1hdGlvbiBzdWNoIGFzIGxpbmUgIgogICAgICAgICJudW1iZXJzLiIpCgogICAgYXAuYWRkX2FyZ3VtZW50KAogICAgICAgICctLW5vLWluaXQtb2Zmc2V0JywKICAgICAgICBkZXN0PSdpbml0X29mZnNldCcsCiAgICAgICAgYWN0aW9uPSdzdG9yZV9mYWxzZScsCiAgICAgICAgaGVscD0iQnkgZGVmYXVsdCwgdW5ycHljIGF0dGVtcHRzIHRvIGd1ZXNzIHdoZW4gaW5pdCBvZmZzZXQgc3RhdGVtZW50cyB3ZXJlIHVzZWQgYW5kIGluc2VydCAiCiAgICAgICAgInRoZW0uIFRoaXMgaXMgYWx3YXlzIHNhZmUgdG8gZG8gZm9yIHJlbidweSA4LCBidXQgYXMgaXQgaXMgYmFzZWQgb24gYSBoZXVyaXN0aWMgaXQgY2FuIGJlICIKICAgICAgICAiZGlzYWJsZWQuIFRoZSBnZW5lcmF0ZWQgY29kZSBpcyBleGFjdGx5IGVxdWl2YWxlbnQsIG9ubHkgc2xpZ2h0bHkgbW9yZSBjbHV0dGVyZWQuIikKCiAgICBhcC5hZGRfYXJndW1lbnQoCiAgICAgICAgJy0tcmVnaXN0ZXItc2wtZGlzcGxheWFibGUnLAogICAgICAgIGRlc3Q9InNsX2N1c3RvbV9uYW1lcyIsCiAgICAgICAgdHlwZT1zdHIsCiAgICAgICAgbmFyZ3M9JysnLAogICAgICAgIGhlbHA9IkFjY2VwdHMgbWFwcGluZyBzZXBhcmF0ZWQgYnkgJz0nLCAiCiAgICAgICAgIndoZXJlIHRoZSBmaXJzdCBhcmd1bWVudCBpcyB0aGUgbmFtZSBvZiB0aGUgdXNlci1kZWZpbmVkIGRpc3BsYXlhYmxlIG9iamVjdCwgIgogICAgICAgICJhbmQgdGhlIHNlY29uZCBhcmd1bWVudCBpcyBhIHN0cmluZyBjb250YWluaW5nIHRoZSBuYW1lIG9mIHRoZSBkaXNwbGF5YWJsZSwgIgogICAgICAgICJwb3RlbnRpYWxseSBmb2xsb3dlZCBieSBhICctJywgYW5kIHRoZSBhbW91bnQgb2YgY2hpbGRyZW4gdGhlIGRpc3BsYXlhYmxlIHRha2VzIgogICAgICAgICIodmFsaWQgb3B0aW9ucyBhcmUgJzAnLCAnMScgb3IgJ21hbnknLCB3aXRoICdtYW55JyBiZWluZyB0aGUgZGVmYXVsdCkiKQoKICAgIGFwLmFkZF9hcmd1bWVudCgKICAgICAgICAnLXQnLAogICAgICAgICctLXRyYW5zbGF0ZScsCiAgICAgICAgZGVzdD0ndHJhbnNsYXRlJywKICAgICAgICB0eXBlPXN0ciwKICAgICAgICBhY3Rpb249J3N0b3JlJywKICAgICAgICBoZWxwPSJDaGFuZ2VzIHRoZSBkaWFsb2d1ZSBsYW5ndWFnZSBpbiB0aGUgZGVjb21waWxlZCBzY3JpcHQgZmlsZXMsIHVzaW5nIGEgdHJhbnNsYXRpb24gIgogICAgICAgICJhbHJlYWR5IHByZXNlbnQgaW4gdGhlIHRsIGRpci4iKQoKICAgIGFwLmFkZF9hcmd1bWVudCgKICAgICAgICAnLS12ZXJzaW9uJywKICAgICAgICBhY3Rpb249J3ZlcnNpb24nLAogICAgICAgIHZlcnNpb249ZiJ7X190aXRsZV9ffSB7X192ZXJzaW9uX199IikKCiAgICBhcmdzID0gYXAucGFyc2VfYXJncygpCgogICAgIyBDYXRjaCBpbXBvc3NpYmxlIGFyZyBjb21iaW5hdGlvbnMgc28gdGhleSBkb24ndCBwcm9kdWNlIHN0cmFuZ2UgZXJyb3JzIG9yIGZhaWwgc2lsZW50bHkKICAgIGlmIChhcmdzLm5vX3B5ZXhwciBvciBhcmdzLmNvbXBhcmFibGUpIGFuZCBub3QgYXJncy5kdW1wOgogICAgICAgIGFwLmVycm9yKCJPcHRpb25zICctLWNvbXBhcmFibGUnIGFuZCAnLS1ub19weWV4cHInIHJlcXVpcmUgJy0tZHVtcCcuIikKCiAgICBpZiBhcmdzLmR1bXAgYW5kIGFyZ3MudHJhbnNsYXRlOgogICAgICAgIGFwLmVycm9yKCJPcHRpb25zICctLXRyYW5zbGF0ZScgYW5kICctLWR1bXAnIGNhbm5vdCBiZSB1c2VkIHRvZ2V0aGVyLiIpCgogICAgaWYgYXJncy5zbF9jdXN0b21fbmFtZXMgaXMgbm90IE5vbmU6CiAgICAgICAgdHJ5OgogICAgICAgICAgICBhcmdzLnNsX2N1c3RvbV9uYW1lcyA9IHBhcnNlX3NsX2N1c3RvbV9uYW1lcyhhcmdzLnNsX2N1c3RvbV9uYW1lcykKICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6CiAgICAgICAgICAgIHByaW50KCJcbiIuam9pbihlLmFyZ3MpKQogICAgICAgICAgICByZXR1cm4KCiAgICBkZWYgZ2xvYl9vcl9jb21wbGFpbihpbnBhdGgpOgogICAgICAgICIiIkV4cGFuZHMgd2lsZGNhcmRzIGFuZCBjYXN0cyBvdXRwdXQgdG8gcGF0aGxpa2Ugc3RhdGUuIiIiCiAgICAgICAgcmV0dmFsID0gW1BhdGgoZWxlbSkucmVzb2x2ZShzdHJpY3Q9VHJ1ZSkgZm9yIGVsZW0gaW4gZ2xvYi5nbG9iKGlucGF0aCwgcmVjdXJzaXZlPVRydWUpXQogICAgICAgIGlmIG5v"
        <nul set /p="dCByZXR2YWw6CiAgICAgICAgICAgIHByaW50KGYnSW5wdXQgcGF0aCBub3QgZm91bmQ6IHtpbnBhdGh9JykKICAgICAgICByZXR1cm4gcmV0dmFsCgogICAgZGVmIHRyYXZlcnNlKGlucGF0aCk6CiAgICAgICAgIiIiCiAgICAgICAgRmlsdGVycyBmcm9tIGlucHV0IHBhdGggZm9yIHJweWMvcnB5bWMgZmlsZXMgYW5kIHJldHVybnMgdGhlbS4gUmVjdXJzZXMgaW50byBhbGwgZ2l2ZW4KICAgICAgICBkaXJlY3RvcmllcyBieSBjYWxsaW5nIGl0c2VsZi4KICAgICAgICAiIiIKICAgICAgICBpZiBpbnBhdGguaXNfZmlsZSgpIGFuZCBpbnBhdGguc3VmZml4IGluIFsnLnJweWMnLCAnLnJweW1jJ106CiAgICAgICAgICAgIHlpZWxkIGlucGF0aAogICAgICAgIGVsaWYgaW5wYXRoLmlzX2RpcigpOgogICAgICAgICAgICBmb3IgaXRlbSBpbiBpbnBhdGguaXRlcmRpcigpOgogICAgICAgICAgICAgICAgeWllbGQgZnJvbSB0cmF2ZXJzZShpdGVtKQoKICAgICMgQ2hlY2sgcGF0aHMgZnJvbSBhcmdwYXJzZSB0aHJvdWdoIGdsb2JpbmcgYW5kIHBhdGhsaWIuIENvbnN0cnVjdHMgYSB0YXNrbGlzdCB3aXRoIGFsbAogICAgIyBgUmVuJ1B5IGNvbXBpbGVkIGZpbGVzYCB0aGUgYXBwIHdhcyBhc3NpZ25lZCB0byBwcm9jZXNzLgogICAgd29ya2xpc3QgPSBbXQogICAgZm9yIGVudHJ5IGluIGFyZ3MuZmlsZToKICAgICAgICBmb3IgZ2xvYml0ZW0gaW4gZ2xvYl9vcl9jb21wbGFpbihlbnRyeSk6CiAgICAgICAgICAgIGZvciBlbGVtIGluIHRyYXZlcnNlKGdsb2JpdGVtKToKICAgICAgICAgICAgICAgIHdvcmtsaXN0LmFwcGVuZChlbGVtKQoKICAgICMgQ2hlY2sgaWYgd2UgYWN0dWFsbHkgaGF2ZSBmaWxlcy4gRG9uJ3Qgd29ycnkgYWJvdXQgbm8gcGFyYW1ldGVycyBwYXNzZWQsCiAgICAjIHNpbmNlIEFyZ3VtZW50UGFyc2VyIGNhdGNoZXMgdGhhdAogICAgaWYgbm90IHdvcmtsaXN0OgogICAgICAgIHByaW50KCJGb3VuZCBubyBzY3JpcHQgZmlsZXMgdG8gZGVjb21waWxlLiIpCiAgICAgICAgcmV0dXJuCgogICAgaWYgYXJncy5wcm9jZXNzZXMgPiBsZW4od29ya2xpc3QpOgogICAgICAgIGFyZ3MucHJvY2Vzc2VzID0gbGVuKHdvcmtsaXN0KQoKICAgIHByaW50KGYiRm91bmQge3BsdXJhbF9zKGxlbih3b3JrbGlzdCksICdmaWxlJyl9IHRvIHByb2Nlc3MuICIKICAgICAgICAgIGYiUGVyZm9ybWluZyBkZWNvbXBpbGF0aW9uIHVzaW5nIHtwbHVyYWxfcyhhcmdzLnByb2Nlc3NlcywgJ3dvcmtlcicpfS4iKQoKICAgICMgSWYgYSBiaWcgZmlsZSBzdGFydHMgbmVhciB0aGUgZW5kLCB0aGVyZSBjb3VsZCBiZSBhIGxvbmcgdGltZSB3aXRoIG9ubHkgb25lIHRocmVhZCBydW5uaW5nLAogICAgIyB3aGljaCBpcyBpbmVmZmljaWVudC4gQXZvaWQgdGhpcyBieSBzdGFydGluZyBiaWcgZmlsZXMgZmlyc3QuCiAgICB3b3JrbGlzdC5zb3J0KGtleT1sYW1iZGEgeDogeC5zdGF0KCkuc3Rfc2l6ZSwgcmV2ZXJzZT1UcnVlKQoKICAgIHRyYW5zbGF0aW9uX2Vycm9ycyA9IDAKICAgIGFyZ3MudHJhbnNsYXRvciA9IE5vbmUKICAgIGlmIGFyZ3MudHJhbnNsYXRlOgogICAgICAgICMgRm9yIHRyYW5zbGF0aW9uLCB3ZSBmaXJzdCBuZWVkIHRvIGFuYWx5c2UgYWxsIGZpbGVzIGZvciB0cmFuc2xhdGlvbiBkYXRhLgogICAgICAgICMgV2UgdGhlbiBjb2xsZWN0IGFsbCBvZiB0aGVzZSBiYWNrIGludG8gdGhlIG1haW4gcHJvY2VzcywgYW5kIGJ1aWxkIGEKICAgICAgICAjIGRhdGFzdHJ1Y3R1cmUgb2YgYWxsIG9mIHRoZW0uIFRoaXMgZGF0YXN0cnVjdHVyZSBpcyB0aGVuIHBhc3NlZCB0bwogICAgICAgICMgYWxsIGRlY29tcGlsaW5nIHByb2Nlc3Nlcy4KICAgICAgICAjIE5vdGU6IGJlY2F1c2UgdGhpcyBkYXRhIGNvbnRhaW5zIHNvbWUgRmFrZUNsYXNzZXMsIE11bHRpcHJvY2Vzc2luZyBjYW5ub3QKICAgICAgICAjIHBhc3MgaXQgYmV0d2VlbiBwcm9jZXNzZXMgKGl0IHBpY2tsZXMgdGhlbSwgYW5kIHBpY2tsZSB3aWxsIGNvbXBsYWluIGFib3V0CiAgICAgICAgIyB0aGVzZSkuIFRoZXJlZm9yZSwgd2UgbmVlZCB0byBtYW51YWxseSBwaWNrbGUgYW5kIHVucGlja2xlIGl0LgoKICAgICAgICBwcmludCgiU3RlcCAxOiBhbmFseXNpbmcgZmlsZXMgZm9yIHRyYW5zbGF0aW9ucy4iKQogICAgICAgIHJlc3VsdHMgPSBydW5fd29ya2Vycyh3b3JrZXJfdGwsIGFyZ3MsIHdvcmtsaXN0LCBhcmdzLnByb2Nlc3NlcykKCiAgICAgICAgcHJpbnQoJ0NvbXBpbGluZyBleHRyYWN0ZWQgdHJhbnNsYXRpb25zLicpCiAgICAgICAgdGxfZGlhbG9ndWUgPSB7fQogICAgICAgIHRsX3N0cmluZ3MgPSB7fQogICAgICAgIGZvciBlbnRyeSBpbiByZXN1bHRzOgogICAgICAgICAgICBpZiBlbnRyeS5zdGF0ZSAhPSAib2siOgogICAgICAgICAgICAgICAgdHJhbnNsYXRpb25fZXJyb3JzICs9IDEKCiAgICAgICAgICAgIGlmIGVudHJ5LnZhbHVlOgogICAgICAgICAgICAgICAgbmV3X2RpYWxvZ3VlLCBuZXdfc3RyaW5ncyA9IHBpY2tsZV9sb2FkcyhlbnRyeS52YWx1ZSkKICAgICAgICAgICAgICAgIHRsX2RpYWxvZ3VlLnVwZGF0ZShuZXdfZGlhbG9ndWUpCiAgICAgICAgICAgICAgICB0bF9zdHJpbmdzLnVwZGF0ZShuZXdfc3RyaW5ncykKCiAgICAgICAgdHJhbnNsYXRvciA9IHRyYW5zbGF0ZS5UcmFuc2xhdG9yKE5vbmUpCiAgICAgICAgdHJhbnNsYXRvci5kaWFsb2d1ZSA9IHRsX2RpYWxvZ3VlCiAgICAgICAgdHJhbnNsYXRvci5zdHJpbmdzID0gdGxfc3RyaW5ncwogICAgICAgIGFyZ3MudHJhbnNsYXRvciA9IHBpY2tsZV9zYWZlX2R1bXBzKHRyYW5zbGF0b3IpCgogICAgICAgIHByaW50KCJTdGVwIDI6IGRlY29tcGlsaW5nLiIpCgogICAgcmVzdWx0cyA9IHJ1bl93b3JrZXJzKHdvcmtlcl9jb21tb24sIGFyZ3MsIHdvcmtsaXN0LCBhcmdzLnByb2Nlc3NlcykKCiAgICBzdWNjZXNzID0gc3VtKHJlc3VsdC5zdGF0ZSA9PSAib2siIGZvciByZXN1bHQgaW4gcmVzdWx0cykKICAgIHNraXBwZWQgPSBzdW0ocmVzdWx0LnN0YXRlID09ICJza2lwIiBmb3IgcmVzdWx0IGluIHJlc3VsdHMpCiAgICBmYWlsZWQgPSBzdW0ocmVzdWx0LnN0YXRlID09ICJlcnJvciIgZm9yIHJlc3VsdCBpbiByZXN1bHRzKQogICAgYnJva2VuID0gc3VtKHJlc3VsdC5zdGF0ZSA9PSAiYmFkX2hlYWRlciIgZm9yIHJlc3VsdCBpbiByZXN1bHRzKQoKICAgIHByaW50KCIiKQogICAgcHJpbnQoZiJ7NTUgKiAnLSd9IikKICAgIHByaW50KGYie19fdGl0bGVfX30ge19fdmVyc2lvbl9ffSByZXN1bHRzIHN1bW1hcnk6IikKICAgIHByaW50KGYiezU1ICogJy0nfSIpCiAgICBwcmludChmIlByb2Nlc3NlZCB7cGx1cmFsX3MobGVuKHJlc3VsdHMpLCAnZmlsZScpfS4iKQoKICAgIHByaW50KGYiPiB7cGx1cmFsX3Moc3VjY2VzcywgJ2ZpbGUnKX0gd2VyZSBzdWNjZXNzZnVsbHkgZGVjb21waWxlZC4iKQoKICAgIGlmIGJyb2tlbjoKICAgICAgICBwcmludChmIj4ge3BsdXJhbF9zKGJyb2tlbiwgJ2ZpbGUnKX0gZGlkIG5vdCBoYXZlIHRoZSBjb3JyZWN0IGhlYWRlciwgIgogICAgICAgICAgICAgICJ0aGVzZSB3ZXJlIGlnbm9yZWQuIikKCiAgICBpZiBmYWlsZWQ6CiAgICAgICAgcHJpbnQoZiI+IHtwbHVyYWxfcyhmYWlsZWQsICdmaWxlJyl9IGZhaWxlZCB0byBkZWNvbXBpbGUgZHVlIHRvIGVycm9ycy4iKQoKICAgIGlmIHNraXBwZWQ6CiAgICAgICAgcHJpbnQoZiI+IHtwbHVyYWxfcyhza2lwcGVkLCAnZmlsZScpfSB3ZXJlIHNraXBwZWQgYXMgdGhlIG91dHB1dCBmaWxlIGFscmVhZHkgZXhpc3RlZC4iKQoKICAgIGlmIHRyYW5zbGF0aW9uX2Vycm9yczoKICAgICAgICBwcmludChmIj4ge3BsdXJhbF9zKHRyYW5zbGF0aW9uX2Vycm9ycywgJ2ZpbGUnKX0gZmFpbGVkIHRyYW5zbGF0aW9uIGV4dHJhY3Rpb24uIikKCgogICAgaWYgc2tpcHBlZDoKICAgICAgICBwcmludCgiIikKICAgICAgICBwcmludCgiVG8gb3ZlcndyaXRlIGV4aXN0aW5nIGZpbGVzIGluc3RlYWQgb2Ygc2tpcHBpbmcgdGhlbSwgdXNlIHRoZSAtLWNsb2JiZXIgZmxhZy4iKQoKICAgIGlmIGJyb2tlbjoKICAgICAgICBwcmludCgiIikKICAgICAgICBwcmludCgiVG8gYXR0ZW1wdCB0byBieXBhc3MgbW9kaWZpY2F0aW9ucyB0byB0aGUgZmlsZSBoZWFkZXIsIHVzZSB0aGUgLS10cnktaGFyZGVyIGZsYWcuIikKCiAgICBpZiBmYWlsZWQ6CiAgICAgICAgcHJpbnQoIiIpCiAgICAgICAgcHJpbnQoIkVycm9ycyB3ZXJlIGVuY291bnRlcmVkIGR1cmluZyBkZWNvbXBpbGF0aW9uLiBDaGVjayB0aGUgbG9nIGZvciBtb3JlIGluZm9ybWF0aW9uLiIpCiAgICAgICAgcHJpbnQoIldoZW4gbWFraW5nIGEgYnVnAAAAAACAAIAgcmVwb3J0LCBwbGVhc2UgaW5jbHVkZSB0aGlzIGVudGlyZSBsb2cuIikKCmlmIF9fbmFtZV9fID09ICdfX21haW5fXyc6CiAgICBpZiBzeXMucGxhdGZvcm0gPT0gIndpbjMyIjoKICAgICAgICBmcmVlemVfc3VwcG9ydCgpCgogICAgbWFpbigpCiMgQ29weXJpZ2h0IChjKSAyMDEyLTIwMjQgWXVyaSBLLiBTY2hsZXNuZXIsIENlbnNvcmVkVXNlcm5hbWUsIEphY2ttY2Jhcm4KIwojIFBlcm1pc3Npb24gaXMgaGVyZWJ5IGdyYW50ZWQsIGZyZWUgb2YgY2hhcmdlLCB0byBhbnkgcGVyc29uIG9idGFpbmluZyBhIGNvcHkKIyBvZiB0aGlzIHNvZnR3YXJlIGFuZCBhc3NvY2lhdGVkIGRvY3VtZW50YXRpb24gZmlsZXMgKHRoZSAiU29mdHdhcmUiKSwgdG8gZGVhbAojIGluIHRoZSBTb2Z0d2FyZSB3aXRob3V0IHJlc3RyaWN0aW9uLCBpbmNsdWRpbmcgd2l0aG91dCBsaW1pdGF0aW9uIHRoZSByaWdodHMKIyB0byB1c2UsIGNvcHksIG1vZGlmeSwgbWVyZ2UsIHB1Ymxpc2gsIGRpc3RyaWJ1dGUsIHN1YmxpY2Vuc2UsIGFuZC9vciBzZWxsCiMgY29waWVzIG9mIHRoZSBTb2Z0d2FyZSwgYW5kIHRvIHBlcm1pdCBwZXJzb25zIHRvIHdob20gdGhlIFNvZnR3YXJlIGlzCiMgZnVybmlzaGVkIHRvIGRvIHNvLCBzdWJqZWN0IHRvIHRoZSBmb2xsb3dpbmcgY29uZGl0aW9uczoKIwojIFRoZSBhYm92ZSBjb3B5cmlnaHQgbm90aWNlIGFuZCB0aGlzIHBlcm1pc3Npb24gbm90aWNlIHNoYWxsIGJlIGluY2x1ZGVkIGluCiMgYWxsIGNvcGllcyBvciBzdWJzdGFudGlhbCBwb3J0aW9ucyBvZiB0aGUgU29mdHdhcmUuCiMKIyBUSEUgU09GVFdBUkUgSVMgUFJPVklERUQgIkFTIElTIiwgV0lUSE9VVCBXQVJSQU5UWSBPRiBBTlkgS0lORCwgRVhQUkVTUyBPUgojIElNUExJRUQsIElOQ0xVRElORyBCVVQgTk9UIExJTUlURUQgVE8gVEhFIFdBUlJBTlRJRVMgT0YgTUVSQ0hBTlRBQklMSVRZLAojIEZJVE5FU1MgRk9SIEEgUEFSVElDVUxBUiBQVVJQT1NFIEFORCBOT05JTkZSSU5HRU1FTlQuIElOIE5PIEVWRU5UIFNIQUxMIFRIRQojIEFVVEhPUlMgT1IgQ09QWVJJR0hUIEhPTERFUlMgQkUgTElBQkxFIEZPUiBBTlkgQ0xBSU0sIERBTUFHRVMgT1IgT1RIRVIKIyBMSUFCSUxJVFksIFdIRVRIRVIgSU4gQU4gQUNUSU9OIE9GIENPTlRSQUNULCBUT1JUIE9SIE9USEVSV0lTRSwgQVJJU0lORyBGUk9NLAojIE9VVCBPRiBPUiBJTiBDT05ORUNUSU9OIFdJVEggVEhFIFNPRlRXQVJFIE9SIFRIRSBVU0UgT1IgT1RIRVIgREVBTElOR1MgSU4gVEhFCiMgU09GVFdBUkUuCgpmcm9tIC51dGlsIGltcG9ydCBEZWNvbXBpbGVyQmFzZSwgRmlyc3QsIFdvcmRDb25jYXRlbmF0b3IsIHJlY29uc3RydWN0X3BhcmFtaW5mbywgXAogICAgICAgICAgICAgICAg"
        <nul set /p="ICByZWNvbnN0cnVjdF9hcmdpbmZvLCBzdHJpbmdfZXNjYXBlLCBzcGxpdF9sb2dpY2FsX2xpbmVzLCBEaXNwYXRjaGVyLCBcCiAgICAgICAgICAgICAgICAgIHNheV9nZXRfY29kZSwgT3B0aW9uQmFzZQpmcm9tIC5yZW5weWNvbXBhdCBpbXBvcnQgcmVucHkKCmZyb20gb3BlcmF0b3IgaW1wb3J0IGl0ZW1nZXR0ZXIKZnJvbSBpbyBpbXBvcnQgU3RyaW5nSU8KCmZyb20gLiBpbXBvcnQgc2wyZGVjb21waWxlcgpmcm9tIC4gaW1wb3J0IHRlc3RjYXNlZGVjb21waWxlcgpmcm9tIC4gaW1wb3J0IGF0bGRlY29tcGlsZXIKZnJvbSAuIGltcG9ydCBhc3RkdW1wCgpfX2FsbF9fID0gWyJhc3RkdW1wIiwgIm1hZ2ljIiwgInNsMmRlY29tcGlsZXIiLCAidGVzdGNhc2VkZWNvbXBpbGVyIiwgInRyYW5zbGF0ZSIsICJ1dGlsIiwKICAgICAgICAgICAiT3B0aW9ucyIsICJwcHJpbnQiLCAiRGVjb21waWxlciIsICJyZW5weWNvbXBhdCJdCgojIE1haW4gQVBJCgojIE9iamVjdCB0aGF0IGNhcnJpZXMgY29uZmlndXJhYmxlIGRlY29tcGlsYXRpb24gb3B0aW9ucwpjbGFzcyBPcHRpb25zKE9wdGlvbkJhc2UpOgogICAgZGVmIF9faW5pdF9fKHNlbGYsIGluZGVudGF0aW9uPSIgICAgIiwgbG9nPU5vbmUsCiAgICAgICAgICAgICAgICAgdHJhbnNsYXRvcj1Ob25lLCBpbml0X29mZnNldD1GYWxzZSwKICAgICAgICAgICAgICAgICBzbF9jdXN0b21fbmFtZXM9Tm9uZSk6CiAgICAgICAgc3VwZXIoT3B0aW9ucywgc2VsZikuX19pbml0X18oaW5kZW50YXRpb249aW5kZW50YXRpb24sIGxvZz1sb2cpCgogICAgICAgICMgZGVjb21waWxhdGlvbiBvcHRpb25zCiAgICAgICAgc2VsZi50cmFuc2xhdG9yID0gdHJhbnNsYXRvcgogICAgICAgIHNlbGYuaW5pdF9vZmZzZXQgPSBpbml0X29mZnNldAogICAgICAgIHNlbGYuc2xfY3VzdG9tX25hbWVzID0gc2xfY3VzdG9tX25hbWVzCgpkZWYgcHByaW50KG91dF9maWxlLCBhc3QsIG9wdGlvbnM9T3B0aW9ucygpKToKICAgIERlY29tcGlsZXIob3V0X2ZpbGUsIG9wdGlvbnMpLmR1bXAoYXN0KQoKIyBJbXBsZW1lbnRhdGlvbgoKY2xhc3MgRGVjb21waWxlcihEZWNvbXBpbGVyQmFzZSk6CiAgICAiIiIKICAgIEFuIG9iamVjdCB3aGljaCBoYW5kbGVzIHRoZSBkZWNvbXBpbGF0aW9uIG9mIHJlbnB5IGFzdHMgdG8gYSBnaXZlbiBzdHJlYW0KICAgICIiIgoKICAgICMgVGhpcyBkaWN0aW9uYXJ5IGlzIGEgbWFwcGluZyBvZiBDbGFzczogdW5ib3VuZF9tZXRob2QsIHdoaWNoIGlzIHVzZWQgdG8gZGV0ZXJtaW5lCiAgICAjIHdoYXQgbWV0aG9kIHRvIGNhbGwgZm9yIHdoaWNoIGFzdCBjbGFzcwogICAgZGlzcGF0Y2ggPSBEaXNwYXRjaGVyKCkKCiAgICBkZWYgX19pbml0X18oc2VsZiwgb3V0X2ZpbGUsIG9wdGlvbnMpOgogICAgICAgIHN1cGVyKERlY29tcGlsZXIsIHNlbGYpLl9faW5pdF9fKG91dF9maWxlLCBvcHRpb25zKQoKICAgICAgICBzZWxmLnBhaXJlZF93aXRoID0gRmFsc2UKICAgICAgICBzZWxmLnNheV9pbnNpZGVfbWVudSA9IE5vbmUKICAgICAgICBzZWxmLmxhYmVsX2luc2lkZV9tZW51ID0gTm9uZQogICAgICAgIHNlbGYuaW5faW5pdCA9IEZhbHNlCiAgICAgICAgc2VsZi5taXNzaW5nX2luaXQgPSBGYWxzZQogICAgICAgIHNlbGYuaW5pdF9vZmZzZXQgPSAwCiAgICAgICAgc2VsZi5tb3N0X2xpbmVzX2JlaGluZCA9IDAKICAgICAgICBzZWxmLmxhc3RfbGluZXNfYmVoaW5kID0gMAogICAgICAgIHNlbGYuc2Vlbl9sYWJlbCA9IEZhbHNlCiAgICAgICAgc2VsZi5ycHlfZGlyZWN0aXZlX2FyZ3VtZW50cyA9IFtdCgogICAgZGVmIGFkdmFuY2VfdG9fbGluZShzZWxmLCBsaW5lbnVtYmVyKToKICAgICAgICBzZWxmLmxhc3RfbGluZXNfYmVoaW5kID0gbWF4KAogICAgICAgICAgICBzZWxmLmxpbmVudW1iZXIgKyAoMCBpZiBzZWxmLnNraXBfaW5kZW50X3VudGlsX3dyaXRlIGVsc2UgMSkgLSBsaW5lbnVtYmVyLCAwKQogICAgICAgIHNlbGYubW9zdF9saW5lc19iZWhpbmQgPSBtYXgoc2VsZi5sYXN0X2xpbmVzX2JlaGluZCwgc2VsZi5tb3N0X2xpbmVzX2JlaGluZCkKICAgICAgICBzdXBlcihEZWNvbXBpbGVyLCBzZWxmKS5hZHZhbmNlX3RvX2xpbmUobGluZW51bWJlcikKCiAgICBkZWYgc2F2ZV9zdGF0ZShzZWxmKToKICAgICAgICByZXR1cm4gKHN1cGVyKERlY29tcGlsZXIsIHNlbGYpLnNhdmVfc3RhdGUoKSwgc2VsZi5wYWlyZWRfd2l0aCwgc2VsZi5zYXlfaW5zaWRlX21lbnUsCiAgICAgICAgICAgICAgICBzZWxmLmxhYmVsX2luc2lkZV9tZW51LCBzZWxmLmluX2luaXQsIHNlbGYubWlzc2luZ19pbml0LCBzZWxmLm1vc3RfbGluZXNfYmVoaW5kLAogICAgICAgICAgICAgICAgc2VsZi5sYXN0X2xpbmVzX2JlaGluZCwgc2VsZi5zZWVuX2xhYmVsLCBzZWxmLnJweV9kaXJlY3RpdmVfYXJndW1lbnRzKQoKICAgIGRlZiBjb21taXRfc3RhdGUoc2VsZiwgc3RhdGUpOgogICAgICAgIHN1cGVyKERlY29tcGlsZXIsIHNlbGYpLmNvbW1pdF9zdGF0ZShzdGF0ZVswXSkKCiAgICBkZWYgcm9sbGJhY2tfc3RhdGUoc2VsZiwgc3RhdGUpOgogICAgICAgIHNlbGYucGFpcmVkX3dpdGggPSBzdGF0ZVsxXQogICAgICAgIHNlbGYuc2F5X2luc2lkZV9tZW51ID0gc3RhdGVbMl0KICAgICAgICBzZWxmLmxhYmVsX2luc2lkZV9tZW51ID0gc3RhdGVbM10KICAgICAgICBzZWxmLmluX2luaXQgPSBzdGF0ZVs0XQogICAgICAgIHNlbGYubWlzc2luZ19pbml0ID0gc3RhdGVbNV0KICAgICAgICBzZWxmLm1vc3RfbGluZXNfYmVoaW5kID0gc3RhdGVbNl0KICAgICAgICBzZWxmLmxhc3RfbGluZXNfYmVoaW5kID0gc3RhdGVbN10KICAgICAgICBzZWxmLnNlZW5fbGFiZWwgPSBzdGF0ZVs4XQogICAgICAgIHNlbGYucnB5X2RpcmVjdGl2ZV9hcmd1bWVudHMgPSBzdGF0ZVs5XQogICAgICAgIHN1cGVyKERlY29tcGlsZXIsIHNlbGYpLnJvbGxiYWNrX3N0YXRlKHN0YXRlWzBdKQoKICAgIGRlZiBkdW1wKHNlbGYsIGFzdCk6CiAgICAgICAgaWYgc2VsZi5vcHRpb25zLnRyYW5zbGF0b3I6CiAgICAgICAgICAgIHNlbGYub3B0aW9ucy50cmFuc2xhdG9yLnRyYW5zbGF0ZV9kaWFsb2d1ZShhc3QpCgogICAgICAgIGlmIHNlbGYub3B0aW9ucy5pbml0X29mZnNldCBhbmQgaXNpbnN0YW5jZShhc3QsICh0dXBsZSwgbGlzdCkpOgogICAgICAgICAgICBzZWxmLnNldF9iZXN0X2luaXRfb2Zmc2V0KGFzdCkKCiAgICAgICAgIyBza2lwX2luZGVudF91bnRpbF93cml0ZSBhdm9pZHMgYW4gaW5pdGlhbCBibGFuayBsaW5lCiAgICAgICAgc3VwZXIoRGVjb21waWxlciwgc2VsZikuZHVtcChhc3QsIHNraXBfaW5kZW50X3VudGlsX3dyaXRlPVRydWUpCiAgICAgICAgIyBpZiB0aGVyZSdzIGFueXRoaW5nIHdlIHdhbnRlZCB0byB3cml0ZSBvdXQgYnV0IGRpZG4ndCB5ZXQsIGRvIGl0IG5vdwogICAgICAgIGZvciBtIGluIHNlbGYuYmxhbmtfbGluZV9xdWV1ZToKICAgICAgICAgICAgbShOb25lKQogICAgICAgIHNlbGYud3JpdGUoIlxuXG4jIERlY29tcGlsZWQgYnkgdW5ycHljIHt2Mi4wLjR9OiBodHRwczovL2dpdGh1Yi5jb20vQ2Vuc29yZWRVc2VybmFtZS91bnJweWMgbWFzdGVyIDAyLzIzLzI2XG4iKQogICAgICAgIHNlbGYud3JpdGUoIiMgTW9kaWZpZWQgYnkgSm9lTHVybWVsIHdpdGggSU5DRVRPTiBkZWNvZGUsIFBhcmFsbGVsaXNtIGludm9jYXRpb24gcmVncmVzc2lvbiB0byAyLjAuMyB3aGVuIHNpbmdsZSBmaWxlXG4iKQogICAgICAgIGFzc2VydCBub3Qgc2VsZi5taXNzaW5nX2luaXQsICJBIHJlcXVpcmVkIGluaXQsIGluaXQgbGFiZWwsIG9yIHRyYW5zbGF0ZSBibG9jayB3YXMgbWlzc2luZyIKCiAgICBkZWYgcHJpbnRfbm9kZShzZWxmLCBhc3QpOgogICAgICAgICMgaWYgdGhpcyBpcyBhIHNheSBub2RlIHRoYXQgYXBwZWFycyBpbiBhIG1lbnUsIHdlIG5lZWQgdG8gbm90IGFkdmFuY2UgdG8gaXQgYW5kIHNraXAgaXQKICAgICAgICBpZiBpc2luc3RhbmNlKGFzdCwgcmVucHkuYXN0LlNheSk6CiAgICAgICAgICAgIGlmIHNlbGYuaGFuZGxlX3NheV9wb3NzaWJseV9pbnNpZGVfbWVudShhc3QpOgogICAgICAgICAgICAgICAgcmV0dXJuCgogICAgICAgICMgV2Ugc3BlY2lhbC1jYXNlIGxpbmUgYWR2YW5jZW1lbnQgZm9yIHNvbWUgdHlwZXMgaW4gdGhlaXIgcHJpbnQKICAgICAgICAjIG1ldGhvZHMsIHNvIGRvbid0IGFkdmFuY2UgbGluZXMgZm9yIHRoZW0gaGVyZS4KICAgICAgICBpZiBoYXNhdHRyKGFzdCwgJ2xpbmVudW1iZXInKSBhbmQgbm90IGlzaW5zdGFuY2UoCiAgICAgICAgICAgICAgICBhc3QsIChyZW5weS5hc3QuVHJhbnNsYXRlU3RyaW5nLCByZW5weS5hc3QuV2l0aCwgcmVucHkuYXN0LkxhYmVsLAogICAgICAgICAgICAgICAgICAgICAgcmVucHkuYXN0LlBhc3MsIHJlbnB5LmFzdC5SZXR1cm4pCiAgICAgICAgICAgICAgICApOgogICAgICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShhc3QubGluZW51bWJlcikKCiAgICAgICAgc2VsZi5kaXNwYXRjaC5nZXQodHlwZShhc3QpLCB0eXBlKHNlbGYpLnByaW50X3Vua25vd24pKHNlbGYsIGFzdCkKCiAgICAjIEFUTCBzdWJkZWNvbXBpbGVyIGhvb2sKCiAgICBkZWYgcHJpbnRfYXRsKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5saW5lbnVtYmVyID0gYXRsZGVjb21waWxlci5wcHJpbnQoCiAgICAgICAgICAgIHNlbGYub3V0X2ZpbGUsIGFzdCwgc2VsZi5vcHRpb25zLAogICAgICAgICAgICBzZWxmLmluZGVudF9sZXZlbCwgc2VsZi5saW5lbnVtYmVyLCBzZWxmLnNraXBfaW5kZW50X3VudGlsX3dyaXRlCiAgICAgICAgKQogICAgICAgIHNlbGYuc2tpcF9pbmRlbnRfdW50aWxfd3JpdGUgPSBGYWxzZQoKICAgICMgRGlzcGxheWFibGUgcmVsYXRlZCBmdW5jdGlvbnMKCiAgICBkZWYgcHJpbnRfaW1zcGVjKHNlbGYsIGltc3BlYyk6CiAgICAgICAgaWYgaW1zcGVjWzFdIGlzIG5vdCBOb25lOgogICAgICAgICAgICBiZWdpbiA9IGYnZXhwcmVzc2lvbiB7aW1zcGVjWzFdfScKICAgICAgICBlbHNlOgogICAgICAgICAgICBiZWdpbiA9ICIgIi5qb2luKGltc3BlY1swXSkKCiAgICAgICAgd29yZHMgPSBXb3JkQ29uY2F0ZW5hdG9yKGJlZ2luIGFuZCBiZWdpblstMV0gIT0gJyAnLCBUcnVlKQogICAgICAgIGlmIGltc3BlY1syXSBpcyBub3QgTm9uZToKICAgICAgICAgICAgd29yZHMuYXBwZW5kKGYnYXMge2ltc3BlY1syXX0nKQoKICAgICAgICBpZiBsZW4oaW1zcGVjWzZdKSA+IDA6CiAgICAgICAgICAgIHdvcmRzLmFwcGVuZChmJ2JlaGluZCB7IiwgIi5qb2luKGltc3BlY1s2XSl9JykKCiAgICAgICAgaWYgaXNpbnN0YW5jZShpbXNwZWNbNF0sIHN0cik6CiAgICAgICAgICAgIHdvcmRzLmFwcGVuZChmJ29ubGF5ZXIge2ltc3BlY1s0XX0nKQoKICAgICAgICBpZiBpbXNwZWNbNV0gaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHdvcmRzLmFwcGVuZChmJ3pvcmRlciB7aW1zcGVjWzVdfScpCgogICAgICAgIGlmIGxlbihpbXNwZWNbM10pID4gMDoKICAgICAgICAgICAgd29yZHMuYXBwZW5kKGYnYXQgeyIsICIuam9pbihpbXNwZWNbM10pfScpCgogICAgICAgIHNlbGYud3JpdGUoYmVnaW4gKyB3b3Jkcy5qb2luKCkpCiAgICAgICAgcmV0dXJuIHdvcmRzLm5lZWRzX3NwYWNlCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5JbWFnZSkKICAgIGRlZiBwcmludF9pbWFnZShzZWxmLCBhc3QpOgogICAgICAgIHNlbGYucmVxdWlyZV9pbml0KCkKICAgICAg"
        <nul set /p="ICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZShmJ2ltYWdlIHsiICIuam9pbihhc3QuaW1nbmFtZSl9JykKICAgICAgICBpZiBhc3QuY29kZSBpcyBub3QgTm9uZToKICAgICAgICAgICAgc2VsZi53cml0ZShmJyA9IHthc3QuY29kZS5zb3VyY2V9JykKICAgICAgICBlbHNlOgogICAgICAgICAgICBpZiBhc3QuYXRsIGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgc2VsZi53cml0ZSgiOiIpCiAgICAgICAgICAgICAgICBzZWxmLnByaW50X2F0bChhc3QuYXRsKQoKICAgIEBkaXNwYXRjaChyZW5weS5hc3QuVHJhbnNmb3JtKQogICAgZGVmIHByaW50X3RyYW5zZm9ybShzZWxmLCBhc3QpOgogICAgICAgIHNlbGYucmVxdWlyZV9pbml0KCkKICAgICAgICBzZWxmLmluZGVudCgpCgogICAgICAgICMgSWYgd2UgaGF2ZSBhbiBpbXBsaWNpdCBpbml0IGJsb2NrIHdpdGggYSBub24tZGVmYXVsdCBwcmlvcml0eSwgd2UgbmVlZCB0byBzdG9yZSB0aGUKICAgICAgICAjIHByaW9yaXR5IGhlcmUuCiAgICAgICAgcHJpb3JpdHkgPSAiIgogICAgICAgIGlmIGlzaW5zdGFuY2Uoc2VsZi5wYXJlbnQsIHJlbnB5LmFzdC5Jbml0KToKICAgICAgICAgICAgaW5pdCA9IHNlbGYucGFyZW50CiAgICAgICAgICAgIGlmIChpbml0LnByaW9yaXR5ICE9IHNlbGYuaW5pdF9vZmZzZXQKICAgICAgICAgICAgICAgICAgICBhbmQgbGVuKGluaXQuYmxvY2spID09IDEKICAgICAgICAgICAgICAgICAgICBhbmQgbm90IHNlbGYuc2hvdWxkX2NvbWVfYmVmb3JlKGluaXQsIGFzdCkpOgogICAgICAgICAgICAgICAgcHJpb3JpdHkgPSBmJyB7aW5pdC5wcmlvcml0eSAtIHNlbGYuaW5pdF9vZmZzZXR9JwogICAgICAgIHNlbGYud3JpdGUoZid0cmFuc2Zvcm17cHJpb3JpdHl9IHthc3QudmFybmFtZX0nKQogICAgICAgIGlmIGFzdC5wYXJhbWV0ZXJzIGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKHJlY29uc3RydWN0X3BhcmFtaW5mbyhhc3QucGFyYW1ldGVycykpCgogICAgICAgICMgYXRsIGF0dHJpYnV0ZTogc2luY2UgNi4xMAogICAgICAgIGlmIGFzdC5hdGwgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHNlbGYud3JpdGUoIjoiKQogICAgICAgICAgICBzZWxmLnByaW50X2F0bChhc3QuYXRsKQoKICAgICMgRGlyZWN0aW5nIHJlbGF0ZWQgZnVuY3Rpb25zCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5TaG93KQogICAgZGVmIHByaW50X3Nob3coc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgic2hvdyAiKQogICAgICAgIG5lZWRzX3NwYWNlID0gc2VsZi5wcmludF9pbXNwZWMoYXN0Lmltc3BlYykKCiAgICAgICAgaWYgc2VsZi5wYWlyZWRfd2l0aDoKICAgICAgICAgICAgaWYgbmVlZHNfc3BhY2U6CiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCIgIikKICAgICAgICAgICAgc2VsZi53cml0ZShmJ3dpdGgge3NlbGYucGFpcmVkX3dpdGh9JykKICAgICAgICAgICAgc2VsZi5wYWlyZWRfd2l0aCA9IFRydWUKCiAgICAgICAgIyBhdGwgYXR0cmlidXRlOiBzaW5jZSA2LjEwCiAgICAgICAgaWYgYXN0LmF0bCBpcyBub3QgTm9uZToKICAgICAgICAgICAgc2VsZi53cml0ZSgiOiIpCiAgICAgICAgICAgIHNlbGYucHJpbnRfYXRsKGFzdC5hdGwpCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5TaG93TGF5ZXIpCiAgICBkZWYgcHJpbnRfc2hvd2xheWVyKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoZidzaG93IGxheWVyIHthc3QubGF5ZXJ9JykKCiAgICAgICAgaWYgYXN0LmF0X2xpc3Q6CiAgICAgICAgICAgIHNlbGYud3JpdGUoZicgYXQgeyIsICIuam9pbihhc3QuYXRfbGlzdCl9JykKCiAgICAgICAgaWYgYXN0LmF0bCBpcyBub3QgTm9uZToKICAgICAgICAgICAgc2VsZi53cml0ZSgiOiIpCiAgICAgICAgICAgIHNlbGYucHJpbnRfYXRsKGFzdC5hdGwpCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5TY2VuZSkKICAgIGRlZiBwcmludF9zY2VuZShzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCJzY2VuZSIpCgogICAgICAgIGlmIGFzdC5pbXNwZWMgaXMgTm9uZToKICAgICAgICAgICAgaWYgaXNpbnN0YW5jZShhc3QubGF5ZXIsIHN0cik6CiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKGYnIG9ubGF5ZXIge2FzdC5sYXllcn0nKQogICAgICAgICAgICBuZWVkc19zcGFjZSA9IFRydWUKICAgICAgICBlbHNlOgogICAgICAgICAgICBzZWxmLndyaXRlKCIgIikKICAgICAgICAgICAgbmVlZHNfc3BhY2UgPSBzZWxmLnByaW50X2ltc3BlYyhhc3QuaW1zcGVjKQoKICAgICAgICBpZiBzZWxmLnBhaXJlZF93aXRoOgogICAgICAgICAgICBpZiBuZWVkc19zcGFjZToKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoIiAiKQogICAgICAgICAgICBzZWxmLndyaXRlKGYnd2l0aCB7c2VsZi5wYWlyZWRfd2l0aH0nKQogICAgICAgICAgICBzZWxmLnBhaXJlZF93aXRoID0gVHJ1ZQoKICAgICAgICAjIGF0bCBhdHRyaWJ1dGU6IHNpbmNlIDYuMTAKICAgICAgICBpZiBhc3QuYXRsIGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKCI6IikKICAgICAgICAgICAgc2VsZi5wcmludF9hdGwoYXN0LmF0bCkKCiAgICBAZGlzcGF0Y2gocmVucHkuYXN0LkhpZGUpCiAgICBkZWYgcHJpbnRfaGlkZShzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCJoaWRlICIpCiAgICAgICAgbmVlZHNfc3BhY2UgPSBzZWxmLnByaW50X2ltc3BlYyhhc3QuaW1zcGVjKQogICAgICAgIGlmIHNlbGYucGFpcmVkX3dpdGg6CiAgICAgICAgICAgIGlmIG5lZWRzX3NwYWNlOgogICAgICAgICAgICAgICAgc2VsZi53cml0ZSgiICIpCiAgICAgICAgICAgIHNlbGYud3JpdGUoZid3aXRoIHtzZWxmLnBhaXJlZF93aXRofScpCiAgICAgICAgICAgIHNlbGYucGFpcmVkX3dpdGggPSBUcnVlCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5XaXRoKQogICAgZGVmIHByaW50X3dpdGgoc2VsZiwgYXN0KToKICAgICAgICAjIHRoZSAncGFpcmVkJyBhdHRyaWJ1dGUgaW5kaWNhdGVzIHRoYXQgdGhpcyB3aXRoCiAgICAgICAgIyBhbmQgd2l0aCBub2RlIGFmdGVyd2FyZHMgYXJlIHBhcnQgb2YgYSBwb3N0Zml4CiAgICAgICAgIyB3aXRoIHN0YXRlbWVudC4gZGV0ZWN0IHRoaXMgYW5kIHByb2Nlc3MgaXQgcHJvcGVybHkKICAgICAgICBpZiBhc3QucGFpcmVkIGlzIG5vdCBOb25lOgogICAgICAgICAgICAjIFNhbml0eSBjaGVjay4gY2hlY2sgaWYgdGhlcmUncyBhIG1hdGNoaW5nIHdpdGggc3RhdGVtZW50IHR3byBub2RlcyBmdXJ0aGVyCiAgICAgICAgICAgIGlmIG5vdCAoaXNpbnN0YW5jZShzZWxmLmJsb2NrW3NlbGYuaW5kZXggKyAyXSwgcmVucHkuYXN0LldpdGgpCiAgICAgICAgICAgICAgICAgICAgYW5kIHNlbGYuYmxvY2tbc2VsZi5pbmRleCArIDJdLmV4cHIgPT0gYXN0LnBhaXJlZCk6CiAgICAgICAgICAgICAgICByYWlzZSBFeGNlcHRpb24oZidVbm1hdGNoZWQgcGFpcmVkIHdpdGgge3NlbGYucGFpcmVkX3dpdGghcn0gIT0ge2FzdC5leHByIXJ9JykKCiAgICAgICAgICAgIHNlbGYucGFpcmVkX3dpdGggPSBhc3QucGFpcmVkCgogICAgICAgICMgcGFpcmVkX3dpdGggYXR0cmlidXRlIHNpbmNlIDYuNy4xCiAgICAgICAgZWxpZiBzZWxmLnBhaXJlZF93aXRoOgogICAgICAgICAgICAjIENoZWNrIGlmIGl0IHdhcyBjb25zdW1lZCBieSBhIHNob3cvc2NlbmUgc3RhdGVtZW50CiAgICAgICAgICAgIGlmIHNlbGYucGFpcmVkX3dpdGggaXMgbm90IFRydWU6CiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKGYnIHdpdGgge2FzdC5leHByfScpCiAgICAgICAgICAgIHNlbGYucGFpcmVkX3dpdGggPSBGYWxzZQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYuYWR2YW5jZV90b19saW5lKGFzdC5saW5lbnVtYmVyKQogICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgIHNlbGYud3JpdGUoZid3aXRoIHthc3QuZXhwcn0nKQogICAgICAgICAgICBzZWxmLnBhaXJlZF93aXRoID0gRmFsc2UKCiAgICBAZGlzcGF0Y2gocmVucHkuYXN0LkNhbWVyYSkKICAgIGRlZiBwcmludF9jYW1lcmEoc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgiY2FtZXJhIikKCiAgICAgICAgaWYgYXN0LmxheWVyICE9ICJtYXN0ZXIiOgogICAgICAgICAgICBzZWxmLndyaXRlKGYnIHthc3QubGF5ZXJ9JykKCiAgICAgICAgaWYgYXN0LmF0X2xpc3Q6CiAgICAgICAgICAgIHNlbGYud3JpdGUoZicgYXQgeyIsICIuam9pbihhc3QuYXRfbGlzdCl9JykKCiAgICAgICAgaWYgYXN0LmF0bCBpcyBub3QgTm9uZToKICAgICAgICAgICAgc2VsZi53cml0ZSgiOiIpCiAgICAgICAgICAgIHNlbGYucHJpbnRfYXRsKGFzdC5hdGwpCgogICAgIyBGbG93IGNvbnRyb2wKCiAgICBAZGlzcGF0Y2gocmVucHkuYXN0LkxhYmVsKQogICAgZGVmIHByaW50X2xhYmVsKHNlbGYsIGFzdCk6CiAgICAgICAgIyByZWNvcmQgdGhhdCB3ZSd2ZSBzZWVuIGxhYmVscyBpbiB0aGlzIHNjcmlwdCBmaWxlLCBhbmQgY2Fubm90IHN0cmlwIHRoZSBmaW5hbCByZXR1cm4KICAgICAgICBzZWxmLnNlZW5fbGFiZWwgPSBUcnVlCgogICAgICAgICMgSWYgYSBDYWxsIGJsb2NrIHByZWNlZGVkIHVzLCBpdCBwcmludGVkIHVzIGFzICJmcm9tIgogICAgICAgIGlmIChzZWxmLmluZGV4IGFuZCBpc2luc3RhbmNlKHNlbGYuYmxvY2tbc2VsZi5pbmRleCAtIDFdLCByZW5weS5hc3QuQ2FsbCkpOgogICAgICAgICAgICByZXR1cm4KCiAgICAgICAgIyBTZWUgaWYgd2UncmUgdGhlIGxhYmVsIGZvciBhIG1lbnUsIHJhdGhlciB0aGFuIGEgc3RhbmRhbG9uZSBsYWJlbC4KICAgICAgICBpZiBub3QgYXN0LmJsb2NrIGFuZCBhc3QucGFyYW1ldGVycyBpcyBOb25lOgogICAgICAgICAgICByZW1haW5pbmdfYmxvY2tzID0gbGVuKHNlbGYuYmxvY2spIC0gc2VsZi5pbmRleAogICAgICAgICAgICBpZiByZW1haW5pbmdfYmxvY2tzID4gMToKICAgICAgICAgICAgICAgICMgTGFiZWwgZm9sbG93ZWQgYnkgYSBtZW51CiAgICAgICAgICAgICAgICBuZXh0X2FzdCA9IHNlbGYuYmxvY2tbc2VsZi5pbmRleCArIDFdCiAgICAgICAgICAgICAgICBpZiAoaXNpbnN0YW5jZShuZXh0X2FzdCwgcmVucHkuYXN0Lk1lbnUpCiAgICAgICAgICAgICAgICAgICAgICAgIGFuZCBuZXh0X2FzdC5saW5lbnVtYmVyID09IGFzdC5saW5lbnVtYmVyKToKICAgICAgICAgICAgICAgICAgICBzZWxmLmxhYmVsX2luc2lkZV9tZW51ID0gYXN0CiAgICAgICAgICAgICAgICAgICAgcmV0dXJuCgogICAgICAgICAgICBpZiByZW1haW5pbmdfYmxvY2tzID4gMjoKICAgICAgICAgICAgICAgICMgTGFiZWwsIGZvbGxvd2VkIGJ5IGEgc2F5LCBmb2xsb3dlZCBieSBhIG1lbnUKICAgICAgICAgICAgICAgIG5leHRfbmV4dF9hc3QgPSBzZWxmLmJsb2NrW3NlbGYuaW5kZXggKyAyXQogICAgICAgICAgICAgICAgaWYgKGlzaW5zdGFuY2UobmV4dF9hc3QsIHJlbnB5LmFzdC5TYXkpCiAgICAgICAgICAgICAgICAgICAgICAgIGFuZCBpc2luc3RhbmNlKG5leHRfbmV4dF9hc3QsIHJlbnB5LmFzdC5NZW51KQogICAgICAgICAgICAgICAgICAgICAgICBhbmQgbmV4dF9uZXh0X2FzdC5saW5lbnVtYmVyID09IGFzdC5saW5lbnVtYmVy"
        <nul set /p="CiAgICAgICAgICAgICAgICAgICAgICAgIGFuZCBzZWxmLnNheV9iZWxvbmdzX3RvX21lbnUobmV4dF9hc3QsIG5leHRfbmV4dF9hc3QpKToKCiAgICAgICAgICAgICAgICAgICAgc2VsZi5sYWJlbF9pbnNpZGVfbWVudSA9IGFzdAogICAgICAgICAgICAgICAgICAgIHJldHVybgoKICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShhc3QubGluZW51bWJlcikKICAgICAgICBzZWxmLmluZGVudCgpCgogICAgICAgICMgSXQncyBwb3NzaWJsZSB0aGF0IHdlJ3JlIGFuICJpbml0IGxhYmVsIiwgbm90IGEgcmVndWxhciBsYWJlbC4gVGhlcmUncyBubyB3YXkgdG8ga25vdwogICAgICAgICMgaWYgd2UgYXJlIHVudGlsIHdlIHBhcnNlIG91ciBjaGlsZHJlbiwgc28gdGVtcG9yYXJpbHkgcmVkaXJlY3QgYWxsIG9mIG91ciBvdXRwdXQgdW50aWwKICAgICAgICAjIHRoYXQncyBkb25lLCBzbyB0aGF0IHdlIGNhbiBzcXVlZXplIGluIGFuICJpbml0ICIgaWYgd2UgYXJlLgogICAgICAgIG91dF9maWxlID0gc2VsZi5vdXRfZmlsZQogICAgICAgIHNlbGYub3V0X2ZpbGUgPSBTdHJpbmdJTygpCiAgICAgICAgbWlzc2luZ19pbml0ID0gc2VsZi5taXNzaW5nX2luaXQKICAgICAgICBzZWxmLm1pc3NpbmdfaW5pdCA9IEZhbHNlCiAgICAgICAgdHJ5OgogICAgICAgICAgICBzZWxmLndyaXRlKGYnbGFiZWwge2FzdC5uYW1lfXtyZWNvbnN0cnVjdF9wYXJhbWluZm8oYXN0LnBhcmFtZXRlcnMpfScKICAgICAgICAgICAgICAgICAgICAgICBmJ3siIGhpZGUiIGlmIGFzdC5oaWRlIGVsc2UgIiJ9OicpCiAgICAgICAgICAgIHNlbGYucHJpbnRfbm9kZXMoYXN0LmJsb2NrLCAxKQogICAgICAgIGZpbmFsbHk6CiAgICAgICAgICAgIGlmIHNlbGYubWlzc2luZ19pbml0OgogICAgICAgICAgICAgICAgb3V0X2ZpbGUud3JpdGUoImluaXQgIikKICAgICAgICAgICAgc2VsZi5taXNzaW5nX2luaXQgPSBtaXNzaW5nX2luaXQKICAgICAgICAgICAgb3V0X2ZpbGUud3JpdGUoc2VsZi5vdXRfZmlsZS5nZXR2YWx1ZSgpKQogICAgICAgICAgICBzZWxmLm91dF9maWxlID0gb3V0X2ZpbGUKCiAgICBAZGlzcGF0Y2gocmVucHkuYXN0Lkp1bXApCiAgICBkZWYgcHJpbnRfanVtcChzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKGYnanVtcCB7ImV4cHJlc3Npb24gIiBpZiBhc3QuZXhwcmVzc2lvbiBlbHNlICIifXthc3QudGFyZ2V0fScpCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5DYWxsKQogICAgZGVmIHByaW50X2NhbGwoc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgd29yZHMgPSBXb3JkQ29uY2F0ZW5hdG9yKEZhbHNlKQogICAgICAgIHdvcmRzLmFwcGVuZCgiY2FsbCIpCiAgICAgICAgaWYgYXN0LmV4cHJlc3Npb246CiAgICAgICAgICAgIHdvcmRzLmFwcGVuZCgiZXhwcmVzc2lvbiIpCiAgICAgICAgd29yZHMuYXBwZW5kKGFzdC5sYWJlbCkKCiAgICAgICAgaWYgYXN0LmFyZ3VtZW50cyBpcyBub3QgTm9uZToKICAgICAgICAgICAgaWYgYXN0LmV4cHJlc3Npb246CiAgICAgICAgICAgICAgICB3b3Jkcy5hcHBlbmQoInBhc3MiKQogICAgICAgICAgICB3b3Jkcy5hcHBlbmQocmVjb25zdHJ1Y3RfYXJnaW5mbyhhc3QuYXJndW1lbnRzKSkKCiAgICAgICAgIyBXZSBkb24ndCBoYXZlIHRvIGNoZWNrIGlmIHRoZXJlJ3MgZW5vdWdoIGVsZW1lbnRzIGhlcmUsCiAgICAgICAgIyBzaW5jZSBhIExhYmVsIG9yIGEgUGFzcyBpcyBhbHdheXMgZW1pdHRlZCBhZnRlciBhIENhbGwuCiAgICAgICAgbmV4dF9ibG9jayA9IHNlbGYuYmxvY2tbc2VsZi5pbmRleCArIDFdCiAgICAgICAgaWYgaXNpbnN0YW5jZShuZXh0X2Jsb2NrLCByZW5weS5hc3QuTGFiZWwpOgogICAgICAgICAgICB3b3Jkcy5hcHBlbmQoZidmcm9tIHtuZXh0X2Jsb2NrLm5hbWV9JykKCiAgICAgICAgc2VsZi53cml0ZSh3b3Jkcy5qb2luKCkpCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5SZXR1cm4pCiAgICBkZWYgcHJpbnRfcmV0dXJuKHNlbGYsIGFzdCk6CiAgICAgICAgaWYgKGFzdC5leHByZXNzaW9uIGlzIE5vbmUKICAgICAgICAgICAgICAgIGFuZCBzZWxmLnBhcmVudCBpcyBOb25lCiAgICAgICAgICAgICAgICBhbmQgc2VsZi5pbmRleCArIDEgPT0gbGVuKHNlbGYuYmxvY2spCiAgICAgICAgICAgICAgICBhbmQgc2VsZi5pbmRleAogICAgICAgICAgICAgICAgYW5kICgKICAgICAgICAgICAgICAgICAgICBhc3QubGluZW51bWJlciA9PSBzZWxmLmJsb2NrW3NlbGYuaW5kZXggLSAxXS5saW5lbnVtYmVyIG9yCiAgICAgICAgICAgICAgICAgICAgaXNpbnN0YW5jZShzZWxmLmJsb2NrW3NlbGYuaW5kZXggLSAxXSwgKHJlbnB5LmFzdC5SZXR1cm4sIHJlbnB5LmFzdC5KdW1wKSkgb3IKICAgICAgICAgICAgICAgICAgICBub3Qgc2VsZi5zZWVuX2xhYmVsCiAgICAgICAgICAgICAgICAgICAgKQogICAgICAgICAgICAgICAgKToKICAgICAgICAgICAgIyBBcyBvZiBSZW4nUHkgY29tbWl0IDM1NmM2ZTM0LCBhIHJldHVybiBzdGF0ZW1lbnQgaXMgYWRkZWQgdG8KICAgICAgICAgICAgIyB0aGUgZW5kIG9mIGVhY2ggcnB5YyBmaWxlLiBEb24ndCBpbmNsdWRlIHRoaXMgaW4gdGhlIHNvdXJjZS4KICAgICAgICAgICAgIyBBcyBvZiBSZW4nUHkgY29tbWl0IGUwMmMwYTkgd2UgY2FuJ3QgZGV0ZWN0IGlmIHRoZXNlIHJldHVybiBzdGF0ZW1lbnRzCiAgICAgICAgICAgICMgYXJlIGF1dG9tYXRpY2FsbHkgZ2VuZXJhdGVkIGFueW1vcmUsIHNvIG5vdyB3ZSBhdXRvLXN0cmlwIHRoZW0gaWYKICAgICAgICAgICAgIyB0aGVyZSB3YXMgYSByZXR1cm4gc3RhdGVtZW50IGJlZm9yZSB0aGlzIG9uZSwgYW4gdW5jb25kaXRpb25hbCBqdW1wLCBvcgogICAgICAgICAgICAjIGlmIHRoZXJlIHdlcmUgbm8gbGFiZWxzIGluIHRoaXMgZmlsZSBzbyB0aGVyZSB3b3VsZG4ndCBiZSBhbnkgc2NyaXB0IGV4ZWN1dGlvbiBhbnl3YXkuCiAgICAgICAgICAgIHJldHVybgoKICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShhc3QubGluZW51bWJlcikKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgicmV0dXJuIikKCiAgICAgICAgaWYgYXN0LmV4cHJlc3Npb24gaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHNlbGYud3JpdGUoZicge2FzdC5leHByZXNzaW9ufScpCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5JZikKICAgIGRlZiBwcmludF9pZihzZWxmLCBhc3QpOgogICAgICAgIHN0YXRlbWVudCA9IEZpcnN0KCJpZiIsICJlbGlmIikKCiAgICAgICAgZm9yIGksIChjb25kaXRpb24sIGJsb2NrKSBpbiBlbnVtZXJhdGUoYXN0LmVudHJpZXMpOgogICAgICAgICAgICAjIFRoZSB1bmljb2RlIHN0cmluZyAiVHJ1ZSIgaXMgdXNlZCBhcyB0aGUgY29uZGl0aW9uIGZvciBlbHNlOi4KICAgICAgICAgICAgIyBCdXQgaWYgaXQncyBhbiBhY3R1YWwgZXhwcmVzc2lvbiwgaXQncyBhIHJlbnB5LmFzdC5QeUV4cHIKICAgICAgICAgICAgaWYgKGkgKyAxKSA9PSBsZW4oYXN0LmVudHJpZXMpIGFuZCBub3QgaXNpbnN0YW5jZShjb25kaXRpb24sICgKICAgICAgICAgICAgICAgICAgICByZW5weS5hc3QuUHlFeHByLCByZW5weS5hc3RzdXBwb3J0LlB5RXhwcikpOgogICAgICAgICAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgICAgICAgICAgc2VsZi53cml0ZSgiZWxzZToiKQogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgaWYgKGhhc2F0dHIoY29uZGl0aW9uLCAnbGluZW51bWJlcicpKToKICAgICAgICAgICAgICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShjb25kaXRpb24ubGluZW51bWJlcikKICAgICAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoZid7c3RhdGVtZW50KCl9IHtjb25kaXRpb259OicpCgogICAgICAgICAgICBzZWxmLnByaW50X25vZGVzKGJsb2NrLCAxKQoKICAgIEBkaXNwYXRjaChyZW5weS5hc3QuV2hpbGUpCiAgICBkZWYgcHJpbnRfd2hpbGUoc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZShmJ3doaWxlIHthc3QuY29uZGl0aW9ufTonKQoKICAgICAgICBzZWxmLnByaW50X25vZGVzKGFzdC5ibG9jaywgMSkKCiAgICBAZGlzcGF0Y2gocmVucHkuYXN0LlBhc3MpCiAgICBkZWYgcHJpbnRfcGFzcyhzZWxmLCBhc3QpOgogICAgICAgIGlmIChzZWxmLmluZGV4IGFuZCBpc2luc3RhbmNlKHNlbGYuYmxvY2tbc2VsZi5pbmRleCAtIDFdLCByZW5weS5hc3QuQ2FsbCkpOgogICAgICAgICAgICByZXR1cm4KCiAgICAgICAgaWYgKHNlbGYuaW5kZXggPiAxCiAgICAgICAgICAgICAgICBhbmQgaXNpbnN0YW5jZShzZWxmLmJsb2NrW3NlbGYuaW5kZXggLSAyXSwgcmVucHkuYXN0LkNhbGwpCiAgICAgICAgICAgICAgICBhbmQgaXNpbnN0YW5jZShzZWxmLmJsb2NrW3NlbGYuaW5kZXggLSAxXSwgcmVucHkuYXN0LkxhYmVsKQogICAgICAgICAgICAgICAgYW5kIHNlbGYuYmxvY2tbc2VsZi5pbmRleCAtIDJdLmxpbmVudW1iZXIgPT0gYXN0LmxpbmVudW1iZXIpOgogICAgICAgICAgICByZXR1cm4KCiAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2xpbmUoYXN0LmxpbmVudW1iZXIpCiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoInBhc3MiKQoKICAgIGRlZiBzaG91bGRfY29tZV9iZWZvcmUoc2VsZiwgZmlyc3QsIHNlY29uZCk6CiAgICAgICAgcmV0dXJuIGZpcnN0LmxpbmVudW1iZXIgPCBzZWNvbmQubGluZW51bWJlcgoKICAgIGRlZiByZXF1aXJlX2luaXQoc2VsZik6CiAgICAgICAgaWYgbm90IHNlbGYuaW5faW5pdDoKICAgICAgICAgICAgc2VsZi5taXNzaW5nX2luaXQgPSBUcnVlCgogICAgZGVmIHNldF9iZXN0X2luaXRfb2Zmc2V0KHNlbGYsIG5vZGVzKToKICAgICAgICB2b3RlcyA9IHt9CiAgICAgICAgZm9yIGFzdCBpbiBub2RlczoKICAgICAgICAgICAgaWYgbm90IGlzaW5zdGFuY2UoYXN0LCByZW5weS5hc3QuSW5pdCk6CiAgICAgICAgICAgICAgICBjb250aW51ZQogICAgICAgICAgICBvZmZzZXQgPSBhc3QucHJpb3JpdHkKICAgICAgICAgICAgIyBLZWVwIHRoaXMgYmxvY2sgaW4gc3luYyB3aXRoIHByaW50X2luaXQKICAgICAgICAgICAgaWYgbGVuKGFzdC5ibG9jaykgPT0gMSBhbmQgbm90IHNlbGYuc2hvdWxkX2NvbWVfYmVmb3JlKGFzdCwgYXN0LmJsb2NrWzBdKToKICAgICAgICAgICAgICAgIGlmIGlzaW5zdGFuY2UoYXN0LmJsb2NrWzBdLCByZW5weS5hc3QuU2NyZWVuKToKICAgICAgICAgICAgICAgICAgICBvZmZzZXQgLT0gLTUwMAogICAgICAgICAgICAgICAgZWxpZiBpc2luc3RhbmNlKGFzdC5ibG9ja1swXSwgcmVucHkuYXN0LlRlc3RjYXNlKToKICAgICAgICAgICAgICAgICAgICBvZmZzZXQgLT0gNTAwCiAgICAgICAgICAgICAgICBlbGlmIGlzaW5zdGFuY2UoYXN0LmJsb2NrWzBdLCByZW5weS5hc3QuSW1hZ2UpOgogICAgICAgICAgICAgICAgICAgIG9mZnNldCAtPSA1MDAKICAgICAgICAgICAgdm90ZXNbb2Zmc2V0XSA9IHZvdGVzLmdldChvZmZzZXQsIDApICsgMQogICAgICAgIGlmIHZvdGVzOgogICAgICAgICAgICB3aW5uZXIgPSBtYXgodm90ZXMsIGtleT12b3Rlcy5nZXQpCiAgICAgICAgICAgICMgSXQncyBvbmx5IHdvcnRoIHNldHRpbmcgYW4gaW5pdCBvZmZzZXQgaWYgaXQgd291bGQgc2F2ZQogICAgICAgICAgICAjIG1vcmUgdGhh"
        <nul set /p="biBvbmUgcHJpb3JpdHkgc3BlY2lmaWNhdGlvbiB2ZXJzdXMgbm90IHNldHRpbmcgb25lLgogICAgICAgICAgICBpZiB2b3Rlcy5nZXQoMCwgMCkgKyAxIDwgdm90ZXNbd2lubmVyXToKICAgICAgICAgICAgICAgIHNlbGYuc2V0X2luaXRfb2Zmc2V0KHdpbm5lcikKCiAgICBkZWYgc2V0X2luaXRfb2Zmc2V0KHNlbGYsIG9mZnNldCk6CiAgICAgICAgZGVmIGRvX3NldF9pbml0X29mZnNldChsaW5lbnVtYmVyKToKICAgICAgICAgICAgIyBpZiB3ZSBnb3QgdG8gdGhlIGVuZCBvZiB0aGUgZmlsZSBhbmQgaGF2ZW4ndCBlbWl0dGVkIHRoaXMgeWV0LAogICAgICAgICAgICAjIGRvbid0IGJvdGhlciwgc2luY2UgaXQgb25seSBhcHBsaWVzIHRvIHN0dWZmIGJlbG93IGl0LgogICAgICAgICAgICBpZiBsaW5lbnVtYmVyIGlzIE5vbmUgb3IgbGluZW51bWJlciAtIHNlbGYubGluZW51bWJlciA8PSAxIG9yIHNlbGYuaW5kZW50X2xldmVsOgogICAgICAgICAgICAgICAgcmV0dXJuIFRydWUKICAgICAgICAgICAgaWYgb2Zmc2V0ICE9IHNlbGYuaW5pdF9vZmZzZXQ6CiAgICAgICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKGYnaW5pdCBvZmZzZXQgPSB7b2Zmc2V0fScpCiAgICAgICAgICAgICAgICBzZWxmLmluaXRfb2Zmc2V0ID0gb2Zmc2V0CiAgICAgICAgICAgIHJldHVybiBGYWxzZQoKICAgICAgICBzZWxmLmRvX3doZW5fYmxhbmtfbGluZShkb19zZXRfaW5pdF9vZmZzZXQpCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5Jbml0KQogICAgZGVmIHByaW50X2luaXQoc2VsZiwgYXN0KToKICAgICAgICBpbl9pbml0ID0gc2VsZi5pbl9pbml0CiAgICAgICAgc2VsZi5pbl9pbml0ID0gVHJ1ZQogICAgICAgIHRyeToKICAgICAgICAgICAgIyBBIGJ1bmNoIG9mIHN0YXRlbWVudHMgY2FuIGhhdmUgaW1wbGljaXQgaW5pdCBibG9ja3MKICAgICAgICAgICAgIyBEZWZpbmUgaGFzIGEgZGVmYXVsdCBwcmlvcml0eSBvZiAwLCBzY3JlZW4gb2YgLTUwMCBhbmQgaW1hZ2Ugb2YgOTkwCiAgICAgICAgICAgICMgS2VlcCB0aGlzIGJsb2NrIGluIHN5bmMgd2l0aCBzZXRfYmVzdF9pbml0X29mZnNldAogICAgICAgICAgICAjIFRPRE8gbWVyZ2UgdGhpcyBhbmQgcmVxdWlyZV9pbml0IGludG8gYW5vdGhlciBkZWNvcmF0b3Igb3Igc29tZXRoaW5nCiAgICAgICAgICAgIGlmIChsZW4oYXN0LmJsb2NrKSA9PSAxCiAgICAgICAgICAgICAgICAgICAgYW5kIChpc2luc3RhbmNlKGFzdC5ibG9ja1swXSwgKHJlbnB5LmFzdC5EZWZpbmUsIHJlbnB5LmFzdC5EZWZhdWx0LAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICByZW5weS5hc3QuVHJhbnNmb3JtKSkKICAgICAgICAgICAgICAgICAgICAgICAgIG9yIChhc3QucHJpb3JpdHkgPT0gLTUwMCArIHNlbGYuaW5pdF9vZmZzZXQKICAgICAgICAgICAgICAgICAgICAgICAgICAgICBhbmQgaXNpbnN0YW5jZShhc3QuYmxvY2tbMF0sIHJlbnB5LmFzdC5TY3JlZW4pKQogICAgICAgICAgICAgICAgICAgICAgICAgb3IgKGFzdC5wcmlvcml0eSA9PSBzZWxmLmluaXRfb2Zmc2V0CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgYW5kIGlzaW5zdGFuY2UoYXN0LmJsb2NrWzBdLCByZW5weS5hc3QuU3R5bGUpKQogICAgICAgICAgICAgICAgICAgICAgICAgb3IgKGFzdC5wcmlvcml0eSA9PSA1MDAgKyBzZWxmLmluaXRfb2Zmc2V0CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgYW5kIGlzaW5zdGFuY2UoYXN0LmJsb2NrWzBdLCByZW5weS5hc3QuVGVzdGNhc2UpKQogICAgICAgICAgICAgICAgICAgICAgICAgb3IgKGFzdC5wcmlvcml0eSA9PSAwICsgc2VsZi5pbml0X29mZnNldAogICAgICAgICAgICAgICAgICAgICAgICAgICAgIGFuZCBpc2luc3RhbmNlKGFzdC5ibG9ja1swXSwgcmVucHkuYXN0LlVzZXJTdGF0ZW1lbnQpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgYW5kIGFzdC5ibG9ja1swXS5saW5lLnN0YXJ0c3dpdGgoImxheWVyZWRpbWFnZSAiKSkKICAgICAgICAgICAgICAgICAgICAgICAgIG9yIChhc3QucHJpb3JpdHkgPT0gNTAwICsgc2VsZi5pbml0X29mZnNldAogICAgICAgICAgICAgICAgICAgICAgICAgICAgIGFuZCBpc2luc3RhbmNlKGFzdC5ibG9ja1swXSwgcmVucHkuYXN0LkltYWdlKSkpCiAgICAgICAgICAgICAgICAgICAgYW5kIG5vdCAoc2VsZi5zaG91bGRfY29tZV9iZWZvcmUoYXN0LCBhc3QuYmxvY2tbMF0pKSk6CiAgICAgICAgICAgICAgICAjIElmIHRoZXkgZnVsZmlsbCB0aGlzIGNyaXRlcmlhIHdlIGp1c3QgcHJpbnQgdGhlIGNvbnRhaW5lZCBzdGF0ZW1lbnQKICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfbm9kZXMoYXN0LmJsb2NrKQoKICAgICAgICAgICAgIyB0cmFuc2xhdGVzdHJpbmcgc3RhdGVtZW50cyBhcmUgc3BsaXQgYXBhcnQgYW5kIHB1dCBpbiBhbiBpbml0IGJsb2NrLgogICAgICAgICAgICBlbGlmIChsZW4oYXN0LmJsb2NrKSA+IDAKICAgICAgICAgICAgICAgICAgYW5kIGFzdC5wcmlvcml0eSA9PSBzZWxmLmluaXRfb2Zmc2V0CiAgICAgICAgICAgICAgICAgIGFuZCBhbGwoaXNpbnN0YW5jZShpLCByZW5weS5hc3QuVHJhbnNsYXRlU3RyaW5nKSBmb3IgaSBpbiBhc3QuYmxvY2spCiAgICAgICAgICAgICAgICAgIGFuZCBhbGwoaS5sYW5ndWFnZSA9PSBhc3QuYmxvY2tbMF0ubGFuZ3VhZ2UgZm9yIGkgaW4gYXN0LmJsb2NrWzE6XSkpOgogICAgICAgICAgICAgICAgc2VsZi5wcmludF9ub2Rlcyhhc3QuYmxvY2spCgogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgICAgICAgICAgc2VsZi53cml0ZSgiaW5pdCIpCiAgICAgICAgICAgICAgICBpZiBhc3QucHJpb3JpdHkgIT0gc2VsZi5pbml0X29mZnNldDoKICAgICAgICAgICAgICAgICAgICBzZWxmLndyaXRlKGYnIHthc3QucHJpb3JpdHkgLSBzZWxmLmluaXRfb2Zmc2V0fScpCgogICAgICAgICAgICAgICAgaWYgbGVuKGFzdC5ibG9jaykgPT0gMSBhbmQgbm90IHNlbGYuc2hvdWxkX2NvbWVfYmVmb3JlKGFzdCwgYXN0LmJsb2NrWzBdKToKICAgICAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCIgIikKICAgICAgICAgICAgICAgICAgICBzZWxmLnNraXBfaW5kZW50X3VudGlsX3dyaXRlID0gVHJ1ZQogICAgICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfbm9kZXMoYXN0LmJsb2NrKQogICAgICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCI6IikKICAgICAgICAgICAgICAgICAgICBzZWxmLnByaW50X25vZGVzKGFzdC5ibG9jaywgMSkKICAgICAgICBmaW5hbGx5OgogICAgICAgICAgICBzZWxmLmluX2luaXQgPSBpbl9pbml0CgogICAgZGVmIHByaW50X3NheV9pbnNpZGVfbWVudShzZWxmKToKICAgICAgICBzZWxmLnByaW50X3NheShzZWxmLnNheV9pbnNpZGVfbWVudSwgVHJ1ZSkKICAgICAgICBzZWxmLnNheV9pbnNpZGVfbWVudSA9IE5vbmUKCiAgICBkZWYgcHJpbnRfbWVudV9pdGVtKHNlbGYsIGxhYmVsLCBjb25kaXRpb24sIGJsb2NrLCBhcmd1bWVudHMpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKGYnIntzdHJpbmdfZXNjYXBlKGxhYmVsKX0iJykKCiAgICAgICAgaWYgYXJndW1lbnRzIGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKHJlY29uc3RydWN0X2FyZ2luZm8oYXJndW1lbnRzKSkKCiAgICAgICAgaWYgYmxvY2sgaXMgbm90IE5vbmU6CiAgICAgICAgICAgICMgcmVuJ3B5IHVzZXMgdGhlIHVuaWNvZGUgc3RyaW5nICJUcnVlIiBhcyBjb25kaXRpb24gd2hlbiB0aGVyZSBpc24ndCBvbmUuCiAgICAgICAgICAgIGlmIGlzaW5zdGFuY2UoY29uZGl0aW9uLCAocmVucHkuYXN0LlB5RXhwciwgcmVucHkuYXN0c3VwcG9ydC5QeUV4cHIpKToKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoZicgaWYge2NvbmRpdGlvbn0nKQogICAgICAgICAgICBzZWxmLndyaXRlKCI6IikKICAgICAgICAgICAgc2VsZi5wcmludF9ub2RlcyhibG9jaywgMSkKCiAgICBAZGlzcGF0Y2gocmVucHkuYXN0Lk1lbnUpCiAgICBkZWYgcHJpbnRfbWVudShzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCJtZW51IikKICAgICAgICBpZiBzZWxmLmxhYmVsX2luc2lkZV9tZW51IGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKGYnIHtzZWxmLmxhYmVsX2luc2lkZV9tZW51Lm5hbWV9JykKICAgICAgICAgICAgc2VsZi5sYWJlbF9pbnNpZGVfbWVudSA9IE5vbmUKCiAgICAgICAgIyBhcmd1bWVudHMgYXR0cmlidXRlIGFkZGVkIGluIDcuMS40CiAgICAgICAgaWYgYXN0LmFyZ3VtZW50cyBpcyBub3QgTm9uZToKICAgICAgICAgICAgc2VsZi53cml0ZShyZWNvbnN0cnVjdF9hcmdpbmZvKGFzdC5hcmd1bWVudHMpKQoKICAgICAgICBzZWxmLndyaXRlKCI6IikKCiAgICAgICAgd2l0aCBzZWxmLmluY3JlYXNlX2luZGVudCgpOgogICAgICAgICAgICBpZiBhc3Qud2l0aF8gaXMgbm90IE5vbmU6CiAgICAgICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKGYnd2l0aCB7YXN0LndpdGhffScpCgogICAgICAgICAgICBpZiBhc3Quc2V0IGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgICAgICAgICAgc2VsZi53cml0ZShmJ3NldCB7YXN0LnNldH0nKQoKICAgICAgICAgICAgIyBpdGVtX2FyZ3VtZW50cyBhdHRyaWJ1dGUgc2luY2UgNy4xLjQKICAgICAgICAgICAgaWYgYXN0Lml0ZW1fYXJndW1lbnRzIGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgaXRlbV9hcmd1bWVudHMgPSBhc3QuaXRlbV9hcmd1bWVudHMKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIGl0ZW1fYXJndW1lbnRzID0gW05vbmVdICogbGVuKGFzdC5pdGVtcykKCiAgICAgICAgICAgIGZvciAobGFiZWwsIGNvbmRpdGlvbiwgYmxvY2spLCBhcmd1bWVudHMgaW4gemlwKGFzdC5pdGVtcywgaXRlbV9hcmd1bWVudHMpOgogICAgICAgICAgICAgICAgaWYgc2VsZi5vcHRpb25zLnRyYW5zbGF0b3I6CiAgICAgICAgICAgICAgICAgICAgbGFiZWwgPSBzZWxmLm9wdGlvbnMudHJhbnNsYXRvci5zdHJpbmdzLmdldChsYWJlbCwgbGFiZWwpCgogICAgICAgICAgICAgICAgc3RhdGUgPSBOb25lCgogICAgICAgICAgICAgICAgIyBpZiB0aGUgY29uZGl0aW9uIGlzIGEgdW5pY29kZSBzdWJjbGFzcyB3aXRoIGEgImxpbmVudW1iZXIiIGF0dHJpYnV0ZSBpdCB3YXMKICAgICAgICAgICAgICAgICMgc2NyaXB0LgogICAgICAgICAgICAgICAgIyBJZiBpdCBpc24ndCByZW4ncHkgdXNlZCB0byBpbnNlcnQgYSAiVHJ1ZSIgc3RyaW5nLiBUaGlzIHN0cmluZyB1c2VkIHRvIGJlIG9mCiAgICAgICAgICAgICAgICAjIHR5cGUgc3RyIGJ1dCBub3dhZGF5cyBpdCdzIG9mIHR5cGUgdW5pY29kZSwganVzdCBub3Qgb2YgdHlwZSBQeUV4cHIKICAgICAgICAgICAgICAgICMgdG9kbzogdGhpcyBjaGVjayBwcm9iYWJseSBkb2Vzbid0IHdvcmsgaW4gcmVuJ3B5IDgKICAgICAgICAgICAgICAgIGlmIGlzaW5zdGFuY2UoY29uZGl0aW9uLCBzdHIpIGFuZCBoYXNhdHRyKGNvbmRpdGlvbiwgImxpbmVudW1iZXIiKToKICAgICAgICAgICAgICAgICAgICBpZiAoc2VsZi5zYXlfaW5zaWRl"
        <nul set /p="X21lbnUgaXMgbm90IE5vbmUKICAgICAgICAgICAgICAgICAgICAgICAgICAgIGFuZCBjb25kaXRpb24ubGluZW51bWJlciA+IHNlbGYubGluZW51bWJlciArIDEpOgogICAgICAgICAgICAgICAgICAgICAgICAjIFRoZSBlYXN5IGNhc2U6IHdlIGtub3cgdGhlIGxpbmUgbnVtYmVyIHRoYXQgdGhlIG1lbnUgaXRlbSBpcyBvbiwKICAgICAgICAgICAgICAgICAgICAgICAgIyBiZWNhdXNlIHRoZSBjb25kaXRpb24gdGVsbHMgdXMKICAgICAgICAgICAgICAgICAgICAgICAgIyBTbyB3ZSBwdXQgdGhlIHNheSBzdGF0ZW1lbnQgaGVyZSBpZiB0aGVyZSdzIHJvb20gZm9yIGl0LCBvciBkb24ndCBpZgogICAgICAgICAgICAgICAgICAgICAgICAjIHRoZXJlJ3Mgbm90CiAgICAgICAgICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfc2F5X2luc2lkZV9tZW51KCkKICAgICAgICAgICAgICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShjb25kaXRpb24ubGluZW51bWJlcikKICAgICAgICAgICAgICAgIGVsaWYgc2VsZi5zYXlfaW5zaWRlX21lbnUgaXMgbm90IE5vbmU6CiAgICAgICAgICAgICAgICAgICAgIyBUaGUgaGFyZCBjYXNlOiB3ZSBkb24ndCBrbm93IHRoZSBsaW5lIG51bWJlciB0aGF0IHRoZSBtZW51IGl0ZW0gaXMgb24KICAgICAgICAgICAgICAgICAgICAjIFNvIHRyeSB0byBwdXQgaXQgaW4sIGJ1dCBiZSBwcmVwYXJlZCB0byBiYWNrIGl0IG91dCBpZiB0aGF0IHB1dHMgdXMKICAgICAgICAgICAgICAgICAgICAjIGJlaGluZCBvbiB0aGUgbGluZSBudW1iZXIKICAgICAgICAgICAgICAgICAgICBzdGF0ZSA9IHNlbGYuc2F2ZV9zdGF0ZSgpCiAgICAgICAgICAgICAgICAgICAgc2VsZi5tb3N0X2xpbmVzX2JlaGluZCA9IHNlbGYubGFzdF9saW5lc19iZWhpbmQKICAgICAgICAgICAgICAgICAgICBzZWxmLnByaW50X3NheV9pbnNpZGVfbWVudSgpCgogICAgICAgICAgICAgICAgc2VsZi5wcmludF9tZW51X2l0ZW0obGFiZWwsIGNvbmRpdGlvbiwgYmxvY2ssIGFyZ3VtZW50cykKCiAgICAgICAgICAgICAgICBpZiBzdGF0ZSBpcyBub3QgTm9uZToKICAgICAgICAgICAgICAgICAgICAjIHN0YXRlWzddIGlzIHRoZSBzYXZlZCB2YWx1ZSBvZiBzZWxmLmxhc3RfbGluZXNfYmVoaW5kCiAgICAgICAgICAgICAgICAgICAgaWYgc2VsZi5tb3N0X2xpbmVzX2JlaGluZCA+IHN0YXRlWzddOgogICAgICAgICAgICAgICAgICAgICAgICAjIFdlIHRyaWVkIHRvIHByaW50IHRoZSBzYXkgc3RhdGVtZW50IHRoYXQncyBpbnNpZGUgdGhlIG1lbnUsIGJ1dCBpdAogICAgICAgICAgICAgICAgICAgICAgICAjIGRpZG4ndCBmaXQgaGVyZQogICAgICAgICAgICAgICAgICAgICAgICAjIFVuZG8gaXQgYW5kIHByaW50IHRoaXMgaXRlbSBhZ2FpbiB3aXRob3V0IGl0LiBXZSdsbCBmaXQgaXQgaW4gbGF0ZXIKICAgICAgICAgICAgICAgICAgICAgICAgc2VsZi5yb2xsYmFja19zdGF0ZShzdGF0ZSkKICAgICAgICAgICAgICAgICAgICAgICAgc2VsZi5wcmludF9tZW51X2l0ZW0obGFiZWwsIGNvbmRpdGlvbiwgYmxvY2ssIGFyZ3VtZW50cykKICAgICAgICAgICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgICAgICAgICAjIHN0YXRlWzZdIGlzIHRoZSBzYXZlZCB2YWx1ZSBvZiBzZWxmLm1vc3RfbGluZXNfYmVoaW5kCiAgICAgICAgICAgICAgICAgICAgICAgIHNlbGYubW9zdF9saW5lc19iZWhpbmQgPSBtYXgoc3RhdGVbNl0sIHNlbGYubW9zdF9saW5lc19iZWhpbmQpCiAgICAgICAgICAgICAgICAgICAgICAgIHNlbGYuY29tbWl0X3N0YXRlKHN0YXRlKQoKICAgICAgICAgICAgaWYgc2VsZi5zYXlfaW5zaWRlX21lbnUgaXMgbm90IE5vbmU6CiAgICAgICAgICAgICAgICAjIFRoZXJlIHdhcyBubyByb29tIGZvciB0aGlzIGJlZm9yZSBhbnkgb2YgdGhlIG1lbnUgb3B0aW9ucywgc28gaXQgd2lsbCBqdXN0CiAgICAgICAgICAgICAgICAjIGhhdmUgdG8gZ28gYWZ0ZXIgdGhlbSBhbGwKICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfc2F5X2luc2lkZV9tZW51KCkKCiAgICAjIFByb2dyYW1taW5nIHJlbGF0ZWQgZnVuY3Rpb25zCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5QeXRob24pCiAgICBkZWYgcHJpbnRfcHl0aG9uKHNlbGYsIGFzdCwgZWFybHk9RmFsc2UpOgogICAgICAgIHNlbGYuaW5kZW50KCkKCiAgICAgICAgY29kZSA9IGFzdC5jb2RlLnNvdXJjZQoKICAgICAgICAjIHByZSByZW4ncHkgOC40LCBweXRob24gYmxvY2tzIHdlcmUgc3RvcmVkIHVuLWluZGVudGVkIHdpdGggYSBsZWFkaW5nIFxuCiAgICAgICAgIyBhZnRlciB0aGlzLCBweXRob24gYmxvY2tzIGFyZSBzdG9yZWQgd2l0aCBpbmRlbnRhdGlvbiwgd2l0aG91dCBhIGxlYWRpbmcgXG4uCiAgICAgICAgaW5kZW50ZWQgPSBjb2RlIGFuZCAoY29kZVswXSA9PSAiICIpCiAgICAgICAgbGVhZGluZ19uZXdsaW5lID0gY29kZSBhbmQgKGNvZGVbMF0gPT0gIlxuIikKCiAgICAgICAgaWYgbm90IChpbmRlbnRlZCBvciBsZWFkaW5nX25ld2xpbmUpOgogICAgICAgICAgICAjIHNpbmdsZS1saW5lIHB5dGhvbiBzdGF0ZW1lbnQKICAgICAgICAgICAgc2VsZi53cml0ZShmJyQge2NvZGV9JykKICAgICAgICAgICAgcmV0dXJuCgogICAgICAgIGlmIGxlYWRpbmdfbmV3bGluZToKICAgICAgICAgICAgY29kZSA9IGNvZGVbMTpdCgogICAgICAgIHNlbGYud3JpdGUoInB5dGhvbiIpCiAgICAgICAgaWYgZWFybHk6CiAgICAgICAgICAgIHNlbGYud3JpdGUoIiBlYXJseSIpCiAgICAgICAgaWYgYXN0LmhpZGU6CiAgICAgICAgICAgIHNlbGYud3JpdGUoIiBoaWRlIikKICAgICAgICAjIHN0b3JlIGF0dHJpYnV0ZSBhZGRlZCBpbiA2LjE0CiAgICAgICAgaWYgYXN0LnN0b3JlICE9ICJzdG9yZSI6CiAgICAgICAgICAgIHNlbGYud3JpdGUoIiBpbiAiKQogICAgICAgICAgICAjIFN0cmlwIHByZXBlbmRlZCAic3RvcmUuIgogICAgICAgICAgICBzZWxmLndyaXRlKGFzdC5zdG9yZVs2Ol0pCiAgICAgICAgc2VsZi53cml0ZSgiOiIpCgogICAgICAgIGlmIGluZGVudGVkOgogICAgICAgICAgICBzZWxmLndyaXRlKGYiXG57Y29kZX0iKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHdpdGggc2VsZi5pbmNyZWFzZV9pbmRlbnQoKToKICAgICAgICAgICAgICAgIHNlbGYud3JpdGVfbGluZXMoc3BsaXRfbG9naWNhbF9saW5lcyhjb2RlKSkKCiAgICBAZGlzcGF0Y2gocmVucHkuYXN0LkVhcmx5UHl0aG9uKQogICAgZGVmIHByaW50X2Vhcmx5cHl0aG9uKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5wcmludF9weXRob24oYXN0LCBlYXJseT1UcnVlKQoKICAgIEBkaXNwYXRjaChyZW5weS5hc3QuRGVmaW5lKQogICAgZGVmIHByaW50X2RlZmluZShzZWxmLCBhc3QpOgogICAgICAgIHNlbGYucmVxdWlyZV9pbml0KCkKICAgICAgICBzZWxmLmluZGVudCgpCgogICAgICAgICMgSWYgd2UgaGF2ZSBhbiBpbXBsaWNpdCBpbml0IGJsb2NrIHdpdGggYSBub24tZGVmYXVsdCBwcmlvcml0eSwgd2UgbmVlZCB0byBzdG9yZQogICAgICAgICMgdGhlIHByaW9yaXR5IGhlcmUuCiAgICAgICAgcHJpb3JpdHkgPSAiIgogICAgICAgIGlmIGlzaW5zdGFuY2Uoc2VsZi5wYXJlbnQsIHJlbnB5LmFzdC5Jbml0KToKICAgICAgICAgICAgaW5pdCA9IHNlbGYucGFyZW50CiAgICAgICAgICAgIGlmIChpbml0LnByaW9yaXR5ICE9IHNlbGYuaW5pdF9vZmZzZXQKICAgICAgICAgICAgICAgICAgICBhbmQgbGVuKGluaXQuYmxvY2spID09IDEKICAgICAgICAgICAgICAgICAgICBhbmQgbm90IHNlbGYuc2hvdWxkX2NvbWVfYmVmb3JlKGluaXQsIGFzdCkpOgogICAgICAgICAgICAgICAgcHJpb3JpdHkgPSBmJyB7aW5pdC5wcmlvcml0eSAtIHNlbGYuaW5pdF9vZmZzZXR9JwoKICAgICAgICBpbmRleCA9ICIiCiAgICAgICAgIyBpbmRleCBhdHRyaWJ1dGUgYWRkZWQgaW4gNy40CiAgICAgICAgaWYgYXN0LmluZGV4IGlzIG5vdCBOb25lOgogICAgICAgICAgICBpbmRleCA9IGYnW3thc3QuaW5kZXguc291cmNlfV0nCgogICAgICAgICMgb3BlcmF0b3IgYXR0cmlidXRlIGFkZGVkIGluIDcuNAogICAgICAgIG9wZXJhdG9yID0gYXN0Lm9wZXJhdG9yCgogICAgICAgICMgc3RvcmUgYXR0cmlidXRlIGFkZGVkIGluIDYuMTguMgogICAgICAgIGlmIGFzdC5zdG9yZSA9PSAic3RvcmUiOgogICAgICAgICAgICBzZWxmLndyaXRlKGYnZGVmaW5le3ByaW9yaXR5fSB7YXN0LnZhcm5hbWV9e2luZGV4fSB7b3BlcmF0b3J9IHthc3QuY29kZS5zb3VyY2V9JykKICAgICAgICBlbHNlOgogICAgICAgICAgICBzZWxmLndyaXRlKAogICAgICAgICAgICAgICAgZidkZWZpbmV7cHJpb3JpdHl9IHthc3Quc3RvcmVbNjpdfS57YXN0LnZhcm5hbWV9e2luZGV4fSB7b3BlcmF0b3J9ICcKICAgICAgICAgICAgICAgIGYne2FzdC5jb2RlLnNvdXJjZX0nKQoKICAgIEBkaXNwYXRjaChyZW5weS5hc3QuRGVmYXVsdCkKICAgIGRlZiBwcmludF9kZWZhdWx0KHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5yZXF1aXJlX2luaXQoKQogICAgICAgIHNlbGYuaW5kZW50KCkKCiAgICAgICAgIyBJZiB3ZSBoYXZlIGFuIGltcGxpY2l0IGluaXQgYmxvY2sgd2l0aCBhIG5vbi1kZWZhdWx0IHByaW9yaXR5LCB3ZSBuZWVkIHRvIHN0b3JlIHRoZQogICAgICAgICMgcHJpb3JpdHkgaGVyZS4KICAgICAgICBwcmlvcml0eSA9ICIiCiAgICAgICAgaWYgaXNpbnN0YW5jZShzZWxmLnBhcmVudCwgcmVucHkuYXN0LkluaXQpOgogICAgICAgICAgICBpbml0ID0gc2VsZi5wYXJlbnQKICAgICAgICAgICAgaWYgKGluaXQucHJpb3JpdHkgIT0gc2VsZi5pbml0X29mZnNldAogICAgICAgICAgICAgICAgICAgIGFuZCBsZW4oaW5pdC5ibG9jaykgPT0gMQogICAgICAgICAgICAgICAgICAgIGFuZCBub3Qgc2VsZi5zaG91bGRfY29tZV9iZWZvcmUoaW5pdCwgYXN0KSk6CiAgICAgICAgICAgICAgICBwcmlvcml0eSA9IGYnIHtpbml0LnByaW9yaXR5IC0gc2VsZi5pbml0X29mZnNldH0nCgogICAgICAgIGlmIGFzdC5zdG9yZSA9PSAic3RvcmUiOgogICAgICAgICAgICBzZWxmLndyaXRlKGYnZGVmYXVsdHtwcmlvcml0eX0ge2FzdC52YXJuYW1lfSA9IHthc3QuY29kZS5zb3VyY2V9JykKICAgICAgICBlbHNlOgogICAgICAgICAgICBzZWxmLndyaXRlKGYnZGVmYXVsdHtwcmlvcml0eX0ge2FzdC5zdG9yZVs2Ol19Lnthc3QudmFybmFtZX0gPSB7YXN0LmNvZGUuc291cmNlfScpCgogICAgIyBTcGVjaWFscwoKICAgICMgUmV0dXJucyB3aGV0aGVyIGEgU2F5IHN0YXRlbWVudCBpbW1lZGlhdGVseSBwcmVjZWRpbmcgYSBNZW51IHN0YXRlbWVudAogICAgIyBhY3R1YWxseSBiZWxvbmdzIGluc2lkZSBvZiB0aGUgTWVudSBzdGF0ZW1lbnQuCiAgICBkZWYgc2F5X2JlbG9uZ3NfdG9fbWVudShzZWxmLCBzYXksIG1lbnUpOgogICAgICAgIHJldHVybiAobm90IHNheS5pbnRlcmFjdAogICAgICAgICAgICAgICAgYW5kIHNheS53aG8gaXMgbm90IE5vbmUKICAgICAgICAgICAgICAgIGFuZCBzYXkud2l0aF8gaXMgTm9uZQogICAgICAgICAgICAgICAgYW5kIHNheS5hdHRyaWJ1dGVzIGlzIE5vbmUKICAgICAgICAgICAgICAgIGFuZCBpc2luc3RhbmNlKG1lbnUsIHJlbnB5LmFzdC5NZW51KQogICAgICAgICAgICAgICAgYW5kIG1lbnUuaXRlbXNbMF1bMl0gaXMgbm90IE5vbmUKICAgICAgICAgICAgICAgIGFuZCBub3Qgc2VsZi5zaG91bGRfY29tZV9iZWZvcmUoc2F5LCBtZW51"
        <nul set /p="KSkKCiAgICBkZWYgaGFuZGxlX3NheV9wb3NzaWJseV9pbnNpZGVfbWVudShzZWxmLCBhc3QpOgogICAgICAgICMgaWYgdGhpcyBzYXkgc3RhdGVtZW50IHByZWNlZGVzIGEgbWVudSBzdGF0ZW1lbnQsIHBvc3Rwb25lIGVtaXR0aW5nIGl0IHVudGlsIHdlJ3JlCiAgICAgICAgIyBoYW5kbGluZyB0aGUgbWVudSwgYW5kIHJldHVybiBUcnVlIHNvIHdlIGNhbiBrbm93IHRoYXQgaXQgbmVlZHMgdG8gYmUgc2tpcHBlZAogICAgICAgIGlmIChzZWxmLmluZGV4ICsgMSA8IGxlbihzZWxmLmJsb2NrKQogICAgICAgICAgICAgICAgYW5kIHNlbGYuc2F5X2JlbG9uZ3NfdG9fbWVudShhc3QsIHNlbGYuYmxvY2tbc2VsZi5pbmRleCArIDFdKSk6CiAgICAgICAgICAgIHNlbGYuc2F5X2luc2lkZV9tZW51ID0gYXN0CiAgICAgICAgICAgIHJldHVybiBUcnVlCiAgICAgICAgZWxzZToKICAgICAgICAgICAgcmV0dXJuIEZhbHNlCgoKICAgIEBkaXNwYXRjaChyZW5weS5hc3QuU2F5KQogICAgZGVmIHByaW50X3NheShzZWxmLCBhc3QsIGlubWVudT1GYWxzZSk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoc2F5X2dldF9jb2RlKGFzdCwgaW5tZW51KSkKCiAgICBAZGlzcGF0Y2gocmVucHkuYXN0LlVzZXJTdGF0ZW1lbnQpCiAgICBkZWYgcHJpbnRfdXNlcnN0YXRlbWVudChzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKGFzdC5saW5lKQoKICAgICAgICAjIGJsb2NrIGF0dHJpYnV0ZSBzaW5jZSA2LjEzLjAKICAgICAgICBpZiBhc3QuYmxvY2sgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHdpdGggc2VsZi5pbmNyZWFzZV9pbmRlbnQoKToKICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfbGV4KGFzdC5ibG9jaykKCiAgICBkZWYgcHJpbnRfbGV4KHNlbGYsIGxleCk6CiAgICAgICAgZm9yIGVudHJ5IGluIGxleDoKICAgICAgICAgICAgaWYgbGVuKGVudHJ5KSA9PSA0OgogICAgICAgICAgICAgICAgZmlsZSwgbGluZW51bWJlciwgY29udGVudCwgYmxvY2sgPSBlbnRyeQogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgZmlsZSwgbGluZW51bWJlciwgX2luZGVudCwgY29udGVudCwgYmxvY2sgPSBlbnRyeQogICAgICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShsaW5lbnVtYmVyKQogICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgIHNlbGYud3JpdGUoY29udGVudCkKICAgICAgICAgICAgaWYgYmxvY2s6CiAgICAgICAgICAgICAgICB3aXRoIHNlbGYuaW5jcmVhc2VfaW5kZW50KCk6CiAgICAgICAgICAgICAgICAgICAgc2VsZi5wcmludF9sZXgoYmxvY2spCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5TdHlsZSkKICAgIGRlZiBwcmludF9zdHlsZShzZWxmLCBhc3QpOgogICAgICAgIHNlbGYucmVxdWlyZV9pbml0KCkKICAgICAgICBrZXl3b3JkcyA9IHthc3QubGluZW51bWJlcjogV29yZENvbmNhdGVuYXRvcihGYWxzZSwgVHJ1ZSl9CgogICAgICAgICMgVGhlc2UgZG9uJ3Qgc3RvcmUgYSBsaW5lIG51bWJlciwgc28ganVzdCBwdXQgdGhlbSBvbiB0aGUgZmlyc3QgbGluZQogICAgICAgIGlmIGFzdC5wYXJlbnQgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIGtleXdvcmRzW2FzdC5saW5lbnVtYmVyXS5hcHBlbmQoZidpcyB7YXN0LnBhcmVudH0nKQogICAgICAgIGlmIGFzdC5jbGVhcjoKICAgICAgICAgICAga2V5d29yZHNbYXN0LmxpbmVudW1iZXJdLmFwcGVuZCgiY2xlYXIiKQogICAgICAgIGlmIGFzdC50YWtlIGlzIG5vdCBOb25lOgogICAgICAgICAgICBrZXl3b3Jkc1thc3QubGluZW51bWJlcl0uYXBwZW5kKGYndGFrZSB7YXN0LnRha2V9JykKICAgICAgICBmb3IgZGVsbmFtZSBpbiBhc3QuZGVsYXR0cjoKICAgICAgICAgICAga2V5d29yZHNbYXN0LmxpbmVudW1iZXJdLmFwcGVuZChmJ2RlbCB7ZGVsbmFtZX0nKQoKICAgICAgICAjIFRoZXNlIGRvIHN0b3JlIGEgbGluZSBudW1iZXIKICAgICAgICBpZiBhc3QudmFyaWFudCBpcyBub3QgTm9uZToKICAgICAgICAgICAgaWYgYXN0LnZhcmlhbnQubGluZW51bWJlciBub3QgaW4ga2V5d29yZHM6CiAgICAgICAgICAgICAgICBrZXl3b3Jkc1thc3QudmFyaWFudC5saW5lbnVtYmVyXSA9IFdvcmRDb25jYXRlbmF0b3IoRmFsc2UpCiAgICAgICAgICAgIGtleXdvcmRzW2FzdC52YXJpYW50LmxpbmVudW1iZXJdLmFwcGVuZChmJ3ZhcmlhbnQge2FzdC52YXJpYW50fScpCiAgICAgICAgZm9yIGtleSwgdmFsdWUgaW4gYXN0LnByb3BlcnRpZXMuaXRlbXMoKToKICAgICAgICAgICAgaWYgdmFsdWUubGluZW51bWJlciBub3QgaW4ga2V5d29yZHM6CiAgICAgICAgICAgICAgICBrZXl3b3Jkc1t2YWx1ZS5saW5lbnVtYmVyXSA9IFdvcmRDb25jYXRlbmF0b3IoRmFsc2UpCiAgICAgICAgICAgIGtleXdvcmRzW3ZhbHVlLmxpbmVudW1iZXJdLmFwcGVuZChmJ3trZXl9IHt2YWx1ZX0nKQoKICAgICAgICBrZXl3b3JkcyA9IHNvcnRlZChbKGssIHYuam9pbigpKSBmb3IgaywgdiBpbiBrZXl3b3Jkcy5pdGVtcygpXSwKICAgICAgICAgICAgICAgICAgICAgICAgICBrZXk9aXRlbWdldHRlcigwKSkKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZShmJ3N0eWxlIHthc3Quc3R5bGVfbmFtZX0nKQogICAgICAgIGlmIGtleXdvcmRzWzBdWzFdOgogICAgICAgICAgICBzZWxmLndyaXRlKGYnIHtrZXl3b3Jkc1swXVsxXX0nKQogICAgICAgIGlmIGxlbihrZXl3b3JkcykgPiAxOgogICAgICAgICAgICBzZWxmLndyaXRlKCI6IikKICAgICAgICAgICAgd2l0aCBzZWxmLmluY3JlYXNlX2luZGVudCgpOgogICAgICAgICAgICAgICAgZm9yIGkgaW4ga2V5d29yZHNbMTpdOgogICAgICAgICAgICAgICAgICAgIHNlbGYuYWR2YW5jZV90b19saW5lKAAAAAAAgACAaVswXSkKICAgICAgICAgICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgICAgICAgICAgc2VsZi53cml0ZShpWzFdKQoKICAgICMgVHJhbnNsYXRpb24gZnVuY3Rpb25zCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5UcmFuc2xhdGUpCiAgICBkZWYgcHJpbnRfdHJhbnNsYXRlKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoZid0cmFuc2xhdGUge2FzdC5sYW5ndWFnZSBvciAiTm9uZSJ9IHthc3QuaWRlbnRpZmllcn06JykKCiAgICAgICAgc2VsZi5wcmludF9ub2Rlcyhhc3QuYmxvY2ssIDEpCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5FbmRUcmFuc2xhdGUpCiAgICBkZWYgcHJpbnRfZW5kdHJhbnNsYXRlKHNlbGYsIGFzdCk6CiAgICAgICAgIyBhbiBpbXBsaWNpdGx5IGFkZGVkIG5vZGUgd2hpY2ggZG9lcyBub3RoaW5nLi4uCiAgICAgICAgcGFzcwoKICAgIEBkaXNwYXRjaChyZW5weS5hc3QuVHJhbnNsYXRlU3RyaW5nKQogICAgZGVmIHByaW50X3RyYW5zbGF0ZXN0cmluZyhzZWxmLCBhc3QpOgogICAgICAgIHNlbGYucmVxdWlyZV9pbml0KCkKICAgICAgICAjIFdhcyB0aGUgbGFzdCBub2RlIGEgdHJhbnNsYXRlc3RyaW5ncyBub2RlPwogICAgICAgIGlmIG5vdCAoc2VsZi5pbmRleAogICAgICAgICAgICAgICAgYW5kIGlzaW5zdGFuY2Uoc2VsZi5ibG9ja1tzZWxmLmluZGV4IC0gMV0sIHJlbnB5LmFzdC5UcmFuc2xhdGVTdHJpbmcpCiAgICAgICAgICAgICAgICBhbmQgc2VsZi5ibG9ja1tzZWxmLmluZGV4IC0gMV0ubGFuZ3VhZ2UgPT0gYXN0Lmxhbmd1YWdlKToKICAgICAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgICAgICBzZWxmLndyaXRlKGYndHJhbnNsYXRlIHthc3QubGFuZ3VhZ2Ugb3IgIk5vbmUifSBzdHJpbmdzOicpCgogICAgICAgICMgVHJhbnNsYXRlU3RyaW5nJ3MgbGluZW51bWJlciByZWZlcnMgdG8gdGhlIGxpbmUgd2l0aCAib2xkIiwgbm90IHRvIHRoZQogICAgICAgICMgbGluZSB3aXRoICJ0cmFuc2xhdGUgLi4uIHN0cmluZ3M6IChhYm92ZSkiCiAgICAgICAgd2l0aCBzZWxmLmluY3JlYXNlX2luZGVudCgpOgogICAgICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShhc3QubGluZW51bWJlcikKICAgICAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgICAgICBzZWxmLndyaXRlKGYnb2xkICJ7c3RyaW5nX2VzY2FwZShhc3Qub2xkKX0iJykKICAgICAgICAgICAgIyBuZXdsb2NrIGF0dHJpYnV0ZSBzaW5jZSA2Ljk5CiAgICAgICAgICAgIGlmIGhhc2F0dHIoYXN0LCAibmV3bG9jIik6CiAgICAgICAgICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShhc3QubmV3bG9jWzFdKQogICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgIHNlbGYud3JpdGUoZiduZXcgIntzdHJpbmdfZXNjYXBlKGFzdC5uZXcpfSInKQoKICAgIEBkaXNwYXRjaChyZW5weS5hc3QuVHJhbnNsYXRlQmxvY2spCiAgICBAZGlzcGF0Y2gocmVucHkuYXN0LlRyYW5zbGF0ZUVhcmx5QmxvY2spCiAgICBkZWYgcHJpbnRfdHJhbnNsYXRlYmxvY2soc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZShmJ3RyYW5zbGF0ZSB7YXN0Lmxhbmd1YWdlIG9yICJOb25lIn0gJykKCiAgICAgICAgc2VsZi5za2lwX2luZGVudF91bnRpbF93cml0ZSA9IFRydWUKCiAgICAgICAgaW5faW5pdCA9IHNlbGYuaW5faW5pdAogICAgICAgIGlmIChsZW4oYXN0LmJsb2NrKSA9PSAxCiAgICAgICAgICAgICAgICBhbmQgaXNpbnN0YW5jZShhc3QuYmxvY2tbMF0sIChyZW5weS5hc3QuUHl0aG9uLCByZW5weS5hc3QuU3R5bGUpKSk6CiAgICAgICAgICAgICMgUmVuJ1B5IGNvdW50cyB0aGUgVHJhbnNsYXRlQmxvY2sgZnJvbSAidHJhbnNsYXRlIHB5dGhvbiIgYW5kICJ0cmFuc2xhdGUKICAgICAgICAgICAgIyBzdHlsZSIgYXMgYW4gSW5pdC4KICAgICAgICAgICAgc2VsZi5pbl9pbml0ID0gVHJ1ZQogICAgICAgIHRyeToKICAgICAgICAgICAgc2VsZi5wcmludF9ub2Rlcyhhc3QuYmxvY2spCiAgICAgICAgZmluYWxseToKICAgICAgICAgICAgc2VsZi5pbl9pbml0ID0gaW5faW5pdAoKICAgICMgYW4gb3B0aW1pemVkIHRyYW5zbGF0ZSBibG9jayB3aXRoIGEgc2luZ2xlIHNheSBzdGF0ZW1lbnQKICAgIEBkaXNwYXRjaChyZW5weS5hc3QuVHJhbnNsYXRlU2F5KQogICAgZGVmIHByaW50X3RyYW5zbGF0ZV9zYXkoc2VsZiwgYXN0KToKICAgICAgICBpZiBhc3QubGFuZ3VhZ2U6CiAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgc2VsZi53cml0ZShmJ3RyYW5zbGF0ZSB7YXN0Lmxhbmd1YWdlfSB7YXN0LmlkZW50aWZpZXJ9OicpCgogICAgICAgICAgICB3aXRoIHNlbGYuaW5jcmVhc2VfaW5kZW50KCk6CiAgICAgICAgICAgICAgICBzZWxmLnByaW50X3NheShhc3QsIFRydWUpCiAgICAgICAgZWxzZToKICAgICAgICAgICAgc2VsZi5wcmludF9zYXkoYXN0KQoKICAgICMgU2NyZWVucwoKICAgIEBkaXNwYXRjaChyZW5weS5hc3QuU2NyZWVuKQogICAgZGVmIHByaW50X3NjcmVlbihzZWxmLCBhc3QpOgogICAgICAgIHNlbGYucmVxdWlyZV9pbml0KCkKICAgICAgICBzY3JlZW4gPSBhc3Quc2NyZWVuCiAgICAgICAgaWYgaXNpbnN0YW5jZShzY3JlZW4sIHJlbnB5LnNjcmVlbmxhbmcuU2NyZWVuTGFuZ1NjcmVlbik6CiAgICAgICAgICAgIHJhaXNlIEV4Y2VwdGlvbigKICAgICAgICAgICAgICAgICJEZWNvbXBpbGluZyBzY3JlZW4gbGFuZ3VhZ2UgdmVyc2lvbiAxIHNjcmVlbnMgaXMgbm8gbG9uZ2VyIHN1"
        <nul set /p="cHBvcnRlZC4gIgogICAgICAgICAgICAgICAgInVzZSB0aGUgbGVnYWN5IGJyYW5jaCBvZiB1bnJweWMgaWYgdGhpcyBpcyByZXF1aXJlZCIKICAgICAgICAgICAgKQoKICAgICAgICBpZiBpc2luc3RhbmNlKHNjcmVlbiwgcmVucHkuc2wyLnNsYXN0LlNMU2NyZWVuKToKICAgICAgICAgICAgc2VsZi5saW5lbnVtYmVyID0gc2wyZGVjb21waWxlci5wcHJpbnQoCiAgICAgICAgICAgICAgICBzZWxmLm91dF9maWxlLCBzY3JlZW4sIHNlbGYub3B0aW9ucywKICAgICAgICAgICAgICAgIHNlbGYuaW5kZW50X2xldmVsLCBzZWxmLmxpbmVudW1iZXIsIHNlbGYuc2tpcF9pbmRlbnRfdW50aWxfd3JpdGUKICAgICAgICAgICAgKQogICAgICAgICAgICBzZWxmLnNraXBfaW5kZW50X3VudGlsX3dyaXRlID0gRmFsc2UKICAgICAgICBlbHNlOgogICAgICAgICAgICBzZWxmLnByaW50X3Vua25vd24oc2NyZWVuKQoKICAgICMgVGVzdGNhc2VzCgogICAgQGRpc3BhdGNoKHJlbnB5LmFzdC5UZXN0Y2FzZSkKICAgIGRlZiBwcmludF90ZXN0Y2FzZShzZWxmLCBhc3QpOgogICAgICAgIHNlbGYucmVxdWlyZV9pbml0KCkKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZShmJ3Rlc3RjYXNlIHthc3QubGFiZWx9OicpCiAgICAgICAgc2VsZi5saW5lbnVtYmVyID0gdGVzdGNhc2VkZWNvbXBpbGVyLnBwcmludCgKICAgICAgICAgICAgc2VsZi5vdXRfZmlsZSwgYXN0LnRlc3QuYmxvY2ssIHNlbGYub3B0aW9ucywKICAgICAgICAgICAgc2VsZi5pbmRlbnRfbGV2ZWwgKyAxLCBzZWxmLmxpbmVudW1iZXIsIHNlbGYuc2tpcF9pbmRlbnRfdW50aWxfd3JpdGUKICAgICAgICApCiAgICAgICAgc2VsZi5za2lwX2luZGVudF91bnRpbF93cml0ZSA9IEZhbHNlCgogICAgIyBScHkgcHl0aG9uIGRpcmVjdGl2ZXMKCiAgICBAZGlzcGF0Y2gocmVucHkuYXN0LlJQWSkKICAgIGRlZiBwcmludF9ycHlfcHl0aG9uKHNlbGYsIGFzdCk6CiAgICAgICAgY29tbWFuZCwgYXJnID0gYXN0LnJlc3QKICAgICAgICBhc3NlcnQgY29tbWFuZCA9PSAicHl0aG9uIgogICAgICAgIHNlbGYucnB5X2RpcmVjdGl2ZV9hcmd1bWVudHMuYXBwZW5kKGFyZykKCiAgICAgICAgIyBkZXRlY3QgbXVsdGlwbGUgYXN0LlJQWSBub2RlcyBlbWl0dGVkIGZyb20gdGhlIHNhbWUgcnB5IHB5dGhvbiBsaW5lCiAgICAgICAgbmV4dF9pbmRleCA9IHNlbGYuaW5kZXggKyAxCiAgICAgICAgaWYgKG5leHRfaW5kZXggPCBsZW4oc2VsZi5ibG9jaykKICAgICAgICAgICAgYW5kIGlzaW5zdGFuY2Uoc2VsZi5ibG9ja1tuZXh0X2luZGV4XSwgcmVucHkuYXN0LlJQWSkKICAgICAgICAgICAgYW5kIGFzdC5saW5lbnVtYmVyID09IHNlbGYuYmxvY2tbbmV4dF9pbmRleF0ubGluZW51bWJlcgogICAgICAgICAgICBhbmQgY29tbWFuZCA9PSBzZWxmLmJsb2NrW25leHRfaW5kZXhdLnJlc3RbMF0pOgogICAgICAgICAgICAjIHRoZXNlIGFyZ3VtZW50cyBhcmUgdG8gYmUgbWVyZ2VkIHdpdGggdGhlIG5leHQgc3RhdGVtZW50LCBzbyBkbyBub3RoaW5nIGZvciBub3cKICAgICAgICAgICAgcmV0dXJuCgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKGYicnB5IHtjb21tYW5kfSB7JywgJy5qb2luKHNlbGYucnB5X2RpcmVjdGl2ZV9hcmd1bWVudHMpfSIpCiAgICAgICAgc2VsZi5ycHlfZGlyZWN0aXZlX2FyZ3VtZW50cyA9IFtdIyBDb3B5cmlnaHQgKGMpIDIwMTMtMjAyNCBDZW5zb3JlZFVzZXJuYW1lLCBKYWNrbWNiYXJuCiMKIyBQZXJtaXNzaW9uIGlzIGhlcmVieSBncmFudGVkLCBmcmVlIG9mIGNoYXJnZSwgdG8gYW55IHBlcnNvbiBvYnRhaW5pbmcgYSBjb3B5CiMgb2YgdGhpcyBzb2Z0d2FyZSBhbmQgYXNzb2NpYXRlZCBkb2N1bWVudGF0aW9uIGZpbGVzICh0aGUgIlNvZnR3YXJlIiksIHRvIGRlYWwKIyBpbiB0aGUgU29mdHdhcmUgd2l0aG91dCByZXN0cmljdGlvbiwgaW5jbHVkaW5nIHdpdGhvdXQgbGltaXRhdGlvbiB0aGUgcmlnaHRzCiMgdG8gdXNlLCBjb3B5LCBtb2RpZnksIG1lcmdlLCBwdWJsaXNoLCBkaXN0cmlidXRlLCBzdWJsaWNlbnNlLCBhbmQvb3Igc2VsbAojIGNvcGllcyBvZiB0aGUgU29mdHdhcmUsIGFuZCB0byBwZXJtaXQgcGVyc29ucyB0byB3aG9tIHRoZSBTb2Z0d2FyZSBpcwojIGZ1cm5pc2hlZCB0byBkbyBzbywgc3ViamVjdCB0byB0aGUgZm9sbG93aW5nIGNvbmRpdGlvbnM6CiMKIyBUaGUgYWJvdmUgY29weXJpZ2h0IG5vdGljZSBhbmQgdGhpcyBwZXJtaXNzaW9uIG5vdGljZSBzaGFsbCBiZSBpbmNsdWRlZCBpbgojIGFsbCBjb3BpZXMgb3Igc3Vic3RhbnRpYWwgcG9ydGlvbnMgb2YgdGhlIFNvZnR3YXJlLgojCiMgVEhFIFNPRlRXQVJFIElTIFBST1ZJREVEICJBUyBJUyIsIFdJVEhPVVQgV0FSUkFOVFkgT0YgQU5ZIEtJTkQsIEVYUFJFU1MgT1IKIyBJTVBMSUVELCBJTkNMVURJTkcgQlVUIE5PVCBMSU1JVEVEIFRPIFRIRSBXQVJSQU5USUVTIE9GIE1FUkNIQU5UQUJJTElUWSwKIyBGSVRORVNTIEZPUiBBIFBBUlRJQ1VMQVIgUFVSUE9TRSBBTkQgTk9OSU5GUklOR0VNRU5ULiBJTiBOTyBFVkVOVCBTSEFMTCBUSEUKIyBBVVRIT1JTIE9SIENPUFlSSUdIVCBIT0xERVJTIEJFIExJQUJMRSBGT1IgQU5ZIENMQUlNLCBEQU1BR0VTIE9SIE9USEVSCiMgTElBQklMSVRZLCBXSEVUSEVSIElOIEFOIEFDVElPTiBPRiBDT05UUkFDVCwgVE9SVCBPUiBPVEhFUldJU0UsIEFSSVNJTkcgRlJPTSwKIyBPVVQgT0YgT1IgSU4gQ09OTkVDVElPTiBXSVRIIFRIRSBTT0ZUV0FSRSBPUiBUSEUgVVNFIE9SIE9USEVSIERFQUxJTkdTIElOIFRIRQojIFNPRlRXQVJFLgoKaW1wb3J0IHN5cwppbXBvcnQgaW5zcGVjdAppbXBvcnQgcmVucHkKCmRlZiBwcHJpbnQob3V0X2ZpbGUsIGFzdCwgY29tcGFyYWJsZT1GYWxzZSwgbm9fcHlleHByPUZhbHNlKToKICAgICMgVGhlIG1haW4gZnVuY3Rpb24gb2YgdGhpcyBtb2R1bGUsIGEgd3JhcHBlciB3aGljaCBzZXRzCiAgICAjIHRoZSBjb25maWcgYW5kIGNyZWF0ZXMgdGhlIEFzdER1bXBlciBpbnN0YW5jZQogICAgQXN0RHVtcGVyKG91dF9maWxlLCBjb21wYXJhYmxlPWNvbXBhcmFibGUsIG5vX3B5ZXhwcj1ub19weWV4cHIpLmR1bXAoYXN0KQoKY2xhc3MgQXN0RHVtcGVyKG9iamVjdCk6CiAgICAiIiIKICAgIEFuIG9iamVjdCB3aGljaCBoYW5kbGVzIHRoZSB3YWxraW5nIG9mIGEgdHJlZSBvZiBweXRob24gb2JqZWN0cwogICAgaXQgd2lsbCBjcmVhdGUgYSBodW1hbi1yZWFkYWJsZSByZXByZXNlbnRhdGlvbiBvZiBhbGwgaW50ZXJlc3RpbmcKICAgIGF0dHJpYnV0ZXMgYW5kIHdyaXRlIHRoaXMgdG8gYSBnaXZlbiBzdHJlYW0KICAgICIiIgogICAgTUFQX09QRU4gPSB7bGlzdDogJ1snLCB0dXBsZTogJygnLCBzZXQ6ICdzZXQoeycsIGZyb3plbnNldDogJ2Zyb3plbnNldCh7J30KICAgIE1BUF9DTE9TRSA9IHtsaXN0OiAnXScsIHR1cGxlOiAnKScsIHNldDogJ30pJywgZnJvemVuc2V0OiAnfSknfQoKICAgIGRlZiBfX2luaXRfXyhzZWxmLCBvdXRfZmlsZT1Ob25lLCBub19weWV4cHI9RmFsc2UsCiAgICAgICAgICAgICAgICAgY29tcGFyYWJsZT1GYWxzZSwgaW5kZW50YXRpb249IiAgICAiKToKICAgICAgICBzZWxmLmluZGVudGF0aW9uID0gaW5kZW50YXRpb24KICAgICAgICBzZWxmLm91dF9maWxlID0gb3V0X2ZpbGUgb3Igc3lzLnN0ZG91dAogICAgICAgIHNlbGYuY29tcGFyYWJsZSA9IGNvbXBhcmFibGUKICAgICAgICBzZWxmLm5vX3B5ZXhwciA9IG5vX3B5ZXhwcgoKICAgIGRlZiBkdW1wKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5saW5lbnVtYmVyID0gMQogICAgICAgIHNlbGYuaW5kZW50ID0gMAogICAgICAgICMgV2UnbGwga2VlcCBhIHN0YWNrIG9mIG9iamVjdHMgd2hpY2ggd2UndmUgdHJhdmVyc2VkIGhlcmUgc28gd2UgZG9uJ3QgcmVjdXJzZQogICAgICAgICMgZW5kbGVzc2x5IG9uIGNpcmN1bGFyIHJlZmVyZW5jZXMKICAgICAgICBzZWxmLnBhc3NlZCA9IFtdCiAgICAgICAgc2VsZi5wYXNzZWRfd2hlcmUgPSBbXQogICAgICAgIHNlbGYucHJpbnRfYXN0KGFzdCkKCiAgICBkZWYgcHJpbnRfYXN0KHNlbGYsIGFzdCk6CiAgICAgICAgIyBEZWNpZGVzIHdoaWNoIGZ1bmN0aW9uIHNob3VsZCBiZSB1c2VkIHRvIHByaW50IHRoZSBnaXZlbiBhc3Qgb2JqZWN0LgogICAgICAgIHRyeToKICAgICAgICAgICAgaSA9IHNlbGYucGFzc2VkLmluZGV4KGFzdCkKICAgICAgICBleGNlcHQgVmFsdWVFcnJvcjoKICAgICAgICAgICAgcGFzcwogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYucChmJzxjaXJjdWxhciByZWZlcmVuY2UgdG8gb2JqZWN0IG9uIGxpbmUge3NlbGYucGFzc2VkX3doZXJlW2ldfT4nKQogICAgICAgICAgICByZXR1cm4KICAgICAgICBzZWxmLnBhc3NlZC5hcHBlbmQoYXN0KQogICAgICAgIHNlbGYucGFzc2VkX3doZXJlLmFwcGVuZChzZWxmLmxpbmVudW1iZXIpCiAgICAgICAgaWYgaXNpbnN0YW5jZShhc3QsIChsaXN0LCB0dXBsZSwgc2V0LCBmcm96ZW5zZXQpKToKICAgICAgICAgICAgc2VsZi5wcmludF9saXN0KGFzdCkKICAgICAgICBlbGlmIGlzaW5zdGFuY2UoYXN0LCAocmVucHkuYXN0LlB5RXhwciwgcmVucHkuYXN0c3VwcG9ydC5QeUV4cHIpKToKICAgICAgICAgICAgc2VsZi5wcmludF9weWV4cHIoYXN0KQogICAgICAgIGVsaWYgaXNpbnN0YW5jZShhc3QsIGRpY3QpOgogICAgICAgICAgICBzZWxmLnByaW50X2RpY3QoYXN0KQogICAgICAgIGVsaWYgaXNpbnN0YW5jZShhc3QsIHN0cik6CiAgICAgICAgICAgIHNlbGYucHJpbnRfc3RyaW5nKGFzdCkKICAgICAgICBlbGlmIGlzaW5zdGFuY2UoYXN0LCAoYnl0ZXMsIGJ5dGVhcnJheSkpOgogICAgICAgICAgICBzZWxmLnByaW50X2J5dGVzKGFzdCkKICAgICAgICBlbGlmIGlzaW5zdGFuY2UoYXN0LCAoaW50LCBib29sKSkgb3IgYXN0IGlzIE5vbmU6CiAgICAgICAgICAgIHNlbGYucHJpbnRfb3RoZXIoYXN0KQogICAgICAgIGVsaWYgaW5zcGVjdC5pc2NsYXNzKGFzdCk6CiAgICAgICAgICAgIHNlbGYucHJpbnRfY2xhc3MoYXN0KQogICAgICAgIGVsaWYgaXNpbnN0YW5jZShhc3QsIG9iamVjdCk6CiAgICAgICAgICAgIHNlbGYucHJpbnRfb2JqZWN0KGFzdCkKICAgICAgICBlbHNlOgogICAgICAgICAgICBzZWxmLnByaW50X290aGVyKGFzdCkKICAgICAgICBzZWxmLnBhc3NlZF93aGVyZS5wb3AoKQogICAgICAgIHNlbGYucGFzc2VkLnBvcCgpCgogICAgZGVmIHByaW50X2xpc3Qoc2VsZiwgYXN0KToKICAgICAgICAjIGhhbmRsZXMgdGhlIHByaW50aW5nIG9mIHNpbXBsZSBjb250YWluZXJzIG9mIE4gZWxlbWVudHMuCiAgICAgICAgaWYgdHlwZShhc3QpIG5vdCBpbiAobGlzdCwgdHVwbGUsIHNldCwgZnJvemVuc2V0KToKICAgICAgICAgICAgc2VsZi5wKHJlcHIodHlwZShhc3QpKSkKCiAgICAgICAgICAgIGZvciBrIGluIChsaXN0LCB0dXBsZSwgc2V0LCBmcm96ZW5zZXQpOgogICAgICAgICAgICAgICAgaWYgaXNpbnN0YW5jZShhc3QsIGspOgogICAgICAgICAgICAgICAgICAgIGtsYXNzID0gawoKICAgICAgICBlbHNlOgogICAgICAgICAgICBrbGFzcyA9IGFzdC5fX2NsYXNzX18KCiAgICAgICAgc2VsZi5wKHNlbGYuTUFQX09QRU5ba2xhc3NdKQoKICAgICAgICBzZWxmLmluZCgxLCBhc3QpCiAgICAgICAgZm9yIGksIG9iaiBpbiBlbnVtZXJhdGUoYXN0KToKICAgICAgICAgICAgc2VsZi5w"
        <nul set /p="cmludF9hc3Qob2JqKQogICAgICAgICAgICBpZiBpKzEgIT0gbGVuKGFzdCk6CiAgICAgICAgICAgICAgICBzZWxmLnAoJywnKQogICAgICAgICAgICAgICAgc2VsZi5pbmQoKQogICAgICAgIHNlbGYuaW5kKC0xLCBhc3QpCiAgICAgICAgc2VsZi5wKHNlbGYuTUFQX0NMT1NFW2tsYXNzXSkKCiAgICBkZWYgcHJpbnRfZGljdChzZWxmLCBhc3QpOgogICAgICAgICMgaGFuZGxlcyB0aGUgcHJpbnRpbmcgb2YgZGljdGlvbmFyaWVzCiAgICAgICAgaWYgdHlwZShhc3QpICE9IGRpY3Q6CiAgICAgICAgICAgIHNlbGYucChyZXByKHR5cGUoYXN0KSkpCgogICAgICAgIHNlbGYucCgneycpCgogICAgICAgIHNlbGYuaW5kKDEsIGFzdCkKICAgICAgICBmb3IgaSwga2V5IGluIGVudW1lcmF0ZShhc3QpOgogICAgICAgICAgICBzZWxmLnByaW50X2FzdChrZXkpCiAgICAgICAgICAgIHNlbGYucCgnOiAnKQogICAgICAgICAgICBzZWxmLnByaW50X2FzdChhc3Rba2V5XSkKICAgICAgICAgICAgaWYgaSsxICE9IGxlbihhc3QpOgogICAgICAgICAgICAgICAgc2VsZi5wKCcsJykKICAgICAgICAgICAgICAgIHNlbGYuaW5kKCkKICAgICAgICBzZWxmLmluZCgtMSwgYXN0KQogICAgICAgIHNlbGYucCgnfScpCgogICAgZGVmIHNob3VsZF9wcmludF9rZXkoc2VsZiwgYXN0LCBrZXkpOgogICAgICAgIGlmIGtleS5zdGFydHN3aXRoKCdfJykgb3Igbm90IGhhc2F0dHIoYXN0LCBrZXkpIG9yIGluc3BlY3QuaXNyb3V0aW5lKGdldGF0dHIoYXN0LCBrZXkpKToKICAgICAgICAgICAgcmV0dXJuIEZhbHNlCiAgICAgICAgZWxpZiBub3Qgc2VsZi5jb21wYXJhYmxlOgogICAgICAgICAgICByZXR1cm4gVHJ1ZQogICAgICAgIGVsaWYga2V5ID09ICdzZXJpYWwnOgogICAgICAgICAgICBhc3Quc2VyaWFsID0gMAogICAgICAgIGVsaWYga2V5ID09ICdjb2xfb2Zmc2V0JzoKICAgICAgICAgICAgYXN0LmNvbF9vZmZzZXQgPSAwICAjIFRPRE8gbWF5YmUgbWFrZSB0aGlzIG1hdGNoPwogICAgICAgIGVsaWYga2V5ID09ICduYW1lJyBhbmQgdHlwZShhc3QubmFtZSkgPT0gdHVwbGU6CiAgICAgICAgICAgIG5hbWUgPSBhc3QubmFtZVswXQogICAgICAgICAgICBpZiBpc2luc3RhbmNlKG5hbWUsIHN0cik6CiAgICAgICAgICAgICAgICBuYW1lID0gbmFtZS5lbmNvZGUoJ3V0Zi04JykKICAgICAgICAgICAgYXN0Lm5hbWUgPSAobmFtZS5zcGxpdChiJy8nKVstMV0sIDAsIDApCiAgICAgICAgZWxpZiBrZXkgPT0gJ2xvY2F0aW9uJyBhbmQgdHlwZShhc3QubG9jYXRpb24pID09IHR1cGxlOgogICAgICAgICAgICBpZiBsZW4oYXN0LmxvY2F0aW9uKSA9PSA0OgogICAgICAgICAgICAgICAgYXN0LmxvY2F0aW9uID0gKGFzdC5sb2NhdGlvblswXS5zcGxpdCgnLycpWy0xXS5zcGxpdCgnXFwnKVstMV0sCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgYXN0LmxvY2F0aW9uWzFdLCBhc3QubG9jYXRpb25bMl0sIDApCiAgICAgICAgICAgIGVsaWYgbGVuKGFzdC5sb2NhdGlvbikgPT0gMzoKICAgICAgICAgICAgICAgIGFzdC5sb2NhdGlvbiA9IChhc3QubG9jYXRpb25bMF0uc3BsaXQoJy8nKVstMV0uc3BsaXQoJ1xcJylbLTFdLAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGFzdC5sb2NhdGlvblsxXSwgMCkKICAgICAgICAgICAgZWxpZiBsZW4oYXN0LmxvY2F0aW9uKSA9PSAyOgogICAgICAgICAgICAgICAgYXN0LmxvY2F0aW9uID0gKGFzdC5sb2NhdGlvblswXS5zcGxpdCgnLycpWy0xXS5zcGxpdCgnXFwnKVstMV0sCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgYXN0LmxvY2F0aW9uWzFdKQogICAgICAgIGVsaWYga2V5ID09ICdsb2MnIGFuZCB0eXBlKGFzdC5sb2MpID09IHR1cGxlOgogICAgICAgICAgICBhc3QubG9jID0gKGFzdC5sb2NbMF0uc3BsaXQoJy8nKVstMV0uc3BsaXQoJ1xcJylbLTFdLCBhc3QubG9jWzFdKQogICAgICAgIGVsaWYga2V5ID09ICdmaWxlbmFtZSc6CiAgICAgICAgICAgIGFzdC5maWxlbmFtZSA9IGFzdC5maWxlbmFtZS5zcGxpdCgnLycpWy0xXS5zcGxpdCgnXFwnKVstMV0KICAgICAgICBlbGlmIChrZXkgPT0gJ3BhcmFtZXRlcnMnCiAgICAgICAgICAgICAgYW5kIGFzdC5wYXJhbWV0ZXJzIGlzIE5vbmUKICAgICAgICAgICAgICBhbmQgaXNpbnN0YW5jZShhc3QsIHJlbnB5LnNjcmVlbmxhbmcuU2NyZWVuTGFuZ1NjcmVlbikpOgogICAgICAgICAgICAjIFdoZW4gbm8gcGFyYW1ldGVycyBleGlzdCwgc29tZSB2ZXJzaW9ucyBvZiBSZW4nUHkgc2V0IHBhcmFtZXRlcnMKICAgICAgICAgICAgIyB0byBOb25lIGFuZCBzb21lIGRvbid0IHNldCBpdCBhdCBhbGwuCiAgICAgICAgICAgIHJldHVybiBGYWxzZQogICAgICAgIGVsaWYgKGtleSA9PSAnaGlkZScKICAgICAgICAgICAgICBhbmQgYXN0LmhpZGUgaXMgRmFsc2UKICAgICAgICAgICAgICBhbmQgKGlzaW5zdGFuY2UoYXN0LCByZW5weS5hc3QuUHl0aG9uKQogICAgICAgICAgICAgICAgICAgb3IgaXNpbnN0YW5jZShhc3QsIHJlbnB5LmFzdC5MYWJlbCkpKToKICAgICAgICAgICAgIyBXaGVuIGhpZGUgaXNuJ3Qgc2V0LCBzb21lIHZlcnNpb25zIG9mIFJlbidQeSBzZXQgaXQgdG8gRmFsc2UgYW5kCiAgICAgICAgICAgICMgc29tZSBkb24ndCBzZXQgaXQgYXQgYWxsLgogICAgICAgICAgICByZXR1cm4gRmFsc2UKICAgICAgICBlbGlmIChrZXkgPT0gJ2F0dHJpYnV0ZXMnCiAgICAgICAgICAgICAgYW5kIGFzdC5hdHRyaWJ1dGVzIGlzIE5vbmUKICAgICAgICAgICAgICBhbmQgaXNpbnN0YW5jZShhc3QsIHJlbnB5LmFzdC5TYXkpKToKICAgICAgICAgICAgIyBXaGVuIG5vIGF0dHJpYnV0ZXMgYXJlIHNldCwgc29tZSB2ZXJzaW9ucyBvZiBSZW4nUHkgc2V0IGl0IHRvIE5vbmUKICAgICAgICAgICAgIyBhbmQgc29tZSBkb24ndCBzZXQgaXQgYXQgYWxsLgogICAgICAgICAgICByZXR1cm4gRmFsc2UKICAgICAgICBlbGlmIChrZXkgPT0gJ3RlbXBvcmFyeV9hdHRyaWJ1dGVzJwogICAgICAgICAgICAgIGFuZCBhc3QudGVtcG9yYXJ5X2F0dHJpYnV0ZXMgaXMgTm9uZQogICAgICAgICAgICAgIGFuZCBpc2luc3RhbmNlKGFzdCwgcmVucHkuYXN0LlNheSkpOgogICAgICAgICAgICAjIFdoZW4gbm8gdGVtcG9yYXJ5IGF0dHJpYnV0ZXMgYXJlIHNldCwgc29tZSB2ZXJzaW9ucyBvZiBSZW4nUHkgc2V0CiAgICAgICAgICAgICMgaXQgdG8gTm9uZSBhbmQgc29tZSBkb24ndCBzZXQgaXQgYXQgYWxsLgogICAgICAgICAgICByZXR1cm4gRmFsc2UKICAgICAgICBlbGlmIChrZXkgPT0gJ3JvbGxiYWNrJwogICAgICAgICAgICAgIGFuZCBhc3Qucm9sbGJhY2sgPT0gJ25vcm1hbCcKICAgICAgICAgICAgICBhbmQgaXNpbnN0YW5jZShhc3QsIHJlbnB5LmFzdC5TYXkpKToKICAgICAgICAgICAgIyBXaGVuIHJvbGxiYWNrIGlzIG5vcm1hbCwgc29tZSB2ZXJzaW9ucyBvZiBSZW4nUHkgc2V0IGl0IHRvICdub3JtYWwnCiAgICAgICAgICAgICMgYW5kIHNvbWUgZG9uJ3Qgc2V0IGl0IGF0IGFsbC4KICAgICAgICAgICAgcmV0dXJuIEZhbHNlCiAgICAgICAgZWxpZiAoa2V5ID09ICdibG9jaycKICAgICAgICAgICAgICBhbmQgYXN0LmJsb2NrID09IFtdCiAgICAgICAgICAgICAgYW5kIGlzaW5zdGFuY2UoYXN0LCByZW5weS5hc3QuVXNlclN0YXRlbWVudCkpOgogICAgICAgICAgICAjIFdoZW4gdGhlcmUncyBubyBibG9jaywgc29tZSB2ZXJzaW9ucyBvZiBSZW4nUHkgc2V0IGl0IHRvIE5vbmUKICAgICAgICAgICAgIyBhbmQgc29tZSBkb24ndCBzZXQgaXQgYXQgYWxsLgogICAgICAgICAgICByZXR1cm4gRmFsc2UKICAgICAgICBlbGlmIChrZXkgPT0gJ3N0b3JlJwogICAgICAgICAgICAgIGFuZCBhc3Quc3RvcmUgPT0gJ3N0b3JlJwogICAgICAgICAgICAgIGFuZCBpc2luc3RhbmNlKGFzdCwgcmVucHkuYXN0LlB5dGhvbikpOgogICAgICAgICAgICAjIFdoZW4gYSBzdG9yZSBpc24ndCBzcGVjaWZpZWQsIHNvbWUgdmVyc2lvbnMgb2YgUmVuJ1B5IHNldCBpdCB0bwogICAgICAgICAgICAjICJzdG9yZSIgYW5kIHNvbWUgZG9uJ3Qgc2V0IGl0IGF0IGFsbC4KICAgICAgICAgICAgcmV0dXJuIEZhbHNlCiAgICAgICAgZWxpZiBrZXkgPT0gJ3RyYW5zbGF0YWJsZScgYW5kIGlzaW5zdGFuY2UoYXN0LCByZW5weS5hc3QuVXNlclN0YXRlbWVudCk6CiAgICAgICAgICAgICMgT2xkIHZlcnNpb25zIG9mIFJlbidQeSBkaWRuJ3QgaGF2ZSB0aGlzIGF0dHJpYnV0ZSwgYW5kIGl0J3Mgbm90CiAgICAgICAgICAgICMgY29udHJvbGxhYmxlIGZyb20gdGhlIHNvdXJjZS4KICAgICAgICAgICAgcmV0dXJuIEZhbHNlCiAgICAgICAgZWxpZiBrZXkgPT0gJ2hvdHNwb3QnIGFuZCBpc2luc3RhbmNlKGFzdCwgcmVucHkuc2wyLnNsYXN0LlNMRGlzcGxheWFibGUpOgogICAgICAgICAgICAjIE9sZCB2ZXJzaW9ucyBvZiBSZW4nUHkgZGlkbid0IGhhdmUgdGhpcyBhdHRyaWJ1dGUsIGFuZCBpdCdzIG5vdAogICAgICAgICAgICAjIGNvbnRyb2xsYWJsZSBmcm9tIHRoZSBzb3VyY2UuCiAgICAgICAgICAgIHJldHVybiBGYWxzZQogICAgICAgIHJldHVybiBUcnVlCgogICAgZGVmIHByaW50X29iamVjdChzZWxmLCBhc3QpOgogICAgICAgICMgaGFuZGxlcyB0aGUgcHJpbnRpbmcgb2YgYW55dGhpbmcgdW5rbm93biB3aGljaCBpbmhlcml0cyBmcm9tIG9iamVjdC4KICAgICAgICAjIHByaW50cyB0aGUgdmFsdWVzIG9mIHJlbGV2YW50IGF0dHJpYnV0ZXMgaW4gYSBkaWN0aW9uYXJ5LWxpa2Ugd2F5CiAgICAgICAgIyBpdCB3aWxsIG5vdCBwcmludCBhbnl0aGluZyB3aGljaCBpcyBhIGJvdW5kIG1ldGhvZCBvciBzdGFydHMgd2l0aCBhIF8KICAgICAgICBzZWxmLnAoJzwnKQogICAgICAgIHNlbGYucChzdHIoYXN0Ll9fY2xhc3NfXylbODotMl0gaWYgaGFzYXR0cihhc3QsICdfX2NsYXNzX18nKSBlbHNlIHN0cihhc3QpKQoKICAgICAgICBrZXlzID0gbGlzdChpIGZvciBpIGluIGRpcihhc3QpIGlmIHNlbGYuc2hvdWxkX3ByaW50X2tleShhc3QsIGkpKQogICAgICAgIGlmIGtleXM6CiAgICAgICAgICAgIHNlbGYucCgnICcpCiAgICAgICAgc2VsZi5pbmQoMSwga2V5cykKICAgICAgICBmb3IgaSwga2V5IGluIGVudW1lcmF0ZShrZXlzKToKICAgICAgICAgICAgc2VsZi5wKCcuJykKICAgICAgICAgICAgc2VsZi5wKHN0cihrZXkpKQogICAgICAgICAgICBzZWxmLnAoJyA9ICcpCiAgICAgICAgICAgIHNlbGYucHJpbnRfYXN0KGdldGF0dHIoYXN0LCBrZXkpKQogICAgICAgICAgICBpZiBpKzEgIT0gbGVuKGtleXMpOgogICAgICAgICAgICAgICAgc2VsZi5wKCcsJykKICAgICAgICAgICAgICAgIHNlbGYuaW5kKCkKICAgICAgICBzZWxmLmluZCgtMSwga2V5cykKICAgICAgICBzZWxmLnAoJz4nKQoKICAgIGRlZiBwcmludF9weWV4cHIoc2VsZiwgYXN0KToKICAgICAgICBpZiBub3Qgc2VsZi5ub19weWV4cHI6CiAgICAgICAgICAgIHNlbGYucHJpbnRfb2JqZWN0KGFzdCkKICAgICAgICAgICAgc2VsZi5wKCcgPSAnKQogICAgICAgIHNlbGYucHJpbnRfc3RyaW5nKGFzdCkKCiAgICBkZWYgcHJpbnRfY2xhc3Moc2VsZiwgYXN0KToKICAgICAgICAjIGhhbmRsZXMgdGhlIHByaW50aW5nIG9mIGNsYXNzZXMKICAgICAgICBzZWxmLnAoJzxjbGFzcyAnKQogICAgICAgIHNlbGYucChzdHIoYXN0KVs4Oi0yXSkKICAgICAgICBzZWxmLnAoJz4nKQoKICAgIGRlZiBwcmludF9zdHJpbmcoc2Vs"
        <nul set /p="ZiwgYXN0KToKICAgICAgICAjIHByaW50cyB0aGUgcmVwcmVzZW50YXRpb24gb2YgYSBzdHJpbmcuIElmIHRoZXJlIGFyZSBuZXdsaW5lcyBpbiB0aGlzIHN0cmluZywKICAgICAgICAjIGl0IHdpbGwgcHJpbnQgaXQgYXMgYSBkb2NzdHJpbmcuCiAgICAgICAgaWYgJ1xuJyBpbiBhc3Q6CiAgICAgICAgICAgIGFzdGxpc3QgPSBhc3Quc3BsaXQoJ1xuJykKICAgICAgICAgICAgc2VsZi5wKCciIiInKQogICAgICAgICAgICBzZWxmLnAoc2VsZi5lc2NhcGVfc3RyaW5nKGFzdGxpc3QucG9wKDApKSkKICAgICAgICAgICAgZm9yIGksIGl0ZW0gaW4gZW51bWVyYXRlKGFzdGxpc3QpOgogICAgICAgICAgICAgICAgc2VsZi5wKCdcbicpCiAgICAgICAgICAgICAgICBzZWxmLnAoc2VsZi5lc2NhcGVfc3RyaW5nKGl0ZW0pKQogICAgICAgICAgICBzZWxmLnAoJyIiIicpCiAgICAgICAgICAgIHNlbGYuaW5kKCkKCiAgICAgICAgZWxzZToKICAgICAgICAgICAgc2VsZi5wKHJlcHIoYXN0KSkKCiAgICBkZWYgcHJpbnRfYnl0ZXMoc2VsZiwgYXN0KToKICAgICAgICAjIHByaW50cyB0aGUgcmVwcmVzZW50YXRpb24gb2YgYSBieXRlcyBvYmplY3QuIElmIHRoZXJlIGFyZSBuZXdsaW5lcyBpbiB0aGlzIHN0cmluZywKICAgICAgICAjIGl0IHdpbGwgcHJpbnQgaXQgYXMgYSBkb2NzdHJpbmcuCiAgICAgICAgaXNfYnl0ZWFycmF5ID0gaXNpbnN0YW5jZShhc3QsIGJ5dGVhcnJheSkKCiAgICAgICAgaWYgYidcbicgaW4gYXN0OgogICAgICAgICAgICBhc3RsaXN0ID0gYXN0LnNwbGl0KGInXG4nKQogICAgICAgICAgICBpZiBpc19ieXRlYXJyYXk6CiAgICAgICAgICAgICAgICBzZWxmLnAoJ2J5dGVhcnJheSgnKQogICAgICAgICAgICBzZWxmLnAoJ2InKQogICAgICAgICAgICBzZWxmLnAoJyIiIicpCiAgICAgICAgICAgIHNlbGYucChzZWxmLmVzY2FwZV9zdHJpbmcoYXN0bGlzdC5wb3AoMCkpKQogICAgICAgICAgICBmb3IgaSwgaXRlbSBpbiBlbnVtZXJhdGUoYXN0bGlzdCk6CiAgICAgICAgICAgICAgICBzZWxmLnAoJ1xuJykKICAgICAgICAgICAgICAgIHNlbGYucChzZWxmLmVzY2FwZV9zdHJpbmcoaXRlbSkpCiAgICAgICAgICAgIHNlbGYucCgnIiIiJykKICAgICAgICAgICAgaWYgaXNfYnl0ZWFycmF5OgogICAgICAgICAgICAgICAgc2VsZi5wKCcpJykKICAgICAgICAgICAgc2VsZi5pbmQoKQoKICAgICAgICBlbHNlOgogICAgICAgICAgICBzZWxmLnAocmVwcihhc3QpKQoKICAgIGRlZiBlc2NhcGVfc3RyaW5nKHNlbGYsIHN0cmluZyk6CiAgICAgICAgIyBlc3NlbnRpYWxseSB0aGUgcmVwcmVzZW50YXRpb24gb2YgYSBzdHJpbmcgd2l0aG91dCB0aGUgc3Vycm91bmRpbmcgcXVvdGVzCiAgICAgICAgaWYgaXNpbnN0YW5jZShzdHJpbmcsIHN0cik6CiAgICAgICAgICAgIHJldHVybiByZXByKHN0cmluZylbMTotMV0KICAgICAgICBlbGlmIGlzaW5zdGFuY2Uoc3RyaW5nLCBieXRlcyk6CiAgICAgICAgICAgIHJldHVybiByZXByKHN0cmluZylbMjotMV0KICAgICAgICBlbGlmIGlzaW5zdGFuY2Uoc3RyaW5nLCBieXRlYXJyYXkpOgogICAgICAgICAgICByZXR1cm4gcmVwcihieXRlcyhzdHJpbmcpKVsyOi0xXQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHJldHVybiBzdHJpbmcKCiAgICBkZWYgcHJpbnRfb3RoZXIoc2VsZiwgYXN0KToKICAgICAgICAjIHVzZWQgYXMgYSBsYXN0IGZhbGxiYWNrCiAgICAgICAgc2VsZi5wKHJlcHIoYXN0KSkKCiAgICBkZWYgaW5kKHNlbGYsIGRpZmZfaW5kZW50PTAsIGFzdD1Ob25lKToKICAgICAgICAjIHByaW50IGEgbmV3bGluZSBhbmQgaW5kZW50LiBkaWZmX2luZGVudCByZXByZXNlbnRzIHRoZSBkaWZmZXJlbmNlIGluIGluZGVudGF0aW9uCiAgICAgICAgIyBjb21wYXJlZCB0byB0aGUgbGFzdCBsaW5lLiBpdCB3aWxsIGNoZWNrIHRoZSBsZW5ndGggb2YgYXN0IHRvIGRldGVybWluZSBpZiBpdAogICAgICAgICMgc2hvdWxkbid0IGluZGVudCBpbiBjYXNlIHRoZXJlJ3Mgb25seSBvbmUgb3IgemVybyBvYmplY3RzIGluIHRoaXMgb2JqZWN0IHRvIHByaW50CiAgICAgICAgaWYgYXN0IGlzIE5vbmUgb3IgbGVuKGFzdCkgPiAxOgogICAgICAgICAgICBzZWxmLmluZGVudCArPSBkaWZmX2luZGVudAogICAgICAgICAgICBzZWxmLnAoJ1xuJyArIHNlbGYuaW5kZW50YXRpb24gKiBzZWxmLmluZGVudCkKCiAgICBkZWYgcChzZWxmLCBzdHJpbmcpOgogICAgICAgICMgd3JpdGUgdGhlIHN0cmluZyB0byB0aGUgc3RyZWFtCiAgICAgICAgc3RyaW5nID0gc3RyKHN0cmluZykKICAgICAgICBzZWxmLmxpbmVudW1iZXIgKz0gc3RyaW5nLmNvdW50KCdcbicpCiAgICAgICAgc2VsZi5vdXRfZmlsZS53cml0ZShzdHJpbmcpCiMgQ29weXJpZ2h0IChjKSAyMDEyLTIwMjQgWXVyaSBLLiBTY2hsZXNuZXIsIENlbnNvcmVkVXNlcm5hbWUsIEphY2ttY2Jhcm4KIwojIFBlcm1pc3Npb24gaXMgaGVyZWJ5IGdyYW50ZWQsIGZyZWUgb2YgY2hhcmdlLCB0byBhbnkgcGVyc29uIG9idGFpbmluZyBhIGNvcHkKIyBvZiB0aGlzIHNvZnR3YXJlIGFuZCBhc3NvY2lhdGVkIGRvY3VtZW50YXRpb24gZmlsZXMgKHRoZSAiU29mdHdhcmUiKSwgdG8gZGVhbAojIGluIHRoZSBTb2Z0d2FyZSB3aXRob3V0IHJlc3RyaWN0aW9uLCBpbmNsdWRpbmcgd2l0aG91dCBsaW1pdGF0aW9uIHRoZSByaWdodHMKIyB0byB1c2UsIGNvcHksIG1vZGlmeSwgbWVyZ2UsIHB1Ymxpc2gsIGRpc3RyaWJ1dGUsIHN1YmxpY2Vuc2UsIGFuZC9vciBzZWxsCiMgY29waWVzIG9mIHRoZSBTb2Z0d2FyZSwgYW5kIHRvIHBlcm1pdCBwZXJzb25zIHRvIHdob20gdGhlIFNvZnR3YXJlIGlzCiMgZnVybmlzaGVkIHRvIGRvIHNvLCBzdWJqZWN0IHRvIHRoZSBmb2xsb3dpbmcgY29uZGl0aW9uczoKIwojIFRoZSBhYm92ZSBjb3B5cmlnaHQgbm90aWNlIGFuZCB0aGlzIHBlcm1pc3Npb24gbm90aWNlIHNoYWxsIGJlIGluY2x1ZGVkIGluCiMgYWxsIGNvcGllcyBvciBzdWJzdGFudGlhbCBwb3J0aW9ucyBvZiB0aGUgU29mdHdhcmUuCiMKIyBUSEUgU09GVFdBUkUgSVMgUFJPVklERUQgIkFTIElTIiwgV0lUSE9VVCBXQVJSQU5UWSBPRiBBTlkgS0lORCwgRVhQUkVTUyBPUgojIElNUExJRUQsIElOQ0xVRElORyBCVVQgTk9UIExJTUlURUQgVE8gVEhFIFdBUlJBTlRJRVMgT0YgTUVSQ0hBTlRBQklMSVRZLAojIEZJVE5FU1MgRk9SIEEgUEFSVElDVUxBUiBQVVJQT1NFIEFORCBOT05JTkZSSU5HRU1FTlQuIElOIE5PIEVWRU5UIFNIQUxMIFRIRQojIEFVVEhPUlMgT1IgQ09QWVJJR0hUIEhPTERFUlMgQkUgTElBQkxFIEZPUiBBTlkgQ0xBSU0sIERBTUFHRVMgT1IgT1RIRVIKIyBMSUFCSUxJVFksIFdIRVRIRVIgSU4gQU4gQUNUSU9OIE9GIENPTlRSQUNULCBUT1JUIE9SIE9USEVSV0lTRSwgQVJJU0lORyBGUk9NLAojIE9VVCBPRiBPUiBJTiBDT05ORUNUSU9OIFdJVEggVEhFIFNPRlRXQVJFIE9SIFRIRSBVU0UgT1IgT1RIRVIgREVBTElOR1MgSU4gVEhFCiMgU09GVFdBUkUuCgpmcm9tIC51dGlsIGltcG9ydCBEZWNvbXBpbGVyQmFzZSwgV29yZENvbmNhdGVuYXRvciwgRGlzcGF0Y2hlcgoKaW1wb3J0IHJlbnB5CgpkZWYgcHByaW50KG91dF9maWxlLCBhc3QsIG9wdGlvbnMsCiAgICAgICAgICAgaW5kZW50X2xldmVsPTAsIGxpbmVudW1iZXI9MSwgc2tpcF9pbmRlbnRfdW50aWxfd3JpdGU9RmFsc2UpOgogICAgcmV0dXJuIEFUTERlY29tcGlsZXIob3V0X2ZpbGUsIG9wdGlvbnMpLmR1bXAoCiAgICAgICAgYXN0LCBpbmRlbnRfbGV2ZWwsIGxpbmVudW1iZXIsIHNraXBfaW5kZW50X3VudGlsX3dyaXRlKQoKY2xhc3MgQVRMRGVjb21waWxlcihEZWNvbXBpbGVyQmFzZSk6CiAgICAiIiIKICAgIEFuIG9iamVjdCB0aGF0IGhhbmRsZXMgZGVjb21waWxhdGlvbiBvZiBhdGwgYmxvY2tzIGZyb20gdGhlIHJlbidweSBBU1QKICAgICIiIgoKICAgIGRpc3BhdGNoID0gRGlzcGF0Y2hlcigpCgogICAgZGVmIGR1bXAoc2VsZiwgYXN0LCBpbmRlbnRfbGV2ZWw9MCwgbGluZW51bWJlcj0xLCBza2lwX2luZGVudF91bnRpbF93cml0ZT1GYWxzZSk6CiAgICAgICAgIyBBdCB0aGlzIHBvaW50LCB0aGUgcHJlY2VkaW5nICI6IiBoYXMgYmVlbiB3cml0dGVuLCBhbmQgaW5kZW50IGhhc24ndCBiZWVuIGluY3JlYXNlZAogICAgICAgICMgeWV0LiBUaGVyZSdzIG5vIGNvbW1vbiBzeW50YXggZm9yIHN0YXJ0aW5nIGFuIEFUTCBub2RlLCBhbmQgdGhlIGJhc2UgYmxvY2sgdGhhdCBpcwogICAgICAgICMgY3JlYXRlZCBpcyBqdXN0IGEgUmF3QmxvY2suIG5vcm1hbGx5IFJhd0Jsb2NrcyBhcmUgY3JlYXRlZCB3aXRoIGEgYmxvY2s6IHN0YXRlbWVudAogICAgICAgICMgc28gd2UgY2Fubm90IGp1c3QgcmV1c2UgdGhlIG5vZGUgZm9yIHRoYXQuIEluc3RlYWQsIHdlIGltcGxlbWVudCB0aGUgdG9wIGxldmVsIG5vZGUKICAgICAgICAjIGRpcmVjdGx5IGhlcmUKICAgICAgICBzZWxmLmluZGVudF9sZXZlbCA9IGluZGVudF9sZXZlbAogICAgICAgIHNlbGYubGluZW51bWJlciA9IGxpbmVudW1iZXIKICAgICAgICBzZWxmLnNraXBfaW5kZW50X3VudGlsX3dyaXRlID0gc2tpcF9pbmRlbnRfdW50aWxfd3JpdGUKCiAgICAgICAgc2VsZi5wcmludF9ibG9jayhhc3QpCgogICAgICAgIHJldHVybiBzZWxmLmxpbmVudW1iZXIKCiAgICBkZWYgcHJpbnRfbm9kZShzZWxmLCBhc3QpOgogICAgICAgICMgTGluZSBhZHZhbmNlbWVudCBsb2dpYzoKICAgICAgICBpZiBoYXNhdHRyKGFzdCwgImxvYyIpOgogICAgICAgICAgICBpZiBpc2luc3RhbmNlKGFzdCwgcmVucHkuYXRsLlJhd0Jsb2NrKToKICAgICAgICAgICAgICAgIHNlbGYuYWR2YW5jZV90b19ibG9jayhhc3QpCgogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2xpbmUoYXN0LmxvY1sxXSkKCiAgICAgICAgc2VsZi5kaXNwYXRjaC5nZXQodHlwZShhc3QpLCB0eXBlKHNlbGYpLnByaW50X3Vua25vd24pKHNlbGYsIGFzdCkKCiAgICBkZWYgcHJpbnRfYmxvY2soc2VsZiwgYmxvY2spOgogICAgICAgICMgUHJpbnRzIGEgYmxvY2sgb2YgQVRMIHN0YXRlbWVudHMKICAgICAgICAjIGJsb2NrIGlzIGEgcmVucHkuYXRsLlJhd0Jsb2NrIGluc3RhbmNlLgogICAgICAgIHdpdGggc2VsZi5pbmNyZWFzZV9pbmRlbnQoKToKICAgICAgICAgICAgIyByZW4ncHkgcmVxdWlyZXMgdGhhdCBhbmltYXRpb24gaXMgdGhlIGZpcnN0IHN0YXRlbWVudCBpbiBhIGJsb2NrLCBzbyBwcmludCBpdCBmaXJzdAogICAgICAgICAgICAjIGl0IGRvZXNuJ3QgYWN0dWFsbHkgc2VlbSB0byBjaGVjayB0aGF0IHRob3VnaD8KICAgICAgICAgICAgaWYgYmxvY2suYW5pbWF0aW9uOgogICAgICAgICAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgICAgICAgICAgc2VsZi53cml0ZSgiYW5pbWF0aW9uIikKCiAgICAgICAgICAgIGlmIGJsb2NrLnN0YXRlbWVudHM6CiAgICAgICAgICAgICAgICBzZWxmLnByaW50X25vZGVzKGJsb2NrLnN0YXRlbWVudHMpCgogICAgICAgICAgICAjIElmIGEgc3RhdGVtZW50IGVuZHMgd2l0aCBhIGNvbG9uIGJ1dCBoYXMgbm8gYmxvY2sgYWZ0ZXIgaXQsIGxvYyB3aWxsCiAgICAgICAgICAgICMgZ2V0IHNldCB0byAoJycsIDApLiBUaGF0IGlzbid0IHN1cHBvc2VkIHRvIGJlIHZhbGlkIHN5bnRheCwgYnV0IGl0J3MKICAgICAgICAgICAgIyB0aGUgb25seSB0aGluZyB0aGF0IGNhbiBnZW5lcmF0ZSB0"
        <nul set /p="aGF0LCBzbyB3ZSBkbyBub3Qgd3JpdGUgInBhc3MiIHRoZW4uCiAgICAgICAgICAgIGVsaWYgYmxvY2subG9jICE9ICgnJywgMCk6CgogICAgICAgICAgICAgICAgIyBpZiB0aGVyZSB3ZXJlIG5vIGNvbnRlbnRzIGluc2VydCBhIHBhc3Mgbm9kZSB0byBrZWVwIHN5bnRheCB2YWxpZC4KICAgICAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoInBhc3MiKQoKICAgIGRlZiBhZHZhbmNlX3RvX2Jsb2NrKHNlbGYsIGJsb2NrKToKICAgICAgICAjIG5vdGU6IHRoZSBsb2NhdGlvbiBwcm9wZXJ0eSBvZiBhIFJhd0Jsb2NrIHBvaW50cyB0byB0aGUgZmlyc3QgbGluZSBvZiB0aGUgYmxvY2ssCiAgICAgICAgIyBub3QgdGhlIHN0YXRlbWVudCB0aGF0IGNyZWF0ZWQgaXQuCiAgICAgICAgIyBpdCBjYW4gYWxzbyBjb250YWluIHRoZSBmb2xsb3dpbmcgbm9uc2Vuc2UgaWYgdGhlcmUgd2FzIG5vIGJsb2NrIGZvciBzb21lIHJlYXNvbi4KICAgICAgICBpZiBibG9jay5sb2MgIT0gKCcnLCAwKToKICAgICAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2xpbmUoYmxvY2subG9jWzFdIC0gMSkKCiAgICBAZGlzcGF0Y2gocmVucHkuYXRsLlJhd011bHRpcHVycG9zZSkKICAgIGRlZiBwcmludF9hdGxfcmF3bXVsdGkoc2VsZiwgYXN0KToKICAgICAgICB3YXJwX3dvcmRzID0gV29yZENvbmNhdGVuYXRvcihGYWxzZSkKCiAgICAgICAgIyB3YXJwZXJzCiAgICAgICAgIyBJIHRoaW5rIHNvbWV0aGluZyBjaGFuZ2VkIGFib3V0IHRoZSBoYW5kbGluZyBvZiBwYXVzZSwgdGhhdCBsYXN0IHNwZWNpYWwgY2FzZQogICAgICAgICMgZG9lc24ndCBsb29rIG5lY2Vzc2FyeSBhbnltb3JlIGFzIGEgcHJvcGVyIHBhdXNlIHdhcnBlciBleGlzdHMgbm93IGJ1dCB3ZSdsbAogICAgICAgICMga2VlcCBpdCBhcm91bmQgZm9yIGJhY2t3YXJkcyBjb21wYXRpYmlsaXR5CiAgICAgICAgaWYgYXN0LndhcnBfZnVuY3Rpb246CiAgICAgICAgICAgIHdhcnBfd29yZHMuYXBwZW5kKCJ3YXJwIiwgYXN0LndhcnBfZnVuY3Rpb24sIGFzdC5kdXJhdGlvbikKICAgICAgICBlbGlmIGFzdC53YXJwZXI6CiAgICAgICAgICAgIHdhcnBfd29yZHMuYXBwZW5kKGFzdC53YXJwZXIsIGFzdC5kdXJhdGlvbikKICAgICAgICBlbGlmIGFzdC5kdXJhdGlvbiAhPSAiMCI6CiAgICAgICAgICAgIHdhcnBfd29yZHMuYXBwZW5kKCJwYXVzZSIsIGFzdC5kdXJhdGlvbikKCiAgICAgICAgd2FycCA9IHdhcnBfd29yZHMuam9pbigpCiAgICAgICAgd29yZHMgPSBXb3JkQ29uY2F0ZW5hdG9yKHdhcnAgYW5kIHdhcnBbLTFdICE9ICcgJywgVHJ1ZSkKCiAgICAgICAgIyByZXZvbHV0aW9uCiAgICAgICAgaWYgYXN0LnJldm9sdXRpb246CiAgICAgICAgICAgIHdvcmRzLmFwcGVuZChhc3QucmV2b2x1dGlvbikKCiAgICAgICAgIyBjaXJjbGVzCiAgICAgICAgaWYgYXN0LmNpcmNsZXMgIT0gIjAiOgogICAgICAgICAgICB3b3Jkcy5hcHBlbmQoZidjaXJjbGVzIHthc3QuY2lyY2xlc30nKQoKICAgICAgICAjIHNwbGluZXMKICAgICAgICBzcGxpbmVfd29yZHMgPSBXb3JkQ29uY2F0ZW5hdG9yKEZhbHNlKQogICAgICAgIGZvciBuYW1lLCBleHByZXNzaW9ucyBpbiBhc3Quc3BsaW5lczoKICAgICAgICAgICAgc3BsaW5lX3dvcmRzLmFwcGVuZChuYW1lLCBleHByZXNzaW9uc1stMV0pCiAgICAgICAgICAgIGZvciBleHByZXNzaW9uIGluIGV4cHJlc3Npb25zWzotMV06CiAgICAgICAgICAgICAgICBzcGxpbmVfd29yZHMuYXBwZW5kKCJrbm90IiwgZXhwcmVzc2lvbikKICAgICAgICB3b3Jkcy5hcHBlbmQoc3BsaW5lX3dvcmRzLmpvaW4oKSkKCiAgICAgICAgIyBwcm9wZXJ0aWVzCiAgICAgICAgcHJvcGVydHlfd29yZHMgPSBXb3JkQ29uY2F0ZW5hdG9yKEZhbHNlKQogICAgICAgIGZvciBrZXksIHZhbHVlIGluIGFzdC5wcm9wZXJ0aWVzOgogICAgICAgICAgICBwcm9wZXJ0eV93b3Jkcy5hcHBlbmQoa2V5LCB2YWx1ZSkKICAgICAgICB3b3Jkcy5hcHBlbmQocHJvcGVydHlfd29yZHMuam9pbigpKQoKICAgICAgICAjIHdpdGgKICAgICAgICBleHByZXNzaW9uX3dvcmRzID0gV29yZENvbmNhdGVuYXRvcihGYWxzZSkKICAgICAgICAjIFRPRE8gVGhlcmUncyBhIGxvdCBvZiBjYXNlcyB3aGVyZSBwYXNzIGlzbid0IG5lZWRlZCwgc2luY2Ugd2UgY291bGQKICAgICAgICAjIHJlb3JkZXIgc3R1ZmYgc28gdGhlcmUncyBuZXZlciAyIGV4cHJlc3Npb25zIGluIGEgcm93LiAoQW5kIGl0J3MgbmV2ZXIKICAgICAgICAjIG5lY2Vzc2FyeSBmb3IgdGhlIGxhc3Qgb25lLCBidXQgd2UgZG9uJ3Qga25vdyB3aGF0IHRoZSBsYXN0IG9uZSBpcwogICAgICAgICMgc2luY2UgaXQgY291bGQgZ2V0IHJlb3JkZXJlZC4pCiAgICAgICAgbmVlZHNfcGFzcyA9IGxlbihhc3QuZXhwcmVzc2lvbnMpID4gMQogICAgICAgIGZvciAoZXhwcmVzc2lvbiwgd2l0aF9leHByZXNzaW9uKSBpbiBhc3QuZXhwcmVzc2lvbnM6CiAgICAgICAgICAgIGV4cHJlc3Npb25fd29yZHMuYXBwZW5kKGV4cHJlc3Npb24pCiAgICAgICAgICAgIGlmIHdpdGhfZXhwcmVzc2lvbjoKICAgICAgICAgICAgICAgIGV4cHJlc3Npb25fd29yZHMuYXBwZW5kKCJ3aXRoIiwgd2l0aF9leHByZXNzaW9uKQogICAgICAgICAgICBpZiBuZWVkc19wYXNzOgogICAgICAgICAgICAgICAgZXhwcmVzc2lvbl93b3Jkcy5hcHBlbmQoInBhc3MiKQogICAgICAgIHdvcmRzLmFwcGVuZChleHByZXNzaW9uX3dvcmRzLmpvaW4oKSkKCiAgICAgICAgdG9fd3JpdGUgPSB3YXJwICsgd29yZHMuam9pbigpCiAgICAgICAgaWYgdG9fd3JpdGU6CiAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgc2VsZi53cml0ZSh0b193cml0ZSkKICAgICAgICBlbHNlOgogICAgICAgICAgICAjIEEgdHJhaWxpbmcgY29tbWEgcmVzdWx0cyBpbiBhbiBlbXB0eSBSYXdNdWx0aXB1cnBvc2UgYmVpbmcKICAgICAgICAgICAgIyBnZW5lcmF0ZWQgb24gdGhlIHNhbWUgbGluZSBhcyB0aGUgbGFzdCByZWFsIG9uZS4KICAgICAgICAgICAgc2VsZi53cml0ZSgiLCIpCgogICAgQGRpc3BhdGNoKHJlbnB5LmF0bC5SYXdCbG9jaykKICAgIGRlZiBwcmludF9hdGxfcmF3YmxvY2soc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgiYmxvY2s6IikKICAgICAgICBzZWxmLnByaW50X2Jsb2NrKGFzdCkKCiAgICBAZGlzcGF0Y2gocmVucHkuYXRsLlJhd0NoaWxkKQogICAgZGVmIHByaW50X2F0bF9yYXdjaGlsZChzZWxmLCBhc3QpOgogICAgICAgIGZvciBjaGlsZCBpbiBhc3QuY2hpbGRyZW46CiAgICAgICAgICAgIHNlbGYuYWR2YW5jZV90b19ibG9jayhjaGlsZCkKICAgICAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgICAgICBzZWxmLndyaXRlKCJjb250YWluczoiKQogICAgICAgICAgICBzZWxmLnByaW50X2Jsb2NrKGNoaWxkKQoKICAgIEBkaXNwYXRjaChyZW5weS5hdGwuUmF3Q2hvaWNlKQogICAgZGVmIHByaW50X2F0bF9yYXdjaG9pY2Uoc2VsZiwgYXN0KToKICAgICAgICBmb3IgY2hhbmNlLCBibG9jayBpbiBhc3QuY2hvaWNlczoKICAgICAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2Jsb2NrKGJsb2NrKQogICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgIHNlbGYud3JpdGUoImNob2ljZSIpCiAgICAgICAgICAgIGlmIGNoYW5jZSAhPSAiMS4wIjoKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoZicge2NoYW5jZX0nKQogICAgICAgICAgICBzZWxmLndyaXRlKCI6IikKICAgICAgICAgICAgc2VsZi5wcmludF9ibG9jayhibG9jaykKICAgICAgICBpZiAoc2VsZi5pbmRleCArIDEgPCBsZW4oc2VsZi5ibG9jaykKICAgICAgICAgICAgICAgIGFuZCBpc2luc3RhbmNlKHNlbGYuYmxvY2tbc2VsZi5pbmRleCArIDFdLCByZW5weS5hdGwuUmF3Q2hvaWNlKSk6CiAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgc2VsZi53cml0ZSgicGFzcyIpCgogICAgQGRpc3BhdGNoKHJlbnB5LmF0bC5SYXdDb250YWluc0V4cHIpCiAgICBkZWYgcHJpbnRfYXRsX3Jhd2NvbnRhaW5zZXhwcihzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKGYnY29udGFpbnMge2FzdC5leHByZXNzaW9ufScpCgogICAgQGRpc3BhdGNoKHJlbnB5LmF0bC5SYXdFdmVudCkKICAgIGRlZiBwcmludF9hdGxfcmF3ZXZlbnQoc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZShmJ2V2ZW50IHthc3QubmFtZX0nKQoKICAgIEBkaXNwYXRjaChyZW5weS5hdGwuUmF3RnVuY3Rpb24pCiAgICBkZWYgcHJpbnRfYXRsX3Jhd2Z1bmN0aW9uKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoZidmdW5jdGlvbiB7YXN0LmV4cHJ9JykKCiAgICBAZGlzcGF0Y2gocmVucHkuYXRsLlJhd09uKQogICAgZGVmIHByaW50X2F0bF9yYXdvbihzZWxmLCBhc3QpOgogICAgICAgIGZvciBuYW1lLCBibG9jayBpbiBzb3J0ZWQoYXN0LmhhbmRsZXJzLml0ZW1zKCksCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBrZXk9bGFtYmRhIGk6IGlbMV0ubG9jWzFdKToKICAgICAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2Jsb2NrKGJsb2NrKQogICAgICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgICAgIHNlbGYud3JpdGUoZidvbiB7bmFtZX06JykKICAgICAgICAgICAgc2VsZi5wcmludF9ibG9jayhibG9jaykKCiAgICBAZGlzcGF0Y2gocmVucHkuYXRsLlJhd1BhcmFsbGVsKQogICAgZGVmIHByaW50X2F0bF9yYXdwYXJhbGxlbChzZWxmLCBhc3QpOgogICAgICAgIGZvciBibG9jayBpbiBhc3QuYmxvY2tzOgogICAgICAgICAgICBzZWxmLmFkdmFuY2VfdG9fYmxvY2soYmxvY2spCiAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgc2VsZi53cml0ZSgicGFyYWxsZWw6IikKICAgICAgICAgICAgc2VsZi5wcmludF9ibG9jayhibG9jaykKICAgICAgICBpZiAoc2VsZi5pbmRleCArIDEgPCBsZW4oc2VsZi5ibG9jaykKICAgICAgICAgICAgICAgIGFuZCBpc2luc3RhbmNlKHNlbGYuYmxvY2tbc2VsZi5pbmRleCArIDFdLCByZW5weS5hdGwuUmF3UGFyYWxsZWwpKToKICAgICAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgICAgICBzZWxmLndyaXRlKCJwYXNzIikKCiAgICBAZGlzcGF0Y2gocmVucHkuYXRsLlJhd1JlcGVhdCkKICAgIGRlZiBwcmludF9hdGxfcmF3cmVwZWF0KHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoInJlcGVhdCIpCiAgICAgICAgaWYgYXN0LnJlcGVhdHM6CiAgICAgICAgICAgIHNlbGYud3JpdGUoZicge2FzdC5yZXBlYXRzfScpICAjIG5vdCBzdXJlIGlmIHRoaXMgaXMgZXZlbiBhIHN0cmluZwoKICAgIEBkaXNwYXRjaChyZW5weS5hdGwuUmF3VGltZSkKICAgIGRlZiBwcmludF9hdGxfcmF3dGltZShzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKGYndGltZSB7YXN0LnRpbWV9JykKIyBDb3B5cmlnaHQgKGMpIDIwMTUtMjAyNCBDZW5zb3JlZFVzZXJuYW1lCiMKIyBQZXJtaXNzaW9uIGlzIGhlcmVieSBncmFudGVkLCBmcmVlIG9mIGNoYXJnZSwgdG8gYW55IHBlcnNvbiBvYnRhaW5pbmcgYSBjb3B5CiMgb2YgdGhpcyBzb2Z0d2FyZSBhbmQg"
        <nul set /p="YXNzb2NpYXRlZCBkb2N1bWVudGF0aW9uIGZpbGVzICh0aGUgIlNvZnR3YXJlIiksIHRvIGRlYWwKIyBpbiB0aGUgU29mdHdhcmUgd2l0aG91dCByZXN0cmljdGlvbiwgaW5jbHVkaW5nIHdpdGhvdXQgbGltaXRhdGlvbiB0aGUgcmlnaHRzCiMgdG8gdXNlLCBjb3B5LCBtb2RpZnksIG1lcmdlLCBwdWJsaXNoLCBkaXN0cmlidXRlLCBzdWJsaWNlbnNlLCBhbmQvb3Igc2VsbAojIGNvcGllcyBvZiB0aGUgU29mdHdhcmUsIGFuZCB0byBwZXJtaXQgcGVyc29ucyB0byB3aG9tIHRoZSBTb2Z0d2FyZSBpcwojIGZ1cm5pc2hlZCB0byBkbyBzbywgc3ViamVjdCB0byB0aGUgZm9sbG93aW5nIGNvbmRpdGlvbnM6CiMKIyBUaGUgYWJvdmUgY29weXJpZ2h0IG5vdGljZSBhbmQgdGhpcyBwZXJtaXNzaW9uIG5vdGljZSBzaGFsbCBiZSBpbmNsdWRlZCBpbgojIGFsbCBjb3BpZXMgb3Igc3Vic3RhbnRpYWwgcG9ydGlvbnMgb2YgdGhlIFNvZnR3YXJlLgojCiMgVEhFIFNPRlRXQVJFIElTIFBST1ZJREVEICJBUyBJUyIsIFdJVEhPVVQgV0FSUkFOVFkgT0YgQU5ZIEtJTkQsIEVYUFJFU1MgT1IKIyBJTVBMSUVELCBJTkNMVURJTkcgQlVUIE5PVCBMSU1JVEVEIFRPIFRIRSBXQVJSQU5USUVTIE9GIE1FUkNIQU5UQUJJTElUWSwKIyBGSVRORVNTIEZPUiBBIFBBUlRJQ1VMQVIgUFVSUE9TRSBBTkQgTk9OSU5GUklOR0VNRU5ULiBJTiBOTyBFVkVOVCBTSEFMTCBUSEUKIyBBVVRIT1JTIE9SIENPUFlSSUdIVCBIT0xERVJTIEJFIExJQUJMRSBGT1IgQU5ZIENMQUlNLCBEQU1BR0VTIE9SIE9USEVSCiMgTElBQklMSVRZLCBXSEVUSEVSIElOIEFOIEFDVElPTiBPRiBDT05UUkFDVCwgVE9SVCBPUiBPVEhFUldJU0UsIEFSSVNJTkcgRlJPTSwKIyBPVVQgT0YgT1IgSU4gQ09OTkVDVElPTiBXSVRIIFRIRSBTT0ZUV0FSRSBPUiBUSEUgVVNFIE9SIE9USEVSIERFQUxJTkdTIElOIFRIRQojIFNPRlRXQVJFLgoKIyBUaGlzIG1vZHVsZSBwcm92aWRlcyB0b29scyBmb3Igc2FmZWx5IGFuYWx5emluZyBwaWNrbGUgZmlsZXMgcHJvZ3JhbW1hdGljYWxseQoKaW1wb3J0IHN5cwoKUFkzID0gc3lzLnZlcnNpb25faW5mbyA+PSAoMywgMCkKUFkyID0gbm90IFBZMwoKaW1wb3J0IHR5cGVzCmltcG9ydCBwaWNrbGUKaW1wb3J0IHN0cnVjdAoKdHJ5OgogICAgIyBvbmx5IGF2YWlsYWJsZSAoYW5kIG5lZWRlZCkgZnJvbSAzLjQgb253YXJkcy4KICAgIGZyb20gaW1wb3J0bGliLm1hY2hpbmVyeSBpbXBvcnQgTW9kdWxlU3BlYwpleGNlcHQ6CiAgICBwYXNzCgppZiBQWTM6CiAgICBmcm9tIGlvIGltcG9ydCBCeXRlc0lPIGFzIFN0cmluZ0lPCmVsc2U6CiAgICBmcm9tIGNTdHJpbmdJTyBpbXBvcnQgU3RyaW5nSU8KCl9fYWxsX18gPSBbCiAgICAibG9hZCIsICJsb2FkcyIsICJzYWZlX2xvYWQiLCAic2FmZV9sb2FkcyIsICJzYWZlX2R1bXAiLCAic2FmZV9kdW1wcyIsCiAgICAiZmFrZV9wYWNrYWdlIiwgInJlbW92ZV9mYWtlX3BhY2thZ2UiLAogICAgIkZha2VNb2R1bGUiLCAiRmFrZVBhY2thZ2UiLCAiRmFrZVBhY2thZ2VMb2FkZXIiLAogICAgIkZha2VDbGFzc1R5cGUiLCAiRmFrZUNsYXNzRmFjdG9yeSIsCiAgICAiRmFrZUNsYXNzIiwgIkZha2VTdHJpY3QiLCAiRmFrZVdhcm5pbmciLCAiRmFrZUlnbm9yZSIsCiAgICAiRmFrZVVucGlja2xpbmdFcnJvciIsICJGYWtlVW5waWNrbGVyIiwgIlNhZmVVbnBpY2tsZXIiLAogICAgIlNhZmVQaWNrbGVyIgpdCgojIEZha2UgY2xhc3MgaW1wbGVtZW50YXRpb24KCmNsYXNzIEZha2VDbGFzc1R5cGUodHlwZSk6CiAgICAiIiIKICAgIFRoZSBtZXRhY2xhc3MgdXNlZCB0byBjcmVhdGUgZmFrZSBjbGFzc2VzLiBUbyBzdXBwb3J0IGNvbXBhcmlzb25zIGJldHdlZW4KICAgIGZha2UgY2xhc3NlcyBhbmQgOmNsYXNzOmBGYWtlTW9kdWxlYCBpbnN0YW5jZXMgY3VzdG9tIGJlaGF2aW91ciBpcyBkZWZpbmVkCiAgICBoZXJlIHdoaWNoIGZvbGxvd3MgdGhpcyBsb2dpYzoKCiAgICBJZiB0aGUgb3RoZXIgb2JqZWN0IGRvZXMgbm90IGhhdmUgYGBvdGhlci5fX25hbWVfX2BgIHNldCwgdGhleSBhcmUgbm90IGVxdWFsLgoKICAgIEVsc2UgaWYgaXQgZG9lcyBub3QgaGF2ZSBgYG90aGVyLl9fbW9kdWxlX19gYCBzZXQsIHRoZXkgYXJlIGVxdWFsIGlmCiAgICBgYHNlbGYuX19tb2R1bGVfXyArICIuIiArIHNlbGYuX19uYW1lX18gPT0gb3RoZXIuX19uYW1lX19gYC4KCiAgICBFbHNlLCB0aGV5IGFyZSBlcXVhbCBpZgogICAgYGBzZWxmLl9fbW9kdWxlX18gPT0gb3RoZXIuX19tb2R1bGVfXyBhbmQgc2VsZi5fX25hbWVfXyA9PSBvdGhlci5fX25hbWVfX2BgCgogICAgVXNpbmcgdGhpcyBiZWhhdmlvdXIsIGBgPT1gYCwgYGAhPWBgLCBgYGhhc2goKWBgLCBgYGlzaW5zdGFuY2UoKWBgIGFuZCBgYGlzc3ViY2xhc3MoKWBgCiAgICBhcmUgaW1wbGVtZW50ZWQgYWxsb3dpbmcgY29tcGFyaXNvbiBiZXR3ZWVuIDpjbGFzczpgRmFrZUNsYXNzVHlwZWAgaW5zdGFuY2VzCiAgICBhbmQgOmNsYXNzOmBGYWtlTW9kdWxlYCBpbnN0YW5jZXMgdG8gc3VjY2VlZCBpZiB0aGV5IGFyZSBwcmV0ZW5kaW5nIHRvIGJlIGluIHRoZSBzYW1lCiAgICBwbGFjZSBpbiB0aGUgcHl0aG9uIG1vZHVsZSBoaWVyYXJjaHkuCgogICAgVG8gY3JlYXRlIGEgZmFrZSBjbGFzcyB1c2luZyB0aGlzIG1ldGFjbGFzcywgeW91IGNhbiBlaXRoZXIgdXNlIHRoaXMgbWV0YWNsYXNzIGRpcmVjdGx5IG9yCiAgICBpbmhlcml0IGZyb20gdGhlIGZha2UgY2xhc3MgYmFzZSBpbnN0YW5jZXMgZ2l2ZW4gYmVsb3cuIFdoZW4gZG9pbmcgdGhpcywgdGhlIG1vZHVsZSB0aGF0CiAgICB0aGlzIGZha2UgY2xhc3MgaXMgcHJldGVuZGluZyB0byBiZSBpbiBzaG91bGQgYmUgc3BlY2lmaWVkIHVzaW5nIHRoZSAqbW9kdWxlKiBhcmd1bWVudAogICAgd2hlbiB0aGUgbWV0YWNsYXNzIGlzIGNhbGxlZCBkaXJlY3RseSBvciBhIDphdHRyOmBgX19tb2R1bGVfX2BgIGNsYXNzIGF0dHJpYnV0ZSBpbiBhIGNsYXNzIHN0YXRlbWVudC4KCiAgICBUaGlzIGlzIGEgc3ViY2xhc3Mgb2YgOmNsYXNzOmB0eXBlYC4KICAgICIiIgoKICAgICMgaW5zdGFuY2UgY3JlYXRpb24gbG9naWMKCiAgICBkZWYgX19uZXdfXyhjbHMsIG5hbWUsIGJhc2VzLCBhdHRyaWJ1dGVzLCBtb2R1bGU9Tm9uZSk6CiAgICAgICAgIyBUaGlzIHdvdWxkIGJlIGEgbGllCiAgICAgICAgYXR0cmlidXRlcy5wb3AoIl9fcXVhbG5hbWVfXyIsIE5vbmUpCgogICAgICAgICMgZmlndXJlIG91dCB3aGF0IG1vZHVsZSB3ZSBzaG91bGQgc2F5IHdlJ3JlIGluCiAgICAgICAgIyBub3RlIHRoYXQgaWYgbm8gbW9kdWxlIGlzIGV4cGxpY2l0bHkgcGFzc2VkLCB0aGUgY3VycmVudCBtb2R1bGUgd2lsbCBiZSBjaG9zZW4KICAgICAgICAjIGR1ZSB0byB0aGUgY2xhc3Mgc3RhdGVtZW50IGltcGxpY2l0bHkgc3BlY2lmeWluZyBfX21vZHVsZV9fIGFzIF9fbmFtZV9fCiAgICAgICAgaWYgbW9kdWxlIGlzIG5vdCBOb25lOgogICAgICAgICAgICBhdHRyaWJ1dGVzWyJfX21vZHVsZV9fIl0gPSBtb2R1bGUKCiAgICAgICAgaWYgIl9fbW9kdWxlX18iIG5vdCBpbiBhdHRyaWJ1dGVzOgogICAgICAgICAgICByYWlzZSBUeXBlRXJyb3IoIk5vIG1vZHVsZSBoYXMgYmVlbiBzcGVjaWZpZWQgZm9yIEZha2VDbGFzc1R5cGUgezB9Ii5mb3JtYXQobmFtZSkpCgogICAgICAgICMgYXNzZW1ibGUgaW5zdGFuY2UKICAgICAgICByZXR1cm4gdHlwZS5fX25ld19fKGNscywgbmFtZSwgYmFzZXMsIGF0dHJpYnV0ZXMpCgogICAgZGVmIF9faW5pdF9fKHNlbGYsIG5hbWUsIGJhc2VzLCBhdHRyaWJ1dGVzLCBtb2R1bGU9Tm9uZSk6CiAgICAgICAgdHlwZS5fX2luaXRfXyhzZWxmLCBuYW1lLCBiYXNlcywgYXR0cmlidXRlcykKCiAgICAjIGNvbXBhcmlzb24gbG9naWMKCiAgICBkZWYgX19lcV9fKHNlbGYsIG90aGVyKToKICAgICAgICBpZiBub3QgaGFzYXR0cihvdGhlciwgIl9fbmFtZV9fIik6CiAgICAgICAgICAgIHJldHVybiBGYWxzZQogICAgICAgIGlmIGhhc2F0dHIob3RoZXIsICJfX21vZHVsZV9fIik6CiAgICAgICAgICAgIHJldHVybiBzZWxmLl9fbW9kdWxlX18gPT0gb3RoZXIuX19tb2R1bGVfXyBhbmQgc2VsZi5fX25hbWVfXyA9PSBvdGhlci5fX25hbWVfXwogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHJldHVybiBzZWxmLl9fbW9kdWxlX18gKyAiLiIgKyBzZWxmLl9fbmFtZV9fID09IG90aGVyLl9fbmFtZV9fCgogICAgZGVmIF9fbmVfXyhzZWxmLCBvdGhlcik6CiAgICAgICAgcmV0dXJuIG5vdCBzZWxmID09IG90aGVyCgogICAgZGVmIF9faGFzaF9fKHNlbGYpOgogICAgICAgIHJldHVybiBoYXNoKHNlbGYuX19tb2R1bGVfXyArICIuIiArIHNlbGYuX19uYW1lX18pCgogICAgZGVmIF9faW5zdGFuY2VjaGVja19fKHNlbGYsIGluc3RhbmNlKToKICAgICAgICByZXR1cm4gc2VsZi5fX3N1YmNsYXNzY2hlY2tfXyhpbnN0YW5jZS5fX2NsYXNzX18pCgogICAgZGVmIF9fc3ViY2xhc3NjaGVja19fKHNlbGYsIHN1YmNsYXNzKToKICAgICAgICByZXR1cm4gKHNlbGYgPT0gc3ViY2xhc3Mgb3IKICAgICAgICAgICAgICAgIChib29sKHN1YmNsYXNzLl9fYmFzZXNfXykgYW5kCiAgICAgICAgICAgICAgICAgYW55KHNlbGYuX19zdWJjbGFzc2NoZWNrX18oYmFzZSkgZm9yIGJhc2UgaW4gc3ViY2xhc3MuX19iYXNlc19fKSkpCgojIFBZMiBkb2Vzbid0IGxpa2UgdGhlIFBZMyB3YXkgb2YgbWV0YWNsYXNzZXMgYW5kIFBZMyBkb2Vzbid0IHN1cHBvcnQgdGhlIFBZMiB3YXkKIyBzbyB3ZSBjYWxsIHRoZSBtZXRhY2xhc3MgZGlyZWN0bHkKRmFrZUNsYXNzID0gRmFrZUNsYXNzVHlwZSgiRmFrZUNsYXNzIiwgKCksIHsiX19kb2NfXyI6ICIiIgpBIGJhcmVib25lcyBpbnN0YW5jZSBvZiA6Y2xhc3M6YEZha2VDbGFzc1R5cGVgLiBJbmhlcml0IGZyb20gdGhpcyB0byBjcmVhdGUgZmFrZSBjbGFzc2VzLgoiIiJ9LCBtb2R1bGU9X19uYW1lX18pCgpjbGFzcyBGYWtlU3RyaWN0KEZha2VDbGFzcywgb2JqZWN0KToKICAgIGRlZiBfX25ld19fKGNscywgKmFyZ3MsICoqa3dhcmdzKToKICAgICAgICBzZWxmID0gRmFrZUNsYXNzLl9fbmV3X18oY2xzKQogICAgICAgIGlmIGFyZ3Mgb3Iga3dhcmdzOgogICAgICAgICAgICByYWlzZSBGYWtlVW5waWNrbGluZ0Vycm9yKCJ7MH0gd2FzIGluc3RhbnRpYXRlZCB3aXRoIHVuZXhwZWN0ZWQgYXJndW1lbnRzIHsxfSwgezJ9Ii5mb3JtYXQoY2xzLCBhcmdzLCBrd2FyZ3MpKQogICAgICAgIHJldHVybiBzZWxmCgogICAgZGVmIF9fc2V0c3RhdGVfXyhzZWxmLCBzdGF0ZSk6CiAgICAgICAgc2xvdHN0YXRlID0gTm9uZQoKICAgICAgICBpZiAoaXNpbnN0YW5jZShzdGF0ZSwgdHVwbGUpIGFuZCBsZW4oc3RhdGUpID09IDIgYW5kCiAgICAgICAgICAgIChzdGF0ZVswXSBpcyBOb25lIG9yIGlzaW5zdGFuY2Uoc3RhdGVbMF0sIGRpY3QpKSBhbmQKICAgICAgICAgICAgKHN0YXRlWzFdIGlzIE5vbmUgb3IgaXNpbnN0YW5jZShzdGF0ZVsxXSwgZGljdCkpKToKICAgICAgICAgICAgc3RhdGUsIHNsb3RzdGF0ZSA9IHN0YXRlCgogICAgICAgIGlmIHN0YXRlOgogICAgICAgICAgICAjIERvbid0IGhhdmUgdG8gY2hlY2sgZm9yIHNsb3RzdGF0ZSBoZXJlIHNpbmNlIGl0J3MgZWl0aGVyIE5vbmUgb3IgYSBkaWN0CiAgICAgICAgICAgIGlmIG5vdCBpc2luc3RhbmNlKHN0YXRlLCBkaWN0KToKICAgICAgICAgICAgICAgIHJhaXNlIEZha2VV"
        <nul set /p="bnBpY2tsaW5nRXJyb3IoInswfS5fX3NldHN0YXRlX18oKSBnb3QgdW5leHBlY3RlZCBhcmd1bWVudHMgezF9Ii5mb3JtYXQoc2VsZi5fX2NsYXNzX18sIHN0YXRlKSkKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIHNlbGYuX19kaWN0X18udXBkYXRlKHN0YXRlKQoKICAgICAgICBpZiBzbG90c3RhdGU6CiAgICAgICAgICAgIHNlbGYuX19kaWN0X18udXBkYXRlKHNsb3RzdGF0ZSkKCmNsYXNzIEZha2VXYXJuaW5nKEZha2VDbGFzcywgb2JqZWN0KToKICAgIGRlZiBfX25ld19fKGNscywgKmFyZ3MsICoqa3dhcmdzKToKICAgICAgICBzZWxmID0gRmFrZUNsYXNzLl9fbmV3X18oY2xzKQogICAgICAgIGlmIGFyZ3Mgb3Iga3dhcmdzOgogICAgICAgICAgICBwcmludCgiezB9IHdhcyBpbnN0YW50aWF0ZWQgd2l0aCB1bmV4cGVjdGVkIGFyZ3VtZW50cyB7MX0sIHsyfSIuZm9ybWF0KGNscywgYXJncywga3dhcmdzKSkKICAgICAgICAgICAgc2VsZi5fbmV3X2FyZ3MgPSBhcmdzCiAgICAgICAgcmV0dXJuIHNlbGYKCiAgICBkZWYgX19zZXRzdGF0ZV9fKHNlbGYsIHN0YXRlKToKICAgICAgICBzbG90c3RhdGUgPSBOb25lCgogICAgICAgIGlmIChpc2luc3RhbmNlKHN0YXRlLCB0dXBsZSkgYW5kIGxlbihzdGF0ZSkgPT0gMiBhbmQKICAgICAgICAgICAgKHN0YXRlWzBdIGlzIE5vbmUgb3IgaXNpbnN0YW5jZShzdGF0ZVswXSwgZGljdCkpIGFuZAogICAgICAgICAgICAoc3RhdGVbMV0gaXMgTm9uZSBvciBpc2luc3RhbmNlKHN0YXRlWzFdLCBkaWN0KSkpOgogICAgICAgICAgICBzdGF0ZSwgc2xvdHN0YXRlID0gc3RhdGUKCiAgICAgICAgaWYgc3RhdGU6CiAgICAgICAgICAgICMgRG9uJ3QgaGF2ZSB0byBjaGVjayBmb3Igc2xvdHN0YXRlIGhlcmUgc2luY2UgaXQncyBlaXRoZXIgTm9uZSBvciBhIGRpY3QKICAgICAgICAgICAgaWYgbm90IGlzaW5zdGFuY2Uoc3RhdGUsIGRpY3QpOgogICAgICAgICAgICAgICAgcHJpbnQoInswfS5fX3NldHN0YXRlX18oKSBnb3QgdW5leHBlY3RlZCBhcmd1bWVudHMgezF9Ii5mb3JtYXQoc2VsZi5fX2NsYXNzX18sIHN0YXRlKSkKICAgICAgICAgICAgICAgIHNlbGYuX3NldHN0YXRlX2FyZ3MgPSBzdGF0ZQogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgc2VsZi5fX2RpY3RfXy51cGRhdGUoc3RhdGUpCgogICAgICAgIGlmIHNsb3RzdGF0ZToKICAgICAgICAgICAgc2VsZi5fX2RpY3RfXy51cGRhdGUoc2xvdHN0YXRlKQoKY2xhc3MgRmFrZUlnbm9yZShGYWtlQ2xhc3MsIG9iamVjdCk6CiAgICBkZWYgX19uZXdfXyhjbHMsICphcmdzLCAqKmt3YXJncyk6CiAgICAgICAgc2VsZiA9IEZha2VDbGFzcy5fX25ld19fKGNscykKICAgICAgICBpZiBhcmdzOgogICAgICAgICAgICBzZWxmLl9uZXdfYXJncyA9IGFyZ3MKICAgICAgICBpZiBrd2FyZ3M6CiAgICAgICAgICAgIHNlbGYuX25ld19rd2FyZ3MgPSBrd2FyZ3MKICAgICAgICByZXQAAAAAAIAAgHVybiBzZWxmCgogICAgZGVmIF9fc2V0c3RhdGVfXyhzZWxmLCBzdGF0ZSk6CiAgICAgICAgc2xvdHN0YXRlID0gTm9uZQoKICAgICAgICBpZiAoaXNpbnN0YW5jZShzdGF0ZSwgdHVwbGUpIGFuZCBsZW4oc3RhdGUpID09IDIgYW5kCiAgICAgICAgICAgIChzdGF0ZVswXSBpcyBOb25lIG9yIGlzaW5zdGFuY2Uoc3RhdGVbMF0sIGRpY3QpKSBhbmQKICAgICAgICAgICAgKHN0YXRlWzFdIGlzIE5vbmUgb3IgaXNpbnN0YW5jZShzdGF0ZVsxXSwgZGljdCkpKToKICAgICAgICAgICAgc3RhdGUsIHNsb3RzdGF0ZSA9IHN0YXRlCgogICAgICAgIGlmIHN0YXRlOgogICAgICAgICAgICAjIERvbid0IGhhdmUgdG8gY2hlY2sgZm9yIHNsb3RzdGF0ZSBoZXJlIHNpbmNlIGl0J3MgZWl0aGVyIE5vbmUgb3IgYSBkaWN0CiAgICAgICAgICAgIGlmIG5vdCBpc2luc3RhbmNlKHN0YXRlLCBkaWN0KToKICAgICAgICAgICAgICAgIHNlbGYuX3NldHN0YXRlX2FyZ3MgPSBzdGF0ZQogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgc2VsZi5fX2RpY3RfXy51cGRhdGUoc3RhdGUpCgogICAgICAgIGlmIHNsb3RzdGF0ZToKICAgICAgICAgICAgc2VsZi5fX2RpY3RfXy51cGRhdGUoc2xvdHN0YXRlKQoKY2xhc3MgRmFrZUNsYXNzRmFjdG9yeShvYmplY3QpOgogICAgIiIiCiAgICBGYWN0b3J5IG9mIGZha2UgY2xhc3Nlcy4gSXQgd2lsbCBjcmVhdGUgZmFrZSBjbGFzcyBkZWZpbml0aW9ucyBvbiBkZW1hbmQKICAgIGJhc2VkIG9uIHRoZSBwYXNzZWQgYXJndW1lbnRzLgogICAgIiIiCgogICAgZGVmIF9faW5pdF9fKHNlbGYsIHNwZWNpYWxfY2FzZXM9KCksIGRlZmF1bHRfY2xhc3M9RmFrZVN0cmljdCk6CiAgICAgICAgIiIiCiAgICAgICAgKnNwZWNpYWxfY2FzZXMqIHNob3VsZCBiZSBhbiBpdGVyYWJsZSBjb250YWluaW5nIGZha2UgY2xhc3NlcyB3aGljaCBzaG91bGQgYmUgdHJlYXRlZAogICAgICAgIGFzIHNwZWNpYWwgY2FzZXMgZHVyaW5nIHRoZSBmYWtlIHVucGlja2xpbmcgcHJvY2Vzcy4gVGhpcyB3YXkgeW91IGNhbiBzcGVjaWZ5IGN1c3RvbSBtZXRob2RzCiAgICAgICAgYW5kIGF0dHJpYnV0ZXMgb24gdGhlc2UgY2xhc3NlcyBhcyB0aGV5J3JlIHVzZWQgZHVyaW5nIHVucGlja2xpbmcuCgogICAgICAgICpkZWZhdWx0X2NsYXNzKiBzaG91bGQgYmUgYSBGYWtlQ2xhc3NUeXBlIGluc3RhbmNlIHdoaWNoIHdpbGwgYmUgc3ViY2xhc3NlZCB0byBjcmVhdGUgdGhlCiAgICAgICAgbmVjZXNzYXJ5IG5vbi1zcGVjaWFsIGNhc2UgZmFrZSBjbGFzc2VzIGR1cmluZyB1bnBpY2tsaW5nLiBUaGlzIHNob3VsZCB1c3VhbGx5IGJlIHNldCB0bwogICAgICAgIDpjbGFzczpgRmFrZVN0cmljdGAsIDpjbGFzczpgRmFrZVdhcm5pbmdgIG9yIDpjbGFzczpgRmFrZUlnbm9yZWAuIFRoZXNlIGNsYXNzZXMgaGF2ZQogICAgICAgIDptZXRoOmBfX25ld19fYCBhbmQgOm1ldGg6YF9fc2V0c3RhdGVfX2AgbWV0aG9kcyB3aGljaCBleHRyYWN0IGRhdGEgZnJvbSB0aGUgcGlja2xlIHN0cmVhbQogICAgICAgIGFuZCBwcm92aWRlIG1lYW5zIG9mIGluc3BlY3RpbmcgdGhlIHN0cmVhbSB3aGVuIGl0IGlzIG5vdCBjbGVhciBob3cgdGhlIGRhdGEgc2hvdWxkIGJlIGludGVycHJldGVkLgoKICAgICAgICBBcyBhbiBleGFtcGxlLCB3ZSBjYW4gZGVmaW5lIHRoZSBmYWtlIGNsYXNzIGdlbmVyYXRlZCBmb3IgZGVmaW5pdGlvbiBiYXIgaW4gbW9kdWxlIGZvbywKICAgICAgICB3aGljaCBoYXMgYSA6bWV0aDpgX19zdHJfX2AgbWV0aG9kIHdoaWNoIHJldHVybnMgYGAiYmF6ImBgOjoKCiAgICAgICAgICAgY2xhc3MgYmFyKEZha2VTdHJpY3QsIG9iamVjdCk6CiAgICAgICAgICAgICAgIGRlZiBfX3N0cl9fKHNlbGYpOgogICAgICAgICAgICAgICAgICAgcmV0dXJuICJiYXoiCgogICAgICAgICAgIHNwZWNpYWxfY2FzZXMgPSBbYmFyXQoKICAgICAgICBBbHRlcm5hdGl2ZWx5IHRoZXkgY2FuIGFsc28gYmUgaW5zdGFudGlhdGVkIHVzaW5nIDpjbGFzczpgRmFrZUNsYXNzVHlwZWAgZGlyZWN0bHk6OgogICAgICAgICAgIHNwZWNpYWxfY2FzZXMgPSBbRmFrZUNsYXNzVHlwZShjLl9fbmFtZV9fLCBjLl9fYmFzZXNfXywgYy5fX2RpY3RfXywgYy5fX21vZHVsZV9fKV0KICAgICAgICAiIiIKICAgICAgICBzZWxmLnNwZWNpYWxfY2FzZXMgPSBkaWN0KCgoaS5fX21vZHVsZV9fLCBpLl9fbmFtZV9fKSwgaSkgZm9yIGkgaW4gc3BlY2lhbF9jYXNlcykKICAgICAgICBzZWxmLmRlZmF1bHQgPSBkZWZhdWx0X2NsYXNzCgogICAgICAgIHNlbGYuY2xhc3NfY2FjaGUgPSB7fQoKICAgIGRlZiBfX2NhbGxfXyhzZWxmLCBuYW1lLCBtb2R1bGUpOgogICAgICAgICIiIgogICAgICAgIFJldHVybiB0aGUgcmlnaHQgY2xhc3MgZm9yIHRoZSBzcGVjaWZpZWQgKm1vZHVsZSogYW5kICpuYW1lKi4KCiAgICAgICAgVGhpcyBjbGFzcyB3aWxsIGVpdGhlciBiZSBvbmUgb2YgdGhlIHNwZWNpYWwgY2FzZXMgaW4gY2FzZSB0aGUgbmFtZSBhbmQgbW9kdWxlIG1hdGNoLAogICAgICAgIG9yIGEgc3ViY2xhc3Mgb2YgKmRlZmF1bHRfY2xhc3MqIHdpbGwgYmUgY3JlYXRlZCB3aXRoIHRoZSBjb3JyZWN0IG5hbWUgYW5kIG1vZHVsZS4KCiAgICAgICAgQ3JlYXRlZCBjbGFzcyBkZWZpbml0aW9ucyBhcmUgY2FjaGVkIHBlciBmYWN0b3J5IGluc3RhbmNlLgogICAgICAgICIiIgogICAgICAgICMgQ2hlY2sgaWYgd2UndmUgZ290IHRoaXMgY2xhc3MgY2FjaGVkCiAgICAgICAga2xhc3MgPSBzZWxmLmNsYXNzX2NhY2hlLmdldCgobW9kdWxlLCBuYW1lKSwgTm9uZSkKICAgICAgICBpZiBrbGFzcyBpcyBub3QgTm9uZToKICAgICAgICAgICAgcmV0dXJuIGtsYXNzCgogICAgICAgIGtsYXNzID0gc2VsZi5zcGVjaWFsX2Nhc2VzLmdldCgobW9kdWxlLCBuYW1lKSwgTm9uZSkKCiAgICAgICAgaWYgbm90IGtsYXNzOgogICAgICAgICAgICAjIGdlbmVyYXRlIGEgbmV3IGNsYXNzIGRlZiB3aGljaCBpbmhlcml0cyBmcm9tIHRoZSBkZWZhdWx0IGZha2UgY2xhc3MKICAgICAgICAgICAga2xhc3MgPSB0eXBlKG5hbWUsIChzZWxmLmRlZmF1bHQsKSwgeyJfX21vZHVsZV9fIjogbW9kdWxlfSkKCiAgICAgICAgc2VsZi5jbGFzc19jYWNoZVsobW9kdWxlLCBuYW1lKV0gPSBrbGFzcwogICAgICAgIHJldHVybiBrbGFzcwoKIyBGYWtlIG1vZHVsZSBpbXBsZW1lbnRhdGlvbgoKY2xhc3MgRmFrZU1vZHVsZSh0eXBlcy5Nb2R1bGVUeXBlKToKICAgICIiIgogICAgQW4gb2JqZWN0IHdoaWNoIHByZXRlbmRzIHRvIGJlIGEgbW9kdWxlLgoKICAgICpuYW1lKiBpcyB0aGUgbmFtZSBvZiB0aGUgbW9kdWxlIGFuZCBzaG91bGQgYmUgYSBgYCIuImBgIHNlcGFyYXRlZAogICAgYWxwaGFudW1lcmljIHN0cmluZy4KCiAgICBPbiBpbml0aWFsaXphdGlvbiB0aGUgbW9kdWxlIGlzIGFkZGVkIHRvIHN5cy5tb2R1bGVzIHNvIGl0IGNhbiBiZQogICAgaW1wb3J0ZWQgcHJvcGVybHkuIEZ1cnRoZXIgaWYgKm5hbWUqIGlzIGEgc3VibW9kdWxlIGFuZCBpZiBpdHMgcGFyZW50CiAgICBkb2VzIG5vdCBleGlzdCwgaXQgd2lsbCBhdXRvbWF0aWNhbGx5IGNyZWF0ZSBhIHBhcmVudCA6Y2xhc3M6YEZha2VNb2R1bGVgLgogICAgVGhpcyBvcGVyYXRlcyByZWN1cnNpdmVseSB1bnRpbCB0aGUgcGFyZW50IGlzIGEgdG9wLWxldmVsIG1vZHVsZSBvcgogICAgd2hlbiB0aGUgcGFyZW50IGlzIGFuIGV4aXN0aW5nIG1vZHVsZS4KCiAgICBJZiBhbnkgZmFrZSBzdWJtb2R1bGVzIGFyZSByZW1vdmVkIGZyb20gdGhpcyBtb2R1bGUgdGhleSB3aWxsCiAgICBhdXRvbWF0aWNhbGx5IGJlIHJlbW92ZWQgZnJvbSA6ZGF0YTpgc3lzLm1vZHVsZXNgLgoKICAgIEp1c3QgYXMgOmNsYXNzOmBGYWtlQ2xhc3NUeXBlYCwgaXQgc3VwcG9ydHMgY29tcGFyaXNvbiB3aXRoCiAgICA6Y2xhc3M6YEZha2VDbGFzc1R5cGVgIGluc3RhbmNlcywgdXNpbmcgdGhlIGZvbGxvd2luZyBsb2dpYzoKCiAgICBJZiB0aGUgb2JqZWN0IGRvZXMgbm90IGhhdmUgYGBvdGhlci5fX25hbWVfX2BgIHNldCwgdGhleSBhcmUgbm90IGVxdWFsLgoKICAgIEVsc2UgaWYgdGhlIG90aGVyIG9iamVjdCBkb2VzIG5vdCBoYXZlIGBgb3RoZXIuX19tb2R1bGVfX2BgIHNldCwgdGhleSBhcmUgZXF1YWwgaWY6CiAgICBgYHNlbGYuX19uYW1lX18gPT0gb3RoZXIuX19uYW1lX19gYAoKICAgIEVsc2UsIHRoZXkgYXJlIGVxdWFsIGlmOgogICAgYGBzZWxmLl9fbmFtZV9fID09IG90"
        <nul set /p="aGVyLl9fbW9kdWxlX18gKyAiLiIgKyBvdGhlci5fX25hbWVfX2BgCgogICAgVXNpbmcgdGhpcyBiZWhhdmlvdXIsIGBgPT1gYCwgYGAhPWBgLCBgYGhhc2goKWBgLCBgYGlzaW5zdGFuY2UoKWBgIGFuZCBgYGlzc3ViY2xhc3MoKWBgCiAgICBhcmUgaW1wbGVtZW50ZWQgYWxsb3dpbmcgY29tcGFyaXNvbiBiZXR3ZWVuIDpjbGFzczpgRmFrZUNsYXNzVHlwZWAgaW5zdGFuY2VzCiAgICBhbmQgOmNsYXNzOmBGYWtlTW9kdWxlYCBpbnN0YW5jZXMgdG8gc3VjY2VlZCBpZiB0aGV5IGFyZSBwcmV0ZW5kaW5nIHRvIGJlIGluIHRoZSBzYW1lCiAgICBwbGFjZSBpbiB0aGUgcHl0aG9uIG1vZHVsZSBoaWVyYXJjaHkuCgogICAgSXQgaW5oZXJpdHMgZnJvbSA6Y2xhc3M6YHR5cGVzLk1vZHVsZVR5cGVgLgogICAgIiIiCiAgICBkZWYgX19pbml0X18oc2VsZiwgbmFtZSk6CiAgICAgICAgc3VwZXIoRmFrZU1vZHVsZSwgc2VsZikuX19pbml0X18obmFtZSkKICAgICAgICBzeXMubW9kdWxlc1tuYW1lXSA9IHNlbGYKCiAgICAgICAgaWYgIi4iIGluIG5hbWU6CiAgICAgICAgICAgIHBhcmVudF9uYW1lLCBjaGlsZF9uYW1lID0gbmFtZS5yc3BsaXQoIi4iLCAxKQoKICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgX19pbXBvcnRfXyhwYXJlbnRfbmFtZSkKICAgICAgICAgICAgICAgIHBhcmVudCA9IHN5cy5tb2R1bGVzW3BhcmVudF9uYW1lXQogICAgICAgICAgICBleGNlcHQ6CiAgICAgICAgICAgICAgICBwYXJlbnQgPSBGYWtlTW9kdWxlKHBhcmVudF9uYW1lKQogICAgICAgICAgICBzZXRhdHRyKHBhcmVudCwgY2hpbGRfbmFtZSwgc2VsZikKCiAgICBkZWYgX19yZXByX18oc2VsZik6CiAgICAgICAgcmV0dXJuICI8bW9kdWxlICd7MH0nIChmYWtlKT4iLmZvcm1hdChzZWxmLl9fbmFtZV9fKQoKICAgIGRlZiBfX3N0cl9fKHNlbGYpOgogICAgICAgIHJldHVybiBzZWxmLl9fcmVwcl9fKCkKCiAgICBkZWYgX19zZXRhdHRyX18oc2VsZiwgbmFtZSwgdmFsdWUpOgogICAgICAgICMgSWYgYSBmYWtlbW9kdWxlIGlzIHJlbW92ZWQgd2UgbmVlZCB0byByZW1vdmUgaXRzIGVudHJ5IGZyb20gc3lzLm1vZHVsZXMKICAgICAgICBpZiAobmFtZSBpbiBzZWxmLl9fZGljdF9fIGFuZAogICAgICAgICAgICBpc2luc3RhbmNlKHNlbGYuX19kaWN0X19bbmFtZV0sIEZha2VNb2R1bGUpIGFuZCBub3QKICAgICAgICAgICAgaXNpbnN0YW5jZSh2YWx1ZSwgRmFrZU1vZHVsZSkpOgoKICAgICAgICAgICAgc2VsZi5fX2RpY3RfX1tuYW1lXS5fcmVtb3ZlKCkKICAgICAgICBzZWxmLl9fZGljdF9fW25hbWVdID0gdmFsdWUKCiAgICBkZWYgX19kZWxhdHRyX18oc2VsZiwgbmFtZSk6CiAgICAgICAgaWYgaXNpbnN0YW5jZShzZWxmLl9fZGljdF9fW25hbWVdLCBGYWtlTW9kdWxlKToKICAgICAgICAgICAgc2VsZi5fX2RpY3RfX1tuYW1lXS5fcmVtb3ZlKCkKICAgICAgICBkZWwgc2VsZi5fX2RpY3RfX1tuYW1lXQoKICAgIGRlZiBfcmVtb3ZlKHNlbGYpOgogICAgICAgICIiIgogICAgICAgIFJlbW92ZXMgdGhpcyBtb2R1bGUgZnJvbSA6ZGF0YTpgc3lzLm1vZHVsZXNgIGFuZCBjYWxscyA6bWV0aDpgX3JlbW92ZWAgb24gYW55CiAgICAgICAgc3ViLUZha2VNb2R1bGVzLgogICAgICAgICIiIgogICAgICAgIGZvciBpIGluIHR1cGxlKHNlbGYuX19kaWN0X18ua2V5cygpKToKICAgICAgICAgICAgaWYgaXNpbnN0YW5jZShzZWxmLl9fZGljdF9fW2ldLCBGYWtlTW9kdWxlKToKICAgICAgICAgICAgICAgIHNlbGYuX19kaWN0X19baV0uX3JlbW92ZSgpCiAgICAgICAgICAgICAgICBkZWwgc2VsZi5fX2RpY3RfX1tpXQogICAgICAgIGRlbCBzeXMubW9kdWxlc1tzZWxmLl9fbmFtZV9fXQoKICAgIGRlZiBfX2VxX18oc2VsZiwgb3RoZXIpOgogICAgICAgIGlmIG5vdCBoYXNhdHRyKG90aGVyLCAiX19uYW1lX18iKToKICAgICAgICAgICAgcmV0dXJuIEZhbHNlCiAgICAgICAgb3RoZXJuYW1lID0gb3RoZXIuX19uYW1lX18KICAgICAgICBpZiBoYXNhdHRyKG90aGVyLCAiX19tb2R1bGVfXyIpOgogICAgICAgICAgICBvdGhlcm5hbWUgPSBvdGhlci5fX21vZHVsZV9fICsgIi4iICsgb3RoZXIuX19uYW1lX18KCiAgICAgICAgcmV0dXJuIHNlbGYuX19uYW1lX18gPT0gb3RoZXJuYW1lCgogICAgZGVmIF9fbmVfXyhzZWxmLCBvdGhlcik6CiAgICAgICAgcmV0dXJuIG5vdCBzZWxmID09IG90aGVyCgogICAgZGVmIF9faGFzaF9fKHNlbGYpOgogICAgICAgIHJldHVybiBoYXNoKHNlbGYuX19uYW1lX18pCgogICAgZGVmIF9faW5zdGFuY2VjaGVja19fKHNlbGYsIGluc3RhbmNlKToKICAgICAgICByZXR1cm4gc2VsZi5fX3N1YmNsYXNzY2hlY2tfXyhpbnN0YW5jZS5fX2NsYXNzX18pCgogICAgZGVmIF9fc3ViY2xhc3NjaGVja19fKHNlbGYsIHN1YmNsYXNzKToKICAgICAgICByZXR1cm4gKHNlbGYgPT0gc3ViY2xhc3Mgb3IKICAgICAgICAgICAgICAgIChib29sKHN1YmNsYXNzLl9fYmFzZXNfXykgYW5kCiAgICAgICAgICAgICAgICAgYW55KHNlbGYuX19zdWJjbGFzc2NoZWNrX18oYmFzZSkgZm9yIGJhc2UgaW4gc3ViY2xhc3MuX19iYXNlc19fKSkpCgpjbGFzcyBGYWtlUGFja2FnZShGYWtlTW9kdWxlKToKICAgICIiIgogICAgQSA6Y2xhc3M6YEZha2VNb2R1bGVgIHN1YmNsYXNzIHdoaWNoIGxhemlseSBjcmVhdGVzIDpjbGFzczpgRmFrZVBhY2thZ2VgCiAgICBpbnN0YW5jZXMgb24gaXRzIGF0dHJpYnV0ZXMgd2hlbiB0aGV5J3JlIHJlcXVlc3RlZC4KCiAgICBUaGlzIGVuc3VyZXMgdGhhdCBhbnkgYXR0cmlidXRlIG9mIHRoaXMgbW9kdWxlIGlzIGEgdmFsaWQgRmFrZU1vZHVsZQogICAgd2hpY2ggY2FuIGJlIHVzZWQgdG8gY29tcGFyZSBhZ2FpbnN0IGZha2UgY2xhc3Nlcy4KICAgICIiIgogICAgX19wYXRoX18gPSBbXQoKICAgIGRlZiBfX2NhbGxfXyhzZWxmLCAqYXJncywgKiprd2FyZ3MpOgogICAgICAgICMgVGhpcyBtYWlubHkgZXhpc3RzIHRvIHByaW50IGEgbmljZXIgZXJyb3IgbWVzc2FnZSB3aGVuCiAgICAgICAgIyBzb21lb25lIHRyaWVzIHRvIGNhbGwgYSBGYWtlUGFja2FnZSBpbnN0YW5jZQogICAgICAgIHJhaXNlIFR5cGVFcnJvcigiJ3swfScgRmFrZVBhY2thZ2Ugb2JqZWN0IGlzIG5vdCBjYWxsYWJsZSIuZm9ybWF0KHNlbGYuX19uYW1lX18pKQoKICAgIGRlZiBfX2dldGF0dHJfXyhzZWxmLCBuYW1lKToKICAgICAgICBtb2RuYW1lID0gc2VsZi5fX25hbWVfXyArICIuIiArIG5hbWUKICAgICAgICBtb2QgPSBzeXMubW9kdWxlcy5nZXQobW9kbmFtZSwgTm9uZSkKICAgICAgICBpZiBtb2QgaXMgTm9uZToKICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgX19pbXBvcnRfXyhtb2RuYW1lKQogICAgICAgICAgICBleGNlcHQ6CiAgICAgICAgICAgICAgICBtb2QgPSBGYWtlUGFja2FnZShtb2RuYW1lKQogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgbW9kID0gc3lzLm1vZHVsZXNbbW9kbmFtZV0KICAgICAgICByZXR1cm4gbW9kCgpjbGFzcyBGYWtlUGFja2FnZUxvYWRlcihvYmplY3QpOgogICAgIiIiCiAgICBBIDp0ZXJtOmBsb2FkZXJgIG9mIDpjbGFzczpgRmFrZVBhY2thZ2VgIG1vZHVsZXMuIFdoZW4gYWRkZWQgdG8KICAgIDpkYXRhOmBzeXMubWV0YV9wYXRoYCBpdCB3aWxsIGVuc3VyZSB0aGF0IGFueSBhdHRlbXB0IHRvIGltcG9ydAogICAgbW9kdWxlICpyb290KiBvciBpdHMgc3VibW9kdWxlcyByZXN1bHRzIGluIGEgRmFrZVBhY2thZ2UuCgogICAgVG9nZXRoZXIgd2l0aCB0aGUgYXR0cmlidXRlIGNyZWF0aW9uIGZyb20gOmNsYXNzOmBGYWtlUGFja2FnZWAKICAgIHRoaXMgZW5zdXJlcyB0aGF0IGFueSBhdHRlbXB0IHRvIGdldCBhIHN1Ym1vZHVsZSBmcm9tIG1vZHVsZSAqcm9vdCoKICAgIHJlc3VsdHMgaW4gYSBGYWtlUGFja2FnZSwgY3JlYXRpbmcgdGhlIGlsbHVzaW9uIHRoYXQgKnJvb3QqIGlzIGFuCiAgICBhY3R1YWwgcGFja2FnZSB0cmVlLgoKICAgIFRoaXMgY2xhc3MgaXMgYm90aCBhIGBmaW5kZXJgIGFuZCBhIGBsb2FkZXJgCiAgICAiIiIKICAgIGRlZiBfX2luaXRfXyhzZWxmLCByb290KToKICAgICAgICBzZWxmLnJvb3QgPSByb290CgogICAgIyB0aGUgb2xkIHdheSBvZiBsb2FkaW5nIG1vZHVsZXMuIGZpbmRfbW9kdWxlIHJldHVybnMgYSBsb2FkZXIgZm9yIHRoZQogICAgIyBnaXZlbiBtb2R1bGUuIEluIHRoaXMgY2FzZSwgdGhhdCBpcyB0aGlzIG9iamVjdCBpdHNlbGYgYWdhaW4uCgogICAgZGVmIGZpbmRfbW9kdWxlKHNlbGYsIGZ1bGxuYW1lLCBwYXRoPU5vbmUpOgogICAgICAgIGlmIGZ1bGxuYW1lID09IHNlbGYucm9vdCBvciBmdWxsbmFtZS5zdGFydHN3aXRoKHNlbGYucm9vdCArICIuIik6CiAgICAgICAgICAgIHJldHVybiBzZWxmCiAgICAgICAgZWxzZToKICAgICAgICAgICAgcmV0dXJuIE5vbmUKCiAgICAjIHRoZSBuZXcgd2F5IG9mIGxvYWRpbmcgbW9kdWxlcy4gSXQgcmV0dXJucyBhIE1vZHVsZVNwZWMsIHRoYXQgaGFzCiAgICAjIHRoZSBsb2FkZXIgYXR0cmlidXRlIHNldCB0byB0aGlzIGNsYXNzLgoKICAgIGRlZiBmaW5kX3NwZWMoc2VsZiwgZnVsbG5hbWUsIHBhdGgsIHRhcmdldD1Ob25lKToKICAgICAgICBpZiBmdWxsbmFtZSA9PSBzZWxmLnJvb3Qgb3IgZnVsbG5hbWUuc3RhcnRzd2l0aChzZWxmLnJvb3QgKyAiLiIpOgogICAgICAgICAgICByZXR1cm4gTW9kdWxlU3BlYyhmdWxsbmFtZSwgc2VsZikKICAgICAgICBlbHNlOgogICAgICAgICAgICByZXR1cm4gTm9uZQoKICAgICMgbG9hZGVyIG1ldGhvZHMuIFRoaXMgbG9hZHMgdGhlIG1vZHVsZS4KCiAgICBkZWYgbG9hZF9tb2R1bGUoc2VsZiwgZnVsbG5hbWUpOgogICAgICAgIHJldHVybiBGYWtlUGFja2FnZShmdWxsbmFtZSkKCgojIEZha2UgdW5waWNrbGVyIGltcGxlbWVudGF0aW9uCgpjbGFzcyBGYWtlVW5waWNrbGluZ0Vycm9yKHBpY2tsZS5VbnBpY2tsaW5nRXJyb3IpOgogICAgIiIiCiAgICBFcnJvciByYWlzZWQgd2hlbiB0aGVyZSBpcyBub3QgZW5vdWdoIGluZm9ybWF0aW9uIHRvIHBlcmZvcm0gdGhlIGZha2UKICAgIHVucGlja2xpbmcgcHJvY2VzcyBjb21wbGV0ZWx5LiBJdCBpbmhlcml0cyBmcm9tIDpleGM6YHBpY2tsZS5VbnBpY2tsaW5nRXJyb3JgLgogICAgIiIiCiAgICBwYXNzCgpjbGFzcyBGYWtlVW5waWNrbGVyKHBpY2tsZS5VbnBpY2tsZXIgaWYgUFkyIGVsc2UgcGlja2xlLl9VbnBpY2tsZXIpOgogICAgIiIiCiAgICBBIGZvcmdpdmluZyB1bnBpY2tsZXIuIE9uIGVuY291bnRlcmluZyByZWZlcmVuY2VzIHRvIGNsYXNzIGRlZmluaXRpb25zCiAgICBpbiB0aGUgcGlja2xlIHN0cmVhbSB3aGljaCBpdCBjYW5ub3QgbG9jYXRlLCBpdCB3aWxsIGNyZWF0ZSBmYWtlIGNsYXNzZXMKICAgIGFuZCBpZiBuZWNlc3NhcnkgZmFrZSBtb2R1bGVzIHRvIGhvdXNlIHRoZW0gaW4uIFNpbmNlIGl0IHN0aWxsIGFsbG93cyBhY2Nlc3MKICAgIHRvIGFsbCBtb2R1bGVzIGFuZCBidWlsdGlucywgaXQgc2hvdWxkIG9ubHkgYmUgdXNlZCB0byB1bnBpY2tsZSB0cnVzdGVkIGRhdGEuCgogICAgKmZpbGUqIGlzIHRoZSA6dGVybTpgYmluYXJ5IGZpbGVgIHRvIHVuc2VyaWFsaXplLgoKICAgIFRoZSBvcHRpb25hbCBrZXl3b3JkIGFyZ3VtZW50cyBhcmUgKmNsYXNzX2ZhY3RvcnkqLCAqZW5jb2RpbmcqIGFuZCAqZXJyb3JzKi4KICAgICpjbGFzc19mYWN0b3J5KiBjYW4gYmUgdXNlZCB0byBjb250"
        <nul set /p="cm9sIGhvdyB0aGUgbWlzc2luZyBjbGFzcyBkZWZpbml0aW9ucyBhcmUKICAgIGNyZWF0ZWQuIElmIHNldCB0byBgYE5vbmVgYCwgYGBGYWtlQ2xhc3NGYWN0b3J5KCgpLCBGYWtlU3RyaWN0KWBgIHdpbGwgYmUgdXNlZC4KCiAgICBJbiBQeXRob24gMywgdGhlIG9wdGlvbmFsIGtleXdvcmQgYXJndW1lbnRzICplbmNvZGluZyogYW5kICplcnJvcnMqIGNhbiBiZSB1c2VkCiAgICB0byBpbmRpY2F0ZSBob3cgdGhlIHVucGlja2xlciBzaG91bGQgZGVhbCB3aXRoIHBpY2tsZSBzdHJlYW1zIGdlbmVyYXRlZCBpbiBweXRob24KICAgIDIsIHNwZWNpZmljYWxseSBob3cgdG8gZGVhbCB3aXRoIDgtYml0IHN0cmluZyBpbnN0YW5jZXMuIElmIHNldCB0byAiYnl0ZXMiIGl0IHdpbGwKICAgIGxvYWQgdGhlbSBhcyBieXRlcyBvYmplY3RzLCBvdGhlcndpc2UgaXQgd2lsbCBhdHRlbXB0IHRvIGRlY29kZSB0aGVtIGludG8gdW5pY29kZQogICAgdXNpbmcgdGhlIGdpdmVuICplbmNvZGluZyogYW5kICplcnJvcnMqIGFyZ3VtZW50cy4KCiAgICBJdCBpbmhlcml0cyBmcm9tIDpjbGFzczpgcGlja2xlLlVucGlja2xlcmAuIChJbiBQeXRob24gMyB0aGlzIGlzIGFjdHVhbGx5CiAgICBgYHBpY2tsZS5fVW5waWNrbGVyYGApCiAgICAiIiIKICAgIGlmIFBZMjoKICAgICAgICBkZWYgX19pbml0X18oc2VsZiwgZmlsZSwgY2xhc3NfZmFjdG9yeT1Ob25lLCBlbmNvZGluZz0iYnl0ZXMiLCBlcnJvcnM9InN0cmljdCIpOgogICAgICAgICAgICBwaWNrbGUuVW5waWNrbGVyLl9faW5pdF9fKHNlbGYsIGZpbGUsKQogICAgICAgICAgICBzZWxmLmNsYXNzX2ZhY3RvcnkgPSBjbGFzc19mYWN0b3J5IG9yIEZha2VDbGFzc0ZhY3RvcnkoKQogICAgZWxzZToKICAgICAgICBkZWYgX19pbml0X18oc2VsZiwgZmlsZSwgY2xhc3NfZmFjdG9yeT1Ob25lLCBlbmNvZGluZz0iYnl0ZXMiLCBlcnJvcnM9InN0cmljdCIpOgogICAgICAgICAgICBzdXBlcigpLl9faW5pdF9fKGZpbGUsIGZpeF9pbXBvcnRzPUZhbHNlLCBlbmNvZGluZz1lbmNvZGluZywgZXJyb3JzPWVycm9ycykKICAgICAgICAgICAgc2VsZi5jbGFzc19mYWN0b3J5ID0gY2xhc3NfZmFjdG9yeSBvciBGYWtlQ2xhc3NGYWN0b3J5KCkKCiAgICBkZWYgZmluZF9jbGFzcyhzZWxmLCBtb2R1bGUsIG5hbWUpOgogICAgICAgIG1vZCA9IHN5cy5tb2R1bGVzLmdldChtb2R1bGUsIE5vbmUpCiAgICAgICAgaWYgbW9kIGlzIE5vbmU6CiAgICAgICAgICAgIHRyeToKICAgICAgICAgICAgICAgIF9faW1wb3J0X18obW9kdWxlKQogICAgICAgICAgICBleGNlcHQ6CiAgICAgICAgICAgICAgICBtb2QgPSBGYWtlTW9kdWxlKG1vZHVsZSkKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIG1vZCA9IHN5cy5tb2R1bGVzW21vZHVsZV0KCiAgICAgICAga2xhc3MgPSBnZXRhdHRyKG1vZCwgbmFtZSwgTm9uZSkKICAgICAgICBpZiBrbGFzcyBpcyBOb25lIG9yIGlzaW5zdGFuY2Uoa2xhc3MsIEZha2VNb2R1bGUpOgogICAgICAgICAgICBrbGFzcyA9IHNlbGYuY2xhc3NfZmFjdG9yeShuYW1lLCBtb2R1bGUpCiAgICAgICAgICAgIHNldGF0dHIobW9kLCBuYW1lLCBrbGFzcykKCiAgICAgICAgcmV0dXJuIGtsYXNzCgpjbGFzcyBTYWZlVW5waWNrbGVyKEZha2VVbnBpY2tsZXIpOgogICAgIiIiCiAgICBBIHNhZmUgdW5waWNrbGVyLiBJdCB3aWxsIGNyZWF0ZSBmYWtlIGNsYXNzZXMgZm9yIGFueSByZWZlcmVuY2VzIHRvIGNsYXNzCiAgICBkZWZpbml0aW9ucyBpbiB0aGUgcGlja2xlIHN0cmVhbS4gRnVydGhlciBpdCBjYW4gYmxvY2sgYWNjZXNzIHRvIHRoZSBleHRlbnNpb24KICAgIHJlZ2lzdHJ5IG1ha2luZyB0aGlzIHVucGlja2xlciBzYWZlIHRvIHVzZSBvbiB1bnRydXN0ZWQgZGF0YS4KCiAgICAqZmlsZSogaXMgdGhlIDp0ZXJtOmBiaW5hcnkgZmlsZWAgdG8gdW5zZXJpYWxpemUuCgogICAgVGhlIG9wdGlvbmFsIGtleXdvcmQgYXJndW1lbnRzIGFyZSAqY2xhc3NfZmFjdG9yeSosICpzYWZlX21vZHVsZXMqLCAqdXNlX2NvcHlyZWcqLAogICAgKmVuY29kaW5nKiBhbmQgKmVycm9ycyouICpjbGFzc19mYWN0b3J5KiBjYW4gYmUgdXNlZCB0byBjb250cm9sIGhvdyB0aGUgbWlzc2luZyBjbGFzcwogICAgZGVmaW5pdGlvbnMgYXJlIGNyZWF0ZWQuIElmIHNldCB0byBgYE5vbmVgYCwgYGBGYWtlQ2xhc3NGYWN0b3J5KCgpLCBGYWtlU3RyaWN0KWBgIHdpbGwgYmUKICAgIHVzZWQuICpzYWZlX21vZHVsZXMqIGNhbiBiZSBzZXQgdG8gYSBzZXQgb2Ygc3RyaW5ncyBvZiBtb2R1bGUgbmFtZXMsIHdoaWNoIHdpbGwgYmUKICAgIHJlZ2FyZGVkIGFzIHNhZmUgYnkgdGhlIHVucGlja2xpbmcgcHJvY2VzcywgbWVhbmluZyB0aGF0IGl0IHdpbGwgaW1wb3J0IG9iamVjdHMKICAgIGZyb20gdGhhdCBtb2R1bGUgaW5zdGVhZCBvZiBnZW5lcmF0aW5nIGZha2UgY2xhc3NlcyAodGhpcyBkb2VzIG5vdCBhcHBseSB0byBvYmplY3RzCiAgICBpbiBzdWJtb2R1bGVzKS4gKnVzZV9jb3B5cmVnKiBpcyBhIGJvb2xlYW4gdmFsdWUgaW5kaWNhdGluZyBpZiBpdCdzIGFsbG93ZWQgdG8KICAgIHVzZSBleHRlbnNpb25zIGZyb20gdGhlIHBpY2tsZSBleHRlbnNpb24gcmVnaXN0cnkgKGRvY3VtZW50ZWQgaW4gdGhlIDptb2Q6YGNvcHlyZWdgCiAgICBtb2R1bGUpLgoKICAgIEluIFB5dGhvbiAzLCB0aGUgb3B0aW9uYWwga2V5d29yZCBhcmd1bWVudHMgKmVuY29kaW5nKiBhbmQgKmVycm9ycyogY2FuIGJlIHVzZWQKICAgIHRvIGluZGljYXRlIGhvdyB0aGUgdW5waWNrbGVyIHNob3VsZCBkZWFsIHdpdGggcGlja2xlIHN0cmVhbXMgZ2VuZXJhdGVkIGluIHB5dGhvbgogICAgMiwgc3BlY2lmaWNhbGx5IGhvdyB0byBkZWFsIHdpdGggOC1iaXQgc3RyaW5nIGluc3RhbmNlcy4gSWYgc2V0IHRvICJieXRlcyIgaXQgd2lsbAogICAgbG9hZCB0aGVtIGFzIGJ5dGVzIG9iamVjdHMsIG90aGVyd2lzZSBpdCB3aWxsIGF0dGVtcHQgdG8gZGVjb2RlIHRoZW0gaW50byB1bmljb2RlCiAgICB1c2luZyB0aGUgZ2l2ZW4gKmVuY29kaW5nKiBhbmQgKmVycm9ycyogYXJndW1lbnRzLgoKICAgIFRoaXMgZnVuY3Rpb24gY2FuIGJlIHVzZWQgdG8gdW5waWNrbGUgdW50cnVzdGVkIGRhdGEgc2FmZWx5IHdpdGggdGhlIGRlZmF1bHQKICAgIGNsYXNzX2ZhY3Rvcnkgd2hlbiAqc2FmZV9tb2R1bGVzKiBpcyBlbXB0eSBhbmQgKnVzZV9jb3B5cmVnKiBpcyBGYWxzZS4KICAgIEl0IGluaGVyaXRzIGZyb20gOmNsYXNzOmBwaWNrbGUuVW5waWNrbGVyYC4gKEluIFB5dGhvbiAzIHRoaXMgaXMgYWN0dWFsbHkKICAgIGBgcGlja2xlLl9VbnBpY2tsZXJgYCkKCiAgICBJdCBzaG91bGQgYmUgbm90ZWQgdGhvdWdoIHRoYXQgd2hlbiB0aGUgdW5waWNrbGVyIHRyaWVzIHRvIGdldCBhIG5vbmV4aXN0ZW50CiAgICBhdHRyaWJ1dGUgb2YgYSBzYWZlIG1vZHVsZSwgYW4gOmV4YzpgQXR0cmlidXRlRXJyb3JgIHdpbGwgYmUgcmFpc2VkLgoKICAgIFRoaXMgaW5oZXJpdHMgZnJvbSA6Y2xhc3M6YEZha2VVbnBpY2tsZXJgCiAgICAiIiIKICAgIGRlZiBfX2luaXRfXyhzZWxmLCBmaWxlLCBjbGFzc19mYWN0b3J5PU5vbmUsIHNhZmVfbW9kdWxlcz0oKSwKICAgICAgICAgICAgICAgICB1c2VfY29weXJlZz1GYWxzZSwgZW5jb2Rpbmc9ImJ5dGVzIiwgZXJyb3JzPSJzdHJpY3QiKToKICAgICAgICBGYWtlVW5waWNrbGVyLl9faW5pdF9fKHNlbGYsIGZpbGUsIGNsYXNzX2ZhY3RvcnksIGVuY29kaW5nPWVuY29kaW5nLCBlcnJvcnM9ZXJyb3JzKQogICAgICAgICMgQSBzZXQgb2YgbW9kdWxlcyB3aGljaCBhcmUgc2FmZSB0byBsb2FkCiAgICAgICAgc2VsZi5zYWZlX21vZHVsZXMgPSBzZXQoc2FmZV9tb2R1bGVzKQogICAgICAgIHNlbGYudXNlX2NvcHlyZWcgPSB1c2VfY29weXJlZwoKICAgIGRlZiBmaW5kX2NsYXNzKHNlbGYsIG1vZHVsZSwgbmFtZSk6CiAgICAgICAgaWYgbW9kdWxlIGluIHNlbGYuc2FmZV9tb2R1bGVzOgogICAgICAgICAgICBfX2ltcG9ydF9fKG1vZHVsZSkKICAgICAgICAgICAgbW9kID0gc3lzLm1vZHVsZXNbbW9kdWxlXQogICAgICAgICAgICBpZiBub3QgaGFzYXR0cihtb2QsICJfX2FsbF9fIikgb3IgbmFtZSBpbiBtb2QuX19hbGxfXzoKICAgICAgICAgICAgICAgIGtsYXNzID0gZ2V0YXR0cihtb2QsIG5hbWUpCiAgICAgICAgICAgICAgICByZXR1cm4ga2xhc3MKCiAgICAgICAgcmV0dXJuIHNlbGYuY2xhc3NfZmFjdG9yeShuYW1lLCBtb2R1bGUpCgogICAgZGVmIGdldF9leHRlbnNpb24oc2VsZiwgY29kZSk6CiAgICAgICAgaWYgc2VsZi51c2VfY29weXJlZzoKICAgICAgICAgICAgcmV0dXJuIEZha2VVbnBpY2tsZXIuZ2V0X2V4dGVuc2lvbihzZWxmLCBjb2RlKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHJldHVybiBzZWxmLmNsYXNzX2ZhY3RvcnkoImV4dGVuc2lvbl9jb2RlX3swfSIuZm9ybWF0KGNvZGUpLCAiY29weXJlZyIpCgpjbGFzcyBTYWZlUGlja2xlcihwaWNrbGUuUGlja2xlciBpZiBQWTIgZWxzZSBwaWNrbGUuX1BpY2tsZXIpOgogICAgIiIiCiAgICBBIHBpY2tsZXIgd2hpY2ggY2FuIHJlcGlja2xlIG9iamVjdCBoaWVyYXJjaGllcyBjb250YWluaW5nIG9iamVjdHMgY3JlYXRlZCBieSBTYWZlVW5waWNrbGVyLgogICAgRHVlIHRvIHJlYXNvbnMgdW5rbm93biwgcHl0aG9ucyBwaWNrbGUgaW1wbGVtZW50YXRpb24gd2lsbCBub3JtYWxseSBjaGVjayBpZiBhIGdpdmVuIGNsYXNzCiAgICBhY3R1YWxseSBtYXRjaGVzIHdpdGggdGhlIG9iamVjdCBzcGVjaWZpZWQgYXQgdGhlIF9fbW9kdWxlX18gYW5kIF9fbmFtZV9fIG9mIHRoZSBjbGFzcy4gU2luY2UKICAgIHRoaXMgY2hlY2sgaXMgcGVyZm9ybWVkIHdpdGggb2JqZWN0IGlkZW50aXR5IGluc3RlYWQgb2Ygb2JqZWN0IGVxdWFsaXR5IHdlIGNhbm5vdCBmYWtlIHRoaXMgZnJvbQogICAgdGhlIGNsYXNzZXMgdGhlbXNlbHZlcywgYW5kIHdlIG5lZWQgdG8gb3ZlcnJpZGUgdGhlIG1ldGhvZCB1c2VkIGZvciBub3JtYWxseSBzYXZpbmcgY2xhc3Nlcy4KICAgICIiIgoKICAgIGRlZiBzYXZlX2dsb2JhbChzZWxmLCBvYmosIG5hbWU9Tm9uZSwgcGFjaz1Ob25lKToKICAgICAgICBpZiBpc2luc3RhbmNlKG9iaiwgRmFrZUNsYXNzVHlwZSk6CiAgICAgICAgICAgIGlmIFBZMjoKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUocGlja2xlLkdMT0JBTAogICAgICAgICAgICAgICAgICAgICAgICAgICArIG9iai5fX21vZHVsZV9fICsgJ1xuJyArIG9iai5fX25hbWVfXyArICdcbicpCiAgICAgICAgICAgIGVsaWYgc2VsZi5wcm90byA+PSA0OgogICAgICAgICAgICAgICAgc2VsZi5zYXZlKG9iai5fX21vZHVsZV9fKQogICAgICAgICAgICAgICAgc2VsZi5zYXZlKG9iai5fX25hbWVfXykKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUocGlja2xlLlNUQUNLX0dMT0JBTCkKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUocGlja2xlLkdMT0JBTAogICAgICAgICAgICAgICAgICAgICAgICAgICArIChvYmouX19tb2R1bGVfXyArICdcbicgKyBvYmouX19uYW1lX18gKyAnXG4nKS5kZWNvZGUoInV0Zi04IikpCiAgICAgICAgICAgIHNlbGYubWVtb2l6ZShvYmopCiAgICAgICAgICAgIHJldHVybgoKICAgICAgICBzdXBlcigpLnNhdmVfZ2xvYmFsKG9iaiwgbmFtZSkKCiMgdGhlIG1haW4gQVBJCgpkZWYgbG9hZChmaWxlLCBjbGFzc19mYWN0b3J5"
        <nul set /p="PU5vbmUsIGVuY29kaW5nPSJieXRlcyIsIGVycm9ycz0iZXJyb3JzIik6CiAgICAiIiIKICAgIFJlYWQgYSBwaWNrbGVkIG9iamVjdCByZXByZXNlbnRhdGlvbiBmcm9tIHRoZSBvcGVuIGJpbmFyeSA6dGVybTpgZmlsZSBvYmplY3RgICpmaWxlKgogICAgYW5kIHJldHVybiB0aGUgcmVjb25zdGl0dXRlZCBvYmplY3QgaGllcmFyY2h5IHNwZWNpZmllZCB0aGVyZWluLCBnZW5lcmF0aW5nCiAgICBhbnkgbWlzc2luZyBjbGFzcyBkZWZpbml0aW9ucyBhdCBydW50aW1lLiBUaGlzIGlzIGVxdWl2YWxlbnQgdG8KICAgIGBgRmFrZVVucGlja2xlcihmaWxlKS5sb2FkKClgYC4KCiAgICBUaGUgb3B0aW9uYWwga2V5d29yZCBhcmd1bWVudHMgYXJlICpjbGFzc19mYWN0b3J5KiwgKmVuY29kaW5nKiBhbmQgKmVycm9ycyouCiAgICAqY2xhc3NfZmFjdG9yeSogY2FuIGJlIHVzZWQgdG8gY29udHJvbCBob3cgdGhlIG1pc3NpbmcgY2xhc3MgZGVmaW5pdGlvbnMgYXJlCiAgICBjcmVhdGVkLiBJZiBzZXQgdG8gYGBOb25lYGAsIGBgRmFrZUNsYXNzRmFjdG9yeSh7fSwgJ3N0cmljdCcpYGAgd2lsbCBiZSB1c2VkLgoKICAgIEluIFB5dGhvbiAzLCB0aGUgb3B0aW9uYWwga2V5d29yZCBhcmd1bWVudHMgKmVuY29kaW5nKiBhbmQgKmVycm9ycyogY2FuIGJlIHVzZWQKICAgIHRvIGluZGljYXRlIGhvdyB0aGUgdW5waWNrbGVyIHNob3VsZCBkZWFsIHdpdGggcGlja2xlIHN0cmVhbXMgZ2VuZXJhdGVkIGluIHB5dGhvbgogICAgMiwgc3BlY2lmaWNhbGx5IGhvdyB0byBkZWFsIHdpdGggOC1iaXQgc3RyaW5nIGluc3RhbmNlcy4gSWYgc2V0IHRvICJieXRlcyIgaXQgd2lsbAogICAgbG9hZCB0aGVtIGFzIGJ5dGVzIG9iamVjdHMsIG90aGVyd2lzZSBpdCB3aWxsIGF0dGVtcHQgdG8gZGVjb2RlIHRoZW0gaW50byB1bmljb2RlCiAgICB1c2luZyB0aGUgZ2l2ZW4gKmVuY29kaW5nKiBhbmQgKmVycm9ycyogYXJndW1lbnRzLgoKICAgIFRoaXMgZnVuY3Rpb24gc2hvdWxkIG9ubHkgYmUgdXNlZCB0byB1bnBpY2tsZSB0cnVzdGVkIGRhdGEuCiAgICAiIiIKICAgIHJldHVybiBGYWtlVW5waWNrbGVyKGZpbGUsIGNsYXNzX2ZhY3RvcnksIGVuY29kaW5nPWVuY29kaW5nLCBlcnJvcnM9ZXJyb3JzKS5sb2FkKCkKCmRlZiBsb2FkcyhzdHJpbmcsIGNsYXNzX2ZhY3Rvcnk9Tm9uZSwgZW5jb2Rpbmc9ImJ5dGVzIiwgZXJyb3JzPSJlcnJvcnMiKToKICAgICIiIgogICAgU2ltaWxhciB0byA6ZnVuYzpgbG9hZGAsIGJ1dCB0YWtlcyBhbiA4LWJpdCBzdHJpbmcgKGJ5dGVzIGluIFB5dGhvbiAzLCBzdHIgaW4gUHl0aG9uIDIpCiAgICBhcyBpdHMgZmlyc3QgYXJndW1lbnQgaW5zdGVhZCBvZiBhIGJpbmFyeSA6dGVybTpgZmlsZSBvYmplY3RgLgogICAgIiIiCiAgICByZXR1cm4gRmFrZVVucGlja2xlcihTdHJpbmdJTyhzdHJpbmcpLCBjbGFzc19mYWN0b3J5LAogICAgICAgICAgICAgICAgICAgICAgICAgZW5jb2Rpbmc9ZW5jb2RpbmcsIGVycm9ycz1lcnJvcnMpLmxvYWQoKQoKZGVmIHNhZmVfbG9hZChmaWxlLCBjbGFzc19mYWN0b3J5PU5vbmUsIHNhZmVfbW9kdWxlcz0oKSwgdXNlX2NvcHlyZWc9RmFsc2UsCiAgICAgICAgICAgICAgZW5jb2Rpbmc9ImJ5dGVzIiwgZXJyb3JzPSJlcnJvcnMiKToKICAgICIiIgogICAgUmVhZCBhIHBpY2tsZWQgb2JqZWN0IHJlcHJlc2VudGF0aW9uIGZyb20gdGhlIG9wZW4gYmluYXJ5IDp0ZXJtOmBmaWxlIG9iamVjdGAgKmZpbGUqCiAgICBhbmQgcmV0dXJuIHRoZSByZWNvbnN0aXR1dGVkIG9iamVjdCBoaWVyYXJjaHkgc3BlY2lmaWVkIHRoZXJlaW4sIHN1YnN0aXR1dGluZyBhbnkKICAgIGNsYXNzIGRlZmluaXRpb25zIGJ5IGZha2UgY2xhc3NlcywgZW5zdXJpbmcgc2FmZXR5IGluIHRoZSB1bnBpY2tsaW5nIHByb2Nlc3MuCiAgICBUaGlzIGlzIGVxdWl2YWxlbnQgdG8gYGBTYWZlVW5waWNrbGVyKGZpbGUpLmxvYWQoKWBgLgoKICAgIFRoZSBvcHRpb25hbCBrZXl3b3JkIGFyZ3VtZW50cyBhcmUgKmNsYXNzX2ZhY3RvcnkqLCAqc2FmZV9tb2R1bGVzKiwgKnVzZV9jb3B5cmVnKiwKICAgICplbmNvZGluZyogYW5kICplcnJvcnMqLiAqY2xhc3NfZmFjdG9yeSogY2FuIGJlIHVzZWQgdG8gY29udHJvbCBob3cgdGhlIG1pc3NpbmcgY2xhc3MKICAgIGRlZmluaXRpb25zIGFyZSBjcmVhdGVkLiBJZiBzZXQgdG8gYGBOb25lYGAsIGBgRmFrZUNsYXNzRmFjdG9yeSh7fSwgJ3N0cmljdCcpYGAgd2lsbCBiZQogICAgdXNlZC4gKnNhZmVfbW9kdWxlcyogY2FuIGJlIHNldCB0byBhIHNldCBvZiBzdHJpbmdzIG9mIG1vZHVsZSBuYW1lcywgd2hpY2ggd2lsbCBiZQogICAgcmVnYXJkZWQgYXMgc2FmZSBieSB0aGUgdW5waWNrbGluZyBwcm9jZXNzLCBtZWFuaW5nIHRoYXQgaXQgd2lsbCBpbXBvcnQgb2JqZWN0cwogICAgZnJvbSB0aGF0IG1vZHVsZSBpbnN0ZWFkIG9mIGdlbmVyYXRpbmcgZmFrZSBjbGFzc2VzICh0aGlzIGRvZXMgbm90IGFwcGx5IHRvIG9iamVjdHMKICAgIGluIHN1Ym1vZHVsZXMpLiAqdXNlX2NvcHlyZWcqIGlzIGEgYm9vbGVhbiB2YWx1ZSBpbmRpY2F0aW5nIGlmIGl0J3MgYWxsb3dlZCB0bwogICAgdXNlIGV4dGVuc2lvbnMgZnJvbSB0aGUgcGlja2xlIGV4dGVuc2lvbiByZWdpc3RyeSAoZG9jdW1lbnRlZCBpbiB0aGUgOm1vZDpgY29weXJlZ2AKICAgIG1vZHVsZSkuCgogICAgSW4gUHl0aG9uIDMsIHRoZSBvcHRpb25hbCBrZXl3b3JkIGFyZ3VtZW50cyAqZW5jb2RpbmcqIGFuZCAqZXJyb3JzKiBjYW4gYmUgdXNlZAogICAgdG8gaW5kaWNhdGUgaG93IHRoZSB1bnBpY2tsZXIgc2hvdWxkIGRlYWwgd2l0aCBwaWNrbGUgc3RyZWFtcyBnZW5lcmF0ZWQgaW4gcHl0aG9uCiAgICAyLCBzcGVjaWZpY2FsbHkgaG93IHRvIGRlYWwgd2l0aCA4LWJpdCBzdHJpbmcgaW5zdGFuY2VzLiBJZiBzZXQgdG8gImJ5dGVzIiBpdCB3aWxsCiAgICBsb2FkIHRoZW0gYXMgYnl0ZXMgb2JqZWN0cywgb3RoZXJ3aXNlIGl0IHdpbGwgYXR0ZW1wdCB0byBkZWNvZGUgdGhlbSBpbnRvIHVuaWNvZGUKICAgIHVzaW5nIHRoZSBnaXZlbiAqZW5jb2RpbmcqIGFuZCAqZXJyb3JzKiBhcmd1bWVudHMuCgogICAgVGhpcyBmdW5jdGlvbiBjYW4gYmUgdXNlZCB0byB1bnBpY2tsZSB1bnRydXN0ZWQgZGF0YSBzYWZlbHkgd2l0aCB0aGUgZGVmYXVsdAogICAgY2xhc3NfZmFjdG9yeSB3aGVuICpzYWZlX21vZHVsZXMqIGlzIGVtcHR5IGFuZCAqdXNlX2NvcHlyZWcqIGlzIEZhbHNlLgogICAgIiIiCiAgICByZXR1cm4gU2FmZVVucGlja2xlcihmaWxlLCBjbGFzc19mYWN0b3J5LCBzYWZlX21vZHVsZXMsIHVzZV9jb3B5cmVnLAogICAgICAgICAgICAgICAgICAgICAgICAgZW5jb2Rpbmc9ZW5jb2RpbmcsIGVycm9ycz1lcnJvcnMpLmxvYWQoKQoKZGVmIHNhZmVfbG9hZHMoc3RyaW5nLCBjbGFzc19mYWN0b3J5PU5vbmUsIHNhZmVfbW9kdWxlcz0oKSwgdXNlX2NvcHlyZWc9RmFsc2UsCiAgICAgICAgICAgICAgIGVuY29kaW5nPSJieXRlcyIsIGVycm9ycz0iZXJyb3JzIik6CiAgICAiIiIKICAgIFNpbWlsYXIgdG8gOmZ1bmM6YHNhZmVfbG9hZGAsIGJ1dCB0YWtlcyBhbiA4LWJpdCBzdHJpbmcgKGJ5dGVzIGluIFB5dGhvbiAzLCBzdHIgaW4gUHl0aG9uIDIpCiAgICBhcyBpdHMgZmlyc3QgYXJndW1lbnQgaW5zdGVhZCBvZiBhIGJpbmFyeSA6dGVybTpgZmlsZSBvYmplY3RgLgogICAgIiIiCiAgICByZXR1cm4gU2FmZVVucGlja2xlcihTdHJpbmdJTyhzdHJpbmcpLCBjbGFzc19mYWN0b3J5LCBzYWZlX21vZHVsZXMsIHVzZV9jb3B5cmVnLAogICAgICAgICAgICAgICAgICAgICAgICAgZW5jb2Rpbmc9ZW5jb2RpbmcsIGVycm9ycz1lcnJvcnMpLmxvYWQoKQoKZGVmIHNhZmVfZHVtcChvYmosIGZpbGUsIHByb3RvY29sPXBpY2tsZS5ISUdIRVNUX1BST1RPQ09MKToKICAgICIiIgogICAgQSBjb252ZW5pZW5jZSBmdW5jdGlvbiB3cmFwcGluZyBTYWZlUGlja2xlci4gSXQgZnVuY3Rpb25zIHNpbWlsYXJseSB0byBwaWNrbGUuZHVtcAogICAgIiIiCiAgICBTYWZlUGlja2xlcihmaWxlLCBwcm90b2NvbCkuZHVtcChvYmopCgpkZWYgc2FmZV9kdW1wcyhvYmosIHByb3RvY29sPXBpY2tsZS5ISUdIRVNUX1BST1RPQ09MKToKICAgICIiIgogICAgQSBjb252ZW5pZW5jZSBmdW5jdGlvbiB3cmFwcGluZyBTYWZlUGlja2xlci4gSXQgZnVuY3Rpb25zIHNpbWlsYXJseSB0byBwaWNrbGUuZHVtcHMKICAgICIiIgogICAgZmlsZSA9IFN0cmluZ0lPKCkKICAgIFNhZmVQaWNrbGVyKGZpbGUsIHByb3RvY29sKS5kdW1wKG9iaikKICAgIHJldHVybiBmaWxlLmdldHZhbHVlKCkKCmRlZiBmYWtlX3BhY2thZ2UobmFtZSk6CiAgICAiIiIKICAgIE1vdW50cyBhIGZha2UgcGFja2FnZSB0cmVlIHdpdGggdGhlIG5hbWUgKm5hbWUqLiBUaGlzIGNhdXNlcyBhbnkgYXR0ZW1wdCB0byBpbXBvcnQKICAgIG1vZHVsZSAqbmFtZSosIGF0dHJpYnV0ZXMgb2YgdGhlIG1vZHVsZSBvciBzdWJtb2R1bGVzIHdpbGwgcmV0dXJuIGEgOmNsYXNzOmBGYWtlUGFja2FnZWAKICAgIGluc3RhbmNlIHdoaWNoIGltcGxlbWVudHMgdGhlIHNhbWUgYmVoYXZpb3VyLiBUaGVzZSA6Y2xhc3M6YEZha2VQYWNrYWdlYCBpbnN0YW5jZXMgY29tcGFyZQogICAgcHJvcGVybHkgd2l0aCA6Y2xhc3M6YEZha2VDbGFzc1R5cGVgIGluc3RhbmNlcyBhbGxvd2luZyB5b3UgdG8gY29kZSB1c2luZyBGYWtlUGFja2FnZXMgYXMKICAgIGlmIHRoZSBtb2R1bGVzIGFuZCB0aGVpciBhdHRyaWJ1dGVzIGFjdHVhbGx5IGV4aXN0ZWQuCgogICAgVGhpcyBpcyBpbXBsZW1lbnRlZCBieSBjcmVhdGluZyBhIDpjbGFzczpgRmFrZVBhY2thZ2VMb2FkZXJgIGluc3RhbmNlIHdpdGggcm9vdCAqbmFtZSoKICAgIGFuZCBpbnNlcnRpbmcgaXQgaW4gdGhlIGZpcnN0IHNwb3QgaW4gOmRhdGE6YHN5cy5tZXRhX3BhdGhgLiBUaGlzIGVuc3VyZXMgdGhhdCBpbXBvcnRpbmcgdGhlCiAgICBtb2R1bGUgYW5kIHN1Ym1vZHVsZXMgd2lsbCB3b3JrIHByb3Blcmx5LiBGdXJ0aGVyIHRoZSA6Y2xhc3M6YEZha2VQYWNrYWdlYCBpbnN0YW5jZXMgdGFrZQogICAgY2FyZSBvZiBnZW5lcmF0aW5nIHN1Ym1vZHVsZXMgYXMgYXR0cmlidXRlcyBvbiByZXF1ZXN0LgoKICAgIElmIGEgZmFrZSBwYWNrYWdlIHRyZWUgd2l0aCB0aGUgc2FtZSAqbmFtZSogaXMgYWxyZWFkeSByZWdpc3RlcmVkLCBubyBuZXcgZmFrZSBwYWNrYWdlCiAgICB0cmVlIHdpbGwgYmUgbW91bnRlZC4KCiAgICBUaGlzIHJldHVybnMgdGhlIDpjbGFzczpgRmFrZVBhY2thZ2VgIGluc3RhbmNlICpuYW1lKi4KICAgICIiIgogICAgaWYgbmFtZSBpbiBzeXMubW9kdWxlcyBhbmQgaXNpbnN0YW5jZShzeXMubW9kdWxlc1tuYW1lXSwgRmFrZVBhY2thZ2UpOgogICAgICAgIHJldHVybiBzeXMubW9kdWxlc1tuYW1lXQogICAgZWxzZToKICAgICAgICBsb2FkZXIgPSBGYWtlUGFja2FnZUxvYWRlcihuYW1lKQogICAgICAgIHN5cy5tZXRhX3BhdGguaW5zZXJ0KDAsIGxvYWRlcikKICAgICAgICByZXR1cm4gX19pbXBvcnRfXyhuYW1lKQoKZGVmIHJlbW92ZV9mYWtlX3BhY2thZ2UobmFtZSk6CiAgICAiIiIKICAgIFJlbW92ZXMgdGhlIGZha2UgcGFja2FnZSB0cmVlIG1vdW50ZWQgYXQgKm5hbWUqLgoKICAgIFRoaXMgd29ya3MgYnkgZmlyc3QgbG9va2luZyBmb3IgYW55IEZha2VQYWNrYWdlTG9hZGVycyBpbiA6ZGF0YTpgc3lzLnBhdGhgCiAgICB3aXRoIHRoZWlyIHJvb3Qg"
        <nul set /p="c2V0IHRvICpuYW1lKiBhbmQgcmVtb3ZpbmcgdGhlbSBmcm9tIHN5cy5wYXRoLiBOZXh0IGl0IHdpbGwKICAgIGZpbmQgdGhlIHRvcC1sZXZlbCA6Y2xhc3M6YEZha2VQYWNrYWdlYCBpbnN0YW5jZSAqbmFtZSogYW5kIGZyb20gdGhpcyBwb2ludAogICAgdHJhdmVyc2UgdGhlIHRyZWUgb2YgY3JlYXRlZCBzdWJtb2R1bGVzLCByZW1vdmluZyB0aGVtIGZyb20gOmRhdGE6YHN5cy5wYXRoYAogICAgYW5kIHJlbW92aW5nIHRoZWlyIGF0dHJpYnV0ZXMuIEFmdGVyIHRoaXMgdGhlIG1vZHVsZXMgYXJlIG5vdCByZWdpc3RlcmVkCiAgICBhbnltb3JlIGFuZCBpZiB0aGV5IGFyZSBub3QgcmVmZXJlbmNlZCBmcm9tIHVzZXIgY29kZSBhbnltb3JlIHRoZXkgd2lsbCBiZQogICAgZ2FyYmFnZSBjb2xsZWN0ZWQuCgogICAgSWYgbm8gZmFrZSBwYWNrYWdlIHRyZWUgKm5hbWUqIGV4aXN0cyBhIDpleGM6YFZhbHVlRXJyb3JgIHdpbGwgYmUgcmFpc2VkLgogICAgIiIiCgogICAgIyBHZXQgdGhlIHBhY2thZ2UgZW50cnkgdmlhIGl0cyBlbnRyeSBpbiBzeXMubW9kdWxlcwogICAgcGFja2FnZSA9IHN5cy5tb2R1bGVzLmdldChuYW1lLCBOb25lKQogICAgaWYgcGFja2FnZSBpcyBOb25lOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIk5vIGZha2UgcGFja2FnZSB3aXRoIHRoZSBuYW1lIHswfSBmb3VuZCIuZm9ybWF0KG5hbWUpKQoKICAgIGlmIG5vdCBpc2luc3RhbmNlKHBhY2thZ2UsIEZha2VQYWNrYWdlKToKICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCJUaGUgbW9kdWxlIHswfSBpcyBub3QgYSBmYWtlIHBhY2thZ2UiLmZvcm1hdChuYW1lKSkKCiAgICAjIEF0dGVtcHQgdG8gcmVtb3ZlIHRoZSBsb2FkZXIgZnJvbSBzeXMubWV0YV9wYXRoCgogICAgbG9hZGVycyA9IFtpIGZvciBpIGluIHN5cy5tZXRhX3BhdGggaWYgaXNpbnN0YW5jZShpLCBGYWtlUGFja2FnZUxvYWRlcikgYW5kIGkucm9vdCA9PSBuYW1lXQogICAgZm9yIGxvYWRlciBpbiBsb2FkZXJzOgogICAgICAgIHN5cy5tZXRhX3BhdGgucmVtb3ZlKGxvYWRlcikKCiAgICAjIFJlbW92ZSBhbGwgbW9kdWxlIGFuZCBzdWJtb2R1bGUgZW50cmllcyBmcm9tIHN5cy5tb2R1bGVzCiAgICBwYWNrYWdlLl9yZW1vdmUoKQoKICAgICMgSXQgaXMgaW1wb3NzaWJsZSB0byBraWxsIHJlZmVyZW5jZXMgdG8gdGhlIG1vZHVsZXMsIGJ1dCBhbGwgdHJhY2VzCiAgICAjIG9mIGl0IGhhdmUgYmVlbiByZW1vdmVkIGZyb20gdGhlIGltcG9ydCBtYWNoaW5lcnkgYW5kIHRoZSBzdWJtb2R1bGUKICAgICMgdHJlZSBzdHJ1Y3R1cmUgaGFzIGJlZW4gYnJva2VuIHVwLgojIENvcHlyaWdodCAoYykgMjAxNS0yMDI0IENlbnNvcmVkVXNlcm5hbWUKIwojIFBlcm1pc3Npb24gaXMgaGVyZWJ5IGdyYW50ZWQsIGZyZWUgb2YgY2hhcmdlLCB0byBhbnkgcGVyc29uIG9idGFpbmluZyBhIGNvcHkKIyBvZiB0aGlzIHNvZnR3YXJlIGFuZCBhc3NvY2lhdGVkIGRvY3VtZW50YXRpb24gZmlsZXMgKHRoZSAiU29mdHdhcmUiKSwgdG8gZGVhbAojIGluIHRoZSBTb2Z0d2FyZSB3aXRob3V0IHJlc3RyaWN0aW9uLCBpbmNsdWRpbmcgd2l0aG91dCBsaW1pdGF0aW9uIHRoZSByaWdodHMKIyB0byB1c2UsIGNvcHksIG1vZGlmeSwgbWVyZ2UsIHB1Ymxpc2gsIGRpc3RyaWJ1dGUsIHN1YmxpY2Vuc2UsIGFuZC9vciBzZWxsCiMgY29waWVzIG9mIHRoZSBTb2Z0d2FyZSwgYW5kIHRvIHBlcm1pdCBwZXJzb25zIHRvIHdob20gdGhlIFNvZnR3YXJlIGlzCiMgZnVybmlzaGVkIHRvIGRvIHNvLCBzdWJqZWN0IHRvIHRoZSBmb2xsb3dpbmcgY29uZGl0aW9uczoKIwojIFRoZSBhYm92ZSBjb3B5cmlnaHQgbm90aWNlIGFuZCB0aGlzIHBlcm1pc3Npb24gbm90aWNlIHNoYWxsIGJlIGluY2x1ZGVkIGluCiMgYWxsIGNvcGllcyBvciBzdWJzdGFudGlhbCBwb3J0aW9ucyBvZiB0aGUgU29mdHdhcmUuCiMKIyBUSEUgU09GVFdBUkUgSVMgUFJPVklERUQgIkFTIElTIiwgV0lUSE9VVCBXQVJSQU5UWSBPRiBBTlkgS0lORCwgRVhQUkVTUyBPUgojIElNUExJRUQsIElOQ0xVRElORyBCVVQgTk9UIExJTUlURUQgVE8gVEhFIFdBUlJBTlRJRVMgT0YgTUVSQ0hBTlRBQklMSVRZLAojIEZJVE5FU1MgRk9SIEEgUEFSVElDVUxBUiBQVVJQT1NFIEFORCBOT05JTkZSSU5HRU1FTlQuIElOIE5PIEVWRU5UIFNIQUxMIFRIRQojIEFVVEhPUlMgT1IgQ09QWVJJR0hUIEhPTERFUlMgQkUgTElBQkxFIEZPUiBBTlkgQ0xBSU0sIERBTUFHRVMgT1IgT1RIRVIKIyBMSUFCSUxJVFksIFdIRVRIRVIgSU4gQU4gQUNUSU9OIE9GIENPTlRSQUNULCBUT1JUIE9SIE9USEVSV0lTRSwgQVJJU0lORyBGUk9NLAojIE9VVCBPRiBPUiBJTiBDT05ORUNUSU9OIFdJVEggVEhFIFNPRlRXQVJFIE9SIFRIRSBVU0UgT1IgT1RIRVIgREVBTElOR1MgSU4gVEhFCiMgU09GVFdBUkUuCgojIFRoaXMgbW9kdWxlIGhvbGRzIHNvbWUgc3BlY2lhbCBjbGFzc2VzIGFuZCBzaG9ydGhhbmQgZnVuY3Rpb25zIGZvciBzdXBwb3J0IG9mIHJlbnB5IGNvbXBhdGliaWxpdHkuCiMgVGhleSdyZSBzZXBhcmF0ZSBzbyB0aGVyZSB3aWxsIGJlIGxlc3MgY29kZSBkdXBsaWNhdGlvbiwgc2ltcGxlciBkZXBlbmRlbmNpZXMgYmV0d2VlbiBmaWxlcyBhbmQKIyB0byBhdm9pZCBtaWRkbGUtb2YtZmlsZSBpbXBvcnRzLgoKZnJvbSAuIGltcG9ydCBtYWdpYwptYWdpYy5mYWtlX3BhY2thZ2UoInJlbnB5IikKaW1wb3J0IHJlbnB5ICAjIG5vcWEKCmltcG9ydCBwaWNrbGV0b29scwoKCiMgdGhlc2UgbmFtZWQgY2xhc3NlcyBuZWVkIHNvbWUgc3BlY2lhbCBoYW5kbGluZyBmb3IgdXMgdG8gYmUgYWJsZSB0byByZWNvbnN0cnVjdCByZW4ncHkgQVNUcyBmcm9tCiMgcGlja2xlcwpTUEVDSUFMX0NMQVNTRVMgPSBbc2V0LCBmcm96ZW5zZXRdCgoKIyByZW4ncHkgX2Fubm95aW5nbHlfIGVuYWJsZXMgZml4X2ltcG9ydHMgZXZlbiBpbiByZW4ncHkgdjggYW5kIHN0aWxsIGRlZmF1bHRzIHRvIHBpY2tsZSBwcm90b2NvbCAyLgojIHNvIHNldC9mcm96ZW5zZXQgZ2V0IG1hcHBlZCB0byB0aGUgd3JvbmcgbG9jYXRpb24gKF9fYnVpbHRpbnNfXyBpbnN0ZWFkIG9mIGJ1aWx0aW5zKQojIHdlIGRvbid0IHdhbnQgdG8gZW5hYmxlIHRoYXQgb3B0aW9uIGFzIHdlIHdhbnQgY29udHJvbCBvdmVyIHdoYXQgdGhlIHBpY2tsZXIgaXMgYWxsb3dlZCB0bwojIHVucGlja2xlCiMgc28gaGVyZSB3ZSBkZWZpbmUgc29tZSBwcm94aWVzCmNsYXNzIG9sZHNldChzZXQpOgogICAgX19tb2R1bGVfXyA9ICJfX2J1aWx0aW5fXyIKCiAgICBkZWYgX19yZWR1Y2VfXyhzZWxmKToKICAgICAgICBjbHMsIGFyZ3MsIHN0YXRlID0gc3VwZXIoKS5fX3JlZHVjZV9fKCkKICAgICAgICByZXR1cm4gKHNldCwgYXJncywgc3RhdGUpCgoKb2xkc2V0Ll9fbmFtZV9fID0gInNldCIKU1BFQ0lBTF9DTEFTU0VTLmFwcGVuZChvbGRzZXQpCgoKY2xhc3Mgb2xkZnJvemVuc2V0KGZyb3plbnNldCk6CiAgICBfX21vZHVsZV9fID0gIl9fYnVpbHRpbl9fIgoKICAgIGRlZiBfX3JlZHVjZV9fKHNlbGYpOgogICAgICAgIGNscywgYXJncywgc3RhdGUgPSBzdXBlcigpLl9fcmVkdWNlX18oKQogICAgICAgIHJldHVybiAoZnJvemVuc2V0LCBhcmdzLCBzdGF0ZSkKCgpvbGRmcm96ZW5zZXQuX19uYW1lX18gPSAiZnJvemVuc2V0IgpTUEVDSUFMX0NMQVNTRVMuYXBwZW5kKG9sZGZyb3plbnNldCkKCgpAU1BFQ0lBTF9DTEFTU0VTLmFwcGVuZApjbGFzcyBQeUV4cHIobWFnaWMuRmFrZVN0cmljdCwgc3RyKToKICAgIF9fbW9kdWxlX18gPSAicmVucHkuYXN0IgoKICAgIGRlZiBfX25ld19fKGNscywgcywgZmlsZW5hbWUsIGxpbmVudW1iZXIsIHB5PU5vbmUpOgogICAgICAgIHNlbGYgPSBzdHIuX19uZXdfXyhjbHMsIHMpCiAgICAgICAgc2VsZi5maWxlbmFtZSA9IGZpbGVuYW1lCiAgICAgICAgc2VsZi5saW5lbnVtYmVyID0gbGluZW51bWJlcgogICAgICAgIHNlbGYucHkgPSBweQogICAgICAgIHJldHVybiBzZWxmCgogICAgZGVmIF9fZ2V0bmV3YXJnc19fKHNlbGYpOgogICAgICAgIGlmIHNlbGYucHkgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHJldHVybiBzdHIoc2VsZiksIHNlbGYuZmlsZW5hbWUsIHNlbGYubGluZW51bWJlciwgc2VsZi5weQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHJldHVybiBzdHIoc2VsZiksIHNlbGYuZmlsZW5hbWUsIHNlbGYubGluZW51bWJlcgoKCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIFB5RXhwcihtYWdpYy5GYWtlU3RyaWN0LCBzdHIpOgogICAgX19tb2R1bGVfXyA9ICJyZW5weS5hc3RzdXBwb3J0IgoKICAgIGRlZiBfX25ld19fKGNscywgcywgZmlsZW5hbWUsIGxpbmVudW1iZXIsIHB5PU5vbmUsIGhhc2hjb2RlPU5vbmUsIGNvbHVtbj1Ob25lKToKICAgICAgICBzZWxmID0gc3RyLl9fbmV3X18oY2xzLCBzKQogICAgICAgIHNlbGYuZmlsZW5hbWUgPSBmaWxlbmFtZQogICAgICAgIHNlbGYubGluZW51bWJlciA9IGxpbmVudW1iZXIKICAgICAgICBzZWxmLnB5ID0gcHkKICAgICAgICBzZWxmLmhhc2hjb2RlID0gaGFzaGNvZGUKICAgICAgICBzZWxmLmNvbHVtbiA9IE5vbmUKICAgICAgICByZXR1cm4gc2VsZgoKICAgIGRlZiBfX2dldG5ld2FyZ3NfXyhzZWxmKToKICAgICAgICBpZiBzZWxmLnB5IGlzIG5vdCBOb25lOgogICAgICAgICAgICByZXR1cm4gc3RyKHNlbGYpLCBzZWxmLmZpbGVuYW1lLCBzZWxmLmxpbmVudW1iZXIsIHNlbGYucHkKICAgICAgICBlbHNlOgogICAgICAgICAgICByZXR1cm4gc3RyKHNlbGYpLCBzZWxmLmZpbGVuYW1lLCBzZWxmLmxpbmVudW1iZXIKCgpAU1BFQ0lBTF9DTEFTU0VTLmFwcGVuZApjbGFzcyBQeUNvZGUobWFnaWMuRmFrZVN0cmljdCk6CiAgICBfX21vZHVsZV9fID0gInJlbnB5LmFzdCIKCiAgICBkZWYgX19zZXRzdGF0ZV9fKHNlbGYsIHN0YXRlKToKICAgICAgICBpZiBsZW4oc3RhdGUpID09IDQ6CiAgICAgICAgICAgIChfLCBzZWxmLnNvdXJjZSwgc2VsZi5sb2NhdGlvbiwgc2VsZi5tb2RlKSA9IHN0YXRlCiAgICAgICAgICAgIHNlbGYucHkgPSBOb25lCiAgICAgICAgICAgIHNlbGYuaGFzaGNvZGUgPSBOb25lCiAgICAgICAgICAgIHNlbGYuY29sX29mZnNldCA9IE5vbmUKICAgICAgICBlbGlmIGxlbihzdGF0ZSkgPT0gNToKICAgICAgICAgICAgKF8sIHNlbGYuc291cmNlLCBzZWxmLmxvY2F0aW9uLCBzZWxmLm1vZGUsIHNlbGYucHkpID0gc3RhdGUKICAgICAgICAgICAgc2VsZi5oYXNoY29kZSA9IE5vbmUKICAgICAgICAgICAgc2VsZi5jb2xfb2Zmc2V0ID0gTm9uZQogICAgICAgIGVsaWYgbGVuKHN0YXRlKSA9PSA2OgogICAgICAgICAgICAoXywgc2VsZi5zb3VyY2UsIHNlbGYubG9jYXRpb24sIHNlbGYubW9kZSwgc2VsZi5weSwgc2VsZi5oYXNoY29kZSkgPSBzdGF0ZQogICAgICAgICAgICBzZWxmLmNvbF9vZmZzZXQgPSBOb25lCiAgICAgICAgZWxzZToKICAgICAgICAgICAgKF8sIHNlbGYuc291cmNlLCBzZWxmLmxvY2F0aW9uLCBzZWxmLm1vZGUsIHNlbGYucHksIHNlbGYuaGFzaGNvZGUsIHNlbGYuY29sX29mZnNldCkgPSBzdGF0ZQogICAgICAgIHNlbGYuYnl0ZWNvZGUgPSBOb25lCgoKQFNQRUNJQUxfQ0xBU1NFUy5hcHBlbmQKY2xhc3MgR3JvdXBlZExpbmUobWFnaWMuRmFrZVN0cmljdCwgdHVwbGUpOgogICAgX19tb2R1bGVfXyA9ICdyZW5weS5sZXhlcicKCiAgICBkZWYgX19uZXdfXyhjbHMsIGZpbGVuYW1lLCBudW1iZXIsIGluZGVu"
        <nul set /p="dCwgdGV4dCwgYmxvY2spOgogICAgICAgIHJldHVybiB0dXBsZS5fX25ld19fKGNscywgKGZpbGVuYW1lLCBudW1iZXIsIGluZGVudCwgdGV4dCwgYmxvY2spKQoKCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIFNlbnRpbmVsKG1hZ2ljLkZha2VTdHJpY3QpOgogICAgX19tb2R1bGVfXyA9ICJyZW5weS5vYmplY3QiCgogICAgZGVmIF9fbmV3X18oY2xzLCBuYW1lKToKICAgICAgICBvYmogPSBvYmplY3QuX19uZXdfXyhjbHMpCiAgICAgICAgb2JqLm5hbWUgPSBuYW1lCiAgICAgICAgcmV0dXJuIG9iagoKCiMgVGhlc2UgYXBwZWFyIGluIHRoZSBwYXJzZWQgY29udGVudHMgb2YgdXNlciBzdGF0ZW1lbnRzLgpAU1BFQ0lBTF9DTEFTU0VTLmFwcGVuZApjbGFzcyBSZXZlcnRhYmxlTGlzdChtYWdpYy5GYWtlU3RyaWN0LCBsaXN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkucmV2ZXJ0YWJsZSIKCiAgICBkZWYgX19uZXdfXyhjbHMpOgogICAgICAgIHJldHVybiBsaXN0Ll9fbmV3X18oY2xzKQoKCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIFJldmVydGFibGVEaWN0KG1hZ2ljLkZha2VTdHJpY3QsIGRpY3QpOgogICAgX19tb2R1bGVfXyA9ICJyZW5weS5yZXZlcnRhYmxlIgoKICAgIGRlZiBfX25ld19fKGNscyk6CiAgICAgICAgcmV0dXJuIGRpY3QuX19uZXdfXyhjbHMpCgoKQFNQRUNJQUxfQ0xBU1NFUy5hcHBlbmQKY2xhc3MgUmV2ZXJ0YWJsZVNldChtYWdpYy5GYWtlU3RyaWN0LCBzZXQpOgogICAgX19tb2R1bGVfXyA9ICJyZW5weS5yZXZlcnRhYmxlIgoKICAgIGRlZiBfX25ld19fKGNscyk6CiAgICAgICAgcmV0dXJuIHNldC5fX25ld19fKGNscykKCiAgICBkZWYgX19zZXRzdGF0ZV9fKHNlbGYsIHN0YXRlKToKICAgICAgICBpZiBpc2luc3RhbmNlKHN0YXRlLCB0dXBsZSk6CiAgICAgICAgICAgIHNlbGYudXBkYXRlKHN0YXRlWzBdLmtleXMoKSkKICAgICAgICBlbHNlOgogICAgICAgICAgICBzZWxmLnVwZGF0ZShzdGF0ZSkKCiMgQmVmb3JlIHJlbidweSA3LjUvOC4wIHRoZXkgbGl2ZWQgaW4gcmVucHkucHl0aG9uLCBzbyBmb3IgY29tcGF0aWJpbGl0eSB3ZSBrZWVwIGl0IGhlcmUuCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIFJldmVydGFibGVMaXN0KG1hZ2ljLkZha2VTdHJpY3QsIGxpc3QpOgogICAgX19tb2R1bGVfXyA9ICJyZW5weS5weXRob24iCgogICAgZGVmIF9fbmV3X18oY2xzKToKICAgICAgICByZXR1cm4gbGlzdC5fX25ld19fKGNscykKCgpAU1BFQ0lBTF9DTEFTU0VTLmFwcGVuZApjbGFzcyBSZXZlcnRhYmxlRGljdChtYWdpYy5GYWtlU3RyaWN0LCBkaWN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkucHl0aG9uIgoKICAgIGRlZiBfX25ld19fKGNscyk6CiAgICAgICAgcmV0dXJuIGRpY3QuX19uZXdfXyhjbHMpCgoKQFNQRUNJQUxfQ0xBU1NFUy5hcHBlbmQKY2xhc3MgUmV2ZXJ0YWJsZVNldChtYWdpYy5GYWtlU3RyaWN0LCBzZXQpOgogICAgX19tb2R1bGVfXyA9ICJyZW5weS5weXRob24iCgogICAgZGVmIF9fbmV3X18oY2xzKToKICAgICAgICByZXR1cm4gc2V0Ll9fbmV3X18oY2xzKQoKICAgIGRlZiBfX3NldHN0YXRlX18oc2VsZiwgc3RhdGUpOgogICAgICAgIGlmIGlzaW5zdGFuY2Uoc3RhdGUsIHR1cGxlKToKICAgICAgICAgICAgc2VsZi51cGRhdGUoc3RhdGVbMF0ua2V5cygpKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYudXBkYXRlKHN0YXRlKQoKCiMgYXMgb2YgcmVuJ3B5IDguNCwgZGVmYXVsdCBwcm9wZXJ0aWVzIG9mIG1hbnkgY2xhc3NlcyBhcmUgbm90IHN0b3JlZCBpbiB0aGUgcGlja2xlIGFueW1vcmUuCiMgc28gd2UgZGVmaW5lIHByb3RvdHlwZXMgb2YgdGhlc2UgY2xhc3NlcyBoZXJlLCBzbyB3ZSBkb24ndCBlbmQgdXAgd2l0aCBhIHNvdXAgb2YgaGFzYXR0ciBjaGVja3MuCiMgcnVsZXM6IHVubGVzcyBvdGhlcndpc2Ugc3RhdGVkLCBpbnQgcHJvcGVydGllcyBkZWZhdWx0IHRvIDAsIGFueXRoaW5nIGVsc2UgaXMgTm9uZQoKIyBhc3QgY2xhc3NlcwoKQFNQRUNJQUxfQ0xBU1NFUy5hcHBlbmQKY2xhc3MgU2F5KG1hZ2ljLkZha2VTdHJpY3QpOgogICAgX19tb2R1bGVfXyA9ICJyZW5weS5hc3QiCgogICAgd2hvID0gTm9uZQogICAgd2l0aF8gPSBOb25lCiAgICBpbnRlcmFjdCA9IFRydWUKICAgIGF0dHJpYnV0ZXMgPSBOb25lCiAgICBhcmd1bWVudHMgPSBOb25lCiAgICB0ZW1wb3JhcnlfYXR0cmlidXRlcyA9IE5vbmUKICAgIGlkZW50aWZpZXIgPSBOb25lCiAgICBleHBsaWNpdF9pZGVudGlmaWVyID0gTm9uZQoKCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIEluaXQobWFnaWMuRmFrZVN0cmljdCk6CiAgICBfX21vZHVsZV9fID0gInJlbnB5LmFzdCIKCiAgICBwcmlvcml0eSA9IDAKCgpAU1BFQ0lBTF9DTEFTU0VTLmFwcGVuZApjbGFzcyBMYWJlbChtYWdpYy5GYWtlU3RyaWN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkuYXN0IgoKICAgIHRyYW5zbGF0aW9uX3JlbGV2YW50ID0gVHJ1ZQogICAgcGFyYW1ldGVycyA9IE5vbmUKICAgIGhpZGUgPSBGYWxzZQoKICAgICMgc2hlbmFuaWdhbnMgaGF2ZSBiZWdvdHRlbiBzaGVuYW5pZ2FucwogICAgQHByb3BlcnR5CiAgICBkZWYgbmFtZShzZWxmKToKICAgICAgICBpZiAibmFtZSIgaW4gc2VsZi5fX2RpY3RfXzoKICAgICAgICAgICAgcmV0dXJuIHNlbGYuX19kaWN0X19bIm5hbWUiXQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHJldHVybiBzZWxmLl9uYW1lCgoKQFNQRUNJQUxfQ0xBU1NFUy5hcHBlbmQKY2xhc3MgUHl0aG9uKG1hZ2ljLkZha2VTdHJpY3QpOgogICAgX19tb2R1bGVfXyA9ICJyZW5weS5hc3QiCgogICAgc3RvcmUgPSAic3RvcmUiCiAgICBoaWRlID0gRmFsc2UKCgpAU1BFQ0lBTF9DTEFTU0VTLmFwcGVuZApjbGFzcyBFYXJseVB5dGhvbihtYWdpYy5GYWtlU3RyaWN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkuYXN0IgoKICAgIHN0b3JlID0gInN0b3JlIgogICAgaGlkZSA9IEZhbHNlCgoKQFNQRUNJQUxfQ0xBU1NFUy5hcHBlbmQKY2xhc3MgSW1hZ2UobWFnaWMuRmFrZVN0cmljdCk6CiAgICBfX21vZHVsZV9fID0gInJlbnB5LmFzdCIKCiAgICBjb2RlID0gTm9uZQogICAgYXRsID0gTm9uZQoKCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIFRyYW5zZm9ybShtYWdpYy5GYWtlU3RyaWN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkuYXN0IgoKICAgIHBhcmFtZXRlcnMgPSBOb25lCiAgICBzdG9yZSA9ICJzdG9yZSIKCgpAU1BFQ0lBTF9DTEFTU0VTLmFwcGVuZApjbGFzcyBTaG93KG1hZ2ljLkZha2VTdHJpY3QpOgogICAgX19tb2R1bGVfXyA9ICJyZW5weS5hc3QiCgogICAgYXRsID0gTm9uZQogICAgd2FycCA9IFRydWUKCgpAU1BFQ0lBTF9DTEFTU0VTLmFwcGVuZApjbGFzcyBTaG93TGF5ZXIobWFnaWMuRmFrZVN0cmljdCk6CiAgICBfX21vZHVsZV9fID0gInJlbnB5LmFzdCIKCiAgICBhdGwgPSBOb25lCiAgICB3YXJwID0gVHJ1ZQogICAgbGF5ZXIgPSAibWFzdGVyIgoKCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIENhbWVyYShtYWdpYy5GYWtlU3RyaWN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkuYXN0IgoKICAgIGF0bCA9IE5vbmUKICAgIHdhcnAgPSBUcnVlCiAgICBsYXllciA9ICJtYXN0ZXIiCgoKQFNQRUNJQUxfQ0xBU1NFUy5hcHBlbmQKY2xhc3MgU2NlbmUobWFnaWMuRmFrZVN0cmljdCk6CiAgICBfX21vZHVsZV9fID0gInJlbnB5LmFzdCIKCiAgICBpbXNwZWMgPSBOb25lCiAgICBhdGwgPSBOb25lCiAgICB3YXJwID0gVHJ1ZQogICAgbGF5ZXIgPSAibWFzdGVyIgoKCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIEhpZGUobWFnaWMuRmFrZVN0cmljdCk6CiAgICBfX21vZHVsZV9fID0gInJlbnB5LmFzdCIKCiAgICB3YXJwID0gVHJ1ZQoKCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIFdpdGgobWFnaWMuRmFrZVN0cmljdCk6CiAgICBfX21vZHVsZV9fID0gInJlbnB5LmFzdCIKCiAgICBwYWlyZWQgPSBOb25lCgoKQFNQRUNJQUxfQ0xBU1NFUy5hcHBlbmQKY2xhc3MgQ2FsbChtYWdpYy5GYWtlU3RyaWN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkuYXN0IgoKICAgIGFyZ3VtZW50cyA9IE5vbmUKICAgIGV4cHJlc3Npb24gPSBGYWxzZQogICAgZ2xvYmFsX2xhYmVsID0gIiIKCgpAU1BFQ0lBTF9DTEFTU0VTLmFwcGVuZApjbGFzcyBSZXR1cm4obWFnaWMuRmFrZVN0cmljdCk6CiAgICBfX21vZHVsZV9fID0gInJlbnB5LmFzdCIKCiAgICBleHByZXNzaW9uID0gTm9uZQoKCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIE1lbnUobWFnaWMuRmFrZVN0cmljdCk6CiAgICBfX21vZHVsZV9fID0gInJlbnB5LmFzdCIKCiAgICB0cmFuc2xhdGlvbl9yZWxldmFudCA9IFRydWUKICAgIHNldCA9IE5vbmUKICAgIHdpdGhfID0gTm9uZQogICAgaGFzX2NhcHRpb24gPSBGYWxzZQogICAgYXJndW1lbnRzID0gTm9uZQogICAgaXRlbV9hcmd1bWVudHMgPSBOb25lCiAgICByb2xsYmFjayA9ICJmb3JjZSIKCgpAU1BFQ0lBTF9DTEFTU0VTLmFwcGVuZApjbGFzcyBKdW1wKG1hZ2ljLkZha2VTdHJpY3QpOgogICAgX19tb2R1bGVfXyA9ICJyZW5weS5hc3QiCgogICAgZXhwcmVzc2lvbiA9IEZhbHNlCiAgICBnbG9iYWxfbGFiZWwgPSAiIgoKCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIFVzZXJTdGF0ZW1lbnQobWFnaWMuRmFrZVN0cmljdCk6CiAgICBfX21vZHVsZV9fID0gInJlbnB5LmFzdCIKCiAgICBibG9jayA9IFtdCiAgICB0cmFuc2xhdGFibGUgPSBGYWxzZQogICAgY29kZV9ibG9jayA9IE5vbmUKICAgIHRyYW5zbGF0aW9uX3JlbGV2YW50ID0gRmFsc2UKICAgIHJvbGxiYWNrID0gIm5vcm1hbCIKICAgIHN1YnBhcnNlcyA9IFtdCiAgICBpbml0X3ByaW9yaXR5ID0gMAogICAgYXRsID0gTm9uZQoKCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIERlZmluZShtYWdpYy5GYWtlU3RyaWN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkuYXN0IgoKICAgIHN0b3JlID0gInN0b3JlIgogICAgb3BlcmF0b3IgPSAiPSIKICAgIGluZGV4ID0gTm9uZQoKCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIERlZmF1bHQobWFnaWMuRmFrZVN0cmljdCk6CiAgICBfX21vZHVsZV9fID0gInJlbnB5LmFzdCIKCiAgICBzdG9yZSA9ICJzdG9yZSIKCgpAU1BFQ0lBTF9DTEFTU0VTLmFwcGVuZApjbGFzcyBTdHlsZShtYWdpYy5GYWtlU3RyaWN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkuYXN0IgoKICAgIHBhcmVudCA9IE5vbmUKICAgIGNsZWFyID0gRmFsc2UKICAgIHRha2UgPSBOb25lCiAgICB2YXJpYW50ID0gTm9uZQoKCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIFRyYW5zbGF0ZShtYWdpYy5GYWtlU3RyaWN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkuYXN0IgoKICAgIHJvbGxiYWNrID0gIm5ldmVyIgogICAgdHJhbnNsYXRpb25fcmVsZXZhbnQgPSBUcnVlCiAgICBhbHRlcm5hdGUgPSBOb25lCiAgICBsYW5ndWFnZSA9IE5vbmUKICAgIGFmdGVyID0gTm9uZQoKCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIFRyYW5zbGF0ZVNheShtYWdpYy5GYWtlU3RyaWN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkuYXN0IgoKICAgIHRyYW5zbGF0YWJsZSA9IFRydWUKICAgIHRyYW5zbGF0aW9uX3JlbGV2YW50ID0gVHJ1ZQogICAgYWx0ZXJuYXRlID0gTm9u"
        <nul set /p="ZQogICAgbGFuZ3VhZ2UgPSBOb25lCgogICAgIyBpbmhlcml0ZWQgZnJvbSBTYXkKAAAAAACAAIAgICAgd2hvID0gTm9uZQogICAgd2l0aF8gPSBOb25lCiAgICBpbnRlcmFjdCA9IFRydWUKICAgIGF0dHJpYnV0ZXMgPSBOb25lCiAgICBhcmd1bWVudHMgPSBOb25lCiAgICB0ZW1wb3JhcnlfYXR0cmlidXRlcyA9IE5vbmUKICAgIGlkZW50aWZpZXIgPSBOb25lCiAgICBleHBsaWNpdF9pZGVudGlmaWVyID0gTm9uZQoKCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIEVuZFRyYW5zbGF0ZShtYWdpYy5GYWtlU3RyaWN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkuYXN0IgoKICAgIHJvbGxiYWNrID0gIm5ldmVyIgoKCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIFRyYW5zbGF0ZVN0cmluZyhtYWdpYy5GYWtlU3RyaWN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkuYXN0IgoKICAgIHRyYW5zbGF0aW9uX3JlbGV2YW50ID0gVHJ1ZQogICAgbGFuZ3VhZ2UgPSBOb25lCgoKCkBTUEVDSUFMX0NMQVNTRVMuYXBwZW5kCmNsYXNzIFRyYW5zbGF0ZVB5dGhvbihtYWdpYy5GYWtlU3RyaWN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkuYXN0IgoKICAgIHRyYW5zbGF0aW9uX3JlbGV2YW50ID0gVHJ1ZQoKCgpAU1BFQ0lBTF9DTEFTU0VTLmFwcGVuZApjbGFzcyBUcmFuc2xhdGVCbG9jayhtYWdpYy5GYWtlU3RyaWN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkuYXN0IgoKICAgIHRyYW5zbGF0aW9uX3JlbGV2YW50ID0gVHJ1ZQogICAgbGFuZ3VhZ2UgPSBOb25lCgoKQFNQRUNJQUxfQ0xBU1NFUy5hcHBlbmQKY2xhc3MgVHJhbnNsYXRlRWFybHlCbG9jayhtYWdpYy5GYWtlU3RyaWN0KToKICAgIF9fbW9kdWxlX18gPSAicmVucHkuYXN0IgoKICAgIHRyYW5zbGF0aW9uX3JlbGV2YW50ID0gVHJ1ZQogICAgbGFuZ3VhZ2UgPSBOb25lCgoKIyBlbmQgb2YgdGhlIGRlY2xhcmF0aXZlIGRhdGEgc2VjdGlvbgoKQ0xBU1NfRkFDVE9SWSA9IG1hZ2ljLkZha2VDbGFzc0ZhY3RvcnkoU1BFQ0lBTF9DTEFTU0VTLCBtYWdpYy5GYWtlU3RyaWN0KQoKCmRlZiBwaWNrbGVfc2FmZV9sb2FkcyhidWZmZXI6IGJ5dGVzKToKICAgIHJldHVybiBtYWdpYy5zYWZlX2xvYWRzKAogICAgICAgIGJ1ZmZlciwgQ0xBU1NfRkFDVE9SWSwgeyJjb2xsZWN0aW9ucyJ9LCBlbmNvZGluZz0iQVNDSUkiLCBlcnJvcnM9InN0cmljdCIpCgoKZGVmIHBpY2tsZV9zYWZlX2R1bXBzKGJ1ZmZlcjogYnl0ZXMpOgogICAgcmV0dXJuIG1hZ2ljLnNhZmVfZHVtcHMoYnVmZmVyKQoKCiMgaWYgdHlwZSBoaW50czogd2hpY2ggb25lIHdvdWxkIGJlIG91dHB1dCBmaWxlPyBieXRlc0lPIG9yIGJ5dGVzPwpkZWYgcGlja2xlX3NhZmVfZHVtcChidWZmZXI6IGJ5dGVzLCBvdXRmaWxlKToKICAgIHJldHVybiBtYWdpYy5zYWZlX2R1bXAoYnVmZmVyLCBvdXRmaWxlKQoKCmRlZiBwaWNrbGVfbG9hZHMoYnVmZmVyOiBieXRlcyk6CiAgICByZXR1cm4gbWFnaWMubG9hZHMoYnVmZmVyLCBDTEFTU19GQUNUT1JZKQoKCmRlZiBwaWNrbGVfZGV0ZWN0X3B5dGhvbjIoYnVmZmVyOiBieXRlcyk6CiAgICAjIFdoZW4gb2JqZWN0cyBnZXQgcGlja2xlZCBpbiBwcm90b2NvbCAyLCBweXRob24gMiB3aWxsCiAgICAjIG5vcm1hbGx5IGVtaXQgQklOU1RSSU5HL1NIT1JUX0JJTlNUUklORyBvcGNvZGVzIGZvciBhbnkgYXR0cmlidXRlCiAgICAjIG5hbWVzIC8gYmluYXJ5IHN0cmluZ3MuCiAgICAjIHByb3RvY29sIDIgaW4gcHl0aG9uIDMgaG93ZXZlciwgd2lsbCBuZXZlciB1c2UgQklOU1RSSU5HL1NIT1JUX0JJTlNUUklORwogICAgIyBzbyBwcmVzZW5jZSBvZiB0aGVzZSBvcGNvZGVzIGlzIGEgdGVsbCB0aGF0IHRoaXMgZmlsZSB3YXMgbm90IGZyb20gcmVucHkgOAogICAgIyBldmVuIHdoZW4gcmVjb3JkaW5nIGEgYnl0ZXN0cmluZyBpbiBweXRob24gMywgaXQgd2lsbCBub3QgdXNlIEJJTlNUUklORy9TSE9SVF9CSU5TVFJJTkcKICAgICMgaW5zdGVhZCBjaG9vc2luZyB0byBlbmNvZGUgaXQgaW50byBhIEJJTlVOSUNPREUgb2JqZWN0CiAgICAjCiAgICAjIGNhdmVhdDoKICAgICMgaWYgYSBmaWxlIHVzZXMgYGZyb20gX19mdXR1cmVfXyBpbXBvcnQgdW5pY29kZV9saXRlcmFsc2AKICAgICMgY29tYmluZWQgd2l0aCBfX3Nsb3RzX18gdGhhdCBhcmUgZW50ZXJlZCBhcyBwbGFpbiAic3RyaW5ncyIKICAgICMgdGhlbiBhdHRyaWJ1dGVzIHdpbGwgdXNlIEJJTlVOSUNPREUgaW5zdGVhZCAobGlrZSBweTMpCiAgICAjIE1vc3QgcmVuJ3B5IEFTVCBjbGFzc2VzIGRvIHVzZSBfX3Nsb3RzX18gc28gdGhhdCdzIGEgYml0IGFubm95aW5nCgogICAgZm9yIG9wY29kZSwgYXJnLCBwb3MgaW4gcGlja2xldG9vbHMuZ2Vub3BzKGJ1ZmZlcik6CiAgICAgICAgaWYgb3Bjb2RlLmNvZGUgPT0gIlx4ODAiOgogICAgICAgICAgICAjIGZyb20gd2hhdCBJIGtub3cgcmVuJ3B5IGZvciBub3cgYWx3YXlzIHVzZXMgcHJvdG9jb2wgMiwKICAgICAgICAgICAgIyBidXQgaXQgbWlnaHQndmUgYmVlbiBkaWZmZXJlbnQgaW4gdGhlIHBhc3QsIGFuZCBjaGFuZ2UgaW4gdGhlIGZ1dHVyZQogICAgICAgICAgICBpZiBhcmcgPCAyOgogICAgICAgICAgICAgICAgcmV0dXJuIFRydWUKCiAgICAgICAgICAgIGVsaWYgYXJnID4gMjoKICAgICAgICAgICAgICAgIHJldHVybiBGYWxzZQoKICAgICAgICBpZiBvcGNvZGUuY29kZSBpbiAiVFUiOgogICAgICAgICAgICByZXR1cm4gVHJ1ZQoKICAgIHJldHVybiBGYWxzZQojIENvcHlyaWdodCAoYykgMjAxNC0yMDI0IENlbnNvcmVkVXNlcm5hbWUsIEphY2ttY2Jhcm4KIwojIFBlcm1pc3Npb24gaXMgaGVyZWJ5IGdyYW50ZWQsIGZyZWUgb2YgY2hhcmdlLCB0byBhbnkgcGVyc29uIG9idGFpbmluZyBhIGNvcHkKIyBvZiB0aGlzIHNvZnR3YXJlIGFuZCBhc3NvY2lhdGVkIGRvY3VtZW50YXRpb24gZmlsZXMgKHRoZSAiU29mdHdhcmUiKSwgdG8gZGVhbAojIGluIHRoZSBTb2Z0d2FyZSB3aXRob3V0IHJlc3RyaWN0aW9uLCBpbmNsdWRpbmcgd2l0aG91dCBsaW1pdGF0aW9uIHRoZSByaWdodHMKIyB0byB1c2UsIGNvcHksIG1vZGlmeSwgbWVyZ2UsIHB1Ymxpc2gsIGRpc3RyaWJ1dGUsIHN1YmxpY2Vuc2UsIGFuZC9vciBzZWxsCiMgY29waWVzIG9mIHRoZSBTb2Z0d2FyZSwgYW5kIHRvIHBlcm1pdCBwZXJzb25zIHRvIHdob20gdGhlIFNvZnR3YXJlIGlzCiMgZnVybmlzaGVkIHRvIGRvIHNvLCBzdWJqZWN0IHRvIHRoZSBmb2xsb3dpbmcgY29uZGl0aW9uczoKIwojIFRoZSBhYm92ZSBjb3B5cmlnaHQgbm90aWNlIGFuZCB0aGlzIHBlcm1pc3Npb24gbm90aWNlIHNoYWxsIGJlIGluY2x1ZGVkIGluCiMgYWxsIGNvcGllcyBvciBzdWJzdGFudGlhbCBwb3J0aW9ucyBvZiB0aGUgU29mdHdhcmUuCiMKIyBUSEUgU09GVFdBUkUgSVMgUFJPVklERUQgIkFTIElTIiwgV0lUSE9VVCBXQVJSQU5UWSBPRiBBTlkgS0lORCwgRVhQUkVTUyBPUgojIElNUExJRUQsIElOQ0xVRElORyBCVVQgTk9UIExJTUlURUQgVE8gVEhFIFdBUlJBTlRJRVMgT0YgTUVSQ0hBTlRBQklMSVRZLAojIEZJVE5FU1MgRk9SIEEgUEFSVElDVUxBUiBQVVJQT1NFIEFORCBOT05JTkZSSU5HRU1FTlQuIElOIE5PIEVWRU5UIFNIQUxMIFRIRQojIEFVVEhPUlMgT1IgQ09QWVJJR0hUIEhPTERFUlMgQkUgTElBQkxFIEZPUiBBTlkgQ0xBSU0sIERBTUFHRVMgT1IgT1RIRVIKIyBMSUFCSUxJVFksIFdIRVRIRVIgSU4gQU4gQUNUSU9OIE9GIENPTlRSQUNULCBUT1JUIE9SIE9USEVSV0lTRSwgQVJJU0lORyBGUk9NLAojIE9VVCBPRiBPUiBJTiBDT05ORUNUSU9OIFdJVEggVEhFIFNPRlRXQVJFIE9SIFRIRSBVU0UgT1IgT1RIRVIgREVBTElOR1MgSU4gVEhFCiMgU09GVFdBUkUuCgpmcm9tIC51dGlsIGltcG9ydCBEZWNvbXBpbGVyQmFzZSwgRmlyc3QsIHJlY29uc3RydWN0X3BhcmFtaW5mbywgXAogICAgICAgICAgICAgICAgICByZWNvbnN0cnVjdF9hcmdpbmZvLCBzcGxpdF9sb2dpY2FsX2xpbmVzLCBEaXNwYXRjaGVyCgpmcm9tIC4gaW1wb3J0IGF0bGRlY29tcGlsZXIKCmZyb20gcmVucHkgaW1wb3J0IHVpLCBzbDIKIyBQeUV4cHIgd2FzIG1vdmVkIGluIHY4LjQgdG8gYXN0c3VwcG9ydCBhbmQgYm90aCBhcHBlYXIgbm93IHNvIHdlIG5lZWQgYSBhbGlhcwpmcm9tIHJlbnB5LmFzdHN1cHBvcnQgaW1wb3J0IFB5RXhwciAgIyB2OC40Kwpmcm9tIHJlbnB5LmFzdCBpbXBvcnQgUHlFeHByIGFzIFB5RXhwcl9vbGQgICMgYmVmb3JlIHY4LjQKZnJvbSByZW5weS50ZXh0IGltcG9ydCB0ZXh0CmZyb20gcmVucHkuc2wyIGltcG9ydCBzbGRpc3BsYXlhYmxlcyBhcyBzbGQKZnJvbSByZW5weS5kaXNwbGF5IGltcG9ydCBsYXlvdXQsIGJlaGF2aW9yLCBpbSwgbW90aW9uLCBkcmFnZHJvcCwgdHJhbnNmb3JtCgojIE1haW4gQVBJCgpkZWYgcHByaW50KG91dF9maWxlLCBhc3QsIG9wdGlvbnMsCiAgICAgICAgICAgaW5kZW50X2xldmVsPTAsIGxpbmVudW1iZXI9MSwgc2tpcF9pbmRlbnRfdW50aWxfd3JpdGU9RmFsc2UpOgogICAgcmV0dXJuIFNMMkRlY29tcGlsZXIob3V0X2ZpbGUsIG9wdGlvbnMpLmR1bXAoCiAgICAgICAgYXN0LCBpbmRlbnRfbGV2ZWwsIGxpbmVudW1iZXIsIHNraXBfaW5kZW50X3VudGlsX3dyaXRlKQoKIyBJbXBsZW1lbnRhdGlvbgoKY2xhc3MgU0wyRGVjb21waWxlcihEZWNvbXBpbGVyQmFzZSk6CiAgICAiIiIKICAgIEFuIG9iamVjdCB3aGljaCBoYW5kbGVzIHRoZSBkZWNvbXBpbGF0aW9uIG9mIHJlbnB5IHNjcmVlbiBsYW5ndWFnZSAyIHNjcmVlbnMgdG8gYSBnaXZlbgogICAgc3RyZWFtCiAgICAiIiIKCiAgICBkZWYgX19pbml0X18oc2VsZiwgb3V0X2ZpbGUsIG9wdGlvbnMpOgogICAgICAgIHN1cGVyKFNMMkRlY29tcGlsZXIsIHNlbGYpLl9faW5pdF9fKG91dF9maWxlLCBvcHRpb25zKQoKICAgICMgVGhpcyBkaWN0aW9uYXJ5IGlzIGEgbWFwcGluZyBvZiBDbGFzczogdW5ib3VuZF9tZXRob2QsIHdoaWNoIGlzIHVzZWQgdG8gZGV0ZXJtaW5lCiAgICAjIHdoYXQgbWV0aG9kIHRvIGNhbGwgZm9yIHdoaWNoIHNsYXN0IGNsYXNzCiAgICBkaXNwYXRjaCA9IERpc3BhdGNoZXIoKQoKICAgIGRlZiBwcmludF9ub2RlKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2xpbmUoYXN0LmxvY2F0aW9uWzFdKQogICAgICAgIHNlbGYuZGlzcGF0Y2guZ2V0KHR5cGUoYXN0KSwgdHlwZShzZWxmKS5wcmludF91bmtub3duKShzZWxmLCBhc3QpCgogICAgQGRpc3BhdGNoKHNsMi5zbGFzdC5TTFNjcmVlbikKICAgIGRlZiBwcmludF9zY3JlZW4oc2VsZiwgYXN0KToKCiAgICAgICAgIyBQcmludCB0aGUgc2NyZWVuIHN0YXRlbWVudCBhbmQgY3JlYXRlIHRoZSBibG9jawogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKGYnc2NyZWVuIHthc3QubmFtZX0nKQogICAgICAgICMgSWYgd2UgaGF2ZSBwYXJhbWV0ZXJzLCBwcmludCB0aGVtLgogICAgICAgIGlmIGFzdC5wYXJhbWV0ZXJzOgogICAgICAgICAgICBzZWxmLndyaXRlKHJlY29uc3RydWN0X3BhcmFtaW5mbyhhc3QucGFyYW1ldGVycykpCgogICAgICAgICMgcHJpbnQgY29udGVudHMKICAgICAgICBmaXJzdF9saW5lLCBvdGhlcl9saW5lcyA9IHNlbGYuc29ydF9rZXl3b3Jkc19hbmRfY2hpbGRyZW4oYXN0KQoKICAgICAgICAjIGFwcGFyZW50bHksIHNjcmVlbiBjb250ZW50cyBhcmUgb3B0aW9uYWwuCiAgICAgICAg"
        <nul set /p="c2VsZi5wcmludF9rZXl3b3JkX29yX2NoaWxkKGZpcnN0X2xpbmUsIGZpcnN0X2xpbmU9VHJ1ZSwgaGFzX2Jsb2NrPWJvb2wob3RoZXJfbGluZXMpKQogICAgICAgIGlmIG90aGVyX2xpbmVzOgogICAgICAgICAgICB3aXRoIHNlbGYuaW5jcmVhc2VfaW5kZW50KCk6CiAgICAgICAgICAgICAgICBmb3IgbGluZSBpbiBvdGhlcl9saW5lczoKICAgICAgICAgICAgICAgICAgICBzZWxmLnByaW50X2tleXdvcmRfb3JfY2hpbGQobGluZSkKCiAgICBAZGlzcGF0Y2goc2wyLnNsYXN0LlNMSWYpCiAgICBkZWYgcHJpbnRfaWYoc2VsZiwgYXN0KToKICAgICAgICAjIGlmIGFuZCBzaG93aWYgc2hhcmUgYSBsb3Qgb2YgdGhlIHNhbWUgaW5mcmFzdHJ1Y3R1cmUKICAgICAgICBzZWxmLl9wcmludF9pZihhc3QsICJpZiIpCgogICAgQGRpc3BhdGNoKHNsMi5zbGFzdC5TTFNob3dJZikKICAgIGRlZiBwcmludF9zaG93aWYoc2VsZiwgYXN0KToKICAgICAgICAjIHNvIGZvciBpZiBhbmQgc2hvd2lmIHdlIGp1c3QgY2FsbCBhbiB1bmRlcmx5aW5nIGZ1bmN0aW9uIHdpdGggYW4gZXh0cmEgYXJndW1lbnQKICAgICAgICBzZWxmLl9wcmludF9pZihhc3QsICJzaG93aWYiKQoKICAgIGRlZiBfcHJpbnRfaWYoc2VsZiwgYXN0LCBrZXl3b3JkKToKICAgICAgICAjIHRoZSBmaXJzdCBjb25kaXRpb24gaXMgbmFtZWQgaWYgb3Igc2hvd2lmLCB0aGUgcmVzdCBlbGlmCiAgICAgICAga2V5d29yZCA9IEZpcnN0KGtleXdvcmQsICJlbGlmIikKICAgICAgICBmb3IgY29uZGl0aW9uLCBibG9jayBpbiBhc3QuZW50cmllczoKICAgICAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2xpbmUoYmxvY2subG9jYXRpb25bMV0pCiAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgIyBpZiBjb25kaXRpb24gaXMgTm9uZSwgdGhpcyBpcyB0aGUgZWxzZSBjbGF1c2UKICAgICAgICAgICAgaWYgY29uZGl0aW9uIGlzIE5vbmU6CiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCJlbHNlIikKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoZid7a2V5d29yZCgpfSB7Y29uZGl0aW9ufScpCgogICAgICAgICAgICAjIEV2ZXJ5IGNvbmRpdGlvbiBoYXMgYSBibG9jayBvZiB0eXBlIHNsYXN0LlNMQmxvY2sKICAgICAgICAgICAgc2VsZi5wcmludF9ibG9jayhibG9jaywgaW1tZWRpYXRlX2Jsb2NrPVRydWUpCgogICAgZGVmIHByaW50X2Jsb2NrKHNlbGYsIGFzdCwgaW1tZWRpYXRlX2Jsb2NrPUZhbHNlKToKICAgICAgICAjIHJlcHJlc2VudHMgYW4gU0xCbG9jayBub2RlLCB3aGljaCBpcyBhIGNvbnRhaW5lciBvZiBrZXl3b3JkIGFyZ3VtZW50cyBhbmQgY2hpbGRyZW4KICAgICAgICAjCiAgICAgICAgIyBibG9jayBpcyBhIGNoaWxkIG9mIHNob3dpZiwgaWYsIHVzZSwgdXNlci1kZWZpbmVkIGRpc3BsYXlhYmxlcy4KICAgICAgICAjIGZvciBzaG93aWYsIGlmIGFuZCB1c2UsIG5vIGtleXdvcmQgcHJvcGVydGllcyBvbiB0aGUgc2FtZSBsaW5lIGFyZSBhbGxvd2VkCiAgICAgICAgIyBmb3IgY3VzdG9tIGRpc3BsYXlhYmxlcywgdGhleSBhcmUgYWxsb3dlZC4KICAgICAgICAjCiAgICAgICAgIyBpbW1lZGlhdGVfYmxvY2s6IGJvb2xlYW4sIGluZGljYXRlcyB0aGF0IG5vIGtleXdvcmQgcHJvcGVydGllcyBhcmUgYmVmb3JlIHRoZSA6LCBhbmQKICAgICAgICAjIHRoYXQgYSBibG9jayBpcyByZXF1aXJlZAogICAgICAgIGZpcnN0X2xpbmUsIG90aGVyX2xpbmVzID0gc2VsZi5zb3J0X2tleXdvcmRzX2FuZF9jaGlsZHJlbigKICAgICAgICAgICAgYXN0LCBpbW1lZGlhdGVfYmxvY2s9aW1tZWRpYXRlX2Jsb2NrKQoKICAgICAgICBoYXNfYmxvY2sgPSBpbW1lZGlhdGVfYmxvY2sgb3IgYm9vbChvdGhlcl9saW5lcykKCiAgICAgICAgc2VsZi5wcmludF9rZXl3b3JkX29yX2NoaWxkKGZpcnN0X2xpbmUsIGZpcnN0X2xpbmU9VHJ1ZSwgaGFzX2Jsb2NrPWhhc19ibG9jaykKCiAgICAgICAgaWYgb3RoZXJfbGluZXM6CiAgICAgICAgICAgIHdpdGggc2VsZi5pbmNyZWFzZV9pbmRlbnQoKToKICAgICAgICAgICAgICAgIGZvciBsaW5lIGluIG90aGVyX2xpbmVzOgogICAgICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfa2V5d29yZF9vcl9jaGlsZChsaW5lKQoKICAgICAgICAgICAgIyBzcGVjaWFsIGNhc2UsIGEgYmxvY2sgaXMgZm9yY2VkLCB3aGlsZSB0aGVyZSBpcyBubyBjb250ZW50CiAgICAgICAgZWxpZiBpbW1lZGlhdGVfYmxvY2s6CiAgICAgICAgICAgIHdpdGggc2VsZi5pbmNyZWFzZV9pbmRlbnQoKToKICAgICAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoInBhc3MiKQoKICAgIEBkaXNwYXRjaChzbDIuc2xhc3QuU0xGb3IpCiAgICBkZWYgcHJpbnRfZm9yKHNlbGYsIGFzdCk6CiAgICAgICAgIyBTaW5jZSB0dXBsZSB1bnBpY2tsaW5nIGlzIGhhcmQsIHJlbnB5IGp1c3QgZ2l2ZXMgdXAgYW5kIGluc2VydHMgYQogICAgICAgICMgJCBhLGIsYyA9IF9zbDJfaSBhZnRlciB0aGUgZm9yIHN0YXRlbWVudCBpZiBhbnkgdHVwbGUgdW5wYWNraW5nIHdhcwogICAgICAgICMgYXR0ZW1wdGVkIGluIHRoZSBmb3Igc3RhdGVtZW50LiBEZXRlY3QgdGhpcyBhbmQgaWdub3JlIHRoaXMgc2xhc3QuU0xQeXRob24gZW50cnkKICAgICAgICBpZiBhc3QudmFyaWFibGUgPT0gIl9zbDJfaSI6CiAgICAgICAgICAgIHZhcmlhYmxlID0gYXN0LmNoaWxkcmVuWzBdLmNvZGUuc291cmNlWzotOV0KICAgICAgICAgICAgY2hpbGRyZW4gPSBhc3QuY2hpbGRyZW5bMTpdCiAgICAgICAgZWxzZToKICAgICAgICAgICAgdmFyaWFibGUgPSBhc3QudmFyaWFibGUuc3RyaXAoKSArICIgIgogICAgICAgICAgICBjaGlsZHJlbiA9IGFzdC5jaGlsZHJlbgoKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgaWYgaGFzYXR0cihhc3QsICJpbmRleF9leHByZXNzaW9uIikgYW5kIGFzdC5pbmRleF9leHByZXNzaW9uIGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKGYnZm9yIHt2YXJpYWJsZX1pbmRleCB7YXN0LmluZGV4X2V4cHJlc3Npb259IGluIHthc3QuZXhwcmVzc2lvbn06JykKCiAgICAgICAgZWxzZToKICAgICAgICAgICAgc2VsZi53cml0ZShmJ2ZvciB7dmFyaWFibGV9aW4ge2FzdC5leHByZXNzaW9ufTonKQoKICAgICAgICAjIGZvciBkb2Vzbid0IGNvbnRhaW4gYSBibG9jaywgYnV0IGp1c3QgYSBsaXN0IG9mIGNoaWxkIG5vZGVzCiAgICAgICAgc2VsZi5wcmludF9ub2RlcyhjaGlsZHJlbiwgMSkKCiAgICBAZGlzcGF0Y2goc2wyLnNsYXN0LlNMQ29udGludWUpCiAgICBkZWYgcHJpbnRfY29udGludWUoc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZSgiY29udGludWUiKQoKICAgIEBkaXNwYXRjaChzbDIuc2xhc3QuU0xCcmVhaykKICAgIGRlZiBwcmludF9icmVhayhzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCJicmVhayIpCgogICAgQGRpc3BhdGNoKHNsMi5zbGFzdC5TTFB5dGhvbikKICAgIGRlZiBwcmludF9weXRob24oc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCgogICAgICAgICMgRXh0cmFjdCB0aGUgc291cmNlIGNvZGUgZnJvbSB0aGUgc2xhc3QuU0xQeXRob24gb2JqZWN0LiBJZiBpdCBzdGFydHMgd2l0aCBhCiAgICAgICAgIyBuZXdsaW5lLCBwcmludCBpdCBhcyBhIHB5dGhvbiBibG9jaywgZWxzZSwgcHJpbnQgaXQgYXMgYSAkIHN0YXRlbWVudAogICAgICAgIGNvZGUgPSBhc3QuY29kZS5zb3VyY2UKICAgICAgICBpZiBjb2RlLnN0YXJ0c3dpdGgoIlxuIik6CiAgICAgICAgICAgIGNvZGUgPSBjb2RlWzE6XQogICAgICAgICAgICBzZWxmLndyaXRlKCJweXRob246IikKICAgICAgICAgICAgd2l0aCBzZWxmLmluY3JlYXNlX2luZGVudCgpOgogICAgICAgICAgICAgICAgc2VsZi53cml0ZV9saW5lcyhzcGxpdF9sb2dpY2FsX2xpbmVzKGNvZGUpKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYud3JpdGUoZickIHtjb2RlfScpCgogICAgQGRpc3BhdGNoKHNsMi5zbGFzdC5TTFBhc3MpCiAgICBkZWYgcHJpbnRfcGFzcyhzZWxmLCBhc3QpOgogICAgICAgICMgQSBwYXNzIHN0YXRlbWVudAogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCJwYXNzIikKCiAgICBAZGlzcGF0Y2goc2wyLnNsYXN0LlNMVXNlKQogICAgZGVmIHByaW50X3VzZShzZWxmLCBhc3QpOgogICAgICAgICMgQSB1c2Ugc3RhdGVtZW50IHJlcXVpcmVzIHJlY29uc3RydWN0aW5nIHRoZSBhcmd1bWVudHMgaXQgd2FudHMgdG8gcGFzcwogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKCJ1c2UgIikKICAgICAgICBhcmdzID0gcmVjb25zdHJ1Y3RfYXJnaW5mbyhhc3QuYXJncykKCiAgICAgICAgaWYgaXNpbnN0YW5jZShhc3QudGFyZ2V0LCAoUHlFeHByLCBQeUV4cHJfb2xkKSk6CiAgICAgICAgICAgIHNlbGYud3JpdGUoZidleHByZXNzaW9uIHthc3QudGFyZ2V0fScpCiAgICAgICAgICAgIGlmIGFyZ3M6CiAgICAgICAgICAgICAgICBzZWxmLndyaXRlKCIgcGFzcyAiKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYud3JpdGUoZid7YXN0LnRhcmdldH0nKQoKICAgICAgICBzZWxmLndyaXRlKGYne2FyZ3N9JykKICAgICAgICBpZiBoYXNhdHRyKGFzdCwgJ2lkJykgYW5kIGFzdC5pZCBpcyBub3QgTm9uZToKICAgICAgICAgICAgc2VsZi53cml0ZShmJyBpZCB7YXN0LmlkfScpCgogICAgICAgIGlmIGhhc2F0dHIoYXN0LCAiYmxvY2siKSBhbmQgYXN0LmJsb2NrOgogICAgICAgICAgICBzZWxmLnByaW50X2Jsb2NrKGFzdC5ibG9jaykKCiAgICBAZGlzcGF0Y2goc2wyLnNsYXN0LlNMVHJhbnNjbHVkZSkKICAgIGRlZiBwcmludF90cmFuc2NsdWRlKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoInRyYW5zY2x1ZGUiKQoKICAgIEBkaXNwYXRjaChzbDIuc2xhc3QuU0xEZWZhdWx0KQogICAgZGVmIHByaW50X2RlZmF1bHQoc2VsZiwgYXN0KToKICAgICAgICAjIEEgZGVmYXVsdCBzdGF0ZW1lbnQKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZShmJ2RlZmF1bHQge2FzdC52YXJpYWJsZX0gPSB7YXN0LmV4cHJlc3Npb259JykKCiAgICBAZGlzcGF0Y2goc2wyLnNsYXN0LlNMRGlzcGxheWFibGUpCiAgICBkZWYgcHJpbnRfZGlzcGxheWFibGUoc2VsZiwgYXN0LCBoYXNfYmxvY2s9RmFsc2UpOgogICAgICAgICMgc2xhc3QuU0xEaXNwbGF5YWJsZSByZXByZXNlbnRzIGEgdmFyaWV0eSBvZiBzdGF0ZW1lbnRzLiBXZSBjYW4gZmlndXJlIG91dAogICAgICAgICMgd2hhdCBzdGF0ZW1lbnQgaXQgcmVwcmVzZW50cyBieSBhbmFseXppbmcgdGhlIGNhbGxlZCBkaXNwbGF5YWJsZSBhbmQgc3R5bGUKICAgICAgICAjIGF0dHJpYnV0ZXMuCiAgICAgICAga2V5ID0gKGFzdC5kaXNwbGF5YWJsZSwgYXN0LnN0eWxlKQogICAgICAgIG5hbWVBbmRDaGlsZHJlbiA9IHNlbGYuZGlzcGxheWFibGVfbmFtZXMuZ2V0KGtleSkKCiAgICAgICAgaWYgbmFtZUFuZENoaWxkcmVuIGlzIE5vbmUgYW5kIHNlbGYub3B0aW9ucy5zbF9jdXN0b21fbmFtZXM6CiAgICAgICAgICAgICMgY2hlY2sgaWYgd2UgaGF2ZSBhIG5hbWUgcmVnaXN0ZXJlZCBmb3IgdGhpcyBkaXNwbGF5YWJsZQogICAgICAg"
        <nul set /p="ICAgICBuYW1lQW5kQ2hpbGRyZW4gPSBzZWxmLm9wdGlvbnMuc2xfY3VzdG9tX25hbWVzLmdldChhc3QuZGlzcGxheWFibGUuX19uYW1lX18pCiAgICAgICAgICAgIHNlbGYucHJpbnRfZGVidWcoCiAgICAgICAgICAgICAgICBmJ1N1YnN0aXR1dGVkICJ7bmFtZUFuZENoaWxkcmVuWzBdfSIgYXMgdGhlIG5hbWUgZm9yIGRpc3BsYXlhYmxlIHthc3QuZGlzcGxheWFibGV9JykKCiAgICAgICAgaWYgbmFtZUFuZENoaWxkcmVuIGlzIE5vbmU6CiAgICAgICAgICAgICMgVGhpcyBpcyBhICh1c2VyLWRlZmluZWQpIGRpc3BsYXlhYmxlIHdlIGRvbid0IGtub3cgYWJvdXQuCiAgICAgICAgICAgICMgZmFsbGJhY2s6IGFzc3VtZSB0aGUgbmFtZSBvZiB0aGUgZGlzcGxheWFibGUgbWF0Y2hlcyB0aGUgZ2l2ZW4gc3R5bGUKICAgICAgICAgICAgIyB0aGlzIGlzIHJhdGhlciBvZnRlbiB0aGUgY2FzZS4gSG93ZXZlciwgYXMgaXQgbWF5IGJlIHdyb25nIHdlIGhhdmUgdG8KICAgICAgICAgICAgIyBwcmludCBhIGRlYnVnIG1lc3NhZ2UKICAgICAgICAgICAgbmFtZUFuZENoaWxkcmVuID0gKGFzdC5zdHlsZSwgJ21hbnknKQogICAgICAgICAgICBzZWxmLnByaW50X2RlYnVnKAogICAgZicnJ1dhcm5pbmc6IEVuY291bnRlcmVkIGEgdXNlci1kZWZpbmVkIGRpc3BsYXlhYmxlIG9mIHR5cGUgInthc3QuZGlzcGxheWFibGV9Ii4KICAgIFVuZm9ydHVuYXRlbHksIHRoZSBuYW1lIG9mIHVzZXItZGVmaW5lZCBkaXNwbGF5YWJsZXMgaXMgbm90IHJlY29yZGVkIGluIHRoZSBjb21waWxlZCBmaWxlLgogICAgRm9yIG5vdyB0aGUgc3R5bGUgbmFtZSAie2FzdC5zdHlsZX0iIHdpbGwgYmUgc3Vic3RpdHV0ZWQuCiAgICBUbyBjaGVjayBpZiB0aGlzIGlzIGNvcnJlY3QsIGZpbmQgdGhlIGNvcnJlc3BvbmRpbmcgcmVucHkucmVnaXN0ZXJfc2xfZGlzcGxheWFibGUgY2FsbC4nJycpICAjIG5vcWEKCiAgICAgICAgKG5hbWUsIGNoaWxkcmVuKSA9IG5hbWVBbmRDaGlsZHJlbgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKG5hbWUpCiAgICAgICAgaWYgYXN0LnBvc2l0aW9uYWw6CiAgICAgICAgICAgIHNlbGYud3JpdGUoIiAiICsgIiAiLmpvaW4oYXN0LnBvc2l0aW9uYWwpKQoKICAgICAgICBhdGxfdHJhbnNmb3JtID0gZ2V0YXR0cihhc3QsICdhdGxfdHJhbnNmb3JtJywgTm9uZSkKICAgICAgICAjIFRoZSBBU1QgY29udGFpbnMgbm8gaW5kaWNhdGlvbiBvZiB3aGV0aGVyIG9yIG5vdCAiaGFzIiBibG9ja3MKICAgICAgICAjIHdlcmUgdXNlZC4gV2UnbGwgdXNlIG9uZSBhbnkgdGltZSBpdCdzIHBvc3NpYmxlIChleGNlcHQgZm9yCiAgICAgICAgIyBkaXJlY3RseSBuZXN0aW5nIHRoZW0sIG9yIGlmIHRoZXkgd291bGRuJ3QgY29udGFpbiBhbnkgY2hpbGRyZW4pLAogICAgICAgICMgc2luY2UgaXQgcmVzdWx0cyBpbiBjbGVhbmVyIGNvZGUuCgogICAgICAgICMgaWYgd2UncmUgbm90IGFscmVhZHkgaW4gYSBoYXMgYmxvY2ssIGFuZCBoYXZlIGEgc2luZ2xlIGNoaWxkIHRoYXQncyBhIGRpc3BsYXlhYmxlLAogICAgICAgICMgd2hpY2ggaXRzZWxmIGhhcyBjaGlsZHJlbiwgYW5kIHRoZSBsaW5lIG51bWJlciBvZiB0aGlzIGNoaWxkIGlzIGFmdGVyIGFueSBhdGwKICAgICAgICAjIHRyYW5zZm9ybSBvciBrZXl3b3JkIHdlIGNhbiBzYWZlbHkgdXNlIGEgaGFzIHN0YXRlbWVudAogICAgICAgIGlmIChub3QgaGFzX2Jsb2NrCiAgICAgICAgICAgICAgICBhbmQgY2hpbGRyZW4gPT0gMQogICAgICAgICAgICAgICAgYW5kIGxlbihhc3QuY2hpbGRyZW4pID09IDEKICAgICAgICAgICAgICAgIGFuZCBpc2luc3RhbmNlKGFzdC5jaGlsZHJlblswXSwgc2wyLnNsYXN0LlNMRGlzcGxheWFibGUpCiAgICAgICAgICAgICAgICBhbmQgYXN0LmNoaWxkcmVuWzBdLmNoaWxkcmVuCiAgICAgICAgICAgICAgICBhbmQgKG5vdCBhc3Qua2V5d29yZAogICAgICAgICAgICAgICAgICAgICAjIHRoaXMgbGluZSBzaG91ZGxuJ3QgYmUgbmVjZXNzYXJ5LCBidXQgZ3VhcmRzIGFnYWluc3QgYnJva2VuIGtleXdvcmRzCiAgICAgICAgICAgICAgICAgICAgIG9yIChhc3Qua2V5d29yZFstMV1bMV0gaXMgbm90IE5vbmUgYW5kCiAgICAgICAgICAgICAgICAgICAgICAgICBhc3QuY2hpbGRyZW5bMF0ubG9jYXRpb25bMV0gPiBhc3Qua2V5d29yZFstMV1bMV0ubGluZW51bWJlcgogICAgICAgICAgICAgICAgICAgICkpCiAgICAgICAgICAgICAgICBhbmQgKGF0bF90cmFuc2Zvcm0gaXMgTm9uZQogICAgICAgICAgICAgICAgICAgICBvciBhc3QuY2hpbGRyZW5bMF0ubG9jYXRpb25bMV0gPiBhdGxfdHJhbnNmb3JtLmxvY1sxXSkpOgoKICAgICAgICAgICAgZmlyc3RfbGluZSwgb3RoZXJfbGluZXMgPSBzZWxmLnNvcnRfa2V5d29yZHNfYW5kX2NoaWxkcmVuKGFzdCwgaWdub3JlX2NoaWxkcmVuPVRydWUpCiAgICAgICAgICAgIHNlbGYucHJpbnRfa2V5d29yZF9vcl9jaGlsZChmaXJzdF9saW5lLCBmaXJzdF9saW5lPVRydWUsIGhhc19ibG9jaz1UcnVlKQoKICAgICAgICAgICAgd2l0aCBzZWxmLmluY3JlYXNlX2luZGVudCgpOgogICAgICAgICAgICAgICAgZm9yIGxpbmUgaW4gb3RoZXJfbGluZXM6CiAgICAgICAgICAgICAgICAgICAgc2VsZi5wcmludF9rZXl3b3JkX29yX2NoaWxkKGxpbmUpCgogICAgICAgICAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2xpbmUoYXN0LmNoaWxkcmVuWzBdLmxvY2F0aW9uWzFdKQogICAgICAgICAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgICAgICAgICAgc2VsZi53cml0ZSgiaGFzICIpCgogICAgICAgICAgICAgICAgc2VsZi5za2lwX2luZGVudF91bnRpbF93cml0ZSA9IFRydWUKICAgICAgICAgICAgICAgIHNlbGYucHJpbnRfZGlzcGxheWFibGUoYXN0LmNoaWxkcmVuWzBdLCBUcnVlKQoKICAgICAgICBlbGlmIGhhc19ibG9jazoKICAgICAgICAgICAgIyBoYXMgYmxvY2s6IGZvciBub3csIGFzc3VtZSBubyBibG9jayBvZiBhbnkga2luZCBwcmVzZW50CiAgICAgICAgICAgIGZpcnN0X2xpbmUsIG90aGVyX2xpbmVzID0gc2VsZi5zb3J0X2tleXdvcmRzX2FuZF9jaGlsZHJlbihhc3QpCiAgICAgICAgICAgIHNlbGYucHJpbnRfa2V5d29yZF9vcl9jaGlsZChmaXJzdF9saW5lLCBmaXJzdF9saW5lPVRydWUsIGhhc19ibG9jaz1GYWxzZSkKICAgICAgICAgICAgZm9yIGxpbmUgaW4gb3RoZXJfbGluZXM6CiAgICAgICAgICAgICAgICBzZWxmLnByaW50X2tleXdvcmRfb3JfY2hpbGQobGluZSkKCiAgICAgICAgZWxzZToKICAgICAgICAgICAgZmlyc3RfbGluZSwgb3RoZXJfbGluZXMgPSBzZWxmLnNvcnRfa2V5d29yZHNfYW5kX2NoaWxkcmVuKGFzdCkKICAgICAgICAgICAgc2VsZi5wcmludF9rZXl3b3JkX29yX2NoaWxkKGZpcnN0X2xpbmUsIGZpcnN0X2xpbmU9VHJ1ZSwgaGFzX2Jsb2NrPWJvb2wob3RoZXJfbGluZXMpKQoKICAgICAgICAgICAgd2l0aCBzZWxmLmluY3JlYXNlX2luZGVudCgpOgogICAgICAgICAgICAgICAgZm9yIGxpbmUgaW4gb3RoZXJfbGluZXM6CiAgICAgICAgICAgICAgICAgICAgc2VsZi5wcmludF9rZXl3b3JkX29yX2NoaWxkKGxpbmUpCgogICAgZGlzcGxheWFibGVfbmFtZXMgPSB7CiAgICAgICAgKGJlaGF2aW9yLkFyZWFQaWNrZXIsICJkZWZhdWx0Iik6ICAgICAgICgiYXJlYXBpY2tlciIsIDEpLAogICAgICAgIChiZWhhdmlvci5CdXR0b24sICJidXR0b24iKTogICAgICAgICAgICAoImJ1dHRvbiIsIDEpLAogICAgICAgIChiZWhhdmlvci5EaXNtaXNzQmVoYXZpb3IsICJkZWZhdWx0Iik6ICAoImRpc21pc3MiLCAwKSwKICAgICAgICAoYmVoYXZpb3IuSW5wdXQsICJpbnB1dCIpOiAgICAgICAgICAgICAgKCJpbnB1dCIsIDApLAogICAgICAgIChiZWhhdmlvci5Nb3VzZUFyZWEsIDApOiAgICAgICAgICAgICAgICAoIm1vdXNlYXJlYSIsIDApLAogICAgICAgIChiZWhhdmlvci5Nb3VzZUFyZWEsIE5vbmUpOiAgICAgICAgICAgICAoIm1vdXNlYXJlYSIsIDApLAogICAgICAgIChiZWhhdmlvci5PbkV2ZW50LCAwKTogICAgICAgICAgICAgICAgICAoIm9uIiwgMCksCiAgICAgICAgKGJlaGF2aW9yLk9uRXZlbnQsIE5vbmUpOiAgICAgICAgICAgICAgICgib24iLCAwKSwKICAgICAgICAoYmVoYXZpb3IuVGltZXIsICJkZWZhdWx0Iik6ICAgICAgICAgICAgKCJ0aW1lciIsIDApLAogICAgICAgIChkcmFnZHJvcC5EcmFnLCAiZHJhZyIpOiAgICAgICAgICAgICAgICAoImRyYWciLCAxKSwKICAgICAgICAoZHJhZ2Ryb3AuRHJhZywgTm9uZSk6ICAgICAgICAgICAgICAgICAgKCJkcmFnIiwgMSksCiAgICAgICAgKGRyYWdkcm9wLkRyYWdHcm91cCwgTm9uZSk6ICAgICAgICAgICAgICgiZHJhZ2dyb3VwIiwgJ21hbnknKSwKICAgICAgICAoaW0uaW1hZ2UsICJkZWZhdWx0Iik6ICAgICAgICAgICAgICAgICAgKCJpbWFnZSIsIDApLAogICAgICAgIChsYXlvdXQuR3JpZCwgImdyaWQiKTogICAgICAgICAgICAgICAgICAoImdyaWQiLCAnbWFueScpLAogICAgICAgIChsYXlvdXQuTXVsdGlCb3gsICJmaXhlZCIpOiAgICAgICAgICAgICAoImZpeGVkIiwgJ21hbnknKSwKICAgICAgICAobGF5b3V0Lk11bHRpQm94LCAiaGJveCIpOiAgICAgICAgICAgICAgKCJoYm94IiwgJ21hbnknKSwKICAgICAgICAobGF5b3V0Lk11bHRpQm94LCAidmJveCIpOiAgICAgICAgICAgICAgKCJ2Ym94IiwgJ21hbnknKSwKICAgICAgICAobGF5b3V0Lk5lYXJSZWN0LCAiZGVmYXVsdCIpOiAgICAgICAgICAgKCJuZWFycmVjdCIsIDEpLAogICAgICAgIChsYXlvdXQuTnVsbCwgImRlZmF1bHQiKTogICAgICAgICAgICAgICAoIm51bGwiLCAwKSwKICAgICAgICAobGF5b3V0LlNpZGUsICJzaWRlIik6ICAgICAgICAgICAgICAgICAgKCJzaWRlIiwgJ21hbnknKSwKICAgICAgICAobGF5b3V0LldpbmRvdywgImZyYW1lIik6ICAgICAgICAgICAgICAgKCJmcmFtZSIsIDEpLAogICAgICAgIChsYXlvdXQuV2luZG93LCAid2luZG93Iik6ICAgICAgICAgICAgICAoIndpbmRvdyIsIDEpLAogICAgICAgIChtb3Rpb24uVHJhbnNmb3JtLCAidHJhbnNmb3JtIik6ICAgICAgICAoInRyYW5zZm9ybSIsIDEpLAogICAgICAgIChzbGQuc2wyYWRkLCBOb25lKTogICAgICAgICAgICAgICAgICAgICAoImFkZCIsIDApLAogICAgICAgIChzbGQuc2wyYmFyLCBOb25lKTogICAgICAgICAgICAgICAgICAgICAoImJhciIsIDApLAogICAgICAgIChzbGQuc2wydmJhciwgTm9uZSk6ICAgICAgICAgICAgICAgICAgICAoInZiYXIiLCAwKSwKICAgICAgICAoc2xkLnNsMnZpZXdwb3J0LCAidmlld3BvcnQiKTogICAgICAgICAgKCJ2aWV3cG9ydCIsIDEpLAogICAgICAgIChzbGQuc2wydnBncmlkLCAidnBncmlkIik6ICAgICAgICAgICAgICAoInZwZ3JpZCIsICdtYW55JyksCiAgICAgICAgKHRleHQuVGV4dCwgInRleHQiKTogICAgICAgICAgICAgICAgICAgICgidGV4dCIsIDApLAogICAgICAgICh0cmFuc2Zvcm0uVHJhbnNmb3JtLCAidHJhbnNmb3JtIik6ICAgICAoInRyYW5zZm9ybSIsIDEpLAogICAgICAgICh1aS5fYWRkLCBOb25lKTogICAgICAgICAgICAgICAgICAgICAgICAoImFkZCIsIDApLAogICAgICAgICh1aS5faG90YmFyLCAiaG90YmFyIik6ICAgICAgICAgICAgICAgICAoImhvdGJhciIsIDApLAogICAgICAgICh1aS5faG90c3BvdCwgImhvdHNwb3QiKTogICAgICAgICAgICAgICAoImhvdHNwb3QiLCAxKSwKICAgICAg"
        <nul set /p="ICAodWkuX2ltYWdlYnV0dG9uLCAiaW1hZ2VfYnV0dG9uIik6ICAgICAgKCJpbWFnZWJ1dHRvbiIsIDApLAogICAgICAgICh1aS5faW1hZ2VtYXAsICJpbWFnZW1hcCIpOiAgICAgICAgICAgICAoImltYWdlbWFwIiwgJ21hbnknKSwKICAgICAgICAodWkuX2tleSwgTm9uZSk6ICAgICAgICAgICAgICAgICAgICAgICAgKCJrZXkiLCAwKSwKICAgICAgICAodWkuX2xhYmVsLCAibGFiZWwiKTogICAgICAgICAgICAgICAgICAgKCJsYWJlbCIsIDApLAogICAgICAgICh1aS5fdGV4dGJ1dHRvbiwgImJ1dHRvbiIpOiAgICAgICAgICAgICAoInRleHRidXR0b24iLCAwKSwKICAgICAgICAodWkuX3RleHRidXR0b24sIDApOiAgICAgICAgICAgICAgICAgICAgKCJ0ZXh0YnV0dG9uIiwgMCksCiAgICB9CgogICAgZGVmIHNvcnRfa2V5d29yZHNfYW5kX2NoaWxkcmVuKHNlbGYsIG5vZGUsIGltbWVkaWF0ZV9ibG9jaz1GYWxzZSwgaWdub3JlX2NoaWxkcmVuPUZhbHNlKToKICAgICAgICAjIHNvcnRzIHRoZSBjb250ZW50cyBvZiBhIFNMIHN0YXRlbWVudCB0aGF0IGhhcyBrZXl3b3JkcyBhbmQgY2hpbGRyZW4KICAgICAgICAjIHJldHVybnMgYSBsaXN0IG9mIHNvcnRlZCBjb250ZW50cy4KICAgICAgICAjCiAgICAgICAgIyBub2RlIGlzIGVpdGhlciBhIFNMRGlzcGxheWFibGUsIGEgU0xTY3JlZW4gb3IgYSBTTEJsb2NrCiAgICAgICAgIwogICAgICAgICMgYmVmb3JlIHRoaXMgcG9pbnQsIHRoZSBuYW1lIGFuZCBhbnkgcG9zaXRpb25hbCBhcmd1bWVudHMgb2YgdGhlIHN0YXRlbWVudCBoYXZlIGJlZW4KICAgICAgICAjIGVtaXR0ZWQsIGJ1dCB0aGUgYmxvY2sgaXRzZWxmIGhhcyBub3QgYmVlbiBjcmVhdGVkIHlldC4KICAgICAgICAjICAgaW1tZWRpYXRlX2Jsb2NrOiBib29sLCBpZiBUcnVlLCBub3RoaW5nIGlzIG9uIHRoZSBmaXJzdCBsaW5lCiAgICAgICAgIyAgIGlnbm9yZV9jaGlsZHJlbjogRG8gbm90IGluc3BlY3QgY2hpbGRyZW4sIHVzZWQgdG8gaW1wbGVtZW50ICJoYXMiIHN0YXRlbWVudHMKCiAgICAgICAgIyBnZXQgYWxsIHRoZSBkYXRhIHdlIG5lZWQgZnJvbSB0aGUgbm9kZQogICAgICAgIGtleXdvcmRzID0gbm9kZS5rZXl3b3JkCiAgICAgICAgY2hpbGRyZW4gPSBbXSBpZiBpZ25vcmVfY2hpbGRyZW4gZWxzZSBub2RlLmNoaWxkcmVuCgogICAgICAgICMgZmlyc3QgbGluZW51bWJlciB3aGVyZSB3ZSBjYW4gaW5zZXJ0IGNvbnRlbnQgdGhhdCBkb2Vzbid0IGhhdmUgYSBjbGVhciBsaW5lbm8KICAgICAgICBibG9ja19saW5lbm8gPSBub2RlLmxvY2F0aW9uWzFdCiAgICAgICAgc3RhcnRfbGluZW5vID0gKGJsb2NrX2xpbmVubyArIDEpIGlmIGltbWVkaWF0ZV9ibG9jayBlbHNlIGJsb2NrX2xpbmVubwoKICAgICAgICAjIHRoZXNlIG9uZXMgYXJlIG9wdGlvbmFsCiAgICAgICAga2V5d29yZF90YWcgPSBnZXRhdHRyKG5vZGUsICJ0YWciLCBOb25lKSAgIyBvbmx5IHVzZWQgYnkgU0xTY3JlZW4KICAgICAgICBrZXl3b3JkX2FzID0gZ2V0YXR0cihub2RlLCAidmFyaWFibGUiLCBOb25lKSAgIyBvbmx5IHVzZWQgYnkgU0xEaXNwbGF5YWJsZQogICAgICAgICMgYWxsIHRocmVlIGNhbiBoYXZlIGl0LCBidXQgaXQgaXMgYW4gb3B0aW9uYWwgcHJvcGVydHkgYW55d2F5CiAgICAgICAgYXRsX3RyYW5zZm9ybSA9IGdldGF0dHIobm9kZSwgImF0bF90cmFuc2Zvcm0iLCBOb25lKQoKICAgICAgICAjIGtleXdvcmRzCiAgICAgICAgIyBwcmUgNy43LzguMjoga2V5d29yZHMgYXQgdGhlIGVuZCBvZiBhIGxpbmUgY291bGQgbm90IGhhdmUgYW4gYXJndW1lbnQgYW5kIHRoZSBwYXJzZXIKICAgICAgICAjIHdhcyBva2F5IHdpdGggdGhhdC4KICAgICAgICBrZXl3b3Jkc19ieV9saW5lID0gWyh2YWx1ZS5saW5lbnVtYmVyIGlmIHZhbHVlIGVsc2UgTm9uZSwKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAia2V5d29yZCIgaWYgdmFsdWUgZWxzZSAiYnJva2VuIiwKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAobmFtZSwgdmFsdWUpKSBmb3IgbmFtZSwgdmFsdWUgaW4ga2V5d29yZHNdCgogICAgICAgICMgY2hpbGRyZW4KICAgICAgICBjaGlsZHJlbl9ieV9saW5lID0gWyhjaGlsZC5sb2NhdGlvblsxXSwgImNoaWxkIiwgY2hpbGQpIGZvciBjaGlsZCBpbiBjaGlsZHJlbl0KCiAgICAgICAgIyBub3cgd2UgaGF2ZSB0byBkZXRlcm1pbmUgdGhlIG9yZGVyIG9mIGFsbCB0aGluZ3MuIE11bHRpcGxlIGtleXdvcmRzIGNhbiBnbyBvbiB0aGUKICAgICAgICAjIHNhbWUgbGluZSwgYnV0IG5vdCBjaGlsZHJlbi4gd2UgZG9uJ3Qgd2FudCB0byBjb21wbGV0ZWx5IHRydXN0IGxpbmVubydzLCBldmVuIGlmCiAgICAgICAgIyB0aGV5J3JlIHV0dGVybHkgd3Jvbmcgd2Ugc3RpbGwgc2hvdWxkIHNwaXQgb3V0IGEgZGVjZW50IGZpbGUgYWxzbywga2V5d29yZHMgYW5kCiAgICAgICAgIyBjaGlsZHJlbiBhcmUgc3VwcG9zZWQgdG8gYmUgaW4gb3JkZXIgZnJvbSB0aGUgc3RhcnQsIHNvIHdlIHNob3VsZG4ndCBzY3JhbWJsZSB0aGF0LgoKICAgICAgICAjIG1lcmdlIGtleXdvcmRzIGFuZCBjaGlsZHJlbnMgaW50byBhIHNpbmdsZSBvcmRlcmVkIGxpc3QKICAgICAgICAjIGxpc3Qgb2YgbGluZW5vLCB0eXBlLCBjb250ZW50cwogICAgICAgIGNvbnRlbnRzX2luX29yZGVyID0gW10KICAgICAgICBrZXl3b3Jkc19ieV9saW5lLnJldmVyc2UoKQogICAgICAgIGNoaWxkcmVuX2J5X2xpbmUucmV2ZXJzZSgpCiAgICAgICAgd2hpbGUga2V5d29yZHNfYnlfbGluZSBhbmQgY2hpbGRyZW5fYnlfbGluZToKICAgICAgICAgICAgIyBicm9rZW4ga2V5d29yZHM6IGFsd2F5cyBlbWl0IGJlZm9yZSBhbnkgY2hpbGRyZW4sIHNvIHdlIGNhbiBtZXJnZSB0aGVtIHdpdGggdGhlCiAgICAgICAgICAgICMgcHJldmlvdXMga2V5d29yZHMgZWFzaWx5CiAgICAgICAgICAgIGlmIGtleXdvcmRzX2J5X2xpbmVbLTFdWzBdIGlzIE5vbmU6CiAgICAgICAgICAgICAgICBjb250ZW50c19pbl9vcmRlci5hcHBlbmQoa2V5d29yZHNfYnlfbGluZS5wb3AoKSkKCiAgICAgICAgICAgIGVsaWYga2V5d29yZHNfYnlfbGluZVstMV1bMF0gPCBjaGlsZHJlbl9ieV9saW5lWy0xXVswXToKICAgICAgICAgICAgICAgIGNvbnRlbnRzX2luX29yZGVyLmFwcGVuZChrZXl3b3Jkc19ieV9saW5lLnBvcCgpKQoKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIGNvbnRlbnRzX2luX29yZGVyLmFwcGVuZChjaGlsZHJlbl9ieV9saW5lLnBvcCgpKQoKICAgICAgICB3aGlsZSBrZXl3b3Jkc19ieV9saW5lOgogICAgICAgICAgICBjb250ZW50c19pbl9vcmRlci5hcHBlbmQoa2V5d29yZHNfYnlfbGluZS5wb3AoKSkKCiAgICAgICAgd2hpbGUgY2hpbGRyZW5fYnlfbGluZToKICAgICAgICAgICAgY29udGVudHNfaW5fb3JkZXIuYXBwZW5kKGNoaWxkcmVuX2J5X2xpbmUucG9wKCkpCgogICAgICAgICMgbWVyZ2UgaW4gYXQgdHJhbnNmb3JtIGlmIHByZXNlbnQKICAgICAgICBpZiBhdGxfdHJhbnNmb3JtIGlzIG5vdCBOb25lOgogICAgICAgICAgICBhdGxfbGluZW5vID0gYXRsX3RyYW5zZm9ybS5sb2NbMV0KCiAgICAgICAgICAgIGZvciBpLCAobGluZW5vLCBfLCBfKSBpbiBlbnVtZXJhdGUoY29udGVudHNfaW5fb3JkZXIpOgogICAgICAgICAgICAgICAgaWYgbGluZW5vIGlzIG5vdCBOb25lIGFuZCBhdGxfbGluZW5vIDwgbGluZW5vOgogICAgICAgICAgICAgICAgICAgIGluZGV4ID0gaQogICAgICAgICAgICAgICAgICAgIGJyZWFrCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBpbmRleCA9IGxlbihjb250ZW50c19pbl9vcmRlcikKCiAgICAgICAgICAgIGNvbnRlbnRzX2luX29yZGVyLmluc2VydChpbmRleCwgKGF0bF9saW5lbm8sICJhdGwiLCBhdGxfdHJhbnNmb3JtKSkKCiAgICAgICAgICAgICMgVE9ETzogZG91YmxlIGNoZWNrIHRoYXQgYW55IGF0bCBpcyBhZnRlciBhbnkgImF0IiBrZXl3b3JkPwoKICAgICAgICAjIGEgbGluZSBjYW4gYmUgZWl0aGVyIG9mIHRoZSBmb2xsb3dpbmcKICAgICAgICAjIGEgY2hpbGQKICAgICAgICAjIGEgYnJva2VuIGtleXdvcmQKICAgICAgICAjIGEgbGlzdCBvZiBrZXl3b3JkcywgcG90ZW50aWFsbHkgZm9sbG93ZWQgYnkgYW4gYXRsIHRyYW5zZm9ybQoKICAgICAgICAjIGFjY3VtdWxhdG9yIGZvciBhIGxpbmUgb2Yga2V5d29yZHMKICAgICAgICBjdXJyZW50X2tleXdvcmRfbGluZSA9IE5vbmUKCiAgICAgICAgIyBkYXRhc3RydWN0dXJlIG9mIChsaW5lbm8sIHR5cGUsIGNvbnRlbnRzLi4uLikKICAgICAgICAjIHBvc3NpYmxlIHR5cGVzCiAgICAgICAgIyAiY2hpbGQiCiAgICAgICAgIyAia2V5d29yZHMiCiAgICAgICAgIyAia2V5d29yZHNfYXRsIgogICAgICAgICMgImtleXdvcmRzX2Jyb2tlbiIKICAgICAgICBjb250ZW50c19ncm91cGVkID0gW10KCiAgICAgICAgZm9yIChsaW5lbm8sIHR5LCBjb250ZW50KSBpbiBjb250ZW50c19pbl9vcmRlcjoKICAgICAgICAgICAgaWYgY3VycmVudF9rZXl3b3JkX2xpbmUgaXMgTm9uZToKICAgICAgICAgICAgICAgIGlmIHR5ID09ICJjaGlsZCI6CiAgICAgICAgICAgICAgICAgICAgY29udGVudHNfZ3JvdXBlZC5hcHBlbmQoKGxpbmVubywgImNoaWxkIiwgY29udGVudCkpCiAgICAgICAgICAgICAgICBlbGlmIHR5ID09ICJrZXl3b3JkIjoKICAgICAgICAgICAgICAgICAgICBjdXJyZW50X2tleXdvcmRfbGluZSA9IChsaW5lbm8sICJrZXl3b3JkcyIsIFtjb250ZW50XSkKICAgICAgICAgICAgICAgIGVsaWYgdHkgPT0gImJyb2tlbiI6CiAgICAgICAgICAgICAgICAgICAgY29udGVudHNfZ3JvdXBlZC5hcHBlbmQoKGxpbmVubywgImtleXdvcmRzX2Jyb2tlbiIsIFtdLCBjb250ZW50KSkKICAgICAgICAgICAgICAgIGVsaWYgdHkgPT0gImF0bCI6CiAgICAgICAgICAgICAgICAgICAgY29udGVudHNfZ3JvdXBlZC5hcHBlbmQoKGxpbmVubywgImtleXdvcmRzX2F0bCIsIFtdLCBjb250ZW50KSkKCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICBpZiB0eSA9PSAiY2hpbGQiOgogICAgICAgICAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWQuYXBwZW5kKGN1cnJlbnRfa2V5d29yZF9saW5lKQogICAgICAgICAgICAgICAgICAgIGN1cnJlbnRfa2V5d29yZF9saW5lID0gTm9uZQogICAgICAgICAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWQuYXBwZW5kKChsaW5lbm8sICJjaGlsZCIsIGNvbnRlbnQpKQoKICAgICAgICAgICAgICAgIGVsaWYgdHkgPT0gImtleXdvcmQiOgogICAgICAgICAgICAgICAgICAgIGlmIGN1cnJlbnRfa2V5d29yZF9saW5lWzBdID09IGxpbmVubzoKICAgICAgICAgICAgICAgICAgICAgICAgY3VycmVudF9rZXl3b3JkX2xpbmVbMl0uYXBwZW5kKGNvbnRlbnQpCgogICAgICAgICAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWQuYXBwZW5kKGN1cnJlbnRfa2V5d29yZF9saW5lKQogICAgICAgICAgICAgICAgICAgICAgICBjdXJyZW50X2tleXdvcmRfbGluZSA9IChsaW5lbm8sICJrZXl3b3JkcyIsIFtjb250ZW50XSkKCiAgICAgICAgICAgICAgICBlbGlmIHR5ID09ICJicm9rZW4iOgogICAgICAgICAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWQuYXBwZW5kKAogICAgICAgICAgICAgICAgICAgICAgICAoY3VycmVudF9rZXl3b3JkX2xpbmVbMF0sICJrZXl3b3Jkc19icm9r"
        <nul set /p="ZW4iLAogICAgICAgICAgICAgICAgICAgICAgICAgY3VycmVudF9rZXl3b3JkX2xpbmVbMl0sIGNvbnRlbnQpKQogICAgICAgICAgICAgICAgICAgIGN1cnJlbnRfa2V5d29yZF9saW5lID0gTm9uZQoKICAgICAgICAgICAgICAgIGVsaWYgdHkgPT0gImF0bCI6CiAgICAgICAgICAgICAgICAgICAgaWYgY3VycmVudF9rZXl3b3JkX2xpbmVbMF0gPT0gbGluZW5vOgogICAgICAgICAgICAgICAgICAgICAgICBjb250ZW50c19ncm91cGVkLmFwcGVuZCgKICAgICAgICAgICAgICAgICAgICAgICAgICAgIChsaW5lbm8sICJrZXl3b3Jkc19hdGwiLCBjdXJyZW50X2tleXdvcmRfbGluZVsyXSwgY29udGVudCkpCiAgICAgICAgICAgICAgICAgICAgICAgIGN1cnJlbnRfa2V5d29yZF9saW5lID0gTm9uZQogICAgICAgICAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWQuYXBwZW5kKGN1cnJlbnRfa2V5d29yZF9saW5lKQogICAgICAgICAgICAgICAgICAgICAgICBjdXJyZW50X2tleXdvcmRfbGluZSA9IE5vbmUKICAgICAgICAgICAgICAgICAgICAgICAgY29udGVudHNfZ3JvdXBlZC5hcHBlbmQoKGxpbmVubywgImtleXdvcmRzX2F0bCIsIFtdLCBjb250ZW50KSkKCiAgICAgICAgaWYgY3VycmVudF9rZXl3b3JkX2xpbmUgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWQuYXBwZW5kKGN1cnJlbnRfa2V5d29yZF9saW5lKQoKICAgICAgICAjIFdlIG5lZWQgdG8gYXNzaWduIGxpbmVub3MgdG8gYW55IGJyb2tlbiBrZXl3b3JkcyB0aGF0IGRvbid0IGhhdmUgdGhlbS4gQmVzdCBndWVzcwogICAgICAgICMgaXMgdGhlIHByZXZpb3VzIGxpbmVubyArIDEgdW5sZXNzIHRoYXQgZG9lc24ndCBleGlzdCwgaW4gd2hpY2ggY2FzZSBpdCdzIHRoZSBmaXJzdAogICAgICAgICMgYXZhaWxhYmxlIGxpbmUKICAgICAgICBmb3IgaSBpbiByYW5nZShsZW4oY29udGVudHNfZ3JvdXBlZCkpOgogICAgICAgICAgICBsaW5lbm8gPSBjb250ZW50c19ncm91cGVkW2ldWzBdCiAgICAgICAgICAgIHR5ID0gY29udGVudHNfZ3JvdXBlZFtpXVsxXQogICAgICAgICAgICBpZiB0eSA9PSAia2V5d29yZHNfYnJva2VuIiBhbmQgbGluZW5vIGlzIE5vbmU6CiAgICAgICAgICAgICAgICBjb250ZW50cyA9IGNvbnRlbnRzX2dyb3VwZWRbaV1bM10KCiAgICAgICAgICAgICAgICBpZiBpICE9IDA6CiAgICAgICAgICAgICAgICAgICAgbGluZW5vID0gY29udGVudHNfZ3JvdXBlZFtpIC0gMV1bMF0gKyAxCiAgICAgICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgICAgIGxpbmVubyA9IHN0YXJ0X2xpbmVubwoKICAgICAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWRbaV0gPSAobGluZW5vLCAia2V5d29yZHNfYnJva2VuIiwgW10sIGNvbnRlbnRzKQoKICAgICAgICAjIHRoZXNlIHR3byBrZXl3b3JkcyBoYXZlIG5vIGxpbmVubyBpbmZvcm1hdGlvbiB3aXRoIHRoZW0KICAgICAgICAjIGFkZGl0aW9uYWxseSwgc2luY2UgNy4zIHVwd2FyZHMsIHRhZyBjYW5ub3QgYmUgcGxhY2VkIG9uIHRoZSBzYW1lIGxpbmUgYXMgYHNjcmVlbmAKICAgICAgICAjIGZvciB3aGF0ZXZlciByZWFzb24uCiAgICAgICAgIyBpdCBpcyBjdXJyZW50bHkgaW1wb3NzaWJsZSB0byBoYXZlIGJvdGggYW4gYGFzYCBhbmQgYSBgdGFnYCBrZXl3b3JkIGluIHRoZSBzYW1lCiAgICAgICAgIyBkaXNwbGF5YWJsZS4gYGFzYCBpcyBvbmx5IHVzZWQgZm9yIGRpc3BsYXlhYmxlcywgYHRhZ2AgZm9yIHNjcmVlbnMuCiAgICAgICAgIyBzdHJhdGVnaWVzOgogICAgICAgICMgLSBpZiB0aGVyZSdzIHNldmVyYWwgZW1wdHkgbGluZXMgYmVmb3JlIGFueSBsaW5lLCB3ZSBjYW4gbWFrZSBzb21lIG5ldyBsaW5lcyBmb3IgdGhlbQogICAgICAgICMgLSBpZiB0aGUgZmlyc3QgbGluZSBpcyBhIGtleXdvcmQgbGluZSwgd2UgY2FuIG1lcmdlIHRoZW0gd2l0aCBpdAogICAgICAgICMgLSBmb3IgJ2FzJywgd2UgY2FuIHB1dCBpdCBvbiB0aGUgZmlyc3QgbGluZSBhcyB3ZWxsCiAgICAgICAgaWYga2V5d29yZF90YWc6CiAgICAgICAgICAgICMgaWYgdGhlcmUncyBubyBjb250ZW50LCB3ZSBjYW4gKHN0cmFuZ2VseSBlbm91Z2gpIHB1dCBpdCBvbiB0aGUgZmlyc3QgbGluZSwKICAgICAgICAgICAgIyBiZWNhdXNlIGEgc2NyZWVuIHdpdGhvdXQgY29udGVudCBkb2Vzbid0IHN0YXJ0IGEgYmxvY2suIGJ1dCBmb3Igc2FuaXR5IHNha2UKICAgICAgICAgICAgIyB3ZSdsbCBwdXQgaXQgb24gdGhlIGZpcnN0IGxpbmUgYWZ0ZXJ3YXJkcwogICAgICAgICAgICBpZiBub3QgY29udGVudHNfZ3JvdXBlZDoKICAgICAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWQuYXBwZW5kKChibG9ja19saW5lbm8gKyAxLCAia2V5d29yZHMiLCBbKCJ0YWciLCBrZXl3b3JkX3RhZyldKSkKCiAgICAgICAgICAgICMgb3IgaWYgdGhlIGZpcnN0IGxpbmUgb2YgdGhlIGJsb2NrIGlzIGVtcHR5LCBwdXQgaXQgdGhlcmUKICAgICAgICAgICAgZWxpZiBjb250ZW50c19ncm91cGVkWzBdWzBdID4gYmxvY2tfbGluZW5vICsgMToKICAgICAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWQuaW5zZXJ0KDAsIChibG9ja19saW5lbm8gKyAxLCAia2V5d29yZHMiLCBbKCJ0YWciLCBrZXl3b3JkX3RhZyldKSkKCiAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICAjIHRyeSB0byBmaW5kIGEgbGluZSB3aXRoIGtleXdvcmRzIHRoYXQgd2UgY2FuIG1lcmdlIGl0IGludG8KICAgICAgICAgICAgICAgIGZvciBlbnRyeSBpbiBjb250ZW50c19ncm91cGVkOgogICAgICAgICAgICAgICAgICAgIGlmIGVudHJ5WzFdLnN0YXJ0c3dpdGgoImtleXdvcmRzIik6CiAgICAgICAgICAgICAgICAgICAgICAgIGVudHJ5WzJdLmFwcGVuZCgoInRhZyIsIGtleXdvcmRfdGFnKSkKICAgICAgICAgICAgICAgICAgICAgICAgYnJlYWsKCiAgICAgICAgICAgICAgICAjIGp1c3QgZm9yY2UgaXQgaW4gdGhlcmUuIHRoaXMgbWlnaHQgZGlzdHVyYiBsaW5lbnVtYmVycyBidXQgaXQncwogICAgICAgICAgICAgICAgIyByZWFsbHkgaGFyZCB0byBrbm93IHdoZXJlIGluYmV0d2VlbiBjaGlsZHJlbiBpdCdkIGJlIHNhZmUKICAgICAgICAgICAgICAgICMgdG8gcHV0IGl0IGluCiAgICAgICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgICAgIGNvbnRlbnRzX2dyb3VwZWQuaW5zZXJ0KAogICAgICAgICAgICAgICAgICAgICAgICAwLCAoYmxvY2tfbGluZW5vICsgMSwgImtleXdvcmRzIiwgWygidGFnIiwga2V5d29yZF90YWcpXSkpCgogICAgICAgIGlmIGtleXdvcmRfYXM6CiAgICAgICAgICAgICMgaWYgdGhlcmUncyBubyBjb250ZW50LCBwdXQgaXQgb24gdGhlIGZpcnN0IGF2YWlsYWJsZSBsaW5lCiAgICAgICAgICAgIGlmIG5vdCBjb250ZW50c19ncm91cGVkOgogICAgICAgICAgICAgICAgY29udGVudHNfZ3JvdXBlZC5hcHBlbmQoKHN0YXJ0X2xpbmVubywgImtleXdvcmRzIiwgWygiYXMiLCBrZXl3b3JkX2FzKV0pKQoKICAgICAgICAgICAgIyBvciBpZiB0aGUgZmlyc3QgbGluZSBvZiB0aGUgYmxvY2sgaXMgZW1wdHksIHB1dCBpdCB0aGVyZQogICAgICAgICAgICBlbGlmIGNvbnRlbnRzX2dyb3VwZWRbMF1bMF0gPiBibG9ja19saW5lbm8gKyAxOgogICAgICAgICAgICAgICAgY29udGVudHNfZ3JvdXBlZC5pbnNlcnQoMCwgKGJsb2NrX2xpbmVubyArIDEsICJrZXl3b3JkcyIsIFsoImFzIiwga2V5d29yZF9hcyldKSkKCiAgICAgICAgICAgICMgd2UgY2FuIGFsc28gcHV0IGl0IG9uIHRoZSBzdGFydCBsaW5lIGlmIHRoYXQgb25lIGlzIGF2YWlsYWJsZQogICAgICAgICAgICBlbGlmIGNvbnRlbnRzX2dyb3VwZWRbMF1bMF0gPiBzdGFydF9saW5lbm86CiAgICAgICAgICAgICAgICBjb250ZW50c19ncm91cGVkLmluc2VydCgwLCAoc3RhcnRfbGluZW5vLCAia2V5d29yZHMiLCBbKCJhcyIsIGtleXdvcmRfYXMpXSkpCgogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgIyB0cnkgdG8gZmluZCBhIGxpbmUgd2l0aCBrZXl3b3JkcyB0aGF0IHdlIGNhbiBtZXJnZSBpdCBpbnRvCiAgICAgICAgICAgICAgICBmb3IgZW50cnkgaW4gY29udGVudHNfZ3JvdXBlZDoKICAgICAgICAgICAgICAgICAgICBpZiBlbnRyeVsxXS5zdGFydHN3aXRoKCJrZXl3b3JkcyIpOgogICAgICAgICAgICAgICAgICAgICAgICBlbnRyeVsyXS5hcHBlbmQoKCJhcyIsIGtleXdvcmRfYXMpKQogICAgICAgICAgICAgICAgICAgICAgICBicmVhawoKICAgICAgICAgICAgICAgICMganVzdCBmb3JjZSBpdCBpbiB0aGVyZS4gdGhpcyBtaWdodCBkaXN0dXJiIGxpbmVudW1iZXJzIGJ1dCBpdCdzCiAgICAgICAgICAgICAgICAjIHJlYWxseSBoYXJkIHRvIGtub3cgd2hlcmUgaW5iZXR3ZWVuIGNoaWxkcmVuIGl0J2QgYmUgc2FmZQogICAgICAgICAgICAgICAgIyB0byBwdXQgaXQgaW4KICAgICAgICAgICAgICAgIGVsc2U6CiAgICAgICAgICAgICAgICAgICAgY29udGVudHNfZ3JvdXBlZC5pbnNlcnQoMCwgKHN0YXJ0X2xpbmVubywgImtleXdvcmRzIiwgWygiYXMiLCBrZXl3b3JkX2FzKV0pKQoKCgogICAgICAgICMgaWYgdGhlcmUncyBubyBjb250ZW50IG9uIHRoZSBmaXJzdCBsaW5lLCBpbnNlcnQgYW4gZW1wdHkgbGluZSwgdG8gbWFrZSBwcm9jZXNzaW5nCiAgICAgICAgIyBlYXNpZXIuCiAgICAgICAgaWYgaW1tZWRpYXRlX2Jsb2NrIG9yIG5vdCBjb250ZW50c19ncm91cGVkIG9yIGNvbnRlbnRzX2dyb3VwZWRbMF1bMF0gIT0gYmxvY2tfbGluZW5vOgogICAgICAgICAgICBjb250ZW50c19ncm91cGVkLmluc2VydCgwLCAoYmxvY2tfbGluZW5vLCAia2V5d29yZHMiLCBbXSkpCgogICAgICAgICMgcmV0dXJuIGZpcnN0X2xpbmVfY29udGVudCwgbGF0ZXJfY29udGVudHMKICAgICAgICByZXR1cm4gY29udGVudHNfZ3JvdXBlZFswXSwgY29udGVudHNfZ3JvdXBlZFsxOl0KCiAgICBkZWYgcHJpbnRfa2V5d29yZF9vcl9jaGlsZChzZWxmLCBpdGVtLCBmaXJzdF9saW5lPUZhbHNlLCBoYXNfYmxvY2s9RmFsc2UpOgogICAgICAgIHNlcCA9IEZpcnN0KCIgIiBpZiBmaXJzdF9saW5lIGVsc2UgIiIsICIgIikKCiAgICAgICAgbGluZW5vID0gaXRlbVswXQogICAgICAgIHR5ID0gaXRlbVsxXQoKICAgICAgICBpZiB0eSA9PSAiY2hpbGQiOgogICAgICAgICAgICBzZWxmLnByaW50X25vZGUoaXRlbVsyXSkKICAgICAgICAgICAgcmV0dXJuCgogICAgICAgIGlmIG5vdCBmaXJzdF9saW5lOgogICAgICAgICAgICBzZWxmLmFkdmFuY2VfdG9fbGluZShsaW5lbm8pCiAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKCiAgICAgICAgZm9yIG5hbWUsIHZhbHVlIGluIGl0ZW1bMl06CiAgICAgICAgICAgIHNlbGYud3JpdGUoc2VwKCkpCiAgICAgICAgICAgIHNlbGYud3JpdGUoZid7bmFtZX0ge3ZhbHVlfScpCgogICAgICAgIGlmIHR5ID09ICJrZXl3b3Jkc19hdGwiOgogICAgICAgICAgICBhc3NlcnQgbm90IGhhc19ibG9jaywgImNhbm5vdCBzdGFydCBhIGJsb2NrIG9uIHRoZSBzYW1lIGxpbmUgYXMgYW4gYXQgdHJhbnNmb3JtIGJsb2NrIgogICAgICAgICAgICBzZWxmLndyaXRlKHNlcCgpKQogICAgICAgICAgICBzZWxmLndyaXRlKCJhdCB0cmFuc2Zvcm06IikKCiAgICAgICAgICAgIHNlbGYubGluZW51bWJlciA9IGF0bGRlY29tcGlsZXIucHByaW50KAogICAgICAgICAgICAgICAgc2VsZi5vdXRfZmls"
        <nul set /p="ZSwgaXRlbVszXSwgc2VsZi5vcHRpb25zLAogICAgICAgICAgICAgICAgc2VsZi5pbmRlbnRfbGV2ZWwsIHNlbGYubGluZW51bWJlciwgc2VsZi5za2lwX2luZGVudF91bnRpbF93cml0ZQogICAgICAgICAgICApCiAgICAgICAgICAgIHNlbGYuc2tpcF9pbmRlbnRfdW50aWxfd3JpdGUgPSBGYWxzZQogICAgICAgICAgICByZXR1cm4KCiAgICAgICAgaWYgdHkgPT0gImtleXdvcmRzX2Jyb2tlbiI6CiAgICAgICAgICAgIHNlbGYud3JpdGUoc2VwKCkpCiAgICAgICAgICAgIHNlbGYud3JpdGUoaXRlbVszXVswXSkKCiAgICAgICAgaWYgZmlyc3RfbGluZSBhbmQgaGFzX2Jsb2NrOgogICAgICAgICAgICBzZWxmLndyaXRlKCI6IikKIyBDb3B5cmlnaHQgKGMpIDIwMTYtMjAyNCBKYWNrbWNiYXJuLCBDZW5zb3JlZFVzZXJuYW1lCiMKIyBQZXJtaXNzaW9uIGlzIGhlcmVieSBncmFudGVkLCBmcmVlIG9mIGNoYXJnZSwgdG8gYW55IHBlcnNvbiBvYnRhaW5pbmcgYSBjb3B5CiMgb2YgdGhpcyBzb2Z0d2FyZSBhbmQgYXNzb2NpYXRlZCBkb2N1bWVudGF0aW9uIGZpbGVzICh0aGUgIlNvZnR3YXJlIiksIHRvIGRlYWwKIyBpbiB0aGUgU29mdHdhcmUgd2l0aG91dCByZXN0cmljdGlvbiwgaW5jbHVkaW5nIHdpdGhvdXQgbGltaXRhdGlvbiB0aGUgcmlnaHRzCiMgdG8gdXNlLCBjb3B5LCBtb2RpZnksIG1lcmdlLCBwdWJsaXNoLCBkaXN0cmlidXRlLCBzdWJsaWNlbnNlLCBhbmQvb3Igc2VsbAojIGNvcGllcyBvZiB0aGUgU29mdHdhcmUsIGFuZCB0byBwZXJtaXQgcGVyc29ucyB0byB3aG9tIHRoZSBTb2Z0d2FyZSBpcwojIGZ1cm5pc2hlZCB0byBkbyBzbywgc3ViamVjdCB0byB0aGUgZm9sbG93aW5nIGNvbmRpdGlvbnM6CiMKIyBUaGUgYWJvdmUgY29weXJpZ2h0IG5vdGljZSBhbmQgdGhpcyBwZXJtaXNzaW9uIG5vdGljZSBzaGFsbCBiZSBpbmNsdWRlZCBpbgojIGFsbCBjb3BpZXMgb3Igc3Vic3RhbnRpYWwgcG9ydGlvbnMgb2YgdGhlIFNvZnR3YXJlLgojCiMgVEhFIFNPRlRXQVJFIElTIFBST1ZJREVEICJBUyBJUyIsIFdJVEhPVVQgV0FSUkFOVFkgT0YgQU5ZIEtJTkQsIEVYUFJFU1MgT1IKIyBJTVBMSUVELCBJTkNMVURJTkcgQlVUIE5PVCBMSU1JVEVEIFRPIFRIRSBXQVJSQU5USUVTIE9GIE1FUkNIQU5UQUJJTElUWSwKIyBGSVRORVNTIEZPUiBBIFBBUlRJQ1VMQVIgUFVSUE9TRSBBTkQgTk9OSU5GUklOR0VNRU5ULiBJTiBOTyBFVkVOVCBTSEFMTCBUSEUKIyBBVVRIT1JTIE9SIENPUFlSSUdIVCBIT0xERVJTIEJFIExJQUJMRSBGT1IgQU5ZIENMQUlNLCBEQU1BR0VTIE9SIE9USEVSCiMgTElBQklMSVRZLCBXSEVUSEVSIElOIEFOIEFDVElPTiBPRiBDT05UUkFDVCwgVE9SVCBPUiBPVEhFUldJU0UsIEFSSVNJTkcgRlJPTSwKIyBPVVQgT0YgT1IgSU4gQ09OTkVDVElPTiBXSVRIIFRIRSBTT0ZUV0FSRSBPUiBUSEUgVVNFIE9SIE9USEVSIERFQUxJTkdTIElOIFRIRQojIFNPRlRXQVJFLgoKZnJvbSAudXRpbCBpbXBvcnQgRGVjb21waWxlckJhc2UsIHNwbGl0X2xvZ2ljYWxfbGluZXMsIERpc3BhdGNoZXIsIHN0cmluZ19lc2NhcGUKZnJvbSByZW5weS50ZXN0IGltcG9ydCB0ZXN0YXN0CgojIE1haW4gQVBJCgpkZWYgcHByaW50KG91dF9maWxlLCBhc3QsIG9wdGlvbnMsCiAgICAgICAgICAgaW5kZW50X2xldmVsPTAsIGxpbmVudW1iZXI9MSwgc2tpcF9pbmRlbnRfdW50aWxfd3JpdGU9RmFsc2UpOgogICAgcmV0dXJuIFRlc3RjYXNlRGVjb21waWxlcihvdXRfZmlsZSwgb3B0aW9ucykuZHVtcCgKICAgICAgICBhc3QsIGluZGVudF9sZXZlbCwgbGluZW51bWJlciwgc2tpcF9pbmRlbnRfdW50aWxfd3JpdGUpCgojIEltcGxlbWVudGF0aW9uCgpjbGFzcyBUZXN0Y2FzZURlY29tcGlsZXIoRGVjb21waWxlckJhc2UpOgogICAgIiIiCiAgICBBbiBvYmplY3Qgd2hpY2ggaGFuZGxlcyB0aGUgZGVjb21waWxhdGlvbiBvZiByZW5weSB0ZXN0Y2FzZSBzdGF0ZW1lbnRzCiAgICAiIiIKCiAgICAjIFRoaXMgZGljdGlvbmFyeSBpcyBhIG1hcHBpbmcgb2YgQ2xhc3M6IHVuYm91bmRfbWV0aG9kLCB3aGljaCBpcyB1c2VkIHRvIGRldGVybWluZQogICAgIyB3aGF0IG1ldGhvZCB0byBjYWxsIGZvciB3aGljaCB0ZXN0YXN0IGNsYXNzCiAgICBkaXNwYXRjaCA9IERpc3BhdGNoZXIoKQoKICAgIGRlZiBwcmludF9ub2RlKHNlbGYsIGFzdCk6CiAgICAgICAgaWYgaGFzYXR0cihhc3QsICdsaW5lbnVtYmVyJyk6CiAgICAgICAgICAgIHNlbGYuYWR2YW5jZV90b19saW5lKGFzdC5saW5lbnVtYmVyKQogICAgICAgIHNlbGYuZGlzcGF0Y2guZ2V0KHR5cGUoYXN0KSwgdHlwZShzZWxmKS5wcmludF91bmtub3duKShzZWxmLCBhc3QpCgogICAgQGRpc3BhdGNoKHRlc3Rhc3QuUHl0aG9uKQogICAgZGVmIHByaW50X3B5dGhvbihzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBjb2RlID0gYXN0LmNvZGUuc291cmNlCiAgICAgICAgaWYgY29kZVswXSA9PSAnXG4nOgogICAgICAgICAgICBzZWxmLndyaXRlKCJweXRob246IikKICAgICAgICAgICAgd2l0aCBzZWxmLmluY3JlYXNlX2luZGVudCgpOgogICAgICAgICAgICAgICAgc2VsZi53cml0ZV9saW5lcyhzcGxpdF9sb2dpY2FsX2xpbmVzKGNvZGVbMTpdKSkKICAgICAgICBlbHNlOgogICAgICAgICAgICBzZWxmLndyaXRlKGYnJCB7Y29kZX0nKQoKICAgIEBkaXNwYXRjaCh0ZXN0YXN0LklmKQogICAgZGVmIHByaW50X2lmKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoZidpZiB7YXN0LmNvbmRpdGlvbn06JykKICAgICAgICBzZWxmLnByaW50X25vZGVzKGFzdC5ibG9jaywgZXh0cmFfaW5kZW50PTEpCgogICAgQGRpc3BhdGNoKHRlc3Rhc3QuQXNzZXJ0KQogICAgZGVmIHByaW50X2Fzc2VydChzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKGYnYXNzZXJ0IHthc3QuZXhwcn0nKQoKICAgIEBkaXNwYXRjaCh0ZXN0YXN0Lkp1bXApCiAgICBkZWYgcHJpbnRfanVtcChzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKGYnanVtcCB7YXN0LnRhcmdldH0nKQoKICAgIEBkaXNwYXRjaCh0ZXN0YXN0LkNhbGwpCiAgICBkZWYgcHJpbnRfY2FsbChzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKGYnY2FsbCB7YXN0LnRhcmdldH0nKQoKICAgIEBkaXNwYXRjaCh0ZXN0YXN0LkFjdGlvbikKICAgIGRlZiBwcmludF9hY3Rpb24oc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZShmJ3J1biB7YXN0LmV4cHJ9JykKCiAgICBAZGlzcGF0Y2godGVzdGFzdC5QYXVzZSkKICAgIGRlZiBwcmludF9wYXVzZShzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBzZWxmLndyaXRlKGYncGF1c2Uge2FzdC5leHByfScpCgogICAgQGRpc3BhdGNoKHRlc3Rhc3QuTGFiZWwpCiAgICBkZWYgcHJpbnRfbGFiZWwoc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgc2VsZi53cml0ZShmJ2xhYmVsIHthc3QubmFtZX0nKQoKICAgIEBkaXNwYXRjaCh0ZXN0YXN0LlR5cGUpCiAgICBkZWYgcHJpbnRfdHlwZShzZWxmLCBhc3QpOgogICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICBpZiBsZW4oYXN0LmtleXNbMF0pID09IDE6CiAgICAgICAgICAgIHNlbGYud3JpdGUoZid0eXBlICJ7c3RyaW5nX2VzY2FwZSgiIi5qb2luKGFzdC5rZXlzKSl9IicpCiAgICAgICAgZWxzZToKICAgICAgICAgICAgc2VsZi53cml0ZShmJ3R5cGUge2FzdC5rZXlzWzBdfScpCiAgICAgICAgaWYgYXN0LnBhdHRlcm4gaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHNlbGYud3JpdGUoZicgcGF0dGVybiAie3N0cmluZ19lc2NhcGUoYXN0LnBhdHRlcm4pfSInKQogICAgICAgIGlmIGhhc2F0dHIoYXN0LCAncG9zaXRpb24nKSBhbmQgYXN0LnBvc2l0aW9uIGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKGYnIHBvcyB7YXN0LnBvc2l0aW9ufScpCgogICAgQGRpc3BhdGNoKHRlc3Rhc3QuRHJhZykKICAgIGRlZiBwcmludF9kcmFnKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoZidkcmFnIHthc3QucG9pbnRzfScpCiAgICAgICAgaWYgYXN0LmJ1dHRvbiAhPSAxOgogICAgICAgICAgICBzZWxmLndyaXRlKGYnIGJ1dHRvbiB7YXN0LmJ1dHRvbn0nKQogICAgICAgIGlmIGFzdC5wYXR0ZXJuIGlzIG5vdCBOb25lOgogICAgICAgICAgICBzZWxmLndyaXRlKGYnIHBhdHRlcm4gIntzdHJpbgAAAADJcslyZ19lc2NhcGUoYXN0LnBhdHRlcm4pfSInKQogICAgICAgIGlmIGFzdC5zdGVwcyAhPSAxMDoKICAgICAgICAgICAgc2VsZi53cml0ZShmJyBzdGVwcyB7YXN0LnN0ZXBzfScpCgogICAgQGRpc3BhdGNoKHRlc3Rhc3QuTW92ZSkKICAgIGRlZiBwcmludF9tb3ZlKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoZidtb3ZlIHthc3QucG9zaXRpb259JykKICAgICAgICBpZiBhc3QucGF0dGVybiBpcyBub3QgTm9uZToKICAgICAgICAgICAgc2VsZi53cml0ZShmJyBwYXR0ZXJuICJ7c3RyaW5nX2VzY2FwZShhc3QucGF0dGVybil9IicpCgogICAgQGRpc3BhdGNoKHRlc3Rhc3QuQ2xpY2spCiAgICBkZWYgcHJpbnRfY2xpY2soc2VsZiwgYXN0KToKICAgICAgICBzZWxmLmluZGVudCgpCiAgICAgICAgaWYgYXN0LnBhdHRlcm4gaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHNlbGYud3JpdGUoZicie3N0cmluZ19lc2NhcGUoYXN0LnBhdHRlcm4pfSInKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHNlbGYud3JpdGUoImNsaWNrIikKICAgICAgICBpZiBoYXNhdHRyKGFzdCwgJ2J1dHRvbicpIGFuZCBhc3QuYnV0dG9uICE9IDE6CiAgICAgICAgICAgIHNlbGYud3JpdGUoZicgYnV0dG9uIHthc3QuYnV0dG9ufScpCiAgICAgICAgaWYgaGFzYXR0cihhc3QsICdwb3NpdGlvbicpIGFuZCBhc3QucG9zaXRpb24gaXMgbm90IE5vbmU6CiAgICAgICAgICAgIHNlbGYud3JpdGUoZicgcG9zIHthc3QucG9zaXRpb259JykKICAgICAgICBpZiBoYXNhdHRyKGFzdCwgJ2Fsd2F5cycpIGFuZCBhc3QuYWx3YXlzOgogICAgICAgICAgICBzZWxmLndyaXRlKCIgYWx3YXlzIikKCiAgICBAZGlzcGF0Y2godGVzdGFzdC5TY3JvbGwpCiAgICBkZWYgcHJpbnRfc2Nyb2xsKHNlbGYsIGFzdCk6CiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoZidzY3JvbGwgIntzdHJpbmdfZXNjYXBlKGFzdC5wYXR0ZXJuKX0iJykKCiAgICBAZGlzcGF0Y2godGVzdGFzdC5VbnRpbCkKICAgIGRlZiBwcmludF91bnRpbChzZWxmLCBhc3QpOgogICAgICAgIGlmIGhhc2F0dHIoYXN0LnJpZ2h0LCAnbGluZW51bWJlcicpOgogICAgICAgICAgICAjIFdlIGRvbid0IGhhdmUgb3VyIG93biBsaW5lIG51bWJlciwgYW5kIGl0J3Mgbm90IGd1YXJhbnRlZWQgdGhhdCBsZWZ0IGhhcyBhIGxpbmUKICAgICAgICAgICAgIyBudW1iZXIuIEdvIHRvIHJpZ2h0J3MgbGluZSBudW1iZXIgbm93IHNpbmNlIHdlIGNhbid0IGdvIHRvIGl0IGFmdGVyIHdlIHByaW50CiAgICAgICAgICAgICMgbGVmdC4KICAgICAgICAgICAgc2VsZi5hZHZhbmNlX3RvX2xpbmUoYXN0LnJpZ2h0LmxpbmVudW1iZXIpCiAg"
        <nul set /p="ICAgICAgc2VsZi5wcmludF9ub2RlKGFzdC5sZWZ0KQogICAgICAgIHNlbGYud3JpdGUoIiB1bnRpbCAiKQogICAgICAgIHNlbGYuc2tpcF9pbmRlbnRfdW50aWxfd3JpdGUgPSBUcnVlCiAgICAgICAgc2VsZi5wcmludF9ub2RlKGFzdC5yaWdodCkKIyBDb3B5cmlnaHQgKGMpIDIwMTYgSmFja21jYmFybgojCiMgUGVybWlzc2lvbiBpcyBoZXJlYnkgZ3JhbnRlZCwgZnJlZSBvZiBjaGFyZ2UsIHRvIGFueSBwZXJzb24gb2J0YWluaW5nIGEgY29weQojIG9mIHRoaXMgc29mdHdhcmUgYW5kIGFzc29jaWF0ZWQgZG9jdW1lbnRhdGlvbiBmaWxlcyAodGhlICJTb2Z0d2FyZSIpLCB0byBkZWFsCiMgaW4gdGhlIFNvZnR3YXJlIHdpdGhvdXQgcmVzdHJpY3Rpb24sIGluY2x1ZGluZyB3aXRob3V0IGxpbWl0YXRpb24gdGhlIHJpZ2h0cwojIHRvIHVzZSwgY29weSwgbW9kaWZ5LCBtZXJnZSwgcHVibGlzaCwgZGlzdHJpYnV0ZSwgc3VibGljZW5zZSwgYW5kL29yIHNlbGwKIyBjb3BpZXMgb2YgdGhlIFNvZnR3YXJlLCBhbmQgdG8gcGVybWl0IHBlcnNvbnMgdG8gd2hvbSB0aGUgU29mdHdhcmUgaXMKIyBmdXJuaXNoZWQgdG8gZG8gc28sIHN1YmplY3QgdG8gdGhlIGZvbGxvd2luZyBjb25kaXRpb25zOgojCiMgVGhlIGFib3ZlIGNvcHlyaWdodCBub3RpY2UgYW5kIHRoaXMgcGVybWlzc2lvbiBub3RpY2Ugc2hhbGwgYmUgaW5jbHVkZWQgaW4KIyBhbGwgY29waWVzIG9yIHN1YnN0YW50aWFsIHBvcnRpb25zIG9mIHRoZSBTb2Z0d2FyZS4KIwojIFRIRSBTT0ZUV0FSRSBJUyBQUk9WSURFRCAiQVMgSVMiLCBXSVRIT1VUIFdBUlJBTlRZIE9GIEFOWSBLSU5ELCBFWFBSRVNTIE9SCiMgSU1QTElFRCwgSU5DTFVESU5HIEJVVCBOT1QgTElNSVRFRCBUTyBUSEUgV0FSUkFOVElFUyBPRiBNRVJDSEFOVEFCSUxJVFksCiMgRklUTkVTUyBGT1IgQSBQQVJUSUNVTEFSIFBVUlBPU0UgQU5EIE5PTklORlJJTkdFTUVOVC4gSU4gTk8gRVZFTlQgU0hBTEwgVEhFCiMgQVVUSE9SUyBPUiBDT1BZUklHSFQgSE9MREVSUyBCRSBMSUFCTEUgRk9SIEFOWSBDTEFJTSwgREFNQUdFUyBPUiBPVEhFUgojIExJQUJJTElUWSwgV0hFVEhFUiBJTiBBTiBBQ1RJT04gT0YgQ09OVFJBQ1QsIFRPUlQgT1IgT1RIRVJXSVNFLCBBUklTSU5HIEZST00sCiMgT1VUIE9GIE9SIElOIENPTk5FQ1RJT04gV0lUSCBUSEUgU09GVFdBUkUgT1IgVEhFIFVTRSBPUiBPVEhFUiBERUFMSU5HUyBJTiBUSEUKIyBTT0ZUV0FSRS4KCmZyb20gLnV0aWwgaW1wb3J0IHNheV9nZXRfY29kZQppbXBvcnQgcmVucHkKCmltcG9ydCBoYXNobGliCmZyb20gY29weSBpbXBvcnQgY29weQoKY2xhc3MgVHJhbnNsYXRvcjoKICAgIGRlZiBfX2luaXRfXyhzZWxmLCBsYW5ndWFnZSwgc2F2aW5nX3RyYW5zbGF0aW9ucz1GYWxzZSk6CiAgICAgICAgc2VsZi5sYW5ndWFnZSA9IGxhbmd1YWdlCiAgICAgICAgc2VsZi5zYXZpbmdfdHJhbnNsYXRpb25zID0gc2F2aW5nX3RyYW5zbGF0aW9ucwogICAgICAgIHNlbGYuc3RyaW5ncyA9IHt9CiAgICAgICAgc2VsZi5kaWFsb2d1ZSA9IHt9CiAgICAgICAgc2VsZi5pZGVudGlmaWVycyA9IHNldCgpCiAgICAgICAgc2VsZi5hbHRlcm5hdGUgPSBOb25lCgogICAgIyBBZGFwdGVkIGZyb20gUmVuJ1B5J3MgUmVzdHJ1Y3R1cmVyLnVuaXF1ZV9pZGVudGlmaWVyCiAgICBkZWYgdW5pcXVlX2lkZW50aWZpZXIoc2VsZiwgbGFiZWwsIGRpZ2VzdCk6CiAgICAgICAgaWYgbGFiZWwgaXMgTm9uZToKICAgICAgICAgICAgYmFzZSA9IGRpZ2VzdAogICAgICAgIGVsc2U6CiAgICAgICAgICAgIGJhc2UgPSBsYWJlbC5yZXBsYWNlKCIuIiwgIl8iKSArICJfIiArIGRpZ2VzdAoKICAgICAgICBpID0gMAogICAgICAgIHN1ZmZpeCA9ICIiCgogICAgICAgIHdoaWxlIFRydWU6CgogICAgICAgICAgICBpZGVudGlmaWVyID0gYmFzZSArIHN1ZmZpeAoKICAgICAgICAgICAgaWYgaWRlbnRpZmllciBub3QgaW4gc2VsZi5pZGVudGlmaWVyczoKICAgICAgICAgICAgICAgIGJyZWFrCgogICAgICAgICAgICBpICs9IDEKICAgICAgICAgICAgc3VmZml4ID0gZidfe2l9JwoKICAgICAgICByZXR1cm4gaWRlbnRpZmllcgoKICAgICMgQWRhcHRlZCBmcm9tIFJlbidQeSdzIFJlc3RydWN0dXJlci5jcmVhdGVfdHJhbnNsYXRlCiAgICBkZWYgY3JlYXRlX3RyYW5zbGF0ZShzZWxmLCBibG9jayk6CiAgICAgICAgaWYgc2VsZi5zYXZpbmdfdHJhbnNsYXRpb25zOgogICAgICAgICAgICByZXR1cm4gW10gICMgRG9lc24ndCBtYXR0ZXIsIHNpbmNlIHdlJ3JlIHRocm93aW5nIHRoaXMgYXdheSBpbiB0aGlzIGNhc2UKCiAgICAgICAgbWQ1ID0gaGFzaGxpYi5tZDUoKQoKICAgICAgICBmb3IgaSBpbiBibG9jazoKICAgICAgICAgICAgaWYgaXNpbnN0YW5jZShpLCByZW5weS5hc3QuU2F5KToKICAgICAgICAgICAgICAgIGNvZGUgPSBzYXlfZ2V0X2NvZGUoaSkKICAgICAgICAgICAgZWxpZiBpc2luc3RhbmNlKGksIHJlbnB5LmFzdC5Vc2VyU3RhdGVtZW50KToKICAgICAgICAgICAgICAgIGNvZGUgPSBpLmxpbmUKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIHJhaXNlIEV4Y2VwdGlvbihmJ0RvblwndCBrbm93IGhvdyB0byBnZXQgY2Fub25pY2FsIGNvZGUgZm9yIGEge3R5cGUoaSkhc30nKQogICAgICAgICAgICBtZDUudXBkYXRlKGNvZGUuZW5jb2RlKCJ1dGYtOCIpICsgYiJcclxuIikKCiAgICAgICAgZGlnZXN0ID0gbWQ1LmhleGRpZ2VzdCgpWzo4XQoKICAgICAgICBpZGVudGlmaWVyID0gc2VsZi51bmlxdWVfaWRlbnRpZmllcihzZWxmLmxhYmVsLCBkaWdlc3QpCiAgICAgICAgc2VsZi5pZGVudGlmaWVycy5hZGQoaWRlbnRpZmllcikKCiAgICAgICAgaWYgc2VsZi5hbHRlcm5hdGUgaXMgbm90IE5vbmU6CiAgICAgICAgICAgIGFsdGVybmF0ZSA9IHNlbGYudW5pcXVlX2lkZW50aWZpZXIoc2VsZi5hbHRlcm5hdGUsIGRpZ2VzdCkKICAgICAgICAgICAgc2VsZi5pZGVudGlmaWVycy5hZGQoYWx0ZXJuYXRlKQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIGFsdGVybmF0ZSA9IE5vbmUKCiAgICAgICAgdHJhbnNsYXRlZF9ibG9jayA9IHNlbGYuZGlhbG9ndWUuZ2V0KGlkZW50aWZpZXIpCiAgICAgICAgaWYgKHRyYW5zbGF0ZWRfYmxvY2sgaXMgTm9uZSkgYW5kIGFsdGVybmF0ZToKICAgICAgICAgICAgdHJhbnNsYXRlZF9ibG9jayA9IHNlbGYuZGlhbG9ndWUuZ2V0KGFsdGVybmF0ZSkKICAgICAgICBpZiB0cmFuc2xhdGVkX2Jsb2NrIGlzIE5vbmU6CiAgICAgICAgICAgIHJldHVybiBibG9jawoKICAgICAgICBuZXdfYmxvY2sgPSBbXQogICAgICAgIG9sZF9saW5lbnVtYmVyID0gYmxvY2tbMF0ubGluZW51bWJlcgogICAgICAgIGZvciBhc3QgaW4gdHJhbnNsYXRlZF9ibG9jazoKICAgICAgICAgICAgbmV3X2FzdCA9IGNvcHkoYXN0KQogICAgICAgICAgICBuZXdfYXN0LmxpbmVudW1iZXIgPSBvbGRfbGluZW51bWJlcgogICAgICAgICAgICBuZXdfYmxvY2suYXBwZW5kKG5ld19hc3QpCiAgICAgICAgcmV0dXJuIG5ld19ibG9jawoKICAgIGRlZiB3YWxrKHNlbGYsIGFzdCwgZik6CiAgICAgICAgaWYgaXNpbnN0YW5jZSgKICAgICAgICAgICAgYXN0LCAocmVucHkuYXN0LkluaXQsIHJlbnB5LmFzdC5MYWJlbCwgcmVucHkuYXN0LldoaWxlLCByZW5weS5hc3QuVHJhbnNsYXRlLAogICAgICAgICAgICAgICAgICByZW5weS5hc3QuVHJhbnNsYXRlQmxvY2spKToKICAgICAgICAgICAgZihhc3QuYmxvY2spCiAgICAgICAgZWxpZiBpc2luc3RhbmNlKGFzdCwgcmVucHkuYXN0Lk1lbnUpOgogICAgICAgICAgICBmb3IgaSBpbiBhc3QuaXRlbXM6CiAgICAgICAgICAgICAgICBpZiBpWzJdIGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgICAgIGYoaVsyXSkKICAgICAgICBlbGlmIGlzaW5zdGFuY2UoYXN0LCByZW5weS5hc3QuSWYpOgogICAgICAgICAgICBmb3IgaSBpbiBhc3QuZW50cmllczoKICAgICAgICAgICAgICAgIGYoaVsxXSkKCiAgICAjIEFkYXB0ZWQgZnJvbSBSZW4nUHkncyBSZXN0cnVjdHVyZXIuY2FsbGJhY2sKICAgIGRlZiB0cmFuc2xhdGVfZGlhbG9ndWUoc2VsZiwgY2hpbGRyZW4pOgogICAgICAgIG5ld19jaGlsZHJlbiA9IFtdCiAgICAgICAgZ3JvdXAgPSBbXQoKICAgICAgICBmb3IgaSBpbiBjaGlsZHJlbjoKCiAgICAgICAgICAgIGlmIGlzaW5zdGFuY2UoaSwgcmVucHkuYXN0LkxhYmVsKToKICAgICAgICAgICAgICAgIGlmIG5vdCAoaGFzYXR0cihpLCAnaGlkZScpIGFuZCBpLmhpZGUpOgogICAgICAgICAgICAgICAgICAgIGlmIGkubmFtZS5zdGFydHN3aXRoKCJfIik6CiAgICAgICAgICAgICAgICAgICAgICAgIHNlbGYuYWx0ZXJuYXRlID0gaS5uYW1lCiAgICAgICAgICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgICAgICAgICAgc2VsZi5sYWJlbCA9IGkubmFtZQogICAgICAgICAgICAgICAgICAgICAgICBzZWxmLmFsdGVybmF0ZSA9IE5vbmUKCiAgICAgICAgICAgIGlmIHNlbGYuc2F2aW5nX3RyYW5zbGF0aW9ucyBhbmQgaXNpbnN0YW5jZSgKICAgICAgICAgICAgICAgICAgICBpLCByZW5weS5hc3QuVHJhbnNsYXRlU3RyaW5nKSBhbmQgaS5sYW5ndWFnZSA9PSBzZWxmLmxhbmd1YWdlOgogICAgICAgICAgICAgICAgc2VsZi5zdHJpbmdzW2kub2xkXSA9IGkubmV3CgogICAgICAgICAgICBpZiBub3QgaXNpbnN0YW5jZShpLCByZW5weS5hc3QuVHJhbnNsYXRlKToKICAgICAgICAgICAgICAgIHNlbGYud2FsayhpLCBzZWxmLnRyYW5zbGF0ZV9kaWFsb2d1ZSkKICAgICAgICAgICAgZWxpZiBzZWxmLnNhdmluZ190cmFuc2xhdGlvbnMgYW5kIGkubGFuZ3VhZ2UgPT0gc2VsZi5sYW5ndWFnZToKICAgICAgICAgICAgICAgIHNlbGYuZGlhbG9ndWVbaS5pZGVudGlmaWVyXSA9IGkuYmxvY2sKICAgICAgICAgICAgICAgIGlmIGhhc2F0dHIoaSwgJ2FsdGVybmF0ZScpIGFuZCBpLmFsdGVybmF0ZSBpcyBub3QgTm9uZToKICAgICAgICAgICAgICAgICAgICBzZWxmLmRpYWxvZ3VlW2kuYWx0ZXJuYXRlXSA9IGkuYmxvY2sKCiAgICAgICAgICAgIGlmIGlzaW5zdGFuY2UoaSwgcmVucHkuYXN0LlNheSk6CiAgICAgICAgICAgICAgICBncm91cC5hcHBlbmQoaSkKICAgICAgICAgICAgICAgIHRsID0gc2VsZi5jcmVhdGVfdHJhbnNsYXRlKGdyb3VwKQogICAgICAgICAgICAgICAgbmV3X2NoaWxkcmVuLmV4dGVuZCh0bCkKICAgICAgICAgICAgICAgIGdyb3VwID0gW10KCiAgICAgICAgICAgIGVsaWYgaGFzYXR0cihpLCAndHJhbnNsYXRhYmxlJykgYW5kIGkudHJhbnNsYXRhYmxlOgogICAgICAgICAgICAgICAgZ3JvdXAuYXBwZW5kKGkpCgogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgaWYgZ3JvdXA6CiAgICAgICAgICAgICAgICAgICAgdGwgPSBzZWxmLmNyZWF0ZV90cmFuc2xhdGUoZ3JvdXApCiAgICAgICAgICAgICAgICAgICAgbmV3X2NoaWxkcmVuLmV4dGVuZCh0bCkKICAgICAgICAgICAgICAgICAgICBncm91cCA9IFtdCgogICAgICAgICAgICAgICAgbmV3X2NoaWxkcmVuLmFwcGVuZChpKQoKICAgICAgICBpZiBncm91cDoKICAgICAgICAgICAgbm9kZXMgPSBzZWxmLmNyZWF0ZV90cmFuc2xhdGUoZ3JvdXApCiAgICAgICAgICAgIG5ld19jaGlsZHJlbi5leHRlbmQobm9kZXMpCiAgICAgICAgICAgIGdyb3VwID0gW10KCiAgICAgICAgY2hpbGRyZW5bOl0gPSBuZXdfY2hpbGRyZW4KIyBDb3B5cmlnaHQgKGMpIDIwMTQtMjAyNCBD"
        <nul set /p="ZW5zb3JlZFVzZXJuYW1lLCBKYWNrbWNiYXJuCiMKIyBQZXJtaXNzaW9uIGlzIGhlcmVieSBncmFudGVkLCBmcmVlIG9mIGNoYXJnZSwgdG8gYW55IHBlcnNvbiBvYnRhaW5pbmcgYSBjb3B5CiMgb2YgdGhpcyBzb2Z0d2FyZSBhbmQgYXNzb2NpYXRlZCBkb2N1bWVudGF0aW9uIGZpbGVzICh0aGUgIlNvZnR3YXJlJyksIHRvIGRlYWwKIyBpbiB0aGUgU29mdHdhcmUgd2l0aG91dCByZXN0cmljdGlvbiwgaW5jbHVkaW5nIHdpdGhvdXQgbGltaXRhdGlvbiB0aGUgcmlnaHRzCiMgdG8gdXNlLCBjb3B5LCBtb2RpZnksIG1lcmdlLCBwdWJsaXNoLCBkaXN0cmlidXRlLCBzdWJsaWNlbnNlLCBhbmQvb3Igc2VsbAojIGNvcGllcyBvZiB0aGUgU29mdHdhcmUsIGFuZCB0byBwZXJtaXQgcGVyc29ucyB0byB3aG9tIHRoZSBTb2Z0d2FyZSBpcwojIGZ1cm5pc2hlZCB0byBkbyBzbywgc3ViamVjdCB0byB0aGUgZm9sbG93aW5nIGNvbmRpdGlvbnM6CiMKIyBUaGUgYWJvdmUgY29weXJpZ2h0IG5vdGljZSBhbmQgdGhpcyBwZXJtaXNzaW9uIG5vdGljZSBzaGFsbCBiZSBpbmNsdWRlZCBpbgojIGFsbCBjb3BpZXMgb3Igc3Vic3RhbnRpYWwgcG9ydGlvbnMgb2YgdGhlIFNvZnR3YXJlLgojCiMgVEhFIFNPRlRXQVJFIElTIFBST1ZJREVEICJBUyBJUyIsIFdJVEhPVVQgV0FSUkFOVFkgT0YgQU5ZIEtJTkQsIEVYUFJFU1MgT1IKIyBJTVBMSUVELCBJTkNMVURJTkcgQlVUIE5PVCBMSU1JVEVEIFRPIFRIRSBXQVJSQU5USUVTIE9GIE1FUkNIQU5UQUJJTElUWSwKIyBGSVRORVNTIEZPUiBBIFBBUlRJQ1VMQVIgUFVSUE9TRSBBTkQgTk9OSU5GUklOR0VNRU5ULiBJTiBOTyBFVkVOVCBTSEFMTCBUSEUKIyBBVVRIT1JTIE9SIENPUFlSSUdIVCBIT0xERVJTIEJFIExJQUJMRSBGT1IgQU5ZIENMQUlNLCBEQU1BR0VTIE9SIE9USEVSCiMgTElBQklMSVRZLCBXSEVUSEVSIElOIEFOIEFDVElPTiBPRiBDT05UUkFDVCwgVE9SVCBPUiBPVEhFUldJU0UsIEFSSVNJTkcgRlJPTSwKIyBPVVQgT0YgT1IgSU4gQ09OTkVDVElPTiBXSVRIIFRIRSBTT0ZUV0FSRSBPUiBUSEUgVVNFIE9SIE9USEVSIERFQUxJTkdTIElOIFRIRQojIFNPRlRXQVJFLgoKCmltcG9ydCBzeXMKaW1wb3J0IHJlCmZyb20gaW8gaW1wb3J0IFN0cmluZ0lPCmZyb20gY29udGV4dGxpYiBpbXBvcnQgY29udGV4dG1hbmFnZXIKCgpjbGFzcyBPcHRpb25CYXNlOgogICAgZGVmIF9faW5pdF9fKHNlbGYsIGluZGVudGF0aW9uPSIgICAgIiwgbG9nPU5vbmUpOgogICAgICAgIHNlbGYuaW5kZW50YXRpb24gPSBpbmRlbnRhdGlvbgogICAgICAgIHNlbGYubG9nID0gW10gaWYgbG9nIGlzIE5vbmUgZWxzZSBsb2cKCgpjbGFzcyBEZWNvbXBpbGVyQmFzZToKICAgIGRlZiBfX2luaXRfXyhzZWxmLCBvdXRfZmlsZT1Ob25lLCBvcHRpb25zPU9wdGlvbkJhc2UoKSk6CiAgICAgICAgIyB0aGUgZmlsZSBvYmplY3QgdGhhdCB0aGUgZGVjb21waWxlciBvdXRwdXRzIHRvCiAgICAgICAgc2VsZi5vdXRfZmlsZSA9IG91dF9maWxlIG9yIHN5cy5zdGRvdXQKICAgICAgICAjIERlY29tcGlsYXRpb24gb3B0aW9ucwogICAgICAgIHNlbGYub3B0aW9ucyA9IG9wdGlvbnMKICAgICAgICAjIHRoZSBzdHJpbmcgd2UgdXNlIGZvciBpbmRlbnRhdGlvbgogICAgICAgIHNlbGYuaW5kZW50YXRpb24gPSBvcHRpb25zLmluZGVudGF0aW9uCgoKICAgICAgICAjIHByb3BlcnRpZXMgdXNlZCBmb3Iga2VlcGluZyB0cmFjayBvZiB3aGVyZSB3ZSBhcmUKICAgICAgICAjIHRoZSBjdXJyZW50IGxpbmUgd2UncmUgd3JpdGluZy4KICAgICAgICBzZWxmLmxpbmVudW1iZXIgPSAwCiAgICAgICAgIyB0aGUgaW5kZW50YXRpb24gbGV2ZWwgd2UncmUgYXQKICAgICAgICBzZWxmLmluZGVudF9sZXZlbCA9IDAKICAgICAgICAjIGEgYm9vbGVhbiB0aGF0IGNhbiBiZSBzZXQgdG8gbWFrZSB0aGUgbmV4dCBjYWxsIHRvIGluZGVudCgpIG5vdCBpbnNlcnQgYSBuZXdsaW5lIGFuZAogICAgICAgICMgaW5kZW50IHVzZWZ1bCB3aGVuIGEgY2hpbGQgbm9kZSBjYW4gY29udGludWUgb24gdGhlIHNhbWUgbGluZSBhcyB0aGUgcGFyZW50IG5vZGUKICAgICAgICAjIGFkdmFuY2VfdG9fbGluZSB3aWxsIGFsc28gY2FuY2VsIHRoaXMgaWYgaXQgY2hhbmdlcyB0aGUgbGluZW5vCiAgICAgICAgc2VsZi5za2lwX2luZGVudF91bnRpbF93cml0ZSA9IEZhbHNlCgogICAgICAgICMgcHJvcGVydGllcyB1c2VkIGZvciBrZWVwaW5nIHRyYWNrIHdoYXQgbGV2ZWwgb2YgYmxvY2sgd2UncmUgaW4KICAgICAgICBzZWxmLmJsb2NrX3N0YWNrID0gW10KICAgICAgICBzZWxmLmluZGV4X3N0YWNrID0gW10KCiAgICAgICAgIyBzdG9yYWdlIGZvciBhbnkgc3R1ZmYgdGhhdCBjYW4gYmUgZW1pdHRlZCB3aGVuZXZlciB3ZSBoYXZlIGEgYmxhbmsgbGluZQogICAgICAgIHNlbGYuYmxhbmtfbGluZV9xdWV1ZSA9IFtdCgogICAgZGVmIGR1bXAoc2VsZiwgYXN0LCBpbmRlbnRfbGV2ZWw9MCwgbGluZW51bWJlcj0xLCBza2lwX2luZGVudF91bnRpbF93cml0ZT1GYWxzZSk6CiAgICAgICAgIiIiCiAgICAgICAgV3JpdGUgdGhlIGRlY29tcGlsZWQgcmVwcmVzZW50YXRpb24gb2YgYGFzdGAgaW50byB0aGUgb3BlbmVkIGZpbGUgZ2l2ZW4gaW4gdGhlIGNvbnN0cnVjdG9yCiAgICAgICAgIiIiCiAgICAgICAgc2VsZi5pbmRlbnRfbGV2ZWwgPSBpbmRlbnRfbGV2ZWwKICAgICAgICBzZWxmLmxpbmVudW1iZXIgPSBsaW5lbnVtYmVyCiAgICAgICAgc2VsZi5za2lwX2luZGVudF91bnRpbF93cml0ZSA9IHNraXBfaW5kZW50X3VudGlsX3dyaXRlCiAgICAgICAgaWYgbm90IGlzaW5zdGFuY2UoYXN0LCAodHVwbGUsIGxpc3QpKToKICAgICAgICAgICAgYXN0ID0gW2FzdF0KICAgICAgICBzZWxmLnByaW50X25vZGVzKGFzdCkKICAgICAgICByZXR1cm4gc2VsZi5saW5lbnVtYmVyCgogICAgQGNvbnRleHRtYW5hZ2VyCiAgICBkZWYgaW5jcmVhc2VfaW5kZW50KHNlbGYsIGFtb3VudD0xKToKICAgICAgICBzZWxmLmluZGVudF9sZXZlbCArPSBhbW91bnQKICAgICAgICB0cnk6CiAgICAgICAgICAgIHlpZWxkCiAgICAgICAgZmluYWxseToKICAgICAgICAgICAgc2VsZi5pbmRlbnRfbGV2ZWwgLT0gYW1vdW50CgogICAgZGVmIHdyaXRlKHNlbGYsIHN0cmluZyk6CiAgICAgICAgIiIiCiAgICAgICAgU2hvcnRoYW5kIG1ldGhvZCBmb3Igd3JpdGluZyBgc3RyaW5nYCB0byB0aGUgZmlsZQogICAgICAgICIiIgogICAgICAgIHN0cmluZyA9IHN0cihzdHJpbmcpCiAgICAgICAgc2VsZi5saW5lbnVtYmVyICs9IHN0cmluZy5jb3VudCgnXG4nKQogICAgICAgIHNlbGYuc2tpcF9pbmRlbnRfdW50aWxfd3JpdGUgPSBGYWxzZQogICAgICAgIHNlbGYub3V0X2ZpbGUud3JpdGUoc3RyaW5nKQoKICAgIGRlZiB3cml0ZV9saW5lcyhzZWxmLCBsaW5lcyk6CiAgICAgICAgIiIiCiAgICAgICAgV3JpdGUgZWFjaCBsaW5lIGluIGxpbmVzIHRvIHRoZSBmaWxlIHdpdGhvdXQgd3JpdGluZyB3aGl0ZXNwYWNlLW9ubHkgbGluZXMKICAgICAgICAiIiIKICAgICAgICBmb3IgbGluZSBpbiBsaW5lczoKICAgICAgICAgICAgaWYgbGluZSA9PSAnJzoKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUoJ1xuJykKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIHNlbGYuaW5kZW50KCkKICAgICAgICAgICAgICAgIHNlbGYud3JpdGUobGluZSkKCiAgICBkZWYgc2F2ZV9zdGF0ZShzZWxmKToKICAgICAgICAiIiIKICAgICAgICBTYXZlIG91ciBjdXJyZW50IHN0YXRlLgogICAgICAgICIiIgogICAgICAgIHN0YXRlID0gKHNlbGYub3V0X2ZpbGUsCiAgICAgICAgICAgICAgICAgc2VsZi5za2lwX2luZGVudF91bnRpbF93cml0ZSwKICAgICAgICAgICAgICAgICBzZWxmLmxpbmVudW1iZXIsCiAgICAgICAgICAgICAgICAgc2VsZi5ibG9ja19zdGFjaywKICAgICAgICAgICAgICAgICBzZWxmLmluZGV4X3N0YWNrLAogICAgICAgICAgICAgICAgIHNlbGYuaW5kZW50X2xldmVsLAogICAgICAgICAgICAgICAgIHNlbGYuYmxhbmtfbGluZV9xdWV1ZSkKICAgICAgICBzZWxmLm91dF9maWxlID0gU3RyaW5nSU8oKQogICAgICAgIHJldHVybiBzdGF0ZQoKICAgIGRlZiBjb21taXRfc3RhdGUoc2VsZiwgc3RhdGUpOgogICAgICAgICIiIgogICAgICAgIENvbW1pdCBjaGFuZ2VzIHNpbmNlIGEgc2F2ZWQgc3RhdGUuCiAgICAgICAgIiIiCiAgICAgICAgb3V0X2ZpbGUgPSBzdGF0ZVswXQogICAgICAgIG91dF9maWxlLndyaXRlKHNlbGYub3V0X2ZpbGUuZ2V0dmFsdWUoKSkKICAgICAgICBzZWxmLm91dF9maWxlID0gb3V0X2ZpbGUKCiAgICBkZWYgcm9sbGJhY2tfc3RhdGUoc2VsZiwgc3RhdGUpOgogICAgICAgICIiIgogICAgICAgIFJvbGwgYmFjayB0byBhIHNhdmVkIHN0YXRlLgogICAgICAgICIiIgogICAgICAgIChzZWxmLm91dF9maWxlLAogICAgICAgICBzZWxmLnNraXBfaW5kZW50X3VudGlsX3dyaXRlLAogICAgICAgICBzZWxmLmxpbmVudW1iZXIsCiAgICAgICAgIHNlbGYuYmxvY2tfc3RhY2ssCiAgICAgICAgIHNlbGYuaW5kZXhfc3RhY2ssCiAgICAgICAgIHNlbGYuaW5kZW50X2xldmVsLAogICAgICAgICBzZWxmLmJsYW5rX2xpbmVfcXVldWUpID0gc3RhdGUKCiAgICBkZWYgYWR2YW5jZV90b19saW5lKHNlbGYsIGxpbmVudW1iZXIpOgogICAgICAgICMgSWYgdGhlcmUgd2FzIGFueXRoaW5nIHRoYXQgd2Ugd2FudGVkIHRvIGRvIGFzIHNvb24gYXMgd2UgZm91bmQgYSBibGFuayBsaW5lLAogICAgICAgICMgdHJ5IHRvIGRvIGl0IG5vdy4KICAgICAgICBzZWxmLmJsYW5rX2xpbmVfcXVldWUgPSBbbSBmb3IgbSBpbiBzZWxmLmJsYW5rX2xpbmVfcXVldWUgaWYgbShsaW5lbnVtYmVyKV0KICAgICAgICBpZiBzZWxmLmxpbmVudW1iZXIgPCBsaW5lbnVtYmVyOgogICAgICAgICAgICAjIFN0b3Agb25lIGxpbmUgc2hvcnQsIHNpbmNlIHRoZSBjYWxsIHRvIGluZGVudCgpIHdpbGwgYWR2YW5jZSB0aGUgbGFzdCBsaW5lLgogICAgICAgICAgICAjIE5vdGUgdGhhdCBpZiBzZWxmLmxpbmVudW1iZXIgPT0gbGluZW51bWJlciAtIDEsIHRoaXMgd2lsbCB3cml0ZSB0aGUgZW1wdHkgc3RyaW5nLgogICAgICAgICAgICAjIFRoaXMgaXMgdG8gbWFrZSBzdXJlIHRoYXQgc2tpcF9pbmRlbnRfdW50aWxfd3JpdGUgaXMgY2xlYXJlZCBpbiB0aGF0IGNhc2UuCiAgICAgICAgICAgIHNlbGYud3JpdGUoIlxuIiAqIChsaW5lbnVtYmVyIC0gc2VsZi5saW5lbnVtYmVyIC0gMSkpCgogICAgZGVmIGRvX3doZW5fYmxhbmtfbGluZShzZWxmLCBtKToKICAgICAgICAiIiIKICAgICAgICBEbyBzb21ldGhpbmcgdGhlIG5leHQgdGltZSB3ZSBmaW5kIGEgYmxhbmsgbGluZS4gbSBzaG91bGQgYmUgYSBtZXRob2QgdGhhdCB0YWtlcyBvbmUKICAgICAgICBwYXJhbWV0ZXIgKHRoZSBsaW5lIHdlJ3JlIGFkdmFuY2luZyB0byksIGFuZCByZXR1cm5zIHdoZXRoZXIgb3Igbm90IGl0IG5lZWRzIHRvIHJ1bgogICAgICAgIGFnYWluLgogICAgICAgICIiIgogICAgICAgIHNlbGYuYmxhbmtfbGluZV9xdWV1ZS5hcHBlbmQobSkKCiAgICBkZWYgaW5kZW50KHNlbGYpOgogICAgICAgICIiIgogICAgICAgIFNob3J0aGFuZCBtZXRob2QgZm9yIHB1c2hpbmcgYSBuZXdsaW5lIGFuZCBpbmRlbnRpbmcgdG8gdGhlIHByb3BlciBpbmRlbnQgbGV2ZWwKICAgICAgICBTZXR0aW5nIHNraXBfaW5kZW50X3VudGlsX3dyaXRlIGNhdXNlcyBjYWxs"
        <nul set /p="cyB0byB0aGlzIG1ldGhvZCB0byBiZSBpZ25vcmVkIHVudGlsIHNvbWV0aGluZwogICAgICAgIGNhbGxzIHRoZSB3cml0ZSBtZXRob2QKICAgICAgICAiIiIKICAgICAgICBpZiBub3Qgc2VsZi5za2lwX2luZGVudF91bnRpbF93cml0ZToKICAgICAgICAgICAgc2VsZi53cml0ZSgnXG4nICsgc2VsZi5pbmRlbnRhdGlvbiAqIHNlbGYuaW5kZW50X2xldmVsKQoKICAgIGRlZiBwcmludF9ub2RlcyhzZWxmLCBhc3QsIGV4dHJhX2luZGVudD0wKToKICAgICAgICAjIFRoaXMgbm9kZSBpcyBhIGxpc3Qgb2Ygbm9kZXMKICAgICAgICAjIFByaW50IGV2ZXJ5IG5vZGUKICAgICAgICB3aXRoIHNlbGYuaW5jcmVhc2VfaW5kZW50KGV4dHJhX2luZGVudCk6CiAgICAgICAgICAgIHNlbGYuYmxvY2tfc3RhY2suYXBwZW5kKGFzdCkKICAgICAgICAgICAgc2VsZi5pbmRleF9zdGFjay5hcHBlbmQoMCkKCiAgICAgICAgICAgIGZvciBpLCBub2RlIGluIGVudW1lcmF0ZShhc3QpOgogICAgICAgICAgICAgICAgc2VsZi5pbmRleF9zdGFja1stMV0gPSBpCiAgICAgICAgICAgICAgICBzZWxmLnByaW50X25vZGUobm9kZSkKCiAgICAgICAgICAgIHNlbGYuYmxvY2tfc3RhY2sucG9wKCkKICAgICAgICAgICAgc2VsZi5pbmRleF9zdGFjay5wb3AoKQoKICAgIEBwcm9wZXJ0eQogICAgZGVmIGJsb2NrKHNlbGYpOgogICAgICAgIHJldHVybiBzZWxmLmJsb2NrX3N0YWNrWy0xXQoKICAgIEBwcm9wZXJ0eQogICAgZGVmIGluZGV4KHNlbGYpOgogICAgICAgIHJldHVybiBzZWxmLmluZGV4X3N0YWNrWy0xXQoKICAgIEBwcm9wZXJ0eQogICAgZGVmIHBhcmVudChzZWxmKToKICAgICAgICBpZiBsZW4oc2VsZi5ibG9ja19zdGFjaykgPCAyOgogICAgICAgICAgICByZXR1cm4gTm9uZQogICAgICAgIHJldHVybiBzZWxmLmJsb2NrX3N0YWNrWy0yXVtzZWxmLmluZGV4X3N0YWNrWy0yXV0KCiAgICBkZWYgcHJpbnRfZGVidWcoc2VsZiwgbWVzc2FnZSk6CiAgICAgICAgc2VsZi5vcHRpb25zLmxvZy5hcHBlbmQobWVzc2FnZSkKCiAgICBkZWYgd3JpdGVfZmFpbHVyZShzZWxmLCBtZXNzYWdlKToKICAgICAgICBzZWxmLnByaW50X2RlYnVnKG1lc3NhZ2UpCiAgICAgICAgc2VsZi5pbmRlbnQoKQogICAgICAgIHNlbGYud3JpdGUoZidwYXNzICMgPDw8Q09VTEQgTk9UIERFQ09NUElMRToge21lc3NhZ2V9Pj4+JykKCiAgICBkZWYgcHJpbnRfdW5rbm93bihzZWxmLCBhc3QpOgogICAgICAgICMgSWYgd2UgZW5jb3VudGVyIGEgcGxhY2Vob2xkZXIgbm90ZSwgcHJpbnQgYSB3YXJuaW5nIGFuZCBpbnNlcnQgYSBwbGFjZWhvbGRlcgogICAgICAgIHNlbGYud3JpdGVfZmFpbHVyZShmJ1Vua25vd24gQVNUIG5vZGU6IHt0eXBlKGFzdCkhc30nKQoKICAgIGRlZiBwcmludF9ub2RlKHNlbGYsIGFzdCk6CiAgICAgICAgcmFpc2UgTm90SW1wbGVtZW50ZWRFcnJvcigpCgpjbGFzcyBGaXJzdDoKICAgICMgQW4gb2Z0ZW4gdXNlZCBwYXR0ZXJuIGlzIHRoYXQgb24gdGhlIGZpcnN0IGl0ZW0KICAgICMgb2YgYSBsb29wIHNvbWV0aGluZyBzcGVjaWFsIGhhcyB0byBiZSBkb25lLiBUaGlzIGNsYXNzCiAgICAjIHByb3ZpZGVzIGFuIGVhc3kgb2JqZWN0IHdoaWNoIG9uIHRoZSBmaXJzdCBhY2Nlc3MKICAgICMgd2lsbCByZXR1cm4gVHJ1ZSwgYnV0IGFueSBzdWJzZXF1ZW50IGFjY2Vzc2VzIEZhbHNlCiAgICBkZWYgX19pbml0X18oc2VsZiwgeWVzX3ZhbHVlPVRydWUsIG5vX3ZhbHVlPUZhbHNlKToKICAgICAgICBzZWxmLnllc192YWx1ZSA9IHllc192YWx1ZQogICAgICAgIHNlbGYubm9fdmFsdWUgPSBub192YWx1ZQogICAgICAgIHNlbGYuZmlyc3QgPSBUcnVlCgogICAgZGVmIF9fY2FsbF9fKHNlbGYpOgogICAgICAgIGlmIHNlbGYuZmlyc3Q6CiAgICAgICAgICAgIHNlbGYuZmlyc3QgPSBGYWxzZQogICAgICAgICAgICByZXR1cm4gc2VsZi55ZXNfdmFsdWUKICAgICAgICBlbHNlOgogICAgICAgICAgICByZXR1cm4gc2VsZi5ub192YWx1ZQoKZGVmIHJlY29uc3RydWN0X3BhcmFtaW5mbyhwYXJhbWluZm8pOgogICAgaWYgcGFyYW1pbmZvIGlzIE5vbmU6CiAgICAgICAgcmV0dXJuICIiCgogICAgcnYgPSBbIigiXQogICAgc2VwID0gRmlyc3QoIiIsICIsICIpCgogICAgaWYgaGFzYXR0cihwYXJhbWluZm8sICdwb3NpdGlvbmFsX29ubHknKToKICAgICAgICAjIHJlbidweSA3LjUtNy42IGFuZCA4LjAtOC4xLCBhIHNsaWdodGx5IGNoYW5nZWQgdmFyaWFudCBvZiA3LjQgYW5kIGJlZm9yZQoKICAgICAgICBhbHJlYWR5X2FjY291bnRlZCA9IHNldChuYW1lIGZvciBuYW1lLCBkZWZhdWx0IGluIHBhcmFtaW5mby5wb3NpdGlvbmFsX29ubHkpCiAgICAgICAgYWxyZWFkeV9hY2NvdW50ZWQudXBkYXRlKG5hbWUgZm9yIG5hbWUsIGRlZmF1bHQgaW4gcGFyYW1pbmZvLmtleXdvcmRfb25seSkKICAgICAgICBvdGhlciA9IFsobmFtZSwgZGVmYXVsdCkKICAgICAgICAgICAgICAgICBmb3IgbmFtZSwgZGVmYXVsdCBpbiBwYXJhbWluZm8ucGFyYW1ldGVycwogICAgICAgICAgICAgICAgIGlmIG5hbWUgbm90IGluIGFscmVhZHlfYWNjb3VudGVkXQoKICAgICAgICBmb3IgbmFtZSwgZGVmYXVsdCBpbiBwYXJhbWluZm8ucG9zaXRpb25hbF9vbmx5OgogICAgICAgICAgICBydi5hcHBlbmQoc2VwKCkpCiAgICAgICAgICAgIHJ2LmFwcGVuZChuYW1lKQogICAgICAgICAgICBpZiBkZWZhdWx0IGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgcnYuYXBwZW5kKCI9IikKICAgICAgICAgICAgICAgIHJ2LmFwcGVuZChkZWZhdWx0KQoKICAgICAgICBpZiBwYXJhbWluZm8ucG9zaXRpb25hbF9vbmx5OgogICAgICAgICAgICBydi5hcHBlbmQoc2VwKCkpCiAgICAgICAgICAgIHJ2LmFwcGVuZCgnLycpCgogICAgICAgIGZvciBuYW1lLCBkZWZhdWx0IGluIG90aGVyOgogICAgICAgICAgICBydi5hcHBlbmQoc2VwKCkpCiAgICAgICAgICAgIHJ2LmFwcGVuZChuYW1lKQogICAgICAgICAgICBpZiBkZWZhdWx0IGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgcnYuYXBwZW5kKCI9IikKICAgICAgICAgICAgICAgIHJ2LmFwcGVuZChkZWZhdWx0KQoKICAgICAgICBpZiBwYXJhbWluZm8uZXh0cmFwb3M6CiAgICAgICAgICAgIHJ2LmFwcGVuZChzZXAoKSkKICAgICAgICAgICAgcnYuYXBwZW5kKCIqIikKICAgICAgICAgICAgcnYuYXBwZW5kKHBhcmFtaW5mby5leHRyYXBvcykKICAgICAgICBlbGlmIHBhcmFtaW5mby5rZXl3b3JkX29ubHk6CiAgICAgICAgICAgIHJ2LmFwcGVuZChzZXAoKSkKICAgICAgICAgICAgcnYuYXBwZW5kKCIqIikKCiAgICAgICAgZm9yIG5hbWUsIGRlZmF1bHQgaW4gcGFyYW1pbmZvLmtleXdvcmRfb25seToKICAgICAgICAgICAgcnYuYXBwZW5kKHNlcCgpKQogICAgICAgICAgICBydi5hcHBlbmQobmFtZSkKICAgICAgICAgICAgaWYgZGVmYXVsdCBpcyBub3QgTm9uZToKICAgICAgICAgICAgICAgIHJ2LmFwcGVuZCgiPSIpCiAgICAgICAgICAgICAgICBydi5hcHBlbmQoZGVmYXVsdCkKCiAgICAgICAgaWYgcGFyYW1pbmZvLmV4dHJha3c6CiAgICAgICAgICAgIHJ2LmFwcGVuZChzZXAoKSkKICAgICAgICAgICAgcnYuYXBwZW5kKCIqKiIpCiAgICAgICAgICAgIHJ2LmFwcGVuZChwYXJhbWluZm8uZXh0cmFrdykKCiAgICBlbGlmIGhhc2F0dHIocGFyYW1pbmZvLCAnZXh0cmFwb3MnKToKICAgICAgICAjIHJlbidweSA3LjQgYW5kIGJlbG93LCBweXRob24gMiBzdHlsZQogICAgICAgIHBvc2l0aW9uYWwgPSBbaSBmb3IgaSBpbiBwYXJhbWluZm8ucGFyYW1ldGVycyBpZiBpWzBdIGluIHBhcmFtaW5mby5wb3NpdGlvbmFsXQogICAgICAgIG5hbWVvbmx5ID0gW2kgZm9yIGkgaW4gcGFyYW1pbmZvLnBhcmFtZXRlcnMgaWYgaSBub3QgaW4gcG9zaXRpb25hbF0KICAgICAgICBmb3IgcGFyYW1ldGVyIGluIHBvc2l0aW9uYWw6CiAgICAgICAgICAgIHJ2LmFwcGVuZChzZXAoKSkKICAgICAgICAgICAgcnYuYXBwZW5kKHBhcmFtZXRlclswXSkKICAgICAgICAgICAgaWYgcGFyYW1ldGVyWzFdIGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgcnYuYXBwZW5kKGYnPXtwYXJhbWV0ZXJbMV19JykKICAgICAgICBpZiBwYXJhbWluZm8uZXh0cmFwb3M6CiAgICAgICAgICAgIHJ2LmFwcGVuZChzZXAoKSkKICAgICAgICAgICAgcnYuYXBwZW5kKGYnKntwYXJhbWluZm8uZXh0cmFwb3N9JykKICAgICAgICBpZiBuYW1lb25seToKICAgICAgICAgICAgaWYgbm90IHBhcmFtaW5mby5leHRyYXBvczoKICAgICAgICAgICAgICAgIHJ2LmFwcGVuZChzZXAoKSkKICAgICAgICAgICAgICAgIHJ2LmFwcGVuZCgiKiIpCiAgICAgICAgICAgIGZvciBwYXJhbWV0ZXIgaW4gbmFtZW9ubHk6CiAgICAgICAgICAgICAgICBydi5hcHBlbmQoc2VwKCkpCiAgICAgICAgICAgICAgICBydi5hcHBlbmQocGFyYW1ldGVyWzBdKQogICAgICAgICAgICAgICAgaWYgcGFyYW1ldGVyWzFdIGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgICAgIHJ2LmFwcGVuZChmJz17cGFyYW1ldGVyWzFdfScpCiAgICAgICAgaWYgcGFyYW1pbmZvLmV4dHJha3c6CiAgICAgICAgICAgIHJ2LmFwcGVuZChzZXAoKSkKICAgICAgICAgICAgcnYuYXBwZW5kKGYnKip7cGFyYW1pbmZvLmV4dHJha3d9JykKCiAgICBlbHNlOgogICAgICAgICMgcmVuJ3B5IDcuNy84LjIgYW5kIGFib3ZlLgogICAgICAgICMgcG9zaXRpb25hbCBvbmx5LCAvLCBwb3NpdGlvbmFsIG9yIGtleXdvcmQsICosIGtleXdvcmQgb25seSwgKioqCiAgICAgICAgIyBwcmVzZW5jZSBvZiB0aGUgLyBpcyBpbmRpY2F0ZWQgYnkgcG9zaXRpb25hbCBvbmx5IGFyZ3VtZW50cyBiZWluZyBwcmVzZW50CiAgICAgICAgIyBwcmVzZW5jZSBvZiB0aGUgKiAoaWYgbm8gKmFyZ3MpIGFyZSBwcmVzZW50IGlzIGluZGljYXRlZCBieSBrZXl3b3JkIG9ubHkgYXJncwogICAgICAgICMgYmVpbmcgcHJlc2VudC4KICAgICAgICBzdGF0ZSA9IDEgICMgKDAgPSBwb3NpdGlvbmFsIG9ubHksIDEgPSBwb3Mva2V5LCAyID0ga2V5d29yZCBvbmx5KQoKICAgICAgICBmb3IgcGFyYW1ldGVyIGluIHBhcmFtaW5mby5wYXJhbWV0ZXJzLnZhbHVlcygpOgogICAgICAgICAgICBydi5hcHBlbmQoc2VwKCkpCiAgICAgICAgICAgIGlmIHBhcmFtZXRlci5raW5kID09IDA6CiAgICAgICAgICAgICAgICAjIHBvc2l0aW9uYWwgb25seQogICAgICAgICAgICAgICAgc3RhdGUgPSAwCgogICAgICAgICAgICAgICAgcnYuYXBwZW5kKHBhcmFtZXRlci5uYW1lKQogICAgICAgICAgICAgICAgaWYgcGFyYW1ldGVyLmRlZmF1bHQgaXMgbm90IE5vbmU6CiAgICAgICAgICAgICAgICAgICAgcnYuYXBwZW5kKGYnPXtwYXJhbWV0ZXIuZGVmYXVsdH0nKQoKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIGlmIHN0YXRlID09IDA6CiAgICAgICAgICAgICAgICAgICAgIyBpbnNlcnQgdGhlIC8gaWYgd2UgaGFkIGEgcG9zaXRpb25hbCBvbmx5IGFyZ3VtZW50IGJlZm9yZS4KICAgICAgICAgICAgICAgICAgICBzdGF0ZSA9IDEKICAgICAgICAgICAgICAgICAgICBydi5hcHBlbmQoIi8iKQogICAgICAgICAgICAgICAgICAgIHJ2LmFwcGVuZChzZXAoKSkKCiAgICAgICAgICAgICAgICBpZiBwYXJhbWV0ZXIua2luZCA9PSAxOgogICAgICAgICAgICAgICAgICAgICMgcG9zaXRpb25hbCBvciBrZXl3b3JkCiAgICAgICAgICAgICAgICAgICAgcnYuYXBwZW5kKHBhcmFtZXRlci5uYW1lKQog"
        <nul set /p="ICAgICAgICAgICAgICAgICAgIGlmIHBhcmFtZXRlci5kZWZhdWx0IGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgICAgICAgICBydi5hcHBlbmQoZic9e3BhcmFtZXRlci5kZWZhdWx0fScpCgogICAgICAgICAgICAgICAgZWxpZiBwYXJhbWV0ZXIua2luZCA9PSAyOgogICAgICAgICAgICAgICAgICAgICMgKnBvc2l0aW9uYWwKICAgICAgICAgICAgICAgICAgICBzdGF0ZSA9IDIKICAgICAgICAgICAgICAgICAgICBydi5hcHBlbmQoZicqe3BhcmFtZXRlci5uYW1lfScpCgogICAgICAgICAgICAgICAgZWxpZiBwYXJhbWV0ZXIua2luZCA9PSAzOgogICAgICAgICAgICAgICAgICAgICMga2V5d29yZCBvbmx5CiAgICAgICAgICAgICAgICAgICAgaWYgc3RhdGUgPT0gMToKICAgICAgICAgICAgICAgICAgICAgICAgIyBpbnNlcnQgdGhlICogaWYgd2UgZGlkbid0IGhhdmUgYSAqYXJncyBiZWZvcmUKICAgICAgICAgICAgICAgICAgICAgICAgc3RhdGUgPSAyCiAgICAgICAgICAgICAgICAgICAgICAgIHJ2LmFwcGVuZCgnKicpCiAgICAgICAgICAgICAgICAgICAgICAgIHJ2LmFwcGVuZChzZXAoKSkKCiAgICAgICAgICAgICAgICAgICAgcnYuYXBwZW5kKHBhcmFtZXRlci5uYW1lKQogICAgICAgICAgICAgICAgICAgIGlmIHBhcmFtZXRlci5kZWZhdWx0IGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgICAgICAgICBydi5hcHBlbmQoZic9e3BhcmFtZXRlci5kZWZhdWx0fScpCgogICAgICAgICAgICAgICAgZWxpZiBwYXJhbWV0ZXIua2luZCA9PSA0OgogICAgICAgICAgICAgICAgICAgICMgKiprZXl3b3JkCiAgICAgICAgICAgICAgICAgICAgc3RhdGUgPSAzCiAgICAgICAgICAgICAgICAgICAgcnYuYXBwZW5kKGYnKip7cGFyYW1ldGVyLm5hbWV9JykKCiAgICBydi5hcHBlbmQoIikiKQoKICAgIHJldHVybiAiIi5qb2luKHJ2KQoKZGVmIHJlY29uc3RydWN0X2FyZ2luZm8oYXJnaW5mbyk6CiAgICBpZiBhcmdpbmZvIGlzIE5vbmU6CiAgICAgICAgcmV0dXJuICIiCgogICAgcnYgPSBbIigiXQogICAgc2VwID0gRmlyc3QoIiIsICIsICIpCgogICAgIyByZW4ncHkgNy40IGFuZCBiZWxvdyB1c2UgYXJnaW5mby4oYXJndW1lbnRzLCBleHRyYXBvcywgZXh0cmFwdykKICAgICMgcmVuJ3B5IDcuNSBhbmQgYWJvdmUgdXNlIGFyZ2luZm8uKGFyZ3VtZW50cywgc3RhcnJlZF9pbmRleGVzLCBkb3VibGVzdGFycmVkX2luZGV4ZXMpCiAgICAjIGhvd2V2ZXIsIHJlbuG5lXkgOC40IGFuZCBhYm92ZSBkbyBub3Qgc3RvcmUgc3RhcnJlZF9pbmRleGVzLCBkb3VibGVzdGFycmVkX2luZGV4ZXMgaW4gdGhlIHBpY2tsZQogICAgIyBzbyB0ZXN0IGZvciBib3RoIHRoZSBwcmVzZW5jZSBvZiBzdGFycmVkX2luZGV4ZXMgYW5kIGV4dHJhcG9zLgogICAgaWYgaGFzYXR0cihhcmdpbmZvLCAnc3RhcnJlZF9pbmRleGVzJykgb3Igbm90IGhhc2F0dHIoYXJnaW5mbywgJ2V4dHJhcG9zJyk6CiAgICAgICAgIyByZW4ncHkgNy41IGFuZCBhYm92ZSwgUEVQIDQ0OCBjb21wbGlhbnQKICAgICAgICBmb3IgaSwgKG5hbWUsIHZhbCkgaW4gZW51bWVyYXRlKGFyZ2luZm8uYXJndW1lbnRzKToKICAgICAgICAgICAgcnYuYXBwZW5kKHNlcCgpKQogICAgICAgICAgICBpZiBuYW1lIGlzIG5vdCBOb25lOgogICAgICAgICAgICAgICAgcnYuYXBwZW5kKGYne25hbWV9PScpCiAgICAgICAgICAgIGVsaWYgaSBpbiBhcmdpbmZvLnN0YXJyZWRfaW5kZXhlczoKICAgICAgICAgICAgICAgIHJ2LmFwcGVuZCgnKicpCiAgICAgICAgICAgIGVsaWYgaSBpbiBhcmdpbmZvLmRvdWJsZXN0YXJyZWRfaW5kZXhlczoKICAgICAgICAgICAgICAgIHJ2LmFwcGVuZCgnKionKQogICAgICAgICAgICBydi5hcHBlbmQodmFsKQoKICAgIGVsc2U6CiAgICAgICAgIyByZW4ncHkgNy40IGFuZCBiZWxvdywgcHl0aG9uIDIgc3R5bGUKICAgICAgICBmb3IgKG5hbWUsIHZhbCkgaW4gYXJnaW5mby5hcmd1bWVudHM6CiAgICAgICAgICAgIHJ2LmFwcGVuZChzZXAoKSkKICAgICAgICAgICAgaWYgbmFtZSBpcyBub3QgTm9uZToKICAgICAgICAgICAgICAgIHJ2LmFwcGVuZChmJ3tuYW1lfT0nKQogICAgICAgICAgICBydi5hcHBlbmQodmFsKQogICAgICAgIGlmIGFyZ2luZm8uZXh0cmFwb3M6CiAgICAgICAgICAgIHJ2LmFwcGVuZChzZXAoKSkKICAgICAgICAgICAgcnYuYXBwZW5kKGYnKnthcmdpbmZvLmV4dHJhcG9zfScpCiAgICAgICAgaWYgYXJnaW5mby5leHRyYWt3OgogICAgICAgICAgICBydi5hcHBlbmQoc2VwKCkpCiAgICAgICAgICAgIHJ2LmFwcGVuZChmJyoqe2FyZ2luZm8uZXh0cmFrd30nKQoKICAgIHJ2LmFwcGVuZCgiKSIpCgogICAgcmV0dXJuICIiLmpvaW4ocnYpCgpkZWYgc3RyaW5nX2VzY2FwZShzKTogICMgVE9ETyBzZWUgaWYgdGhpcyBuZWVkcyB0byB3b3JrIGxpa2UgZW5jb2RlX3NheV9zdHJpbmcgZWxzZXdoZXJlCiAgICBzID0gcy5yZXBsYWNlKCdcXCcsICdcXFxcJykKICAgIHMgPSBzLnJlcGxhY2UoJyInLCAnXFwiJykKICAgIHMgPSBzLnJlcGxhY2UoJ1xuJywgJ1xcbicpCiAgICBzID0gcy5yZXBsYWNlKCdcdCcsICdcXHQnKQogICAgcmV0dXJuIHMKCiMga2V5d29yZHMgdXNlZCBieSByZW4ncHkncyBwYXJzZXIKS0VZV09SRFMgPSBzZXQoWyckJywgJ2FzJywgJ2F0JywgJ2JlaGluZCcsICdjYWxsJywgJ2V4cHJlc3Npb24nLCAnaGlkZScsCiAgICAgICAgICAgICAgICAnaWYnLCAnaW4nLCAnaW1hZ2UnLCAnaW5pdCcsICdqdW1wJywgJ21lbnUnLCAnb25sYXllcicsCiAgICAgICAgICAgICAgICAncHl0aG9uJywgJ3JldHVybicsICdzY2VuZScsICdzZXQnLCAnc2hvdycsICd3aXRoJywKICAgICAgICAgICAgICAgICd3aGlsZScsICd6b3JkZXInLCAndHJhbnNmb3JtJ10pCgp3b3JkX3JlZ2V4cCA9ICdbYS16QS1aX1x1MDBhMC1cdWZmZmRdWzAtOWEtekEtWl9cdTAwYTAtXHVmZmZkXSonCgpkZWYgc2ltcGxlX2V4cHJlc3Npb25fZ3VhcmQocyk6CiAgICAjIFNvbWUgdGhpbmdzIHdlIGRlYWwgd2l0aCBhcmUgc3VwcG9zZWQgdG8gYmUgcGFyc2VkIGJ5CiAgICAjIHJlbidweSdzIExleGVyLnNpbXBsZV9leHByZXNzaW9uIGJ1dCBhY3R1YWxseSBjYW5ub3QKICAgICMgYmUgcGFyc2VkIGJ5IGl0LiBmaWd1cmUgb3V0IGlmIHRoaXMgaXMgdGhlIGNhc2UKICAgICMgYSBzbGlnaHRseSBtb3JlIG5haXZlIGFwcHJvYWNoIHdvdWxkIGJlIHRvIGNoZWNrCiAgICAjIGZvciBzcGFjZXMgaW4gaXQgYW5kIHN1cnJvdW5kIGl0IHdpdGggKCkgaWYgbmVjZXNzYXJ5CiAgICAjIGJ1dCB3ZSdyZSBub3QgbmFpdmUKICAgIHMgPSBzLnN0cmlwKCkKCiAgICBpZiBMZXhlcihzKS5zaW1wbGVfZXhwcmVzc2lvbigpOgogICAgICAgIHJldHVybiBzCiAgICBlbHNlOgogICAgICAgIHJldHVybiBmJyh7c30pJwoKZGVmIHNwbGl0X2xvZ2ljYWxfbGluZXMocyk6CiAgICByZXR1cm4gTGV4ZXIocykuc3BsaXRfbG9naWNhbF9saW5lcygpCgpjbGFzcyBMZXhlcjoKICAgICMgc3BlY2lhbCBsZXhlciBmb3Igc2ltcGxlX2V4cHJlc3Npb25zIHRoZSByZW4ncHkgd2F5CiAgICAjIGZhbHNlIG5lZ2F0aXZlcyBhcmVuJ3QgZGFuZ2Vyb3VzLiBidXQgZmFsc2UgcG9zaXRpdmVzIGFyZQogICAgZGVmIF9faW5pdF9fKHNlbGYsIHN0cmluZyk6CiAgICAgICAgc2VsZi5wb3MgPSAwCiAgICAgICAgc2VsZi5sZW5ndGggPSBsZW4oc3RyaW5nKQogICAgICAgIHNlbGYuc3RyaW5nID0gc3RyaW5nCgogICAgZGVmIHJlKHNlbGYsIHJlZ2V4cCk6CiAgICAgICAgIyBzZWUgaWYgcmVnZXhwIG1hdGNoZXMgYXQgc2VsZi5zdHJpbmdbc2VsZi5wb3NdLgogICAgICAgICMgaWYgaXQgZG9lcywgaW5jcmVtZW50IHNlbGYucG9zCiAgICAgICAgaWYgc2VsZi5sZW5ndGggPT0gc2VsZi5wb3M6CiAgICAgICAgICAgIHJldHVybiBOb25lCgogICAgICAgIG1hdGNoID0gcmUuY29tcGlsZShyZWdleHAsIHJlLkRPVEFMTCkubWF0Y2goc2VsZi5zdHJpbmcsIHNlbGYucG9zKQogICAgICAgIGlmIG5vdCBtYXRjaDoKICAgICAgICAgICAgcmV0dXJuIE5vbmUKCiAgICAgICAgc2VsZi5wb3MgPSBtYXRjaC5lbmQoKQogICAgICAgIHJldHVybiBtYXRjaC5ncm91cCgwKQoKICAgIGRlZiBlb2woc2VsZik6CiAgICAgICAgIyBlYXQgdGhlIG5leHQgd2hpdGVzcGFjZSBhbmQgY2hlY2sgZm9yIHRoZSBlbmQgb2YgdGhpcyBzaW1wbGVfZXhwcmVzc2lvbgogICAgICAgIHNlbGYucmUociIoXHMrfFxcXG4pKyIpCiAgICAgICAgcmV0dXJuIHNlbGYucG9zID49IHNlbGYubGVuZ3RoCgogICAgZGVmIG1hdGNoKHNlbGYsIHJlZ2V4cCk6CiAgICAgICAgIyBzdHJpcCB3aGl0ZXNwYWNlIGFuZCBtYXRjaCByZWdleHAKICAgICAgICBzZWxmLnJlKHIiKFxzK3xcXFxuKSsiKQogICAgICAgIHJldHVybiBzZWxmLnJlKHJlZ2V4cCkKCiAgICBkZWYgcHl0aG9uX3N0cmluZyhzZWxmLCBjbGVhcl93aGl0ZXNwYWNlPVRydWUpOgogICAgICAgICMgcGFyc2Ugc3RyaW5ncyB0aGUgcmVuJ3B5IHdheSAoZG9uJ3QgcGFyc2UgZG9jc3RyaW5ncywgbm8gYi9yIGluIGZyb250IGFsbG93ZWQpCiAgICAgICAgIyBlZGl0OiBub3cgcGFyc2VzIGRvY3N0cmluZ3MgY29ycmVjdGx5LiBUaGVyZSB3YXMgYSBkZWdlbmVyYXRlIGNhc2Ugd2hlcmUKICAgICAgICAjICcnJ3N0cmluZydzdHJpbmcnJycgd291bGQgcmVzdWx0IGluIGlzc3VlcwogICAgICAgIGlmIGNsZWFyX3doaXRlc3BhY2U6CiAgICAgICAgICAgIHJldHVybiBzZWxmLm1hdGNoKHIiIiIodT8oP1A8YT4iKD86IiIpP3wnKD86JycpPykuKj8oPzw9W15cXF0pKD86XFxcXCkqKD9QPWEpKSIiIikKICAgICAgICBlbHNlOgogICAgICAgICAgICByZXR1cm4gc2VsZi5yZShyIiIiKHU/KD9QPGE+Iig/OiIiKT98Jyg/OicnKT8pLio/KD88PVteXFxdKSg/OlxcXFwpKig/UD1hKSkiIiIpCgoKICAgIGRlZiBjb250YWluZXIoc2VsZik6CiAgICAgICAgIyBwYXJzZXMgc29tZXRoaW5nIGVuY2xvc2VkIGJ5IFtdLCAoKSBvciB7fSdzLiBrZXl3b3JkIHNvbWV0aGluZwogICAgICAgIGNvbnRhaW5lcnMgPSB7InsiOiAifSIsICJbIjogIl0iLCAiKCI6ICIpIn0KICAgICAgICBpZiBzZWxmLmVvbCgpOgogICAgICAgICAgICByZXR1cm4gTm9uZQoKICAgICAgICBjID0gc2VsZi5zdHJpbmdbc2VsZi5wb3NdCiAgICAgICAgaWYgYyBub3QgaW4gY29udGFpbmVyczoKICAgICAgICAgICAgcmV0dXJuIE5vbmUKICAgICAgICBzZWxmLnBvcyArPSAxCgogICAgICAgIGMgPSBjb250YWluZXJzW2NdCgogICAgICAgIHdoaWxlIG5vdCBzZWxmLmVvbCgpOgogICAgICAgICAgICBpZiBjID09IHNlbGYuc3RyaW5nW3NlbGYucG9zXToKICAgICAgICAgICAgICAgIHNlbGYucG9zICs9IDEKICAgICAgICAgICAgICAgIHJldHVybiBUcnVlCgogICAgICAgICAgICBpZiBzZWxmLnB5dGhvbl9zdHJpbmcoKSBvciBzZWxmLmNvbnRhaW5lcigpOgogICAgICAgICAgICAgICAgY29udGludWUKCiAgICAgICAgICAgIHNlbGYucG9zICs9IDEKCiAgICAgICAgcmV0dXJuIE5vbmUKCiAgICBkZWYgbnVtYmVyKHNlbGYpOgogICAgICAgICMgcGFyc2VzIGEgbnVtYmVyLCBmbG9hdCBvciBpbnQgKGJ1dCBub3QgZm9yY2VkIGxvbmcpCiAgICAgICAgcmV0dXJuIHNlbGYubWF0Y2gocicoXCt8XC0pPyhcZCtcLj9cZCp8XC5cZCspKD86W2VFXVstK10/XGQrKT8nKQoKICAgIGRlZiB3b3JkKHNlbGYpOgogICAgICAgICMgcGFyc2Vz"
        <nul set /p="IGEgd29yZAogICAgICAgIHJldHVybiBzZWxmLm1hdGNoKHdvcmRfcmVnZXhwKQoKICAgIGRlZiBuYW1lKHNlbGYpOgogICAgICAgICMgcGFyc2VzIGEgd29yZCB1bmxlc3MgaXQncyBpbiBLRVlXT1JEUy4KICAgICAgICBwb3MgPSBzZWxmLnBvcwogICAgICAgIHdvcmQgPSBzZWxmLndvcmQoKQoKICAgICAgICBpZiB3b3JkIGluIEtFWVdPUkRTOgogICAgICAgICAgICBzZWxmLnBvcyA9IHBvcwogICAgICAgICAgICByZXR1cm4gTm9uZQoKICAgICAgICByZXR1cm4gd29yZAoKICAgIGRlZiBzaW1wbGVfZXhwcmVzc2lvbihzZWxmKToKICAgICAgICAjIGNoZWNrIGlmIHRoZXJlJ3MgYW55dGhpbmcgaW4gaGVyZSBhY3R1YWxseQogICAgICAgIGlmIHNlbGYuZW9sKCk6CiAgICAgICAgICAgIHJldHVybiBGYWxzZQoKICAgICAgICAjIHBhcnNlIGFueXRoaW5nIHdoaWNoIGNhbiBiZSBjYWxsZWQgb3IgaGF2ZSBhdHRyaWJ1dGVzIHJlcXVlc3RlZAogICAgICAgIGlmIG5vdCAoc2VsZi5weXRob25fc3RyaW5nKCkKICAgICAgICAgICAgICAgIG9yIHNlbGYubnVtYmVyKCkKICAgICAgICAgICAgICAgIG9yIHNlbGYuY29udGFpbmVyKCkKICAgICAgICAgICAgICAgIG9yIHNlbGYubmFtZSgpKToKICAgICAgICAgICAgcmV0dXJuIEZhbHNlCgogICAgICAgIHdoaWxlIG5vdCBzZWxmLmVvbCgpOgoKICAgICAgICAgICAgIyBpZiB0aGUgcHJldmlvdXMgd2FzIGZvbGxvd2VkIGJ5IGEgZG90LCB0aGVyZSBzaG91bGQgYmUgYSB3b3JkIGFmdGVyIGl0CiAgICAgICAgICAgIGlmIHNlbGYubWF0Y2gocidcLicpOgogICAgICAgICAgICAgICAgaWYgbm90IHNlbGYubmFtZSgpOgogICAgICAgICAgICAgICAgICAgICMgcmVuJ3B5IGVycm9ycyBoZXJlLiBJIGp1c3Qgc3RvcCBjYXJpbmcKICAgICAgICAgICAgICAgICAgICByZXR1cm4gRmFsc2UKCiAgICAgICAgICAgICAgICBjb250aW51ZQoKICAgICAgICAgICAgIyBwYXJzZXMgc2xpY2VzLCBmdW5jdGlvbiBjYWxscywgYW5kIHBvc3RmaXgge30KICAgICAgICAgICAgaWYgc2VsZi5jb250YWluZXIoKToKICAgICAgICAgICAgICAgIGNvbnRpbnVlCgogICAgICAgICAgICBicmVhawoKICAgICAgICAgICAgIyBhcmUgd2UgYXQgdGhlIGVuZCBvZiB0aGUgc2ltcGxlIGV4cHJlc3Npb24/CiAgICAgICAgcmV0dXJuIHNlbGYuZW9sKCkKCiAgICBkZWYgc3BsaXRfbG9naWNhbF9saW5lcyhzZWxmKToKICAgICAgICAjIHNwbGl0IGEgc2VxdWVuY2UgaW4gbG9naWNhbCBsaW5lcwogICAgICAgICMgdGhpcyBiZWhhdmVzIHNpbWlsYXJseSB0byAuc3BsaXRsaW5lcygpIHdoaWNoIHdpbGwgaWdub3JlCiAgICAgICAgIyBhIHRyYWlsaW5nIFxuCiAgICAgICAgbGluZXMgPSBbXQoKICAgICAgICBjb250YWluZWQgPSAwCgogICAgICAgIHN0YXJ0cG9zID0gc2VsZi5wb3MKCiAgICAgICAgd2hpbGUgc2VsZi5wb3MgPCBzZWxmLmxlbmd0aDoKICAgICAgICAgICAgYyA9IHNlbGYuc3RyaW5nW3NlbGYucG9zXQoKICAgICAgICAgICAgaWYgKGMgPT0gJ1xuJwogICAgICAgICAgICAgICAgICAgIGFuZCBub3QgY29udGFpbmVkCiAgICAgICAgICAgICAgICAgICAgYW5kIChub3Qgc2VsZi5wb3Mgb3Igc2VsZi5zdHJpbmdbc2VsZi5wb3MgLSAxXSAhPSAnXFwnKSk6CiAgICAgICAgICAgICAgICBsaW5lcy5hcHBlbmQoc2VsZi5zdHJpbmdbc3RhcnRwb3M6c2VsZi5wb3NdKQogICAgICAgICAgICAgICAgIyB0aGUgJ1xuJyBpcyBub3QgaW5jbHVkZWQgaW4gdGhlIGVtaXR0ZWQgbGluZQogICAgICAgICAgICAgICAgc2VsZi5wb3MgKz0gMQogICAgICAgICAgICAgICAgc3RhcnRwb3MgPSBzZWxmLnBvcwogICAgICAgICAgICAgICAgY29udGludWUKCiAgICAgICAgICAgIGlmIGMgaW4gKCcoJywgJ1snLCAneycpOgogICAgICAgICAgICAgICAgY29udGFpbmVkICs9IDEKICAgICAgICAgICAgICAgIHNlbGYucG9zICs9IDEKICAgICAgICAgICAgICAgIGNvbnRpbnVlCgogICAgICAgICAgICBpZiBjIGluICgnKScsICddJywgJ30nKSBhbmQgY29udGFpbmVkOgogICAgICAgICAgICAgICAgY29udGFpbmVkIC09IDEKICAgICAgICAgICAgICAgIHNlbGYucG9zICs9IDEKICAgICAgICAgICAgICAgIGNvbnRpbnVlCgogICAgICAgICAgICBpZiBjID09ICcjJzoKICAgICAgICAgICAgICAgIHNlbGYucmUoIlteXG5dKiIpCiAgICAgICAgICAgICAgICBjb250aW51ZQoKICAgICAgICAgICAgaWYgc2VsZi5weXRob25fc3RyaW5nKEZhbHNlKToKICAgICAgICAgICAgICAgIGNvbnRpbnVlCgogICAgICAgICAgICBzZWxmLnJlKHInXHcrfCArfC4nKSAgIyBjb25zdW1lIGEgd29yZCwgd2hpdGVzcGFjZSBvciBvbmUgc3ltYm9sCgogICAgICAgIGlmIHNlbGYucG9zICE9IHN0YXJ0cG9zOgogICAgICAgICAgICBsaW5lcy5hcHBlbmQoc2VsZi5zdHJpbmdbc3RhcnRwb3M6XSkKICAgICAgICByZXR1cm4gbGluZXMKCiMgVmVyc2lvbnMgb2YgUmVuJ1B5IHByaW9yIHRvIDYuMTcgcHV0IHRyYWlsaW5nIHdoaXRlc3BhY2Ugb24gdGhlIGVuZCBvZgojIHNpbXBsZV9leHByZXNzaW9ucy4gVGhpcyBjbGFzcyBhdHRlbXB0cyB0byBwcmVzZXJ2ZSB0aGUgYW1vdW50IG9mCiMgd2hpdGVzcGFjZSBpZiBwb3NzaWJsZS4KY2xhc3MgV29yZENvbmNhdGVuYXRvcihvYmplY3QpOgogICAgZGVmIF9faW5pdF9fKHNlbGYsIG5lZWRzX3NwYWNlLCByZW9yZGVyYWJsZT1GYWxzZSk6CiAgICAgICAgc2VsZi53b3JkcyA9IFtdCiAgICAgICAgc2VsZi5uZWVkc19zcGFjZSA9IG5lZWRzX3NwYWNlCiAgICAgICAgc2VsZi5yZW9yZGVyYWJsZSA9IHJlb3JkZXJhYmxlCgogICAgZGVmIGFwcGVuZChzZWxmLCAqYXJncyk6CiAgICAgICAgc2VsZi53b3Jkcy5leHRlbmQoaSBmb3IgaSBpbiBhcmdzIGlmIGkpCgogICAgZGVmIGpvaW4oc2VsZik6CiAgICAgICAgaWYgbm90IHNlbGYud29yZHM6CiAgICAgICAgICAgIHJldHVybiAnJwogICAgICAgIGlmIHNlbGYucmVvcmRlcmFibGUgYW5kIHNlbGYud29yZHNbLTFdWy0xXSA9PSAnICc6CiAgICAgICAgICAgIGZvciBpIGluIHJhbmdlKGxlbihzZWxmLndvcmRzKSAtIDEsIC0xLCAtMSk6CiAgICAgICAgICAgICAgICBpZiBzZWxmLndvcmRzW2ldWy0xXSAhPSAnICc6CiAgICAgICAgICAgICAgICAgICAgc2VsZi53b3Jkcy5hcHBlbmQoc2VsZi53b3Jkcy5wb3AoaSkpCiAgICAgICAgICAgICAgICAgICAgYnJlYWsKICAgICAgICBsYXN0X3dvcmQgPSBzZWxmLndvcmRzWy0xXQogICAgICAgIHNlbGYud29yZHMgPSBbeFs6LTFdIGlmIHhbLTFdID09ICcgJyBlbHNlIHggZm9yIHggaW4gc2VsZi53b3Jkc1s6LTFdXQogICAgICAgIHNlbGYud29yZHMuYXBwZW5kKGxhc3Rfd29yZCkKICAgICAgICBydiA9ICgnICcgaWYgc2VsZi5uZWVkc19zcGFjZSBlbHNlICcnKSArICcgJy5qb2luKHNlbGYud29yZHMpCiAgICAgICAgc2VsZi5uZWVkc19zcGFjZSA9IHJ2Wy0xXSAhPSAnICcKICAgICAgICByZXR1cm4gcnYKCiMgRGljdCBzdWJjbGFzcyBmb3IgYWVzdGhldGljIGRpc3BhdGNoaW5nLiB1c2UgQERpc3BhdGNoZXIoZGF0YSkgdG8gZGlzcGF0Y2gKY2xhc3MgRGlzcGF0Y2hlcihkaWN0KToKICAgIGRlZiBfX2NhbGxfXyhzZWxmLCBuYW1lKToKICAgICAgICBkZWYgY2xvc3VyZShmdW5jKToKICAgICAgICAgICAgc2VsZltuYW1lXSA9IGZ1bmMKICAgICAgICAgICAgcmV0dXJuIGZ1bmMKICAgICAgICByZXR1cm4gY2xvc3VyZQoKIyByZW4ncHkgc3RyaW5nIGhhbmRsaW5nCmRlZiBlbmNvZGVfc2F5X3N0cmluZyhzKToKICAgICIiIgogICAgRW5jb2RlcyBhIHN0cmluZyBpbiB0aGUgZm9ybWF0IHVzZWQgYnkgUmVuJ1B5IHNheSBzdGF0ZW1lbnRzLgogICAgIiIiCgogICAgcyA9IHMucmVwbGFjZSgiXFwiLCAiXFxcXCIpCiAgICBzID0gcy5yZXBsYWNlKCJcbiIsICJcXG4iKQogICAgcyA9IHMucmVwbGFjZSgiXCIiLCAiXFxcIiIpCiAgICBzID0gcmUuc3ViKHInKD88PSApICcsICdcXCAnLCBzKQoKICAgIHJldHVybiAiXCIiICsgcyArICJcIiIKCiMgQWRhcHRlZCBmcm9tIFJlbidQeSdzIFNheS5nZXRfY29kZQpkZWYgc2F5X2dldF9jb2RlKGFzdCwgaW5tZW51PUZhbHNlKToKICAgIHJ2ID0gW10KCiAgICBpZiBhc3Qud2hvOgogICAgICAgIHJ2LmFwcGVuZChhc3Qud2hvKQoKICAgIGlmIGhhc2F0dHIoYXN0LCAnYXR0cmlidXRlcycpIGFuZCBhc3QuYXR0cmlidXRlcyBpcyBub3QgTm9uZToKICAgICAgICBydi5leHRlbmQoYXN0LmF0dHJpYnV0ZXMpCgogICAgaWYgaGFzYXR0cihhc3QsICd0ZW1wb3JhcnlfYXR0cmlidXRlcycpIGFuZCBhc3QudGVtcG9yYXJ5X2F0dHJpYnV0ZXMgaXMgbm90IE5vbmU6CiAgICAgICAgcnYuYXBwZW5kKCJAIikKICAgICAgICBydi5leHRlbmQoYXN0LnRlbXBvcmFyeV9hdHRyaWJ1dGVzKQoKICAgICMgbm8gZGlhbG9ndWVfZmlsdGVyIGFwcGxpZXMgdG8gdXMKCiAgICBydi5hcHBlbmQoZW5jb2RlX3NheV9zdHJpbmcoYXN0LndoYXQpKQoKICAgIGlmIG5vdCBhc3QuaW50ZXJhY3QgYW5kIG5vdCBpbm1lbnU6CiAgICAgICAgcnYuYXBwZW5kKCJub2ludGVyYWN0IikKCiAgICAjIGV4cGxpY2l0X2lkZW50aWZpZXIgd2FzIG9ubHkgYWRkZWQgaW4gNy43LzguMi4KICAgIGlmIGhhc2F0dHIoYXN0LCAnZXhwbGljaXRfaWRlbnRpZmllcicpIGFuZCBhc3QuZXhwbGljaXRfaWRlbnRpZmllcjoKICAgICAgICBydi5hcHBlbmQoImlkIikKICAgICAgICBydi5hcHBlbmQoYXN0LmlkZW50aWZpZXIpCiAgICAjIGlkZW50aWZpZXIgd2FzIGFkZGVkIGluIDcuNC4xLiBCdXQgdGhlIHdheSByZW4ncHkgcHJvY2Vzc2VkIGl0CiAgICAjIG1lYW5zIGl0IGRvZXNuJ3Qgc3RvcmVkIGl0IGluIHRoZSBwaWNrbGUgdW5sZXNzIGV4cGxpY2l0bHkgc2V0CiAgICBlbGlmIGhhc2F0dHIoYXN0LCAnaWRlbnRpZmllcicpIGFuZCBhc3QuaWRlbnRpZmllciBpcyBub3QgTm9uZToKICAgICAgICBydi5hcHBlbmQoImlkIikKICAgICAgICBydi5hcHBlbmQoYXN0LmlkZW50aWZpZXIpCgogICAgaWYgaGFzYXR0cihhc3QsICdhcmd1bWVudHMnKSBhbmQgYXN0LmFyZ3VtZW50cyBpcyBub3QgTm9uZToKICAgICAgICBydi5hcHBlbmQocmVjb25zdHJ1Y3RfYXJnaW5mbyhhc3QuYXJndW1lbnRzKSkKCiAgICBpZiBhc3Qud2l0aF86CiAgICAgICAgcnYuYXBwZW5kKCJ3aXRoIikKICAgICAgICBydi5hcHBlbmQoYXN0LndpdGhfKQoKICAgIHJldHVybiAiICIuam9pbihydikKuCsAAAAAAAAAAAAAAACAAGRlb2JmdXNjYXRlLnB5ANRUAAC4KwAAAAAAAAAAgAB1bnJweWMucHkABZEAAIyAAAAAAAAAAACAAF9faW5pdF9fLnB5ABovAACREQEAAAAAAAAAgABhc3RkdW1wLnB5AL4iAACrQAEAAAAAAAAAgABhdGxkZWNvbXBpbGVyLnB5APp0AABpYwEAAAAAAAAAgABtYWdpYy5weQAgMgAAY9gBAAAAAAAAAIAAcmVucHljb21wYXQucHkA/mUAAIMKAgAAAAAAAACAAHNsMmRlY29tcGlsZXIucHkAZBUAAIFwAgAAAAAAAACAAHRlc3RjYXNlZGVjb21waWxlci5weQCcFQAA5YUCAAAAAAAAAIAAdHJhbnNsYXRlLnB5AEhXAACBmwIAAAAAAAAAgAB1dGlsLnB5AA=="
    )

    set "OFFSET="
)

set "UNREN_A1=!decm1.%LNG%!..."
set "UNREN_A2=!decompcab!"
call :pwsh_exp
if not exist "!decompcab!" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!FCREATE.%LNG%! !YEL!decomp.cab.!RES!. !UNACONT.%LNG%!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    pause>nul|set /p=".       !ANYKEY.%LNG%!..."
    set "UNREN_A1=3"
    call :exitn
) else (
    set "UNREN_A1=!OK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)

set "UNREN_A1=RPYC extract phase"
call :DisplayVars

:: Once converted, extract the cab file. Needs to be a cab file due to expand.exe
set "found=0"
set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!decm6.%LNG%!..."
call :elog
<nul set /p="!decm6.%LNG%!"
mkdir "!decompilerdir!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
"!SystemRoot!\System32\expand.exe" -F:* "!decompcab!" "!decompilerdir!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
move /y "!decompilerdir!\unrpyc.py" "!unrpycpy!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
move /y "!decompilerdir!\deobfuscate.py" "!deobfuscate!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if not exist "!unrpycpy!" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!decm7.%LNG%! !YEL!!unrpycpy!!RES!. !UNACONT.%LNG%!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    pause>nul|set /p=". 			!ANYKEY.%LNG%!..."
    set "UNREN_A1=3"
    goto :exitn
) else (
    set "found=1"
)
if not exist "!deobfuscate!" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!decm7.%LNG%! !YEL!!deobfuscate!!RES!. !UNACONT.%LNG%!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    pause>nul|set /p=". 			!ANYKEY.%LNG%!..."
    set "UNREN_A1=3"
    goto :exitn
) else (
    if defined found (
        set "UNREN_A1=!OK!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    )
)

:: Decompile all RPYC files in parallel using multi-core runner
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!decm13.%LNG%!..."
set "UNREN_A2="
set "UNREN_A3="
call :elog

set "UNREN_CLOBBER_FLAG="
set "UNREN_NOBACKUP_FLAG="
set "UNREN_HARDER_FLAG="
set "UNREN_OFFSET_FLAG="
if "!owrpy!" == "y" set "UNREN_CLOBBER_FLAG=--clobber"
if !NOBACKUP! EQU 1 set "UNREN_NOBACKUP_FLAG=--nobackup"
if "!OPTION!" == "4" set "UNREN_HARDER_FLAG=--try-harder"
if "!OPTION!" == "6" set "UNREN_HARDER_FLAG=--try-harder"
if not "!OFFSET!" == "" set "UNREN_OFFSET_FLAG=--init-offset"

if defined UNREN_PROCESSES (
    echo("!DEC_PYTHON!" !DEC_PYOPTS! -c "!UNREN_PYBOOT!" "!unren_rpyc_runner!" --decompile --gamedir "!UNREN_GAMEDIR!" --unrpyc-dir "!UNREN_TMP!" --logfile "!UNRENLOG!" "--processes" "!UNREN_PROCESSES!" !UNREN_CLOBBER_FLAG! !UNREN_NOBACKUP_FLAG! !UNREN_HARDER_FLAG! !UNREN_OFFSET_FLAG! >> "!UNRENLOG!"
    "!DEC_PYTHON!" !DEC_PYOPTS! -c "!UNREN_PYBOOT!" "!unren_rpyc_runner!" --decompile --gamedir "!UNREN_GAMEDIR!" --unrpyc-dir "!UNREN_TMP!" --logfile "!UNRENLOG!" "--processes" "!UNREN_PROCESSES!" !UNREN_CLOBBER_FLAG! !UNREN_NOBACKUP_FLAG! !UNREN_HARDER_FLAG! !UNREN_OFFSET_FLAG!
) else (
    echo("!DEC_PYTHON!" !DEC_PYOPTS! -c "!UNREN_PYBOOT!" "!unren_rpyc_runner!" --decompile --gamedir "!UNREN_GAMEDIR!" --unrpyc-dir "!UNREN_TMP!" --logfile "!UNRENLOG!" !UNREN_CLOBBER_FLAG! !UNREN_NOBACKUP_FLAG! !UNREN_HARDER_FLAG! !UNREN_OFFSET_FLAG! >> "!UNRENLOG!"
    "!DEC_PYTHON!" !DEC_PYOPTS! -c "!UNREN_PYBOOT!" "!unren_rpyc_runner!" --decompile --gamedir "!UNREN_GAMEDIR!" --unrpyc-dir "!UNREN_TMP!" --logfile "!UNRENLOG!" !UNREN_CLOBBER_FLAG! !UNREN_NOBACKUP_FLAG! !UNREN_HARDER_FLAG! !UNREN_OFFSET_FLAG!
)
if !errorlevel! NEQ 0 (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!LOGCHK.%LNG%!"
    set "UNREN_A3="
    call :elog
) else (
    set "UNREN_A1=!OK!"
    set "UNREN_A2=!decm13.%LNG%!"
    set "UNREN_A3="
    call :elog
)

:: Clean up
:decompile_cleanup
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!CLEANUP.%LNG%!..."
call :elog

cd /d "!WORKDIR!"
set "error=0"
if not "!unrpycpy!" == "" if exist "!unrpycpy!" (
    del /f /q "!unrpycpy!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set /a error=!errorlevel!
    if exist "!unrpycpy!c" del /f /q "!unrpycpy!c" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set /a error=!error!+!errorlevel!
    if exist "!unrpycpy!o" del /f /q "!unrpycpy!o" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set /a error=!error!+!errorlevel!
)
if not "!decompcab!" == "" if exist "!decompcab!" (
    del /f /q "!decompcab!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set /a error=!error!+!errorlevel!
)
if not "!deobfuscate!" == "" if exist "!deobfuscate!" (
    del /f /q "!deobfuscate!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set /a error=!error!+!errorlevel!
    if exist "!deobfuscate!c" del /f /q "!deobfuscate!c" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set /a error=!error!+!errorlevel!
    if exist "!deobfuscate!o" del /f /q "!deobfuscate!o" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set /a error=!error!+!errorlevel!
)
if not "!unren_rpyc_runner!" == "" if exist "!unren_rpyc_runner!" (
    del /f /q "!unren_rpyc_runner!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set /a error=!error!+!errorlevel!
)
if exist "!UNREN_TMP!\__pycache__" (
    rmdir /q /s "!UNREN_TMP!\__pycache__" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set /a error=!error!+!errorlevel!
)
if exist "__pycache__" (
    rmdir /q /s "__pycache__" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set /a error=!error!+!errorlevel!
)
if not "!decompilerdir!" == "" if exist "!decompilerdir!" (
    rmdir /q /s "!decompilerdir!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set /a error=!error!+!errorlevel!
)

if !error! NEQ 0 (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!LOGCHK.%LNG%!"
    set "UNREN_A3="
    call :elog
) else (
    set "UNREN_A1=!OK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)
goto :eof

:: Drop our console/dev mode enabler into the game folder
:console
set "unren-console=!WORKDIR!\game\unren-console.rpy"

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!TWADD.%LNG%! !YEL!!unren-console!.!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!INCASEDEL.%LNG%!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!unren-console!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!unren-console!c!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog

if exist "!unren-console!" (
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!SKIP!"
    set "UNREN_A2=!APRESENT.%LNG%!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
) else (
    >"!unren-console!.b64" (
        <nul set /p="IyBNYWRlIGJ5IChTTSkgYWthIEpvZUx1cm1lbCBAIGY5NXpvbmUudG8NCg0KZGVmaW5lIDk5OSBjb25maWcuY29uc29sZSA9IFRydWUNCmRlZmluZSA5OTkgY29uZmlnLmRldmVsb3BlciA9IFRydWUNCg=="
    )
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!choicea.%LNG%!.."
    set "UNREN_A2=!unren-console!"
    call :pwsh_exp
    if not exist "!unren-console!" (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!FCREATE.%LNG%! !YEL!!unren-console!!RES!"
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    ) else (
        set "UNREN_A1=!OK!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    )
)
timeout /T 2 >nul
goto :eof


:: Drop our debug mode enabler into the game folder
:debug
set "unren-debug=!WORKDIR!\game\unren-debug.rpy"

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!TWADD.%LNG%! !YEL!!unren-debug!.!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!INCASEDEL.%LNG%!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!unren-debug!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!unren-debug!c!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog

if exist "!unren-debug!" (
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!SKIP!"
    set "UNREN_A2=!APRESENT.%LNG%!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
) else (
    >"!unren-debug!.b64" (
        <nul set /p="IyBNYWRlIGJ5IChTTSkgYWthIEpvZUx1cm1lbCBAIGY5NXpvbmUudG8NCg0KZGVmaW5lIDk5OSBjb25maWcuZGVidWcgPSBUcnVlDQo="
    )
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!choiceb.%LNG%!.."
    set "UNREN_A2=!unren-debug!"
    call :pwsh_exp
    if not exist "!unren-debug!" (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!FCREATE.%LNG%! !YEL!!unren-debug!!RES!"
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    ) else (
        set "UNREN_A1=!OK!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    )
)
timeout /T 2 >nul
goto :eof


:: Drop our skip file into the game folder
:skip
set "unren-skip=!WORKDIR!\game\unren-skip.rpy"

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!TWADD.%LNG%! !YEL!!unren-skip!.!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!INCASEDEL.%LNG%!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!unren-skip!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!unren-skip!c!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog

if exist "!unren-skip!" (
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!SKIP!"
    set "UNREN_A2=!APRESENT.%LNG%!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
) else (
    >"!unren-skip!.b64" (
        <nul set /p="IyBNYWRlIGJ5IChTTSkgYWthIEpvZUx1cm1lbCBAIGY5NXpvbmUudG8NCg0KaW5pdCA5OTkgcHl0aG9uOg0KDQogICAgIyBNYW5kYXRvcnkNCiAgICBfcHJlZmVyZW5jZXMuYWxsb3dfc2tpcHBpbmcgPSBUcnVlDQogICAgcmVucHkuY29uZmlnLmFsbG93X3NraXBwaW5nID0gVHJ1ZQ0KDQogICAgdHJ5Og0KICAgICAgICBjb25maWcua2V5bWFwWydza2lwJ10gPSBbICdLX0xDVFJMJywgJ0tfUkNUUkwnIF0NCiAgICBleGNlcHQ6DQogICAgICAgIHBhc3MNCg0KICAgICMgVW5zZWVuIFRleHQNCiAgICBfcHJlZmVyZW5jZXMuc2tpcF91bnNlZW4gPSBUcnVlDQogICAgcmVucHkuZ2FtZS5wcmVmZXJlbmNlcy5za2lwX3Vuc2VlbiA9IFRydWUNCg0KICAgICMgQWZ0ZXIgQ2hvaWNlcw0KICAgIF9wcmVmZXJlbmNlcy5za2lwX2FmdGVyX2Nob2ljZXMgPSBUcnVlDQogICAgcmVucHkuZ2FtZS5wcmVmZXJlbmNlcy5za2lwX2FmdGVyX2Nob2ljZXMgPSBUcnVlDQoNCiAgICAjIEFsbG93IEZhc3Qgc2tpcHBpbmcNCiAgICByZW5weS5jb25maWcuZmFzdF9za2lwcGluZyA9IFRydWUNCg0KICAgICMgRnJvbSBKYXNvbjogQ29taW5nIG9mIGFnZQ0KICAgIHBlcnNpc3RlbnQuZ2FtZV9jb21wbGV0ZWQgPSBUcnVlDQo="
    )
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!choicec.%LNG%!.."
    set "UNREN_A2=!unren-skip!"
    call :pwsh_exp
    if not exist "!unren-skip!" (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!FCREATE.%LNG%! !YEL!!unren-skip!!RES!"
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    ) else (
        set "UNREN_A1=!OK!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    )
)
timeout /T 2 >nul
goto :eof


:: Drop our skip file into the game folder
:skipall
set "unren-skipall=!WORKDIR!\game\unren-skipall.rpy"

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!TWADD.%LNG%! !YEL!!unren-skipall!.!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!INCASEDEL.%LNG%!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!unren-skipall!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!unren-skipall!c!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog

if exist "!unren-skipall!" (
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!SKIP!"
    set "UNREN_A2=!APRESENT.%LNG%!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
) else (
    >"!unren-skipall!.b64" (
        <nul set /p="IyBNYWRlIGJ5IChTTSkgYWthIEpvZUx1cm1lbCBAIGY5NXpvbmUudG8NCg0KaW5pdCA5OTkgcHl0aG9uOg0KDQogICAgIyBNYW5kYXRvcnkNCiAgICBfcHJlZmVyZW5jZXMuYWxsb3dfc2tpcHBpbmcgPSBUcnVlDQogICAgcmVucHkuY29uZmlnLmFsbG93X3NraXBwaW5nID0gVHJ1ZQ0KDQogICAgdHJ5Og0KICAgICAgICBjb25maWcua2V5bWFwWydza2lwJ10gPSBbICdLX0xDVFJMJywgJ0tfUkNUUkwnIF0NCiAgICBleGNlcHQ6DQogICAgICAgIHBhc3MNCg0KICAgICMgVW5zZWVuIFRleHQNCiAgICBfcHJlZmVyZW5jZXMuc2tpcF91bnNlZW4gPSBUcnVlDQogICAgcmVucHkuZ2FtZS5wcmVmZXJlbmNlcy5za2lwX3Vuc2VlbiA9IFRydWUNCg0KICAgICMgQWZ0ZXIgQ2hvaWNlcw0KICAgIF9wcmVmZXJlbmNlcy5za2lwX2FmdGVyX2Nob2ljZXMgPSBUcnVlDQogICAgcmVucHkuZ2FtZS5wcmVmZXJlbmNlcy5za2lwX2FmdGVyX2Nob2ljZXMgPSBUcnVlDQoNCiAgICAjIFRyYW5zaXRpb25zDQogICAgX3ByZWZlcmVuY2VzLnRyYW5zaXRpb25zID0gMA0KDQogICAgIyBBbGxvdyBGYXN0IHNraXBwaW5nDQogICAgcmVucHkuY29uZmlnLmZhc3Rfc2tpcHBpbmcgPSBUcnVlDQoNCiAgICAjIEZyb20gSmFzb246IENvbWluZyBvZiBhZ2UNCiAgICBwZXJzaXN0ZW50LmdhbWVfY29tcGxldGVkID0gVHJ1ZQ0K"
    )
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!choiced.%LNG%!.."
    set "UNREN_A2=!unren-skipall!"
    call :pwsh_exp
    if not exist "!unren-skipall!" (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!FCREATE.%LNG%! !YEL!!unren-skipall!!RES!"
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    ) else (
        set "UNREN_A1=!OK!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    )
)
timeout /T 2 >nul
goto :eof


:: Drop our rollback file into the game folder
:rollback
set "unren-rollback=!WORKDIR!\game\unren-rollback.rpy"

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!TWADD.%LNG%! !YEL!!unren-rollback!.!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!INCASEDEL.%LNG%!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!unren-rollback!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!unren-rollback!c!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog

if exist "!unren-rollback!" (
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!SKIP!"
    set "UNREN_A2=!APRESENT.%LNG%!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
) else (
    >"!unren-rollback!.b64" (
        <nul set /p="IyBNYWRlIGJ5IChTTSkgYWthIEpvZUx1cm1lbCBAIGY5NXpvbmUudG8NCg0KaW5pdCA5OTkgcHl0aG9uOg0KICAgIHJlbnB5LmNvbmZpZy5yb2xsYmFja19lbmFibGVkID0gVHJ1ZQ0KICAgIHJlbnB5LmNvbmZpZy5oYXJkX3JvbGxiYWNrX2xpbWl0ID0gMjU2DQogICAgcmVucHkuY29uZmlnLnJvbGxiYWNrX2xlbmd0aCA9IDI1Ng0KICAgIGRlZiB1bnJlbl9ub2Jsb2NrKCphcmdzLCAqKmt3YXJncyk6DQogICAgICAgIHJldHVybg0KICAgIHJlbnB5LmJsb2NrX3JvbGxiYWNrID0gdW5yZW5fbm9ibG9jaw0KICAgIHRyeToNCiAgICAgICAgY29uZmlnLmtleW1hcFsncm9sbGJhY2snXSA9IFsgJ0tfUEFHRVVQJywgJ3JlcGVhdF9LX1BBR0VVUCcsICdLX0FDX0JBQ0snLCAnbW91c2Vkb3duXzQnIF0NCiAgICBleGNlcHQ6DQogICAgICAgIHBhc3MNCg=="
    )
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!choicee.%LNG%!.."
    set "UNREN_A2=!unren-rollback!"
    call :pwsh_exp
    if not exist "!unren-rollback!" (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!FCREATE.%LNG%! !YEL!!unren-rollback!!RES!"
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    ) else (
        set "UNREN_A1=!OK!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    )
)
timeout /T 2 >nul
goto :eof


:: Drop our Quick Save/Load file into the game folder
:quick
set "unren-quick=!WORKDIR!\game\unren-quick.rpy"

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!TWADD.%LNG%! !YEL!!unren-quick!.!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!INCASEDEL.%LNG%!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!unren-quick!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!unren-quick!c!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog

if exist "!unren-quick!" (
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!SKIP!"
    set "UNREN_A2=!APRESENT.%LNG%!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
) else (
    >"!unren-quick!.b64" (
        <nul set /p="IyBNYWRlIGJ5IChTTSkgYWthIEpvZUx1cm1lbCBAIGY5NXpvbmUudG8NCg0KaW5pdCA5OTkgcHl0aG9uOg0KICAgIHRyeToNCiAgICAgICAgY29uZmlnLnVuZGVybGF5WzBdLmtleW1hcFsncXVpY2tTYXZlJ10gPSBRdWlja1NhdmUoKQ0KICAgICAgICBjb25maWcua2V5bWFwWydxdWlja1NhdmUnXSA9ICdLX0Y1Jw0KICAgICAgICBjb25maWcudW5kZXJsYXlbMF0ua2V5bWFwWydxdWlja0xvYWQnXSA9IFF1aWNrTG9hZCgpDQogICAgICAgIGNvbmZpZy5rZXltYXBbJ3F1aWNrTG9hZCddID0gJ0tfRjknDQogICAgZXhjZXB0Og0KICAgICAgICBwYXNzDQo="
    )
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!choicef.%LNG%!.."
    set "UNREN_A2=!unren-quick!"
    call :pwsh_exp
    if not exist "!unren-quick!" (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!FCREATE.%LNG%! !YEL!!unren-quick!!RES!"
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    ) else (
        set "UNREN_A1=!OK!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    )
)
timeout /T 2 >nul
goto :eof


:: Drop our Quick Menu file into the game folder
:qmenu
set "unren-qmenu=!WORKDIR!\game\unren-qmenu.rpy"

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!TWADD.%LNG%! !YEL!!unren-qmenu!.!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!INCASEDEL.%LNG%!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!unren-qmenu!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!unren-qmenu!c!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog

if exist "!unren-qmenu!" (
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!SKIP!"
    set "UNREN_A2=!APRESENT.%LNG%!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
) else (
    >"!unren-qmenu!.b64" (
        <nul set /p="IyBNYWRlIGJ5IChTTSkgYWthIEpvZUx1cm1lbCBAIGY5NXpvbmUudG8NCg0KaW5pdCBweXRob246DQogICAgZGVmIGFsd2F5c19lbmFibGVfcXVpY2tfbWVudSgpOg0KICAgICAgICBzdG9yZS5xdWlja19tZW51ID0gVHJ1ZQ0KICAgICAgICByZW5weS5zaG93X3NjcmVlbigicXVpY2tfbWVudSIpDQogICAgY29uZmlnLm92ZXJsYXlfZnVuY3Rpb25zLmFwcGVuZChhbHdheXNfZW5hYmxlX3F1aWNrX21lbnUpDQoNCiAgICBkZWYgZm9yY2VfcXVpY2tfbWVudV9vbl9pbnRlcmFjdCgpOg0KICAgICAgICBzdG9yZS5xdWlja19tZW51ID0gVHJ1ZQ0KICAgIGNvbmZpZy5pbnRlcmFjdF9jYWxsYmFja3MuYXBwZW5kKGZvcmNlX3F1aWNrX21lbnVfb25faW50ZXJhY3Qp"
    )
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!choiceg.%LNG%!.."
    set "UNREN_A2=!unren-qmenu!"
    call :pwsh_exp
    if not exist "!unren-qmenu!" (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!FCREATE.%LNG%! !YEL!!unren-qmenu!!RES!"
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    ) else (
        set "UNREN_A1=!OK!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    )
)
timeout /T 2 >nul
goto :eof


:: Add the Universal Gallery Unlocker to the game folder
:add_ugu
set "ugu_name=Universal_Gallery_Unlocker ZLZK"
set "url=https://attachments.f95zone.to/2024/01/3314515_Universal_Gallery_Unlocker_2024-01-24_ZLZK.zip"
set "uguzip=!UNREN_TMP!\Universal_Gallery_Unlocker.zip"
set "uguhardzip=!UNREN_TMP!\hard.zip"
set "ugusoftzip=!UNREN_TMP!\soft.zip"
set "ugudir=!UNREN_GAMEDIR!\_mods"

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!INCASEOF.%LNG%! !RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!MAG!https://f95zone.to/threads/universal-gallery-unlocker-2024-01-24-zlzk.136812/!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!TWADD.%LNG%! !YEL!!ugudir!.!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!INCASEDEL.%LNG%!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!ugudir!\ZLZK_UGU_soft!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!choiceh.%LNG%!.."
call :elog

echo("!PWRSHELL!" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile($env:url,$env:uguzip)" >> "!UNRENLOG!"
"!PWRSHELL!" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile($env:url,$env:uguzip)" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
set "unren_dl_rc=!errorlevel!"
if !unren_dl_rc! NEQ 0 (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!UNDWNLD.%LNG%! !MAG!!url!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    goto :skip_ugu
)
if not exist "!uguzip!" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!UNDWNLD.%LNG%! !MAG!!url!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    goto :skip_ugu
)
echo("!PWRSHELL!" -NoProfile -Command "Expand-Archive -Force -LiteralPath $env:uguzip -DestinationPath $env:UNREN_TMP" >> "!UNRENLOG!"
"!PWRSHELL!" -NoProfile -Command "Expand-Archive -Force -LiteralPath $env:uguzip -DestinationPath $env:UNREN_TMP" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if !errorlevel! NEQ 0 (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!UNEXTRACT.%LNG%! !YEL!!uguzip!!RES!"
    set "UNREN_A3="
    call :elog
    goto :skip_ugu
)
if not exist "!uguhardzip!" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!FNOTFOUND.%LNG%! !YEL!!uguhardzip!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    goto :skip_ugu
)
if not exist "!ugusoftzip!" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!FNOTFOUND.%LNG%! !YEL!!ugusoftzip!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    goto :skip_ugu
)
echo("!PWRSHELL!" -NoProfile -Command "Expand-Archive -Force -LiteralPath $env:ugusoftzip -DestinationPath $env:WORKDIR" >> "!UNRENLOG!"
"!PWRSHELL!" -NoProfile -Command "Expand-Archive -Force -LiteralPath $env:ugusoftzip -DestinationPath $env:WORKDIR" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if !errorlevel! NEQ 0 (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!UNEXTRACT.%LNG%! !YEL!!ugusoftzip!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    goto :skip_ugu
) else (
    set "UNREN_A1=!OK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)
:skip_ugu
if exist "!ugusoftzip!" del /f /q "!ugusoftzip!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if exist "!uguhardzip!" del /f /q "!uguhardzip!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if exist "!uguzip!" del /f /q "!uguzip!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if exist "!UNREN_TMP!\readme.txt" del /f /q "!UNREN_TMP!\readme.txt" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
timeout /T 2 >nul
goto :eof


:: Add the Universal Choice Descriptor to the game folder
:add_ucd
set "ucd_name=Universal_Choice_Descriptor ZLZK"
set "url=https://attachments.f95zone.to/2024/01/3314453_Universal_Choice_Descriptor.zip"
set "ucdzip=!UNREN_TMP!\Universal_Choice_Descriptor.zip"
set "ucdzip_part1=!UNREN_TMP!\Universal_Choice_Descriptor_[2024-01-24]_[ZLZK].zip"
set "ucdzip_part2=!UNREN_TMP!\ZLZK_[2024-01-24]_[ZLZK].zip"
set "ucd_part1=!UNREN_TMP!\part1.zip"
set "ucd_part2=!UNREN_TMP!\part2.zip"
set "ucddir=!UNREN_GAMEDIR!\_mods\"

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!INCASEOF.%LNG%!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!MAG!https://f95zone.to/threads/universal-gallery-unlocker-2024-01-24-zlzk.136812/!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!TWADD.%LNG%! !YEL!!ucddir!.!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!INCASEDEL.%LNG%!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!ucddir!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!choicei.%LNG%!.."
call :elog

echo("!PWRSHELL!" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile($env:url,$env:ucdzip)" >> "!UNRENLOG!"
"!PWRSHELL!" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile($env:url,$env:ucdzip)" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
set "unren_dl_rc=!errorlevel!"
if !unren_dl_rc! NEQ 0 (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!UNDWNLD.%LNG%! !MAG!!url!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    goto :skip_ucd
)
if not exist "!ucdzip!" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!UNDWNLD.%LNG%! !MAG!!url!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    goto :skip_ucd
)
echo("!PWRSHELL!" -NoProfile -Command "Expand-Archive -Force -LiteralPath $env:ucdzip -DestinationPath $env:UNREN_TMP" >> "!UNRENLOG!"
"!PWRSHELL!" -NoProfile -Command "Expand-Archive -Force -LiteralPath $env:ucdzip -DestinationPath $env:UNREN_TMP" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if !errorlevel! NEQ 0 (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!UNEXTRACT.%LNG%! !YEL!!ucdzip!!RES!"
    set "UNREN_A3="
    call :elog
    goto :skip_ucd
)
if not exist "!ucdzip_part1!" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!FNOTFOUND.%LNG%! !YEL!!ucdzip_part1!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    goto :skip_ucd
) else (
    move /y "!ucdzip_part1!" "!ucd_part1!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
)
if not exist "!ucdzip_part2!" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!FNOTFOUND.%LNG%! !YEL!!ucdzip_part2!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    goto :skip_ucd
) else (
    move /y "!ucdzip_part2!" "!ucd_part2!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
)
echo("!PWRSHELL!" -NoProfile -Command "Expand-Archive -Force -LiteralPath $env:ucd_part1 -DestinationPath $env:WORKDIR" >> "!UNRENLOG!"
"!PWRSHELL!" -NoProfile -Command "Expand-Archive -Force -LiteralPath $env:ucd_part1 -DestinationPath $env:WORKDIR" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if !errorlevel! NEQ 0 (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!UNEXTRACT.%LNG%! !YEL!!ucdzip_part1!!RES!"
    set "UNREN_A3="
    call :elog
    goto :skip_ucd
)
echo("!PWRSHELL!" -NoProfile -Command "Expand-Archive -Force -LiteralPath $env:ucd_part2 -DestinationPath $env:WORKDIR" >> "!UNRENLOG!"
"!PWRSHELL!" -NoProfile -Command "Expand-Archive -Force -LiteralPath $env:ucd_part2 -DestinationPath $env:WORKDIR" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if !errorlevel! NEQ 0 (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!UNEXTRACT.%LNG%! !YEL!!ucdzip_part2!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    goto :skip_ucd
)
set "UNREN_A1=!OK!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
:skip_ucd
if exist "!ucdzip!" del /f /q "!ucdzip!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if exist "!ucdzip_part1!" del /f /q "!ucdzip_part1!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if exist "!ucd_part1!" del /f /q "!ucd_part1!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if exist "!ucdzip_part2!" del /f /q "!ucdzip_part2!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if exist "!ucd_part2!" del /f /q "!ucd_part2!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if exist "!UNREN_TMP!\readme.txt" del /f /q "!UNREN_TMP!\readme.txt" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
timeout /T 2 >nul
goto :eof


:: Download and install Universal Transparent Text Box Mod by Penfold Mole
:add_utbox
set "utboxmsg.en=Checking for 7zip.exe availability."
set "utboxmsg.fr=Vérification de la disponibilité de 7zip.exe."
set "utboxmsg.es=Verificación de la disponibilidad de 7zip.exe."
set "utboxmsg.it=Verifica la disponibilità di 7zip.exe."
set "utboxmsg.de=7zip.exe Verfication."
set "utboxmsg.ru=Проверка доступности 7zip.exe."
set "utboxmsg.zh=检查7zip.exe的可用性。"

set "utbox_name=Universal Transparent Text Box Mod"
set "url=https://attachments.f95zone.to/2023/12/3214690_RenPy_universal_transparent_textbox_mod_v2.6.4_by_Penfold_Mole.7z"
set "utboxzip=!UNREN_TMP!\RenPy_Transparent_Text_Box_Mod.7z"
set "utbox_file=!UNREN_GAMEDIR!\y_outline.rpy"
set "utbox_tdir=!UNREN_TMP!\utbox"

set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!utboxmsg.%LNG%!.."
call :elog
:: Need 7z.exe for extraction
if not defined _7ZIPLOC (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!FNOTFOUND.%LNG%! !YEL!7z.exe!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    timeout /T 2 >nul
    goto :skip_utbox
)
if not exist "!_7ZIPLOC!" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!FNOTFOUND.%LNG%! !YEL!!_7ZIPLOC!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    timeout /T 2 >nul
    goto :skip_utbox
) else (
    set "UNREN_A1=!OK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!INCASEOF.%LNG%! !RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!MAG!https://f95zone.to/threads/renpy-transparent-text-box-mod-v2-6-4.11925/!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!TWADD.%LNG%! !YEL!!utbox_file!.!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!INCASEDEL.%LNG%!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!utbox_file!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!choicej.%LNG%!.."
call :elog
echo("!PWRSHELL!" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile($env:url,$env:utboxzip)" >> "!UNRENLOG!"
"!PWRSHELL!" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile($env:url,$env:utboxzip)" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
set "unren_dl_rc=!errorlevel!"
if !unren_dl_rc! NEQ 0 (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!UNDWNLD.%LNG%! !MAG!!url!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    goto :skip_utbox
)
if not exist "!utboxzip!" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!UNDWNLD.%LNG%! !MAG!!url!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    goto :skip_utbox
) else (
    if not exist "!_7ZIPLOC!" goto :skip_utbox
    echo("!_7ZIPLOC!" x -y -o"!utbox_tdir!" "!utboxzip!" >> "!UNRENLOG!"
    "!_7ZIPLOC!" x -y -o"!utbox_tdir!" "!utboxzip!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    if !errorlevel! NEQ 0 (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!UNEXTRACT.%LNG%! !YEL!!utboxzip!!RES!"
        set "UNREN_A3="
        call :elog
        goto :skip_utbox
    )
    if not exist "!utbox_tdir!\game\y_outline.rpy" (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!UNEXTRACT.%LNG%! !YEL!!utboxzip!!RES!"
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        goto :skip_utbox
    ) else (
        move /y "!utbox_tdir!\game\y_outline.rpy" "!UNREN_GAMEDIR!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
        if exist "!utbox_file!" (
            set "UNREN_A1=!OK!"
            set "UNREN_A2="
            set "UNREN_A3="
            call :elog
        ) else (
            set "UNREN_A1=!NOK!"
            set "UNREN_A2=!FNOTFOUND.%LNG%! !YEL!!utbox_file!!RES!"
            set "UNREN_A3="
            call :elog
            set "UNREN_A1=."
            set "UNREN_A2="
            set "UNREN_A3="
            call :elog
        )
    )
)
:skip_utbox
if exist "!utboxzip!" if not "!utboxzip!" == "" (del /f /q "!utboxzip!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!")
if exist "!utbox_tdir!" if not "!utbox_tdir!" == "" (rd /s /q "!utbox_tdir!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!")

timeout /T 2 >nul
goto :eof


:: Download 0x52_URM and add to the game
:add_urm
set "urm_name=0x52_URM"
set "url=https://attachments.f95zone.to/2025/07/5028578_0x52_URM.zip"
set "urm_zip=!UNREN_TMP!\0x52_URM.zip"
set "urm_tmp=!urm_zip!.tmp"
set "urm_rpa=!UNREN_GAMEDIR!\0x52_URM.rpa"

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!INCASEOF.%LNG%! !RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!MAG!https://f95zone.to/threads/universal-renpy-mod-urm-2-6-2-mod-any-renpy-game-yourself.48025/!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!TWADD.%LNG%! !YEL!!urm_rpa!.!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!INCASEDEL.%LNG%!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!urm_rpa!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!choicek.%LNG%!.."
call :elog

echo("!PWRSHELL!" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile($env:url,$env:urm_tmp)" >> "!UNRENLOG!"
"!PWRSHELL!" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile($env:url,$env:urm_tmp)" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
set "unren_dl_rc=!errorlevel!"
if !unren_dl_rc! NEQ 0 (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!UNDWNLD.%LNG%! !YEL!!urm_name!.zip.!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    goto :skip_urm
)
if not exist "!urm_tmp!" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!UNDWNLD.%LNG%! !YEL!!urm_name!.zip.!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    goto :skip_urm
) else (
    move /y "!urm_tmp!" "!urm_zip!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    echo("!PWRSHELL!" -NoProfile -Command "Expand-Archive -Force -LiteralPath $env:urm_zip -DestinationPath $env:UNREN_GAMEDIR" >> "!UNRENLOG!"
    "!PWRSHELL!" -NoProfile -Command "Expand-Archive -Force -LiteralPath $env:urm_zip -DestinationPath $env:UNREN_GAMEDIR" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
	if !errorlevel! NEQ 0 (
		set "UNREN_A1=!NOK!"
		set "UNREN_A2=!FNOTFOUND.%LNG%! !YEL!!urm_name!!RES!"
		set "UNREN_A3="
		call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
	) else (
		set "UNREN_A1=!OK!"
		set "UNREN_A2="
		set "UNREN_A3="
		call :elog
	)
)
:skip_urm
if exist "!urm_tmp!" del /f /q "!urm_tmp!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if exist "!urm_zip!" del /f /q "!urm_zip!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
timeout /T 2 >nul
goto :eof


:: Add a custom add-on
:add_custom_addon
set "download.en=Download and install a custom add-on from a URL or local path."
set "download.fr=Téléchargez et installez un add-on personnalisé à partir d'une URL ou d'un chemin local."
set "download.es=Descarga e instala un complemento personalizado desde una URL o ruta local."
set "download.it=Scarica e installa un add-on personalizzato dall'URL o dal percorso locale."
set "download.de=Laden und installieren Sie ein benutzerdefiniertes Add-on aus einer URL oder einem lokalen Pfad."
set "download.ru=Загрузите и установите пользовательский аддон по URL или локальному пути."
set "download.zh=从 URL 或本地路径下载并安装自定义插件。"

set "custom_name.en=Custom Add-on"
set "custom_name.fr=Add-on personnalisé"
set "custom_name.es=Add-on personalizado"
set "custom_name.it=Add-on personalizzato"
set "custom_name.de=Benutzerdefiniertes Add-on"
set "custom_name.ru=Пользовательский аддон"
set "custom_name.zh=自定义插件"

set "enter_url.en=Enter the URL or local path to the add-on (zip, rar, or folder): "
set "enter_url.fr=Entrez l'URL ou le chemin local vers l'add-on (zip, rar ou dossier) : "
set "enter_url.es=Ingrese la URL o ruta local al add-on (zip, rar o carpeta): "
set "enter_url.it=Inserisci l'URL o il percorso locale all'add-on (zip, rar o cartella): "
set "enter_url.de=Geben Sie die URL oder den lokalen Pfad zum Add-on ein (zip, rar oder Ordner): "
set "enter_url.ru=Введите URL или локальный путь к аддону (zip, rar или папка): "
set "enter_url.zh=输入插件的 URL 或本地路径（zip、rar 或文件夹）："

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!TWADD.%LNG%! !YEL!!WORKDIR!\game\!custom_name.%LNG%!...!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!choicep.%LNG%!.."
set "UNREN_A2="
set "UNREN_A3="
call :elog

set "addon_path="
set "temp_zip="
set "source="
set /p "addon_path=!enter_url.%LNG%!"
if defined addon_path set "addon_path=!addon_path:"=!"
if not defined addon_path (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=No path provided."
    set "UNREN_A3="
    call :elog
    goto :eof
)

:: Check if it's a URL or local path
"!PWRSHELL!" -NoProfile -Command "if ($env:addon_path -match '^https?://') { exit 0 } else { exit 1 }" >nul
if !errorlevel! EQU 0 (
    :: It's a URL
    set "temp_zip=!UNREN_TMP!\custom_addon.zip"
    set "UNREN_A1=-n"
    set "UNREN_A2=!EMPTY!"
    set "UNREN_A3=!download.%LNG%!.."
    call :elog
    echo("!PWRSHELL!" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile($env:addon_path,$env:temp_zip)" >> "!UNRENLOG!"
    "!PWRSHELL!" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile($env:addon_path,$env:temp_zip)" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set "unren_dl_rc=!errorlevel!"
    if !unren_dl_rc! NEQ 0 (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!UNDWNLD.%LNG%! !MAG!!addon_path!!RES!"
        set "UNREN_A3="
        call :elog
        goto :skip_custom
    )
    if not exist "!temp_zip!" (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!UNDWNLD.%LNG%! !MAG!!addon_path!!RES!"
        set "UNREN_A3="
        call :elog
        goto :skip_custom
    )
    set "source=!temp_zip!"
) else (
    :: Local path
    if not exist "!addon_path!" (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!FNOTFOUND.%LNG%! !YEL!!addon_path!!RES!"
        set "UNREN_A3="
        call :elog
        goto :skip_custom
    )
    set "source=!addon_path!"
)

:: Check if it's a zip/rar or folder
if exist "!source!\*" (
    :: It's a folder, copy it
    set "UNREN_A1=Copying folder..."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    "!SystemRoot!\System32\xcopy.exe" "!source!" "!UNREN_GAMEDIR!\" /E /I /H /Y 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    if !errorlevel! NEQ 0 (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=Failed to copy folder."
        set "UNREN_A3="
        call :elog
    ) else (
        set "UNREN_A1=!OK!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    )
) else (
    :: Assume it's an archive
    set "UNREN_A1=-n"
    set "UNREN_A2=!EMPTY!"
    set "UNREN_A3=Extracting archive..."
    call :elog
    echo("!PWRSHELL!" -NoProfile -Command "Expand-Archive -Force -LiteralPath $env:source -DestinationPath $env:UNREN_GAMEDIR" >> "!UNRENLOG!"
    "!PWRSHELL!" -NoProfile -Command "Expand-Archive -Force -LiteralPath $env:source -DestinationPath $env:UNREN_GAMEDIR" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    if !errorlevel! NEQ 0 (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!UNEXTRACT.%LNG%! !YEL!!source!!RES!"
        set "UNREN_A3="
        call :elog
    ) else (
        set "UNREN_A1=!OK!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    )
)

:skip_custom
if defined temp_zip if exist "!temp_zip!" del /f /q "!temp_zip!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
timeout /T 2 >nul
goto :eof


:: Replace any character name in game files
:replace_anyname
set "renaname.en=Please input the new name (without quotes): "
set "renaname.fr=Veuillez saisir le nouveau nom (sans guillemets) : "
set "renaname.es=Por favor ingrese el nuevo nombre (sin comillas): "
set "renaname.it=Si prega di inserire il nuovo nome (senza virgolette): "
set "renaname.de=Bitte geben Sie den neuen Namen (ohne Anführungszeichen) ein: "
set "renaname.ru=Пожалуйста, введите новое имя (без кавычек): "
set "renaname.zh=请输入新名称（不带引号）："

set "renaname2.en=No name provided."
set "renaname2.fr=Aucun nom fourni."
set "renaname2.es=No se proporcionó ningún nombre."
set "renaname2.it=Nome non fornito."
set "renaname2.de=Kein Name angegeben."
set "renaname2.ru=Имя не указано."
set "renaname2.zh=未提供名称。"

set "renaname3.en=Please input the old name (without quotes): "
set "renaname3.fr=Veuillez saisir l'ancien nom (sans guillemets) : "
set "renaname3.es=Por favor ingrese el nombre antiguo (sin comillas): "
set "renaname3.it=Si prega di inserire il vecchio nome (senza virgolette): "
set "renaname3.de=Bitte geben Sie den alten Namen (ohne Anführungszeichen) ein: "
set "renaname3.ru=Пожалуйста, введите старое имя (без кавычек): "
set "renaname3.zh=请输入旧名称（不带引号）："

set "unr-unkonwn=!UNREN_GAMEDIR!\unr-unkonwn.rpy"

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
:oldname
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "oldname="
echo(oldname=!renaname3.%LNG%! >> "!UNRENLOG!"
set /p "oldname=!renaname3.%LNG%!"
if defined oldname set "oldname=!oldname:"=!"
if defined oldname (
    set "unren_badname=0"
    "!PWRSHELL!" -NoProfile -Command "if ($env:oldname.IndexOfAny([IO.Path]::GetInvalidFileNameChars()) -ge 0 -or $env:oldname.Contains('..') -or $env:oldname -eq '.') { exit 1 }" >nul 2>&1 || set "unren_badname=1"
    if "!unren_badname!" == "1" set "oldname="
    set "unren_badname="
)

if "!oldname!" == "" (
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!renaname2.%LNG%!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    goto :oldname
) else (
    echo(oldname=!oldname! >> "!UNRENLOG!"
)
set "unr-unkonwn=!UNREN_GAMEDIR!\unr-!oldname!.rpy"

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!TWADD.%LNG%! !YEL!!unr-unkonwn!.!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!INCASEDEL.%LNG%!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!unr-unkonwn!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!unr-unkonwn!c!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog

:newname
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "newname="
echo(newname=!renaname.%LNG%! >> "!UNRENLOG!"
set /p "newname=!renaname.%LNG%!"
if defined newname set "newname=!newname:"=!"

if "!newname!" == "" (
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!renaname2.%LNG%!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    goto :newname
) else (
    echo(newname=!newname! >> "!UNRENLOG!"
)

>"!unr-unkonwn!.b64" (
    <nul set /p="IyBNYWRlIGJ5IChTTSkgYWthIEpvZUx1cm1lbCBAIGY5NXpvbmUudG8NCg0KaW5pdCA5OTkgcHl0aG9uOg0KICAgIGltcG9ydCByZQ0KDQogICAgIyBQbGFjZWhvbGRlcnMgcmVwbGFjZWQgYnkgUG93ZXJTaGVsbCBiZWZvcmUgZXhlY3V0aW9uDQogICAgT0xEID0gIm9sZG5hbWUiDQogICAgTkVXID0gIm5ld25hbWUiDQoNCiAgICBkZWYgX2Nhc2VfbGlrZShzLCBtb2RlbCk6DQogICAgICAgICMgQWxpZ24gdGhlIGNhc2Ugb2YgcyB3aXRoIHRoYXQgb2YgbW9kZWwgKHVwcGVyLCBUaXRsZSwgbG93ZXIpDQogICAgICAgIGlmIG1vZGVsLmlzdXBwZXIoKToNCiAgICAgICAgICAgIHJldHVybiBzLnVwcGVyKCkNCiAgICAgICAgZWxpZiBtb2RlbFs6MV0uaXN1cHBlcigpIGFuZCBtb2RlbFsxOl0uaXNsb3dlcigpOg0KICAgICAgICAgICAgcmV0dXJuIHMuY2FwaXRhbGl6ZSgpDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICByZXR1cm4gcy5sb3dlcigpDQoNCiAgICBkZWYgcmVwbGFjZV90ZXh0KHQpOg0KICAgICAgICBvbGQgPSBPTEQNCiAgICAgICAgbmV3ID0gTkVXDQoNCiAgICAgICAgb19lc2MgPSByZS5lc2NhcGUob2xkKQ0KICAgICAgICBmX29sZCA9IG9sZFs6MV0NCiAgICAgICAgZl9uZXcgPSBuZXdbOjFdDQoNCiAgICAgICAgIyAxKSBSZXBsYWNlbWVudCBvZiB0aGUgZW50aXJlIHdvcmQgKGNhc2UtaW5zZW5zaXRpdmUpIHdpdGggY2FzZSByZXN0b3JhdGlvbg0KICAgICAgICBiYXNlX3BhdCA9IHJlLmNvbXBpbGUociJcYiglcylcYiIgJSBvX2VzYywgcmUuSUdOT1JFQ0FTRSkNCiAgICAgICAgZGVmIGJhc2VfcmVwbChtKToNCiAgICAgICAgICAgIHJldHVybiBfY2FzZV9saWtlKG5ldywgbS5ncm91cCgxKSkNCiAgICAgICAgdCA9IGJhc2VfcGF0LnN1YihiYXNlX3JlcGwsIHQpDQoNCiAgICAgICAgIyAyKSBTdHV0dGVyaW5nIHR5cGU6IGMtY29ubm9yIC0+IGotam9lIChhbmQgY2FzZSB2YXJpYW50cykNCiAgICAgICAgc3QxX3BhdCA9IHJlLmNvbXBpbGUociJcYiglcyktKCVzKVxiIiAlIChyZS5lc2NhcGUoZl9vbGQpLCBvX2VzYyksIHJlLklHTk9SRUNBU0UpDQogICAgICAgIGRlZiBzdDFfcmVwbChtKToNCiAgICAgICAgICAgIHByZWYgPSBtLmdyb3VwKDEpICAgICAgICMgcHJlZml4IGxldHRlciAoYy9DKQ0KICAgICAgICAgICAgb2xkX3BhcnQgPSBtLmdyb3VwKDIpICAgIyB3b3JkIChjb25ub3IvQ29ubm9yL0NPTk5PUikNCiAgICAgICAgICAgIG5ld193b3JkID0gX2Nhc2VfbGlrZShuZXcsIG9sZF9wYXJ0KQ0KICAgICAgICAgICAgbmV3X2ZpcnN0ID0gZl9uZXcudXBwZXIoKSBpZiBwcmVmLmlzdXBwZXIoKSBlbHNlIGZfbmV3Lmxvd2VyKCkNCiAgICAgICAgICAgIHJldHVybiAiJXMtJXMiICUgKG5ld19maXJzdCwgbmV3X3dvcmQpDQogICAgICAgIHQgPSBzdDFfcGF0LnN1YihzdDFfcmVwbCwgdCkNCg0KICAgICAgICAjIDMpIFN0dXR0ZXJpbmcgdHlwZTogY28tY29ubm9yIC0+IGpvLWpvZSAoYW5kIGNhc2UgdmFyaWFudHMpDQogICAgICAgIHN0Ml9wYXQgPSByZS5jb21waWxlKHIiXGIoJXMpKG8pLSglcylcYiIgJSAocmUuZXNjYXBlKGZfb2xkKSwgb19lc2MpLCByZS5JR05PUkVDQVNFKQ0KICAgICAgICBkZWYgc3QyX3JlcGwobSk6DQogICAgICAgICAgICBwcmVmID0gbS5ncm91cCgxKSAgICAgICAjIHByZWZpeCBsZXR0ZXIgKGMvQykNCiAgICAgICAgICAgIG9jaGFyID0gbS5ncm91cCgyKSAgICAgICMgJ28nIG9yICdPJw0KICAgICAgICAgICAgb2xkX3BhcnQgPSBtLmdyb3VwKDMpICAgIyB3b3JkIChjb25ub3IvQ29ubm9yL0NPTk5PUikNCiAgICAgICAgICAgIG5ld193b3JkID0gX2Nhc2VfbGlrZShuZXcsIG9sZF9wYXJ0KQ0KICAgICAgICAgICAgbmV3X2ZpcnN0ID0gZl9uZXcudXBwZXIoKSBpZiBwcmVmLmlzdXBwZXIoKSBlbHNlIGZfbmV3Lmxvd2VyKCkNCiAgICAgICAgICAgICMgS2VlcCB0aGUgY2FzZSBvZiB0aGUgJ28nIGxldHRlciBhcyBlbmNvdW50ZXJlZA0KICAgICAgICAgICAgcmV0dXJuICIlcyVzLSVzIiAlIChuZXdfZmlyc3QsIG9jaGFyLCBuZXdfd29yZCkNCiAgICAgICAgdCA9IHN0Ml9wYXQuc3ViKHN0Ml9yZXBsLCB0KQ0KDQogICAgICAgIHJldHVybiB0DQoNCiAgICBjb25maWcucmVwbGFjZV90ZXh0ID0gcmVwbGFjZV90ZXh0DQogICAgZGVsIHJlcGxhY2VfdGV4dA0K"
)
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!choicel.%LNG%!.."
set "UNREN_A2=!unr-unkonwn!"
call :pwsh_exp
if not exist "!unr-unkonwn!" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!FNOTFOUND.%LNG%! !YEL!!unr-unkonwn!!RES!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    goto :anynameend
) else (
    if exist "!unr-unkonwn!.b64" del /f /q "!unr-unkonwn!.b64" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set "UNREN_RPY_TARGET=!unr-unkonwn!"
    set "UNREN_RPY_OLD=!oldname!"
    set "UNREN_RPY_NEW=!newname!"
    echo("!PWRSHELL!" -NoProfile -Command "$ErrorActionPreference='Stop'; $c=[IO.File]::ReadAllText($env:UNREN_RPY_TARGET,[Text.Encoding]::UTF8); $o=$env:UNREN_RPY_OLD.Replace('\','\\').Replace([string][char]34,'\'+[char]34); $n=$env:UNREN_RPY_NEW.Replace('\','\\').Replace([string][char]34,'\'+[char]34); $c=[regex]::Replace($c,'oldname|newname',{param($m) if($m.Value -eq 'oldname'){$o}else{$n}}); [IO.File]::WriteAllText($env:UNREN_RPY_TARGET,$c,(New-Object Text.UTF8Encoding $false))" >> "!UNRENLOG!"
    "!PWRSHELL!" -NoProfile -Command "$ErrorActionPreference='Stop'; $c=[IO.File]::ReadAllText($env:UNREN_RPY_TARGET,[Text.Encoding]::UTF8); $o=$env:UNREN_RPY_OLD.Replace('\','\\').Replace([string][char]34,'\'+[char]34); $n=$env:UNREN_RPY_NEW.Replace('\','\\').Replace([string][char]34,'\'+[char]34); $c=[regex]::Replace($c,'oldname|newname',{param($m) if($m.Value -eq 'oldname'){$o}else{$n}}); [IO.File]::WriteAllText($env:UNREN_RPY_TARGET,$c,(New-Object Text.UTF8Encoding $false))" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set "unren_rpy_rc=!errorlevel!"
    set "UNREN_RPY_TARGET="
    set "UNREN_RPY_OLD="
    set "UNREN_RPY_NEW="
    if !unren_rpy_rc! NEQ 0 (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!LOGCHK.%LNG%!"
        set "UNREN_A3="
        call :elog
        goto :anynameend
    )
    if not exist "!unr-unkonwn!" (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!FNOTFOUND.%LNG%! !YEL!!unr-unkonwn!!RES!"
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        goto :anynameend
    ) else (
        set "rename4.en=Renamed character from !YEL!!oldname!!RES! to !YEL!!newname!!RES!"
        set "rename4.fr=Personnage renommé de !YEL!!oldname!!RES! à !YEL!!newname!!RES!"
        set "rename4.es=Personaje renombrado de !YEL!!oldname!!RES! a !YEL!!newname!!RES!"
        set "rename4.it=Personaggio rinominato da !YEL!!oldname!!RES! a !YEL!!newname!!RES!"
        set "rename4.de=Charakter umbenannt von !YEL!!oldname!!RES! zu !YEL!!newname!!RES!"
        set "rename4.ru=Персонаж переименован с !YEL!!oldname!!RES! на !YEL!!newname!!RES!"
        set "rename4.zh=角色已从 !YEL!!oldname!!RES! 重命名为 !YEL!!newname!!RES!"

        set "UNREN_A1=!OK!"
        set "UNREN_A2=!rename4.%LNG%!"
        set "UNREN_A3="
        call :elog
    )
    if exist "!unr-unkonwn!.tmp" del /f /q "!unr-unkonwn!.tmp" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
)

:anynameend
timeout /T 2 >nul
goto :eof


:: Remove nasty sync folder
:nasty_sync
set "unren-nsync=!WORKDIR!\game\unren-nsync.rpy"

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!TWADD.%LNG%! !YEL!!unren-nsync!.!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!INCASEDEL.%LNG%!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!unren-nsync!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!YEL!!unren-nsync!c!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog

if exist "!unren-nsync!" (
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!SKIP!"
    set "UNREN_A2=!APRESENT.%LNG%!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
) else (
    >"!unren-nsync!" (
        echo(# Made by ^(SM^) aka JoeLurmel @ f95zone.to
        echo.
        echo(init 9999 python:
        echo(    renpy.config.has_sync = False
        echo(    renpy.config.extra_savedirs = []
        echo.
    )
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=-n"
    set "UNREN_A2=!EMPTY!"
    set "UNREN_A3=!choicen.%LNG%!.."
    call :elog
    if not exist "!unren-nsync!" (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!FCREATE.%LNG%! !YEL!!unren-nsync!!RES!"
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    ) else (
        set "UNREN_A1=!OK!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    )
)
timeout /T 2 >nul
goto :eof


:: Restore .org files into their original name
:restore_files
cd /d "!WORKDIR!"

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!choicer.%LNG%!"
set "UNREN_A2="
set "UNREN_A3="
call :elog

set "file_found=0"
set "prevDir="
setlocal DisableDelayedExpansion
for /R ".\game" %%f in (*.rpa.org *.rpy.org *.rpyc.org) do (
    set "currDir=%%~dpf"
    set "orgfile=%%f"
    set "filename=%%~nxf"
    call :unren_restore_record
)
endlocal & set "file_found=%file_found%"

if !file_found! EQU 0 (
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!SKIP!"
    set "UNREN_A2=!NOTFOUND.%LNG%!."
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)
timeout /T 2 >nul
goto :eof


:: Delete .org files made by the script
:delete_backups
cd /d "!WORKDIR!"

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!choices.%LNG%!"
set "UNREN_A2="
set "UNREN_A3="
call :elog

set "file_found=0"
set "prevDir="
setlocal DisableDelayedExpansion
for /R ".\game" %%f in (*.rpa.org *.rpy.org *.rpyc.org) do (
    set "currDir=%%~dpf"
    set "orgfile=%%f"
    set "filename=%%~nxf"
    call :unren_delete_record
)
endlocal & set "file_found=%file_found%"

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
if !file_found! EQU 0 (
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!SKIP!"
    set "UNREN_A2=!NOTFOUND.%LNG%!."
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    exit /b 1
)
timeout /T 2 >nul
goto :eof


:: Extract text for translation purpose
:extract_text
set "translation_lang=english"
if /i "!LNG!" == "en"  set "translation_lang=english"
if /i "!LNG!" == "fr"  set "translation_lang=french"
if /i "!LNG!" == "es"  set "translation_lang=spanish"
if /i "!LNG!" == "it"  set "translation_lang=italian"
if /i "!LNG!" == "de"  set "translation_lang=german"
if /i "!LNG!" == "ru"  set "translation_lang=russian"
if /i "!LNG!" == "zh"  set "translation_lang=chinese"

cd /d "!WORKDIR!"

set "etext1.en=Searching for game name"
set "etext1.fr=Recherche du nom du jeu"
set "etext1.es=Buscando el nombre del juego"
set "etext1.it=Cercando il nome del gioco"
set "etext1.de=Suche nach dem Spieletitel"
set "etext1.ru=Поиск названия игры"
set "etext1.zh=正在搜索游戏名称"

set "etext2.en=No game files found with .exe or .py extensions."
set "etext2.fr=Aucun fichier de jeu trouvé avec les extensions .exe ou .py."
set "etext2.es=No se encontraron archivos de juego con las extensiones .exe -o .py."
set "etext2.it=Nessun file di gioco trovato con le estensioni .exe -o .py."
set "etext2.de=Keine Spieldateien mit den Erweiterungen .exe oder .py gefunden."
set "etext2.ru=Не найдено игровых файлов с расширениями .exe или .py."
set "etext2.zh=未找到带有 .exe 或 .py 扩展名的游戏文件。"

set "etext3.en=Enter the target translation language (!YEL!!translation_lang!!RES! by default): "
set "etext3.fr=Entrez la langue de traduction cible (!YEL!!translation_lang!!RES! par défaut) : "
set "etext3.es=Ingrese el idioma de traducción objetivo (!YEL!!translation_lang!!RES! por defecto): "
set "etext3.it=Inserisci la lingua di traduzione di destinazione (!YEL!!translation_lang!!RES! per impostazione predefinita): "
set "etext3.de=Geben Sie die Zielsprache für die Übersetzung ein (!YEL!!translation_lang!!RES! standardmäßig): "
set "etext3.ru=Введите целевой язык перевода (!YEL!!translation_lang!!RES! по умолчанию): "
set "etext3.zh=输入目标翻译语言（默认 !YEL!!translation_lang!!RES!）："

set "etext4.en=Unable to extract text for translation."
set "etext4.fr=Impossible d'extraire le texte pour la traduction."
set "etext4.es=No se pudo extraer el texto para la traducción."
set "etext4.it=Impossibile estrarre il testo per la traduzione."
set "etext4.de=Fehler beim Extrahieren des Textes für die Übersetzung."
set "etext4.ru=Не удалось извлечь текст для перевода."
set "etext4.zh=无法提取文本用于翻译。"

set "etext5.en=Please input the game name (without extension): "
set "etext5.fr=Veuillez saisir le nom du jeu (sans extension) : "
set "etext5.es=Por favor, ingrese el nombre del juego (sin extensión): "
set "etext5.it=Si prega di inserire il nome del gioco (senza estensione): "
set "etext5.de=Bitte geben Sie den Namen des Spiels ein (ohne Erweiterung): "
set "etext5.ru=Пожалуйста, введите название игры (без расширения): "
set "etext5.zh=请输入游戏名称（不带扩展名）："

set "etext6.en=No *.rpy files found in the game directory."
set "etext6.fr=Aucun fichier *.rpy trouvé dans le répertoire du jeu."
set "etext6.es=No se encontraron archivos *.rpy en el directorio del juego."
set "etext6.it=Nessun file *.rpy trovato nella directory del gioco."
set "etext6.de=Keine *.rpy-Dateien im Spielverzeichnis gefunden."
set "etext6.ru=Не удалось найти *.rpy-файлы в каталоге игры."
set "etext6.zh=未找到游戏目录中的 *.rpy 文件。"

set "etext7.en=Please use option 2 to decompile the game first."
set "etext7.fr=Veuillez utiliser l'option 2 pour décompiler le jeu d'abord."
set "etext7.es=Por favor, use la opción 2 para descompilar el juego primero."
set "etext7.it=Si prega di utilizzare l'opzione 2 per decompilare il gioco prima."
set "etext7.de=Bitte verwenden Sie zuerst Option 2, um das Spiel zudekompilieren."
set "etext7.ru=Пожалуйста, сначала используйте опцию 2, чтобы декомпилировать игру."
set "etext7.zh=请先使用选项 2 来反编译游戏。"

set "etext8.en=Please use option 1 to unpack the game first."
set "etext8.fr=Veuillez utiliser l'option 1 pour désarchiver le jeu d'abord."
set "etext8.es=Por favor, use la opcion 1 para descomprimir el juego primero."
set "etext8.it=Si prega di utilizzare l'opzione 1 per disarchivare il gioco prima."
set "etext8.de=Bitte verwenden Sie zuerst Option 1, um das Spiel zu entpacken."
set "etext8.ru=Пожалуйста, сначала используйте опцию 1, чтобы распаковать игру."
set "etext8.zh=请先使用选项 1 来解压游戏。"

:: Check if needed files for extraction are present
"!PYTHONGAME!" !PYNOASSERT! -c "exec('import os,sys\nrpy=0\nrpyc=False\ntarget=sys.argv[1] if len(sys.argv)>1 and sys.argv[1] else os.path.join(os.environ.get(\'WORKDIR\',\'\'),\'game\')\nif sys.version_info[0]<3 and isinstance(target,str):\n    try:\n        import ctypes\n        from ctypes import wintypes\n        c=ctypes.windll.kernel32.GetCommandLineW;c.restype=wintypes.LPWSTR\n        p=ctypes.windll.shell32.CommandLineToArgvW;p.argtypes=[wintypes.LPCWSTR,ctypes.POINTER(ctypes.c_int)];p.restype=ctypes.POINTER(wintypes.LPWSTR)\n        n=ctypes.c_int();v=p(c(),ctypes.byref(n));a=[v[i] for i in range(n.value)]\n        if len(a)>1: target=a[-1]\n    except Exception:\n        target=target.decode(\'mbcs\',\'ignore\')\nfor root,dirs,files in os.walk(target):\n    dirs[:]=[d for d in dirs if d.lower() != \'tl\']\n    for name in files:\n        ext=os.path.splitext(name)[1].lower()\n        if ext == \'.rpy\':\n            rpy+=1\n            if rpy > 3:\n                sys.exit(0)\n        elif ext == \'.rpyc\':\n            rpyc=True\nsys.exit(1 if rpyc else 2)')" "!UNREN_GAMEDIR!" 2>>"!UNRENLOG!"
set "translation_status=!errorlevel!"
if not "!translation_status!" == "0" (
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!etext6.%LNG%!"
    set "UNREN_A3="
    call :elog
    if "!translation_status!" == "1" (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!etext7.%LNG%!"
        set "UNREN_A3="
        call :elog
    ) else (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!etext8.%LNG%!"
        set "UNREN_A3="
        call :elog
    )
    timeout /T 2 >nul
    exit /b 1
)

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
if not "!OPTION!" == "m" echo.
set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!etext1.%LNG%!..."
call :elog

:: find the current game name by checking the presence of same name with .exe, .py and .sh extension
setlocal DisableDelayedExpansion
set "fname="
for %%f in (*.exe) do if exist "%%~dpnf.py" (
    set "fname=%%~nf"
    goto :unren_name_found
)
:unren_name_found
set "unren_export="
if defined fname set "unren_export=%fname:^=^^%"
if defined unren_export set "unren_export=%unren_export:!=^!%"
endlocal & set "fname=%unren_export%"!UNREN_EMPTY!
if defined fname (
    set "UNREN_A1=!OK!"
    set "UNREN_A2=!YEL!!fname!!RES!"
    set "UNREN_A3="
    call :elog
    goto :found_name
)

:: If no name found, ask user to input the name
if "!fname!" == "" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!etext2.%LNG%!"
    set "UNREN_A3="
    call :elog
    goto :input_name
)

:input_name
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "fname="
set /p "fname=!etext5.%LNG%!"
if defined fname set "fname=!fname:"=!"
if not defined fname (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!etext2.%LNG%!"
    set "UNREN_A3="
    call :elog
    goto :input_name
) else (
    if not exist "!fname!.py" (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!etext2.%LNG%!"
        set "UNREN_A3="
        call :elog
        goto :input_name
    )
)

:found_name
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "unren_tl_default=!translation_lang!"
if not defined unren_tl_default set "unren_tl_default=english"
set /p "translation_lang=!etext3.%LNG%!"
if defined translation_lang set "translation_lang=!translation_lang:"=!"
if not defined translation_lang set "translation_lang=!unren_tl_default!"
set "unren_tl_default="

if not exist "!UNREN_GAMEDIR!\tl\" (
    mkdir "!UNREN_GAMEDIR!\tl"
)

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!choicet.%LNG%!..."
call :elog

cd /d "!WORKDIR!"
echo("!PYTHONGAME!" !PYNOASSERT! "!fname!.py" "!EXTRACTDIR!" translate "!translation_lang!" >> "!UNRENLOG!"
"!PYTHONGAME!" !PYNOASSERT! -c "!UNREN_PYBOOT!" "!fname!.py" "!EXTRACTDIR!" translate "!translation_lang!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if !errorlevel! NEQ 0 (
	set "UNREN_A1=!NOK!"
	set "UNREN_A2=!etext4.%LNG%!"
	set "UNREN_A3="
	call :elog
) else (
    set "UNREN_A1=!OK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)
timeout /T 2 >nul
goto :eof


:: Check if old registry key is present and require Administrator rights to remove it
:check_old_reg
echo("!REGEXE!" query "HKLM\Software\Classes\Directory\shell\Run!SCRIPTNAME!" >> "!UNRENLOG!"
"!REGEXE!" query "HKLM\Software\Classes\Directory\shell\Run!SCRIPTNAME!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if !errorlevel! EQU 0 (
    set "OLDREG=1"
) else (
    set "OLDREG=0"
)
goto :eof


:: Add entry to registry
:add_reg
set "areg1.en=This will add an entry to the right-click menu for folders."
set "areg1.fr=Cela ajoutera une entrée au menu contextuel pour les dossiers."
set "areg1.es=Esto añadirá una entrada al menú contextual para las carpetas."
set "areg1.it=Questo aggiungerà una voce al menu contestuale per le cartelle."
set "areg1.de=Dies wird einen Eintrag zum Rechtsklick-Menü für Ordner hinzufügen."
set "areg1.ru=Это добавит элемент в контекстное меню для папок."
set "areg1.zh=这将为文件夹添加右键菜单项。"

set "areg2.en=When you select this option,"
set "areg2.fr=Lorsque vous sélectionnez cette option,"
set "areg2.es=Cuando seleccione esta opción,"
set "areg2.it=Quando selezioni questa opzione,"
set "areg2.de=Wenn Sie diese Option auswählen,"
set "areg2.ru=Когда вы выберете эту опцию,"
set "areg2.zh=当您选择此选项时，"

set "areg2a.en=the script !YEL!!SCRIPTDIR!!SCRIPTNAME!!RES! will be executed."
set "areg2a.fr=le script !YEL!!SCRIPTDIR!!SCRIPTNAME!!RES! sera exécuté."
set "areg2a.es=se ejecutará el script !YEL!!SCRIPTDIR!!SCRIPTNAME!!RES!."
set "areg2a.it=verrà eseguito lo script !YEL!!SCRIPTDIR!!SCRIPTNAME!!RES!."
set "areg2a.de=wird das Skript !YEL!!SCRIPTDIR!!SCRIPTNAME!!RES! ausgeführt."
set "areg2a.ru=будет выполнен скрипт !YEL!!SCRIPTDIR!!SCRIPTNAME!!RES!."
set "areg2a.zh=脚本 !YEL!!SCRIPTDIR!!SCRIPTNAME!!RES! 将被执行。"

set "areg3.en=Adding the right-click menu entry to the registry"
set "areg3.fr=Ajout de l'entrée de menu contextuel au registre"
set "areg3.es=Adding the right-click menu entry to the registry"
set "areg3.it=Aggiunta della voce del menu contestuale al registro"
set "areg3.de=Hinzufügen des Rechtsklick-Menüeintrags zur Registrierung"
set "areg3.ru=Добавление элемента контекстного меню в реестр"
set "areg3.zh=正在向注册表添加右键菜单项"

set "areg4.en=Run !SCRIPTNAME! Script"
set "areg4.fr=Exécuter le script !SCRIPTNAME!"
set "areg4.es=Ejecutar el script !SCRIPTNAME!"
set "areg4.it=Esegui lo script !SCRIPTNAME!"
set "areg4.de=Führen Sie das Skript !SCRIPTNAME! aus"
set "areg4.ru=Запустить скрипт !SCRIPTNAME!"
set "areg4.zh=运行 !SCRIPTNAME! 脚本"

set "areg5.en=You need to first remove the old registry key with the - option."
set "areg5.fr=Vous deez d'abord supprimer l'ancienne clé du registre avec l'option -."
set "areg5.es=Primero debe eliminar la clave de registro antigua con la opción -."
set "areg5.it=Devi prima rimuovere la vecchia chiave di registro con l'opzione -."
set "areg5.de=Sie müssen zuerst den alten Registrierungsschlüssel mit der - Option entfernen."
set "areg5.ru=Сначала вам нужно удалить старый ключ реестра с помощью опции -. "
set "areg5.zh=您需要先使用 - 选项删除旧的注册表键。"

call :check_old_reg
if !OLDREG! EQU 1 (
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!YEL!!areg5.%LNG%!!RES!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."
    exit /b
)

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!areg1.%LNG%!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!areg2.%LNG%!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!areg2a.%LNG%!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!areg3.%LNG%!..."
call :elog

call :unren_remove_shell_launcher
set "UNREN_SHELL_LAUNCHER="
"!PWRSHELL!" -NoProfile -Command "$ErrorActionPreference='Stop'; $d=Join-Path $env:LOCALAPPDATA ('UnRen\'+[Guid]::NewGuid().ToString('N')); New-Item -ItemType Directory -Path $d -ErrorAction Stop|Out-Null; $p=Join-Path $d 'launch.ps1'; $b=[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($env:UNREN_SELF)); $q=[char]34; $pct=[char]37; $s='# UnRen owned Explorer launcher v1'+[Environment]::NewLine+'param([string]$SelectedPath)'+[Environment]::NewLine+'$env:UNREN_SHELL_SELF=[Text.Encoding]::Unicode.GetString([Convert]::FromBase64String('''+$b+'''))'+[Environment]::NewLine+'$env:UNREN_SHELL_DIR=$SelectedPath'+[Environment]::NewLine+'& ($env:SystemRoot+''\System32\cmd.exe'') /d /v:off /s /c '+[char]39+$q+$q+$pct+'UNREN_SHELL_SELF'+$pct+$q+' '+$q+$pct+'UNREN_SHELL_DIR'+$pct+$q+$q+[char]39; [IO.File]::WriteAllText($p,$s,[Text.Encoding]::Unicode); [IO.File]::WriteAllText((Join-Path $env:UNREN_TMP 'shell_launcher.txt'),$p,(New-Object Text.UTF8Encoding($false)))" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if errorlevel 1 exit /b 1
set /p "UNREN_SHELL_LAUNCHER="<"!UNREN_TMP!\shell_launcher.txt"
if not defined UNREN_SHELL_LAUNCHER exit /b 1
"!REGEXE!" add "HKCU\Software\Classes\Directory\shell\Run!SCRIPTNAME!" /ve /d "!areg4.%LNG%!" /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
set "error=!errorlevel!"
"!REGEXE!" add "HKCU\Software\Classes\Directory\shell\Run!SCRIPTNAME!" /v "Icon" /d "!SystemRoot!\System32\shell32.dll,-154" /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
"!REGEXE!" add "HKCU\Software\Classes\Directory\shell\Run!SCRIPTNAME!" /v "UnRenLauncher" /t REG_SZ /d "!UNREN_SHELL_LAUNCHER!" /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
set /a error=!error!+!errorlevel!
"!REGEXE!" add "HKCU\Software\Classes\Directory\shell\Run!SCRIPTNAME!\command" /ve /d "\"!PWRSHELL!\" -NoProfile -ExecutionPolicy Bypass -File \"!UNREN_SHELL_LAUNCHER!\" \"%%V\"" /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
set /a error=!error!+!errorlevel!
"!REGEXE!" add "HKCU\Software\Classes\Directory\Background\shell\Run!SCRIPTNAME!" /ve /d "!areg4.%LNG%!" /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
set "error=!errorlevel!"
"!REGEXE!" add "HKCU\Software\Classes\Directory\Background\shell\Run!SCRIPTNAME!" /v "Icon" /d "!SystemRoot!\System32\shell32.dll,-154" /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
set /a error=!error!+!errorlevel!
"!REGEXE!" add "HKCU\Software\Classes\Directory\Background\shell\Run!SCRIPTNAME!\command" /ve /d "\"!PWRSHELL!\" -NoProfile -ExecutionPolicy Bypass -File \"!UNREN_SHELL_LAUNCHER!\" \"%%V\"" /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
set /a error=!error!+!errorlevel!
if !error! EQU 0 (
	set "UNREN_A1=!OK!"
	set "UNREN_A2="
	set "UNREN_A3="
	call :elog
) else (
	set "UNREN_A1=!NOK!"
	set "UNREN_A2=!LOGCHK.%LNG%!"
	set "UNREN_A3="
	call :elog
)
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog

timeout /T 2 >nul
goto :eof


:: Remove entry from registry
:remove_reg
set "rreg1.en=This will remove the previously added entry from the right-click menu for folders."
set "rreg1.fr=Cela supprimera l'entrée précédemment ajoutée du menu contextuel pour les dossiers."
set "rreg1.es=Esto eliminará la entrada previamente añadida del menú contextual para las carpetas."
set "rreg1.it=Questo rimuoverà la voce precedentemente aggiunta dal menu contestuale per le cartelle."
set "rreg1.de=Dies wird den zuvor hinzugefügten Eintrag aus dem Rechtsklick-Menü für Ordner entfernen."
set "rreg1.ru=Это удалит ранее добавленный элемент из контекстного меню для папок."
set "rreg1.zh=这将移除先前为文件夹添加的右键菜单项。"

set "rreg2.en=Removing the right-click menu entry from the registry"
set "rreg2.fr=Suppression de l'entrée de menu contextuel du registre"
set "rreg2.es=Eliminando la entrada del menú contextual del registro"
set "rreg2.it=Rimozione della voce del menu contestuale dal registro"
set "rreg2.de=Entfernen des Rechtsklick-Menüeintrags aus der Registrierung"
set "rreg2.ru=Удаление элемента контекстного меню из реестра"
set "rreg2.zh=正在从注册表中移除右键菜单项"

:: Remove registry key with Administrator rights if old registry key is present,
:: otherwise remove registry key with current user rights
set "OLDREG=0"
call :check_old_reg
if !OLDREG! EQU 1 (
    call :check_admin
)

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!rreg1.%LNG%!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!rreg2.%LNG%!..."
call :elog

call :unren_remove_shell_launcher
set "error=0"
if !OLDREG! EQU 1 (
    "!REGEXE!" query "HKLM\SOFTWARE\Classes\Directory\shell\RunUnrenForAll" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    if !errorlevel! EQU 0 (
        "!REGEXE!" delete "HKLM\SOFTWARE\Classes\Directory\shell\RunUnrenForAll" /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
        set "error=!errorlevel!"
    )
    "!REGEXE!" query "HKLM\SOFTWARE\Classes\Directory\shell\Run!SCRIPTNAME!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    if !errorlevel! EQU 0 (
        "!REGEXE!" delete "HKLM\SOFTWARE\Classes\Directory\shell\Run!SCRIPTNAME!" /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
        set /a error=!error!+!errorlevel!
    )
    "!REGEXE!" query "HKLM\SOFTWARE\Classes\Directory\Background\shell\Run!SCRIPTNAME!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    if !errorlevel! EQU 0 (
        "!REGEXE!" delete "HKLM\SOFTWARE\Classes\Directory\Background\shell\Run!SCRIPTNAME!" /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
        set /a error=!error!+!errorlevel!
    )
    if !error! NEQ 0 (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!ARIGHT.%LNG%!"
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        pause>nul|set /p=".      !ANYKEY.%LNG%!..."

        set "UNREN_A1=3"
        call :exitn
    )
) else (
    "!REGEXE!" query "HKCU\Software\Classes\Directory\shell\Run!SCRIPTNAME!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    if !errorlevel! EQU 0 (
        "!REGEXE!" delete "HKCU\Software\Classes\Directory\shell\Run!SCRIPTNAME!" /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
        set "error=!errorlevel!"
    )
    "!REGEXE!" query "HKCU\Software\Classes\Directory\Background\shell\Run!SCRIPTNAME!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    if !errorlevel! EQU 0 (
        "!REGEXE!" delete "HKCU\Software\Classes\Directory\Background\shell\Run!SCRIPTNAME!" /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
        set /a error=!error!+!errorlevel!
    )
    if !error! NEQ 0 (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    )
)
if !error! EQU 0 (
    set "UNREN_A1=!OK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "OLDREG=0"
)

timeout /T 2 >nul
goto :eof


:: Check for administrative privileges
:check_admin
setlocal
set "admright.en=Check Admin right"
set "admright.fr=Vérification des droits administrateur"
set "admright.es=Comprobando derechos de administrador"
set "admright.it=Controllo dei diritti di amministratore"
set "admright.de=Überprüfung der Administratorrechte"
set "admright.ru=Проверка прав администратора"
set "admright.zh=检查管理员权限"

set "admright2.en=You did not run this script with administrator privileges."
set "admright2.fr=Vous n'avez pas lancé ce script avec des droits administrateur."
set "admright2.es=No ha iniciado este script con derechos de administrador."
set "admright2.it=Non hai avviato questo script con diritti di amministratore."
set "admright2.de=Sie haben dieses Skript nicht mit Administratorrechten gestartet."
set "admright2.ru=Вы не запустили этот скрипт с правами администратора."
set "admright2.zh=您没有以管理员权限运行此脚本。"

set "admright3.en=Restart the script with administrator rights."
set "admright3.fr=Relance du script avec des droits administrateur."
set "admright3.es=Reinicie el script con derechos de administrador."
set "admright3.it=Riavvia lo script con diritti di amministratore."
set "admright3.de=Starten Sie das Skript mit Administratorrechten neu."
set "admright3.ru=Перезапустите скрипт с правами администратора."
set "admright3.zh=请以管理员权限重新启动脚本。"

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!admright.%LNG%!..."
call :elog

"!SystemRoot!\System32\net.exe" session 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if !errorlevel! EQU 0 (
    set "UNREN_A1=!OK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
) else (
	set "UNREN_A1=!NOK!"
	set "UNREN_A2="
	set "UNREN_A3="
	call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!admright2.%LNG%!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!admright3.%LNG%!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    timeout /T 2 >nul
    set "UNREN_CMD_EXE=!SystemRoot!\System32\cmd.exe"
    set "UNREN_ELEV_DIR=!WORKDIR_ARG!"
    "!PWRSHELL!" -NoProfile -Command "$q=[char]34; $pct=[char]37; $enc=[Text.Encoding]::Unicode; $names=@('UNREN_SELF','UNREN_ELEV_DIR','UNREN_START_ARG2','UNREN_START_ARG3'); $s=''; foreach($n in $names){$v=[Environment]::GetEnvironmentVariable($n); $b=[Convert]::ToBase64String($enc.GetBytes([string]$v)); $s+='$env:'+$n+'=[Text.Encoding]::Unicode.GetString([Convert]::FromBase64String('''+$b+'''));'}; $s+='& ($env:SystemRoot+''\System32\cmd.exe'') /d /v:off /s /c '+[char]39+$q+$q+$pct+'UNREN_SELF'+$pct+$q+' '+$q+$pct+'UNREN_ELEV_DIR'+$pct+$q+' '+$q+$pct+'UNREN_START_ARG2'+$pct+$q+' '+$q+$pct+'UNREN_START_ARG3'+$pct+$q+$q+[char]39; $b=[Convert]::ToBase64String($enc.GetBytes($s)); Start-Process -FilePath (Get-Process -Id $PID).Path -ArgumentList ('-NoProfile -EncodedCommand '+$b) -WorkingDirectory $env:UNREN_CWD -Verb RunAs -ErrorAction Stop" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set "unren_elev_rc=!errorlevel!"
    set "UNREN_CMD_EXE="
    if !unren_elev_rc! NEQ 0 (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!LOGCHK.%LNG%!"
        set "UNREN_A3="
        call :elog
        timeout /T 2 >nul
        endlocal
        goto :eof
    )

    endlocal
    set "UNREN_A1=0"

    goto :exitn
)
endlocal
goto :eof


:: Replace batch file if updated an set relauch if needed
:update_file
set "updating.en=Updating batch file: "
set "updating.fr=Mise à jour du fichier batch : "
set "updating.es=Actualizando archivo por lotes: "
set "updating.it=Aggiornamento del file batch: "
set "updating.de=Aktualisierung der Batch-Datei: "
set "updating.ru=Обновление пакетного файла: "
set "updating.zh=正在更新批处理文件："

set "rupdating.en=Updating the running batch file: "
set "rupdating.fr=Mise à jour du fichier batch en cours : "
set "rupdating.es=Actualizando el archivo por lotes en ejecución: "
set "rupdating.it=Aggiornamento del file batch in esecuzione: "
set "rupdating.de=Aktualisierung der laufenden Batch-Datei: "
set "rupdating.ru=Обновление запущенного пакетного файла: "
set "rupdating.zh=正在更新运行中的批处理文件："

set "batch_name=!UNREN_A1!"
set "running_batch=!SCRIPTNAME!"

:: Guard missing downloaded file before fc.exe
if not exist "!UPD_TDIR!\!batch_name!.bat" goto :eof

:: If no difference do nothing
if exist "!SCRIPTDIR!!batch_name!.bat" (
    "!SystemRoot!\System32\fc.exe" "!UPD_TDIR!\!batch_name!.bat" "!SCRIPTDIR!!batch_name!.bat" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    if !errorlevel! EQU 0 (
        goto :eof
    )
)

:: Check if the new batch file is different from the running one
if /i "!batch_name!.bat" == "!running_batch!" goto :special_upd

set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!updating.%LNG%! !YEL!!SCRIPTDIR!!batch_name!.bat!RES!"
call :elog
move /y "!SCRIPTDIR!!batch_name!.bat" "!SCRIPTDIR!!batch_name!.old" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if !errorlevel! NEQ 0 (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!LOGCHK.%LNG%!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    set "UNREN_A1=2"
    call :exitn
)
copy /y "!UPD_TDIR!\!batch_name!.bat" "!SCRIPTDIR!!batch_name!.bat" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if !errorlevel! NEQ 0 (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!LOGCHK.%LNG%!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    set "UNREN_A1=2"
    call :exitn
) else (
    set "UNREN_A1=!OK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)
timeout /T 2 >nul
goto :eof


:special_upd
set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!rupdating.%LNG%! !YEL!!SCRIPTDIR!!batch_name!.bat !RES!"
call :elog
copy /y "!SCRIPTDIR!!batch_name!.bat" "!SCRIPTDIR!!batch_name!.old" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if !errorlevel! NEQ 0 (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!LOGCHK.%LNG%!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    set "UNREN_A1=2"
    call :exitn
)
copy /y "!UPD_TDIR!\!batch_name!.bat" "!SCRIPTDIR!!batch_name!-new.bat" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if !errorlevel! NEQ 0 (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!LOGCHK.%LNG%!"
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    set "UNREN_A1=2"
    call :exitn
) else (
    set "UNREN_A1=!OK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)
set "relaunch=1"
goto :eof


:: When it's not unavailable, show message and exit
:unavailable
setlocal enabledelayedexpansion
if !RENPYVERSION! LEQ 7 (
    set "unavailable.en=This feature is unavailable in this version."
    set "unavailable.fr=Cette fonctionnalité n'est pas disponible dans cette version."
    set "unavailable.es=Esta función no está disponible en esta versión."
    set "unavailable.it=Questa funzione non è disponibile in questa versione."
    set "unavailable.de=Diese Funktion ist in dieser Version nicht verfügbar."
    set "unavailable.ru=Эта функция недоступна в этой версии."
    set "unavailable.zh=此功能在此版本中不可用。"
) else (
    set "unavailable.en=This feature is unavailable for now, need more coding."
    set "unavailable.fr=Cette fonctionnalité n'est pas disponible pour le moment, nécessite plus de codage."
    set "unavailable.es=Esta función no está disponible por ahora, necesita más codificación."
    set "unavailable.it=Questa funzione non è disponibile per ora, necessita di più codice."
    set "unavailable.de=Diese Funktion ist derzeit nicht verfügbar, es wird mehr Programmierung benötigt."
    set "unavailable.ru=Эта функция недоступна, требуется больше кода."
    set "unavailable.zh=此功能暂不可用，需要更多编码。"
)

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!WARN!"
set "UNREN_A2=!unavailable.%LNG%!"
set "UNREN_A3="
call :elog

timeout /T 2 >nul
endlocal
goto :eof


:: Verify if an update is necessary
:check_update
:: This URL should point to a text file containing the latest version link
set "upd_url=https://github.com/Lurmel/UnRen-forall/blob/main/UnRen-link.txt?raw=true"
set "upd_link=UnRen-link"
set "upd_file=UnRen-new"
set "new_upd=0"
set "relaunch=0"

set "cupd1.en=Checking for updates"
set "cupd1.fr=Vérification des mises à jour"
set "cupd1.es=Comprobando si hay actualizaciones"
set "cupd1.it=Controllo degli aggiornamenti"
set "cupd1.de=Überprüfung auf Updates"
set "cupd1.ru=Проверка обновлений"
set "cupd1.zh=正在检查更新"

set "cupd2.en=No updates found."
set "cupd2.fr=Aucune mise à jour trouvée."
set "cupd2.es=No se encontraron actualizaciones."
set "cupd2.it=Nessun aggiornamento trovato."
set "cupd2.de=Keine Updates gefunden."
set "cupd2.ru=Обновлений не найдено."
set "cupd2.zh=未找到更新。"

set "cupd3.en=An update is available."
set "cupd3.fr=Une mise à jour est disponible."
set "cupd3.es=Una actualización está disponible."
set "cupd3.it=Un aggiornamento è disponibile."
set "cupd3.de=Ein Update ist verfügbar."
set "cupd3.ru=Доступно обновление."
set "cupd3.zh=有可用的更新。"

set "cupd4.en=Downloading the latest version from:"
set "cupd4.fr=Téléchargement de la dernière version depuis :"
set "cupd4.es=Descargando la última versión desde:"
set "cupd4.it=Download dell'ultima versione da:"
set "cupd4.de=Herunterladen der neuesten Version von:"
set "cupd4.ru=Загрузка последней версии с:"
set "cupd4.zh=正在从以下位置下载最新版本："

set "cupd5.en=Update complete."
set "cupd5.fr=Mise à jour terminée."
set "cupd5.es=Actualización completa."
set "cupd5.it=Aggiornamento completato."
set "cupd5.de=Update abgeschlossen."
set "cupd5.ru=Обновление завершено."
set "cupd5.zh=更新完成。"

set "cupd6.en=Error downloading update."
set "cupd6.fr=Erreur lors du téléchargement de la mise à jour."
set "cupd6.es=Error al descargar la actualización."
set "cupd6.it=Errore durante il download dell'aggiornamento."
set "cupd6.de=Fehler beim Herunterladen des Updates."
set "cupd6.ru=Ошибка при загрузке обновления."
set "cupd6.zh=下载更新时出错。"

set "cupd7.en=Do you want to update now? [Y/N] (default: N):"
set "cupd7.fr=Voulez-vous faire la mise à jour maintenant ? [O/N] (défaut : N) :"
set "cupd7.es=¿Desea actualizar ahora? [S/N] (predeterminado: N):"
set "cupd7.it=Vuoi aggiornare adesso? [S/N] (impostazione predefinita: N):"
set "cupd7.de=Möchten Sie jetzt aktualisieren? [Y/N] (Standard: N):"
set "cupd7.ru=Хотите обновиться сейчас? [Y/N] (по умолчанию: N):"
set "cupd7.zh=是否立即更新？[Y/N]（默认 N）："

set "cupd8.en=No download update link found."
set "cupd8.fr=Aucun lien de téléchargement de mise à jour trouvé."
set "cupd8.es=No se encontró el enlace de descarga de la actualización."
set "cupd8.it=Non è stato trovato il link per il download dell'aggiornamento."
set "cupd8.de=Kein Download-Update-Link gefunden."
set "cupd8.ru=Ссылка для загрузки обновления не найдена."
set "cupd8.zh=未找到下载更新链接。"

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!cupd1.%LNG%!..."
call :elog
set "UNREN_UPD_META_TMP=!UNREN_TMP!\!upd_link!.tmp"
if exist "!UNREN_UPD_META_TMP!" del /f /q "!UNREN_UPD_META_TMP!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
echo("!PWRSHELL!" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile($env:upd_url,$env:UNREN_UPD_META_TMP)" >> "!UNRENLOG!"
"!PWRSHELL!" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile($env:upd_url,$env:UNREN_UPD_META_TMP)" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
set "unren_dl_rc=!errorlevel!"
if !unren_dl_rc! NEQ 0 (
    if exist "!UNREN_UPD_META_TMP!" del /f /q "!UNREN_UPD_META_TMP!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!cupd6.%LNG%!"
    set "UNREN_A3="
    call :elog
    goto :eof
)
if not exist "!UNREN_UPD_META_TMP!" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!cupd6.%LNG%!"
    set "UNREN_A3="
    call :elog
    goto :eof
) else (
    REM First time
    if not exist "!SCRIPTDIR!!upd_link!.txt" (
        copy /y nul "!SCRIPTDIR!!upd_link!.txt" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    )
    "!SystemRoot!\System32\fc.exe" "!UNREN_UPD_META_TMP!" "!SCRIPTDIR!!upd_link!.txt" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    if !errorlevel! GEQ 1 (
        set "UNREN_A1=!OK!"
        set "UNREN_A2=!YEL!!cupd3.%LNG%!!RES!"
        set "UNREN_A3="
        call :elog

        set "UNREN_UPDATE_META=!UNREN_UPD_META_TMP!"
        call :unren_update_metadata
        if not defined forall_url (
            set "UNREN_A1=!NOK!"
            set "UNREN_A2=!YEL!!cupd8.%LNG%!!RES!"
            set "UNREN_A3="
            call :elog
            set "UNREN_A1=."
            set "UNREN_A2="
            set "UNREN_A3="
            call :elog
            timeout /T 2 >nul
            goto :eof
        )
        echo(!forall_url!

        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=!cupd7.%LNG%!"
        set "UNREN_A2=OSJYN"
        set "UNREN_A3=N"
        set "UNREN_A4=!CTIME!"
        set "UNREN_A5=-rawMsg"
        call :choiceEx
        if not defined UNREN_CHOICE_OK exit /b 1
        if errorlevel 5 goto :eof
        if not errorlevel 1 goto :eof
        set "new_upd=1"
    ) else (
        set "UNREN_A1=!SKIP!"
        set "UNREN_A2=!YEL!!cupd2.%LNG%!!RES!"
        set "UNREN_A3="
        call :elog

        goto :eof
    )
)

set "UNREN_A1=."
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!INCASEOF.%LNG%!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
set "UNREN_A1=!MAG!!URL_REF!!RES!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
if !new_upd! EQU 1 (
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=-n"
    set "UNREN_A2=!EMPTY!"
    set "UNREN_A3=!cupd4.%LNG%! !YEL!!forall_url!!RES!..."
    call :elog
    set "UNREN_UPD_FILE_TMP=!UNREN_TMP!\!upd_file!.tmp"
    set "UNREN_UPD_FILE_ZIP=!UNREN_TMP!\!upd_file!.zip"
    if exist "!UNREN_UPD_FILE_TMP!" del /f /q "!UNREN_UPD_FILE_TMP!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    echo("!PWRSHELL!" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile($env:forall_url,$env:UNREN_UPD_FILE_TMP)" >> "!UNRENLOG!"
    "!PWRSHELL!" -NoProfile -Command "(New-Object System.Net.WebClient).DownloadFile($env:forall_url,$env:UNREN_UPD_FILE_TMP)" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    set "unren_dl_rc=!errorlevel!"
    if !unren_dl_rc! NEQ 0 (
        if exist "!UNREN_UPD_FILE_TMP!" del /f /q "!UNREN_UPD_FILE_TMP!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!YEL!!cupd6.%LNG%!!RES!"
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        timeout /T 2 >nul

        goto :eof
    )
    if not exist "!UNREN_UPD_FILE_TMP!" (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!YEL!!cupd6.%LNG%!!RES!"
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        timeout /T 2 >nul

        goto :eof
    ) else (
        move /y "!UNREN_UPD_FILE_TMP!" "!UNREN_UPD_FILE_ZIP!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
        if not exist "!UNREN_UPD_FILE_ZIP!" (
            set "UNREN_A1=!NOK!"
            set "UNREN_A2=!YEL!!cupd6.%LNG%!!RES!"
            set "UNREN_A3="
            call :elog
            set "UNREN_A1=."
            set "UNREN_A2="
            set "UNREN_A3="
            call :elog
            timeout /T 2 >nul

            goto :eof
        ) else (
            if exist "!UPD_TDIR!" rd /s /q "!UPD_TDIR!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
            mkdir "!UPD_TDIR!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
            echo("!PWRSHELL!" -NoProfile -Command "Expand-Archive -LiteralPath $env:UNREN_UPD_FILE_ZIP -DestinationPath $env:UPD_TDIR -Force" >> "!UNRENLOG!"
            "!PWRSHELL!" -NoProfile -Command "Expand-Archive -LiteralPath $env:UNREN_UPD_FILE_ZIP -DestinationPath $env:UPD_TDIR -Force" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
            if !errorlevel! NEQ 0 (
                if exist "!UNREN_UPD_FILE_ZIP!" del /f /q "!UNREN_UPD_FILE_ZIP!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
                set "UNREN_A1=!NOK!"
                set "UNREN_A2=!YEL!!cupd6.%LNG%!!RES!"
                set "UNREN_A3="
                call :elog
                set "UNREN_A1=."
                set "UNREN_A2="
                set "UNREN_A3="
                call :elog
                timeout /T 2 >nul

                goto :eof
            ) else (
                del /f /q "!UNREN_UPD_FILE_ZIP!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
            )
            for %%f in (forall) do (
                set "UNREN_A1=UnRen-%%~f"
                call :update_file
            )
            copy /y "!UNREN_UPD_META_TMP!" "!SCRIPTDIR!!upd_link!.txt" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
            rd /s /q "!UPD_TDIR!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
            if !relaunch! EQU 1 (
                set "UNREN_A1=."
                set "UNREN_A2="
                set "UNREN_A3="
                call :elog
                timeout /T 2 >nul
                set "UNREN_NEW_SELF=!SCRIPTDIR!!BASENAME!-new.bat"
                start "!SCRIPTNAME!" "!SystemRoot!\System32\cmd.exe" /d /v:off /s /c ""%%UNREN_NEW_SELF%%" "%%WORKDIR_ARG%%""

                set "UNREN_A1=0"
                call :exitn
            )
            set "UNREN_A1=."
            set "UNREN_A2="
            set "UNREN_A3="
            call :elog
            set "UNREN_A1=!OK!"
            set "UNREN_A2=!YEL!!cupd5.%LNG%!!RES!"
            set "UNREN_A3="
            call :elog
            set "UNREN_A1=."
            set "UNREN_A2="
            set "UNREN_A3="
            call :elog
        )
    )
)
timeout /T 2 >nul
goto :eof


:: Check if all files were downloaded successfully
:check_all_files
set "cfile.en=Verification that all files are present"
set "cfile.fr=Vérification que tous les fichiers sont présents"
set "cfile.es=Verificación de que todos los archivos están presentes"
set "cfile.it=Verifica che tutti i file siano presenti"
set "cfile.de=Überprüfung, ob alle Dateien vorhanden sind"
set "cfile.ru=Проверка наличия всех файлов"
set "cfile.zh=验证所有文件是否存在"

set "cdwnld.en=Download the missing file from:"
set "cdwnld.fr=Télécharger le fichier manquant depuis :"
set "cdwnld.es=Descargar el archivo faltante de:"
set "cdwnld.it=Scarica il file mancante da:"
set "cdwnld.de=Fehlende Datei herunterladen von:"
set "cdwnld.ru=Скачать недостающий файл с:"
set "cdwnld.zh=从以下位置下载缺失的文件："

set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!cfile.%LNG%!..."
call :elog
for %%F in (legacy current forall) do (
    if not exist "!SCRIPTDIR!UnRen-%%~F.bat" (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!YEL!!FNOTFOUND.%LNG%! !YEL!UnRen-%%~F !RES!"
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=!cdwnld.%LNG%! !RES!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=!MAG!!URL_REF! !RES!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        pause>nul|set /p=".      !ANYKEY.%LNG%!..."

        set "UNREN_A1=3"
        call :exitn
    ) else (
        <nul set /p="."
    )
)

:: Cleaning after an update
if /i "!BASENAME:~-4!" == "-new" (
    set "BASENAMENONEW=!BASENAME:~0,-4!"
) else (
    set "BASENAMENONEW=!BASENAME!"
)
if exist "!SCRIPTDIR!!BASENAMENONEW!-new.bat" (
    if /i "!SCRIPTNAME!" == "!BASENAMENONEW!-new.bat" (
        copy /y "!SCRIPTDIR!!BASENAMENONEW!-new.bat" "!SCRIPTDIR!!BASENAMENONEW!.bat" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    ) else (
        del /f /q "!SCRIPTDIR!!BASENAMENONEW!-new.bat" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    )
)
del /f /q "!SCRIPTDIR!!BASENAMENONEW!.old" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"

set "UNREN_A1=!OK!"
set "UNREN_A2="
set "UNREN_A3="
call :elog
exit /b


:: Remove username from the log file.
:remove_username
setlocal enabledelayedexpansion
set "templog=!UNREN_TMP!\!BASENAME!.log.temp"

set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!choicez.%LNG%!..."
call :elog
if exist "!UNRENLOG!" (
    echo("!PWRSHELL!" -NoProfile -Command "$c=[IO.File]::ReadAllText($env:UNRENLOG,[Text.Encoding]::UTF8); $c=[regex]::Replace($c,'(?i)\\Users\\[^\\]+','\Users\XXX'); [IO.File]::WriteAllText($env:templog,$c,(New-Object Text.UTF8Encoding $false))" >> "!UNRENLOG!"
    "!PWRSHELL!" -NoProfile -Command "$c=[IO.File]::ReadAllText($env:UNRENLOG,[Text.Encoding]::UTF8); $c=[regex]::Replace($c,'(?i)\\Users\\[^\\]+','\Users\XXX'); [IO.File]::WriteAllText($env:templog,$c,(New-Object Text.UTF8Encoding $false))" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    if !errorlevel! EQU 0 (
        copy /y "!templog!" "!UNRENLOG!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
        del /f /q "!templog!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
        set "UNREN_A1=!OK!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        timeout /T 2 >nul
    ) else (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!LOGCHK.%LNG%!"
        set "UNREN_A3="
        call :elog
        timeout /T 2 >nul
    )
) else (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!FNOTFOUND.%LNG%! !YEL!!UNRENLOG!!RES!"
    set "UNREN_A3="
    call :elog
    timeout /T 2 >nul
)

endlocal
exit /b


:: Params:
:: 1 - Message to display
:: 2 - Choices list (e.g. "YN" for Yes/No)
:: 3 - Default choice (e.g. "N" for No)
:: 4 - Timeout in seconds (e.g. "10" for 10 seconds)
:: 5 - Additional options (optional) (e.g. "-rawMsg" to not encapsulate the default choice in the choice list)
:choiceEx
setlocal enabledelayedexpansion
set "choiceEx=!UNREN_TMP!\choiceEx.py"
set "unren_need_choiceex=0"
if not defined ALREADYCREATED set "unren_need_choiceex=1"
if not exist "!choiceEx!" set "unren_need_choiceex=1"
if "!unren_need_choiceex!" == "1" (
    >"!choiceEx!.b64" (
        <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uCiMgLSotIGNvZGluZzogdXRmLTggLSotCgppbXBvcnQgc3lzCmltcG9ydCB0aW1lCmltcG9ydCBtc3ZjcnQKaW1wb3J0IGNvZGVjcwppbXBvcnQgb3MKCmlmIHN5cy52ZXJzaW9uX2luZm9bMF0gPCAzOgogICAgaW1wb3J0IGN0eXBlcwogICAgY3R5cGVzLndpbmRsbC5rZXJuZWwzMi5TZXRDb25zb2xlQ1AoNjUwMDEpCiAgICBjdHlwZXMud2luZGxsLmtlcm5lbDMyLlNldENvbnNvbGVPdXRwdXRDUCg2NTAwMSkKCiAgICBpZiBub3QgaXNpbnN0YW5jZShzeXMuc3Rkb3V0LCBjb2RlY3MuU3RyZWFtV3JpdGVyKToKICAgICAgICBzeXMuc3Rkb3V0ID0gY29kZWNzLmdldHdyaXRlcigndXRmLTgnKShzeXMuc3Rkb3V0KQogICAgaWYgbm90IGlzaW5zdGFuY2Uoc3lzLnN0ZGVyciwgY29kZWNzLlN0cmVhbVdyaXRlcik6CiAgICAgICAgc3lzLnN0ZGVyciA9IGNvZGVjcy5nZXR3cml0ZXIoJ3V0Zi04Jykoc3lzLnN0ZGVycikKCmlmIHN5cy52ZXJzaW9uX2luZm9bMF0gPCAzOgogICAgcmF3X21zZyA9IHN5cy5hcmd2WzFdCiAgICBpZiBpc2luc3RhbmNlKHJhd19tc2csIGJ5dGVzKToKICAgICAgICB0cnk6CiAgICAgICAgICAgIG1zZyA9IHJhd19tc2cuZGVjb2RlKCd1dGYtOCcpCiAgICAgICAgZXhjZXB0IFVuaWNvZGVEZWNvZGVFcnJvcjoKICAgICAgICAgICAgbXNnID0gcmF3X21zZy5kZWNvZGUoJ2xhdGluLTEnKQogICAgZWxzZToKICAgICAgICBtc2cgPSByYXdfbXNnCmVsc2U6CiAgICBtc2cgPSBzeXMuYXJndlsxXQoKY2hvaWNlc19hcmcgPSBzeXMuYXJndlsyXSBpZiBsZW4oc3lzLmFyZ3YpID4gMiBlbHNlICJZTiIKZGVmYXVsdF9hcmcgPSBzeXMuYXJndlszXSBpZiBsZW4oc3lzLmFyZ3YpID4gMyBlbHNlICIiCmNob2ljZXMgPSBjaG9pY2VzX2FyZy51cHBlcigpIGlmIGNob2ljZXNfYXJnIGVsc2UgIllOIgpkZWZhdWx0ID0gZGVmYXVsdF9hcmcudXBwZXIoKQppZiBkZWZhdWx0IG5vdCBpbiBjaG9pY2VzOgogICAgZGVmYXVsdCA9IGNob2ljZXNbMF0KCnRyeToKICAgIHRpbWVvdXQgPSBpbnQoc3lzLmFyZ3ZbNF0pIGlmIGxlbihzeXMuYXJndikgPiA0IGVsc2UgMApleGNlcHQgKFR5cGVFcnJvciwgVmFsdWVFcnJvcik6CiAgICB0aW1lb3V0ID0gMAppZiB0aW1lb3V0IDwgMDoKICAgIHRpbWVvdXQgPSAwCgpyYXcgPSAobGVuKHN5cy5hcmd2KSA+IDUgYW5kIHN5cy5hcmd2WzVdID09ICItcmF3TXNnIikKCmlmIHJhdzoKICAgIGRpc3BsYXkgPSBtc2cKZWxzZToKICAgIGRpc3AgPSBbIlslc10iICUgYyBpZiBjID09IGRlZmF1bHQgZWxzZSBjIGZvciBjIGluIGNob2ljZXNdCiAgICBkaXNwbGF5ID0gIiVzICglcywgdGltZW91dCAlc3MpIDogIiAlIChtc2csICcvJy5qb2luKGRpc3ApLCB0aW1lb3V0KQoKc3lzLnN0ZG91dC53cml0ZShkaXNwbGF5KQpzeXMuc3Rkb3V0LmZsdXNoKCkKCmVuZCA9IHRpbWUudGltZSgpICsgdGltZW91dApyZXN1bHQgPSBkZWZhdWx0Cgp3aGlsZSB0aW1lLnRpbWUoKSA8IGVuZDoKICAgIGlmIG1zdmNydC5rYmhpdCgpOgogICAgICAgIGtleSA9IG1zdmNydC5nZXR3Y2goKQogICAgICAgIGlmIGtleSBpbiAodSdceDAwJywgdSdceGUwJywgJ1x4MDAnLCAnXHhlMCcpOgogICAgICAgICAgICBpZiBtc3ZjcnQua2JoaXQoKToKICAgICAgICAgICAgICAgIG1zdmNydC5nZXR3Y2goKQogICAgICAgICAgICBjb250aW51ZQogICAgICAgIGlmIGtleSA9PSAiXHIiOiAgIyBFbnRlcgogICAgICAgICAgICBicmVhawogICAgICAgIGtleSA9IGtleS51cHBlcigpCiAgICAgICAgaWYga2V5IGluIGNob2ljZXM6CiAgICAgICAgICAgIHJlc3VsdCA9IGtleQogICAgICAgICAgICBicmVhawogICAgdGltZS5zbGVlcCgwLjA1KQoKc3lzLnN0ZG91dC53cml0ZShyZXN1bHQpCnN5cy5zdGRvdXQud3JpdGUoIlxuIikKIyBUaGUgcHJpdmF0ZSBwZXItaW52b2NhdGlvbiBmaWxlIGFuZCBub25jZSBkaXN0aW5ndWlzaCBhIGNob2ljZSBmcm9tIGEgY3Jhc2guCnJlc3VsdF9wYXRoID0gb3MuZW52aXJvblsnVU5SRU5fQ0hPSUNFX0ZJTEUnXQpub25jZSA9IG9zLmVudmlyb25bJ1VOUkVOX0NIT0lDRV9OT05DRSddCmZkID0gb3Mub3BlbihyZXN1bHRfcGF0aCwgb3MuT19XUk9OTFkgfCBvcy5PX0NSRUFUIHwgb3MuT19FWENMLCAzODQpCndpdGggb3MuZmRvcGVuKGZkLCAnd2InKSBhcyBvdXQ6CiAgICBvdXQud3JpdGUoKCclczolZCcgJSAobm9uY2UsIGNob2ljZXMuaW5kZXgocmVzdWx0KSArIDEpKS5lbmNvZGUoJ2FzY2lpJykpCnN5cy5leGl0KDAp"
    )
    if defined PYTHONSYST (
        echo("!PYTHONSYST!" !PYOPTS! -c "!UNREN_PYBOOT!" "!UNREN_TMP!\b64decode.py" "!choiceEx!.b64" "!choiceEx!.tmp" >> "!UNRENLOG!"
        "!PYTHONSYST!" !PYOPTS! -c "!UNREN_PYBOOT!" "!UNREN_TMP!\b64decode.py" "!choiceEx!.b64" "!choiceEx!.tmp" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    ) else if defined PYTHONGAME (
        echo("!PYTHONGAME!" !PYNOASSERT! -c "!UNREN_PYBOOT!" "!UNREN_TMP!\b64decode.py" "!choiceEx!.b64" "!choiceEx!.tmp" >> "!UNRENLOG!"
        "!PYTHONGAME!" !PYNOASSERT! -c "!UNREN_PYBOOT!" "!UNREN_TMP!\b64decode.py" "!choiceEx!.b64" "!choiceEx!.tmp" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    ) else (
        set "UNREN_B64_SRC=!choiceEx!.b64"
        set "UNREN_B64_DST=!choiceEx!.tmp"
        echo("!PWRSHELL!" -NoProfile -Command "& { [IO.File]::WriteAllBytes($env:UNREN_B64_DST, [Convert]::FromBase64String([IO.File]::ReadAllText($env:UNREN_B64_SRC)))}" >> "!UNRENLOG!"
        "!PWRSHELL!" -NoProfile -Command "& { [IO.File]::WriteAllBytes($env:UNREN_B64_DST, [Convert]::FromBase64String([IO.File]::ReadAllText($env:UNREN_B64_SRC)))}" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
        set "UNREN_B64_SRC="
        set "UNREN_B64_DST="
    )
    del /f /q "!choiceEx!.b64" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    if exist "!choiceEx!.tmp" (
        echo(move /y "!choiceEx!.tmp" "!choiceEx!" >> "!UNRENLOG!"
        move /y "!choiceEx!.tmp" "!choiceEx!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
        if not errorlevel 1 if exist "!choiceEx!" set "alreadycreated=1"
    )
)
if not exist "!choiceEx!" (
    endlocal & set "ALREADYCREATED=" & set "UNREN_CHOICE_OK=" & exit /b 255
)

set "UNREN_CHOICE_NONCE=!RANDOM!!RANDOM!!RANDOM!!RANDOM!"
set "UNREN_CHOICE_FILE=!UNREN_TMP!\choice_!UNREN_CHOICE_NONCE!.result"
if exist "!UNREN_CHOICE_FILE!" (
    endlocal & set "UNREN_CHOICE_OK=" & exit /b 255
)
"!PYTHONGAME!" !PYNOASSERT! -c "!UNREN_PYBOOT!" "!choiceEx!" "!UNREN_A1!" "!UNREN_A2!" "!UNREN_A3!" "!UNREN_A4!" "!UNREN_A5!"
set "unren_choice_rc=!errorlevel!"
set "unren_choice_record="
if "!unren_choice_rc!" == "0" if exist "!UNREN_CHOICE_FILE!" set /p "unren_choice_record="<"!UNREN_CHOICE_FILE!"
set "unren_choice_result=255"
set "unren_choice_ok="
for /l %%N in (1,1,9) do (
    set /a "unren_choice_index=%%N-1"
    for %%I in (!unren_choice_index!) do if not "!UNREN_A2:~%%I,1!" == "" if "!unren_choice_record!" == "!UNREN_CHOICE_NONCE!:%%N" (
        set "unren_choice_result=%%N"
        set "unren_choice_ok=1"
    )
)
if exist "!UNREN_CHOICE_FILE!" del /f /q "!UNREN_CHOICE_FILE!" >nul 2>&1
endlocal & set "ALREADYCREATED=%alreadycreated%" & set "UNREN_CHOICE_OK=%unren_choice_ok%" & exit /b %unren_choice_result%


:: For debugging help
:DisplayVars
set "emsg=!UNREN_A1!"

>> "!UNRENLOG!" echo.
echo("!emsg!" >> "!UNRENLOG!"
echo(LNG            = %LNG% >> "!UNRENLOG!"
echo(POWERSHELL     = !PWRSHELL! >> "!UNRENLOG!"
echo(SCRIPTDIR      = !SCRIPTDIR! >> "!UNRENLOG!"
echo(WORKDIR        = !WORKDIR! >> "!UNRENLOG!"
echo(PYTHONHOME     = !PYTHONHOME! >> "!UNRENLOG!"
echo(PYTHONPATH     = !PYTHONPATH! >> "!UNRENLOG!"
echo(PYTHONSYST     = [!PYTHONSYST!] >> "!UNRENLOG!"
echo(PYTHONGAME     = !PYTHONGAME! >> "!UNRENLOG!"
echo(PYNOASSERT     = [!PYNOASSERT!] >> "!UNRENLOG!"
echo(PYTHONV2       = [!PYTHONV2!] >> "!UNRENLOG!"
echo(PYTHONV2OPTS   = [!PYTHONV2OPTS!] >> "!UNRENLOG!"
echo(PYTHONV3       = [!PYTHONV3!] >> "!UNRENLOG!"
echo(PYTHONV3OPTS   = [!PYTHONV3OPTS!] >> "!UNRENLOG!"
echo(PYTHONVERS     = [!PYTHONVERS!] >> "!UNRENLOG!"
echo(RPATOOL_NEW    = !RPATOOL_NEW! >> "!UNRENLOG!"
echo(UNRPYC_NEW     = !UNRPYC_NEW! >> "!UNRENLOG!"
echo(RENPYVERSION   = [!RENPYVERSION!] >> "!UNRENLOG!"
echo(OFFSET         = [!OFFSET!] >> "!UNRENLOG!"
>> "!UNRENLOG!" echo.
exit /b


:: Expand a b64-encoded and save it as a file
:: Usage:
::   call :pwsh_exp "Message to display while expanding" "path\to\file_to_expand"
:pwsh_exp
set "expmsg=!UNREN_A1!"
set "f2expand=!UNREN_A2!"
::set DEBUGLEVEL=1

if !DEBUGLEVEL! GEQ 1 (
    echo("expmsg=!expmsg!" >> "!UNRENLOG!"
    echo("f2expand=!f2expand!" >> "!UNRENLOG!"
    echo("PREVMSG=!PREVMSG!" >> "!UNRENLOG!"
    echo("PREVMOD=!PREVMOD!" >> "!UNRENLOG!"
)

set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!expmsg!"
call :elog
if not exist "!f2expand!.b64" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2=!FCREATE.%LNG%! !YEL!!f2expand!.b64!RES!"
    set "UNREN_A3="
    call :elog
    goto :eof
) else (
    if defined PYTHONSYST (
        echo("!PYTHONSYST!" !PYOPTS! -c "!UNREN_PYBOOT!" "!UNREN_TMP!\b64decode.py" "!f2expand!.b64" "!f2expand!.tmp" >> "!UNRENLOG!"
        "!PYTHONSYST!" !PYOPTS! -c "!UNREN_PYBOOT!" "!UNREN_TMP!\b64decode.py" "!f2expand!.b64" "!f2expand!.tmp"
    ) else if defined PYTHONGAME (
        echo("!PYTHONGAME!" !PYNOASSERT! -c "!UNREN_PYBOOT!" "!UNREN_TMP!\b64decode.py" "!f2expand!.b64" "!f2expand!.tmp" >> "!UNRENLOG!"
        "!PYTHONGAME!" !PYNOASSERT! -c "!UNREN_PYBOOT!" "!UNREN_TMP!\b64decode.py" "!f2expand!.b64" "!f2expand!.tmp"
    ) else if defined PYTHONV3 (
        echo("!PYTHONV3!" !PYTHONV3OPTS! -c "!UNREN_PYBOOT!" "!UNREN_TMP!\b64decode.py" "!f2expand!.b64" "!f2expand!.tmp" >> "!UNRENLOG!"
        "!PYTHONV3!" !PYTHONV3OPTS! -c "!UNREN_PYBOOT!" "!UNREN_TMP!\b64decode.py" "!f2expand!.b64" "!f2expand!.tmp"
    ) else if defined PYTHONV2 (
        echo("!PYTHONV2!" !PYTHONV2OPTS! -c "!UNREN_PYBOOT!" "!UNREN_TMP!\b64decode.py" "!f2expand!.b64" "!f2expand!.tmp" >> "!UNRENLOG!"
        "!PYTHONV2!" !PYTHONV2OPTS! -c "!UNREN_PYBOOT!" "!UNREN_TMP!\b64decode.py" "!f2expand!.b64" "!f2expand!.tmp"
    ) else (
        set "UNREN_B64_SRC=!f2expand!.b64"
        set "UNREN_B64_DST=!f2expand!.tmp"
        echo("!PWRSHELL!" -NoProfile -Command "& { [IO.File]::WriteAllBytes($env:UNREN_B64_DST, [Convert]::FromBase64String([IO.File]::ReadAllText($env:UNREN_B64_SRC)))}" >> "!UNRENLOG!"
        "!PWRSHELL!" -NoProfile -Command "& { [IO.File]::WriteAllBytes($env:UNREN_B64_DST, [Convert]::FromBase64String([IO.File]::ReadAllText($env:UNREN_B64_SRC)))}" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
        set "UNREN_B64_SRC="
        set "UNREN_B64_DST="
    )
    echo(del /f /q "!f2expand!.b64" >> "!UNRENLOG!"
    del /f /q "!f2expand!.b64" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    if not exist "!f2expand!.tmp" (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!FCREATE.%LNG%! !YEL!!f2expand!.tmp!RES!"
        set "UNREN_A3="
        call :elog
        goto :eof
    ) else (
        echo(move /y "!f2expand!.tmp" "!f2expand!" >> "!UNRENLOG!"
        move /y "!f2expand!.tmp" "!f2expand!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    )
)
set "expmsg=" & set "f2expand="
::set DEBUGLEVEL=0
exit /b


:: Retrieves the system language via the registry
:CheckLanguage
for /f "tokens=3" %%A in ('""!REGEXE!" query "HKCU\Control Panel\International" /v LocaleName ^| "!SystemRoot!\System32\findstr.exe" LocaleName"') do (
    set "LOCALE=%%A"
)

:: Extract the first two characters of the language code (e.g., fr-FR -> fr)
set "lng=!LOCALE:~0,2!"

:: Converts to lowercase
set "lng=!lng:EN=en!"
set "lng=!lng:FR=fr!"
set "lng=!lng:ES=es!"
set "lng=!lng:IT=it!"
set "lng=!lng:DE=de!"
set "lng=!lng:RU=ru!"
set "lng=!lng:ZH=zh!"

:: Language support test
:lngtest
setlocal EnableDelayedExpansion
if not defined lng if defined LNG set "lng=!LNG!"
set "unren_lng_norm=en"
if defined lng (
    for %%L in (de es en fr it ru zh) do (
        if /i "!lng!" == "%%L" set "unren_lng_norm=%%L"
    )
)
if defined UNREN_START_ARG2 (
    for %%L in (de es en fr it ru zh) do (
        if /i "!UNREN_START_ARG2!" == "%%L" set "unren_lng_norm=%%L"
    )
)
for /f "delims=" %%L in ("!unren_lng_norm!") do endlocal & set "LNG=%%L"
exit /b


:: We need PowerShell for later, make sure it exists
:CheckPowershell
setlocal enabledelayedexpansion

set "pshell.en=Checking PowerShell Availability"
set "pshell.fr=Vérification de la disponibilité de PowerShell"
set "pshell.es=Comprobando la disponibilidad de PowerShell"
set "pshell.it=Verifica della disponibilità di PowerShell"
set "pshell.de=Überprüfung der Verfügbarkeit von PowerShell"
set "pshell.ru=Проверка доступности PowerShell"
set "pshell.zh=检查 PowerShell 是否可用"

set "pwrshell=!SystemRoot!\System32\WindowsPowerShell\v1.0\powershell.exe"

set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!pshell.%LNG%!..."
call :elog

"!SystemRoot!\System32\where.exe" "$PATH:pwsh.exe" >"!UNREN_TMP!\unren_pwsh.txt" 2>nul
setlocal DisableDelayedExpansion
for /f "usebackq delims=" %%A in ("%UNREN_TMP%\unren_pwsh.txt") do set "pwrshell=%%A"
setlocal EnableDelayedExpansion
del /q "!UNREN_TMP!\unren_pwsh.txt" >nul 2>&1

if not exist "!pwrshell!" (
    set "pshell1.en=Powershell is required"
    set "pshell1.fr=Erreur Powershell est requis"
    set "pshell1.es=Error Se requiere Powershell"
    set "pshell1.it=Errore Powershell è richiesto"
    set "pshell1.de=Fehler Powershell ist erforderlich"
    set "pshell1.ru=Ошибка требуется PowerShell"
    set "pshell1.zh=需要 PowerShell"

    set "pshell2.en=This is included in Windows 7, 8 and 10. XP/Vista users can"
    set "pshell2.fr=Ce programme est inclus dans Windows 7, 8 et 10. Les utilisateurs de XP/Vista peuvent"
    set "pshell2.es=Esto está incluido en Windows 7, 8 y 10. Los usuarios de XP/Vista pueden"
    set "pshell2.it=Questo programma è incluso in Windows 7, 8 e 10. Gli utenti di XP/Vista possono"
    set "pshell2.de=Dieses Programm ist in Windows 7, 8 und 10 enthalten. XP/Vista-Benutzer können"
    set "pshell2.ru=Это включено в Windows 7, 8 и 10. Пользователи XP/Vista могут"
    set "pshell2.zh=Windows 7、8 和 10 包含此组件。XP/Vista 用户可以"

    set "pshell3.en=download it here: !MAG!https://learn.microsoft.com/en-us/powershell/scripting/install/installing-powershell-on-windows?view=powershell-7.5!RES!"
    set "pshell3.fr=le télécharger ici : !MAG!https://learn.microsoft.com/fr-fr/powershell/scripting/install/installing-powershell-on-windows?view=powershell-7.5!RES!"
    set "pshell3.es=descargarlo aquí: !MAG!https://learn.microsoft.com/es-es/powershell/scripting/install/installing-powershell-on-windows?view=powershell-7.5!RES!"
    set "pshell3.it=scaricarlo qui: !MAG!https://learn.microsoft.com/it-it/powershell/scripting/install/installing-powershell-on-windows?view=powershell-7.5!RES!"
    set "pshell3.de=es hier herunterladen: !MAG!https://learn.microsoft.com/de-de/powershell/scripting/install/installing-powershell-on-windows?view=powershell-7.5!RES!"
    set "pshell3.ru=скачать его здесь: !MAG!https://learn.microsoft.com/ru-ru/powershell/scripting/install/installing-powershell-on-windows?view=powershell-7.5!RES!"
    set "pshell3.zh=在此下载：!MAG!https://learn.microsoft.com/en-us/powershell/scripting/install/installing-powershell-on-windows?view=powershell-7.5!RES!"

    set "UNREN_A1=!NOK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=    !pshell1.%LNG%!. !UNACONT.%LNG%!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=    !pshell2.%LNG%!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=    !pshell3.%LNG%!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    set "UNREN_A1=3"
    call :exitn
) else (
    set "UNREN_A1=!OK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)

setlocal DisableDelayedExpansion
set "unren_out_PWRSHELL=%pwrshell:^=^^%"
set "unren_out_PWRSHELL=%unren_out_PWRSHELL:!=^!%"
endlocal & endlocal & endlocal & endlocal & set "PWRSHELL=%unren_out_PWRSHELL%"!UNREN_EMPTY!
exit /b


:: Check if Python is available and what version it is
:CheckPythonSystem
setlocal enabledelayedexpansion
set "pysystem1.en=Checking for Python installation on the system"
set "pysystem1.fr=Vérification de l'installation de Python sur le système"
set "pysystem1.es=Comprobando la instalación de Python en el sistema"
set "pysystem1.it=Controllo dell'installazione di Python sul sistema"
set "pysystem1.de=Überprüfung der Python-Installation auf dem System"
set "pysystem1.ru=Проверка установки Python на системе"
set "pysystem1.zh=检查系统是否安装 Python"

set "pysystem2.en=Python 2 and 3 are available on the system."
set "pysystem2.fr=Python 2 et 3 sont disponibles sur le système."
set "pysystem2.es=Python 2 y 3 están disponibles en el sistema."
set "pysystem2.it=Python 2 e 3 sono disponibili sul sistema."
set "pysystem2.de=Python 2 und 3 sind auf dem System verfügbar."
set "pysystem2.ru=Python 2 и 3 доступны на системе."
set "pysystem2.zh=系统上可用 Python 2 和 3。"

set "pysystem3.en=Only Python 2 is available on the system."
set "pysystem3.fr=Seul Python 2 est disponible sur le système."
set "pysystem3.es=Solo Python 2 disponible en el sistema."
set "pysystem3.it=Solo Python 2 è disponibile sul sistema."
set "pysystem3.de=Nur Python 2 ist auf dem System verfügbar."
set "pysystem3.ru=Только Python 2 доступен на системе."
set "pysystem3.zh=只有 Python 2 可用于系统。"

set "pysystem4.en=Only Python 3 is available on the system."
set "pysystem4.fr=Seul Python 3 est disponible sur le système."
set "pysystem4.es=Solo Python 3 disponible en el sistema."
set "pysystem4.it=Solo Python 3 è disponibile sul sistema."
set "pysystem4.de=Nur Python 3 ist auf dem System verfugbar."
set "pysystem4.ru=Только Python 3 доступен на системе."
set "pysystem4.zh=只有 Python 3 可用于系统。"

set "pysystem5.en=Python is not available on the system."
set "pysystem5.fr=Python n'est pas disponible sur le système."
set "pysystem5.es=Python no disponible en el sistema."
set "pysystem5.it=Python non disponibile sul sistema."
set "pysystem5.de=Python ist auf dem System nicht verfugbar."
set "pysystem5.ru=Python не доступен на системе."
set "pysystem5.zh=系统上不可用 Python。"

set "tmplist=!UNREN_TMP!\pylist.txt"

set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!pysystem1.%LNG%!..."
call :elog
if exist "!SystemRoot!\py.exe" (
    if exist "!tmplist!" del /f /q "!tmplist!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    "!SystemRoot!\py.exe" --list > "!tmplist!"
    for /f "usebackq tokens=1,2 delims=:" %%A in ("!tmplist!") do (
        REM %%B contains major.minor eg: "3.14", "3.9 *", "2.7"
        for /f "tokens=1,2 delims=." %%M in ("%%B") do (
            REM %%M = major (eg: "3"), %%N = minor with optional " *" (eg: "14", "9 *")
            for /f "tokens=1 delims= " %%V in ("%%N") do (
                REM %%V = minor clean (eg: "14", "9", "7")
                if "%%M" == "2" if "!UNREN_REQUIRED_PYTHON!" == "2" if not defined pythonv2 (
                    if "%%V" == "7" (
                        set "pythonv2=!SystemRoot!\py.exe"
                        set "pythonv2opts=-V:%%M.%%V -E"
                    )
                )
                if "%%M" == "3" if "!UNREN_REQUIRED_PYTHON!" == "3" (
                    for /f "tokens=1 delims=abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ+-_ " %%X in ("%%V") do set "unren_minor_num=%%X"
                    set "unren_minor_ok=1"
                    if not defined unren_minor_num set "unren_minor_ok=0"
                    if defined unren_minor_num for /f "delims=0123456789" %%D in ("!unren_minor_num!") do set "unren_minor_ok=0"
                    if "!unren_minor_ok!" == "1" if !unren_minor_num! GEQ 9 if not defined pythonv3 (
                        set "pythonv3=!SystemRoot!\py.exe"
                        set "pythonv3opts=-V:%%M.%%V -E"
                    )
                    set "unren_minor_num="
                    set "unren_minor_ok="
                )
            )
        )
    )
)
del /f /q "!tmplist!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"

if "!UNREN_REQUIRED_PYTHON!" == "2" if defined pythonv2 (
    "!pythonv2!" !pythonv2opts! -c "import sys; sys.exit(0 if sys.version_info[:2] == (2, 7) else 1)" >nul 2>&1
    if errorlevel 1 set "pythonv2="
)
if "!UNREN_REQUIRED_PYTHON!" == "3" if defined pythonv3 (
    "!pythonv3!" !pythonv3opts! -c "import sys; sys.exit(0 if sys.version_info[:2] >= (3, 9) else 1)" >nul 2>&1
    if errorlevel 1 set "pythonv3="
)
if "!UNREN_REQUIRED_PYTHON!" == "2" if defined pythonv2 goto :unren_python_found
if "!UNREN_REQUIRED_PYTHON!" == "3" if defined pythonv3 goto :unren_python_found
set "PATH=!SystemDrive!\Python27;!PATH!"
"!SystemRoot!\System32\where.exe" "$PATH:python.exe" >"!UNREN_TMP!\unren_pythons.txt" 2>nul
set "unren_pythons_file=!UNREN_TMP!\unren_pythons.txt"
setlocal DisableDelayedExpansion
for /f "usebackq delims=" %%A in ("%unren_pythons_file%") do (
    if "%UNREN_REQUIRED_PYTHON%" == "2" if not defined pythonv2 (
        set "UNREN_CANDIDATE=%%A"
        call :unren_probe_python
    )
    if "%UNREN_REQUIRED_PYTHON%" == "3" if not defined pythonv3 (
        set "UNREN_CANDIDATE=%%A"
        call :unren_probe_python
    )
    if not defined UNREN_REQUIRED_PYTHON (
        set "UNREN_CANDIDATE=%%A"
        call :unren_probe_python
    )
)
set "unren_out_pv2="
set "unren_out_pv3="
set "unren_out_pv2o="
set "unren_out_pv3o="
if defined pythonv2 set "unren_out_pv2=%pythonv2:^=^^%"
if defined unren_out_pv2 set "unren_out_pv2=%unren_out_pv2:!=^!%"
if defined pythonv3 set "unren_out_pv3=%pythonv3:^=^^%"
if defined unren_out_pv3 set "unren_out_pv3=%unren_out_pv3:!=^!%"
if defined pythonv2opts set "unren_out_pv2o=%pythonv2opts:^=^^%"
if defined unren_out_pv2o set "unren_out_pv2o=%unren_out_pv2o:!=^!%"
if defined pythonv3opts set "unren_out_pv3o=%pythonv3opts:^=^^%"
if defined unren_out_pv3o set "unren_out_pv3o=%unren_out_pv3o:!=^!%"
endlocal & set "pythonv2=%unren_out_pv2%"!UNREN_EMPTY! & set "pythonv3=%unren_out_pv3%"!UNREN_EMPTY! & set "pythonv2opts=%unren_out_pv2o%"!UNREN_EMPTY! & set "pythonv3opts=%unren_out_pv3o%"!UNREN_EMPTY!
set "unren_pythons_file="
:unren_python_found
del /q "!UNREN_TMP!\unren_pythons.txt" >nul 2>&1
if defined pythonv2 if defined pythonv3 (
    set "UNREN_A1=!OK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!INFO! !pysystem2.%LNG%!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)
if defined pythonv2 if not defined pythonv3 (
    set "UNREN_A1=!OK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!INFO! !pysystem3.%LNG%!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)
if not defined pythonv2 if defined pythonv3 (
    set "UNREN_A1=!OK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!INFO! !pysystem4.%LNG%!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)
if not defined pythonv2 if not defined pythonv3 (
    set "UNREN_A1=!SKIP!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!INFO! !pysystem5.%LNG%!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
)

setlocal DisableDelayedExpansion
set "unren_out_PYTHONV2="
set "unren_out_PYTHONV3="
set "unren_out_PYTHONV2OPTS="
set "unren_out_PYTHONV3OPTS="
if defined pythonv2 set "unren_out_PYTHONV2=%pythonv2:^=^^%"
if defined pythonv2 set "unren_out_PYTHONV2=%unren_out_PYTHONV2:!=^!%"
if defined pythonv3 set "unren_out_PYTHONV3=%pythonv3:^=^^%"
if defined pythonv3 set "unren_out_PYTHONV3=%unren_out_PYTHONV3:!=^!%"
if defined pythonv2opts set "unren_out_PYTHONV2OPTS=%pythonv2opts:^=^^%"
if defined pythonv2opts set "unren_out_PYTHONV2OPTS=%unren_out_PYTHONV2OPTS:!=^!%"
if defined pythonv3opts set "unren_out_PYTHONV3OPTS=%pythonv3opts:^=^^%"
if defined pythonv3opts set "unren_out_PYTHONV3OPTS=%unren_out_PYTHONV3OPTS:!=^!%"
endlocal & endlocal & set "PYTHONV2=%unren_out_PYTHONV2%"!UNREN_EMPTY! & set "PYTHONV3=%unren_out_PYTHONV3%"!UNREN_EMPTY! & set "PYTHONV2OPTS=%unren_out_PYTHONV2OPTS%"!UNREN_EMPTY! & set "PYTHONV3OPTS=%unren_out_PYTHONV3OPTS%"!UNREN_EMPTY!
exit /b


:: Check for Python Game
:CheckPythonGame
setlocal enabledelayedexpansion
set "python1.en=Checking if Python Game is available"
set "python1.fr=Vérification de la disponibilité de Python Jeu"
set "python1.es=Comprobando la disponibilidad de Python Juego"
set "python1.it=Controllo della disponibilità di Python Gioco"
set "python1.de=Python-Spiel verfugen"
set "python1.ru=Проверка доступности Python-игры"
set "python1.zh=检查 Python 游戏是否可用"

set "python2.en=Python version:"
set "python2.fr=Version de Python :"
set "python2.es=Versión de Python :"
set "python2.it=Versione di Python :"
set "python2.de=Python-Version :"
set "python2.ru=Версия Python :"
set "python2.zh=Python 版本："

set "python3.en=Cannot locate python directory."
set "python3.fr=Impossible de localiser le répertoire python."
set "python3.es=No se puede localizar el directorio de Python."
set "python3.it=Impossibile localizzare la directory di Python."
set "python3.de=Python-Verzeichnis kann nicht gefunden werden."
set "python3.ru=Не удалось найти каталог Python."
set "python3.zh=找不到 python 目录。"

set "UNREN_A1=-n"
set "UNREN_A2=!EMPTY!"
set "UNREN_A3=!python1.%LNG%!..."
call :elog

set "pythonhome="
set "pythonpath="
set "pythongame="
:: Doublecheck to avoid issues with Milfania games
if not "!PROCESSOR_ARCHITECTURE!" == "x86" if exist "!WORKDIR!\lib\py3-windows-x86_64\python.exe" (
    <nul set /p="."
    set "pythonhome=!WORKDIR!\lib\py3-windows-x86_64"
)
if not defined pythonhome if exist "!WORKDIR!\lib\py3-windows-i686\python.exe" (
    <nul set /p="."
    set "pythonhome=!WORKDIR!\lib\py3-windows-i686"
)
if exist "!WORKDIR!\lib\py2-windows-x86_64\python.exe" (
    if not "!PROCESSOR_ARCHITECTURE!" == "x86" (
        <nul set /p="."
        set "pythonhome=!WORKDIR!\lib\py2-windows-x86_64"
    ) else if exist "!WORKDIR!\lib\py2-windows-i686\python.exe" (
        <nul set /p="."
        set "pythonhome=!WORKDIR!\lib\py2-windows-i686"
    )
) else if exist "!WORKDIR!\lib\py2-windows-i686\python.exe" (
    <nul set /p="."
    set "pythonhome=!WORKDIR!\lib\py2-windows-i686"
)
if exist "!WORKDIR!\lib\windows-x86_64\python.exe" (
    if not "!PROCESSOR_ARCHITECTURE!" == "x86" (
        <nul set /p="."
        set "pythonhome=!WORKDIR!\lib\windows-x86_64"
    ) else if exist "!WORKDIR!\lib\windows-i686\python.exe" (
        <nul set /p="."
        set "pythonhome=!WORKDIR!\lib\windows-i686"
    )
) else if exist "!WORKDIR!\lib\windows-i686\python.exe" (
    <nul set /p="."
    set "pythonhome=!WORKDIR!\lib\windows-i686"
)
set "pythonpath=!pythonhome!"

:: Set the pynoassert according to "!pythonhome!\Lib".
if exist "!pythonhome!\Lib" (
    set "pynoassert=-O"
) else (
    set "pynoassert="
)
set "pythongame=!pythonhome!\python.exe"

set "pythonvers="
set "pythonmajor=0"
set "pythonminor=0"
"!pythongame!" -V >"!UNREN_TMP!\unren_pyversion.txt" 2>&1
for /f "usebackq tokens=2" %%a in ("!UNREN_TMP!\unren_pyversion.txt") do set "pythonvers=%%a"
del /q "!UNREN_TMP!\unren_pyversion.txt" >nul 2>&1
:: Extracting Major and Minor Versions
for /f "tokens=1,2 delims=." %%b in ("!pythonvers!") do (
    set "pythonmajor=%%b"
    set "pythonminor=%%c"
)

set "rpatool_new=n"
set "unrpyc_new=n"
:: Priority to Python 3.x if present
if !pythonmajor! GEQ 3 if exist "!WORKDIR!\lib\python!pythonmajor!.!pythonminor!" (
    <nul set /p="."
    set "pythonpath=!WORKDIR!\lib\python!pythonmajor!.!pythonminor!"
    set "rpatool_new=y"
    set "unrpyc_new=y"
    goto :pyend
)

:: Searching for the latest version of Python 2.x
if exist "!WORKDIR!\lib\pythonlib!pythonmajor!.!pythonminor!" (
    <nul set /p="."
    set "pythonpath=!WORKDIR!\lib\pythonlib!pythonmajor!.!pythonminor!"
) else if exist "!WORKDIR!\lib\python!pythonmajor!.!pythonminor!" (
    <nul set /p="."
    set "pythonpath=!WORKDIR!\lib\python!pythonmajor!.!pythonminor!"
)

:pyend
if not exist "!pythonpath!" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=    !RED!!python3.%LNG%!!RES!. !UNACONT.%LNG%!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=    !wdir2.%LNG%!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    set "UNREN_A1=3"
    call :exitn
) else (
    set "pythonpath=!pythonhome!;!pythonpath!;!pythonpath!\site-packages"
    set "UNREN_A1=!OK!"
    set "UNREN_A2=!python2.%LNG%! !YEL!!PYTHONVERS!!RES!"
    set "UNREN_A3="
    call :elog
)
setlocal DisableDelayedExpansion
set "unren_out_PYTHONHOME="
set "unren_out_PYTHONPATH="
set "unren_out_PYTHONGAME="
set "unren_out_RPATOOL_NEW="
set "unren_out_UNRPYC_NEW="
set "unren_out_PYTHONVERS="
set "unren_out_PYTHONMAJOR="
set "unren_out_PYTHONMINOR="
set "unren_out_PYNOASSERT="
if defined pythonhome set "unren_out_PYTHONHOME=%pythonhome:^=^^%"
if defined pythonhome set "unren_out_PYTHONHOME=%unren_out_PYTHONHOME:!=^!%"
if defined pythonpath set "unren_out_PYTHONPATH=%pythonpath:^=^^%"
if defined pythonpath set "unren_out_PYTHONPATH=%unren_out_PYTHONPATH:!=^!%"
if defined pythongame set "unren_out_PYTHONGAME=%pythongame:^=^^%"
if defined pythongame set "unren_out_PYTHONGAME=%unren_out_PYTHONGAME:!=^!%"
if defined rpatool_new set "unren_out_RPATOOL_NEW=%rpatool_new:^=^^%"
if defined rpatool_new set "unren_out_RPATOOL_NEW=%unren_out_RPATOOL_NEW:!=^!%"
if defined unrpyc_new set "unren_out_UNRPYC_NEW=%unrpyc_new:^=^^%"
if defined unrpyc_new set "unren_out_UNRPYC_NEW=%unren_out_UNRPYC_NEW:!=^!%"
if defined pythonvers set "unren_out_PYTHONVERS=%pythonvers:^=^^%"
if defined pythonvers set "unren_out_PYTHONVERS=%unren_out_PYTHONVERS:!=^!%"
if defined pythonmajor set "unren_out_PYTHONMAJOR=%pythonmajor:^=^^%"
if defined pythonmajor set "unren_out_PYTHONMAJOR=%unren_out_PYTHONMAJOR:!=^!%"
if defined pythonminor set "unren_out_PYTHONMINOR=%pythonminor:^=^^%"
if defined pythonminor set "unren_out_PYTHONMINOR=%unren_out_PYTHONMINOR:!=^!%"
if defined pynoassert set "unren_out_PYNOASSERT=%pynoassert:^=^^%"
if defined pynoassert set "unren_out_PYNOASSERT=%unren_out_PYNOASSERT:!=^!%"
endlocal & endlocal & set "PYTHONHOME=%unren_out_PYTHONHOME%"!UNREN_EMPTY! & set "PYTHONPATH=%unren_out_PYTHONPATH%"!UNREN_EMPTY! & set "PYTHONGAME=%unren_out_PYTHONGAME%"!UNREN_EMPTY! & set "RPATOOL_NEW=%unren_out_RPATOOL_NEW%"!UNREN_EMPTY! & set "UNRPYC_NEW=%unren_out_UNRPYC_NEW%"!UNREN_EMPTY! & set "PYTHONVERS=%unren_out_PYTHONVERS%"!UNREN_EMPTY! & set "PYTHONMAJOR=%unren_out_PYTHONMAJOR%"!UNREN_EMPTY! & set "PYTHONMINOR=%unren_out_PYTHONMINOR%"!UNREN_EMPTY! & set "PYNOASSERT=%unren_out_PYNOASSERT%"!UNREN_EMPTY!
exit /b


:: Check for Ren'Py version
:CheckRenpyVersion
setlocal enabledelayedexpansion
set "renpyvers1.en=Ren'Py version found:"
set "renpyvers1.fr=Version Ren'Py trouvée :"
set "renpyvers1.es=Versión de Ren'Py encontrada:"
set "renpyvers1.it=Versione Ren'Py rilevata:"
set "renpyvers1.de=Ren'Py-Version gefunden:"
set "renpyvers1.ru=Найдена версия Ren'Py:"
set "renpyvers1.zh=检测到的 Ren'Py 版本 :"

set "renpyvers2.en=Checking Ren'Py version"
set "renpyvers2.fr=Vérification de la version de Ren'Py"
set "renpyvers2.es=Comprobando la versión de Ren'Py"
set "renpyvers2.it=Controllo della versione di Ren'Py"
set "renpyvers2.de=Überprüfung der Ren'Py-Version"
set "renpyvers2.ru=Проверка версии Ren'Py"
set "renpyvers2.zh=检查 Ren'Py 版本"

set "renpyvers3.en=Unable to detect Ren'Py version,"
set "renpyvers3.fr=Impossible de détecter la version de Ren'Py,"
set "renpyvers3.es=No se puede detectar la versión de Ren'Py,"
set "renpyvers3.it=Impossibile rilevare la versione di Ren'Py,"
set "renpyvers3.de=Unmöglich, die Ren'Py-Version zu erkennen, bitte sicherstellen,"
set "renpyvers3.ru=Не удалось обнаружить версию Ren'Py, пожалуйста,"
set "renpyvers3.zh=无法检测 Ren'Py 版本，"

set "renpyvers4.en=please ensure the game is compatible with UnRen."
set "renpyvers4.fr=es-tu sûr que le jeu est compatible avec UnRen ?"
set "renpyvers4.es=asegúrese de que el juego sea compatible con UnRen."
set "renpyvers4.it=assicurati che il gioco sia compatibile con UnRen."
set "renpyvers4.de=dass das Spiel mit UnRen kompatibel ist."
set "renpyvers4.ru=убедитесь, что игра совместима с UnRen."
set "renpyvers4.zh=请确保游戏与 UnRen 兼容。"

cd /d "!WORKDIR!"

set "detect_renpy_version=!UNREN_TMP!\detect_renpy_version.py"
>"!detect_renpy_version!.b64" (
    <nul set /p="IyEvdXNyL2Jpbi9lbnYgcHl0aG9uDQojIC0qLSBjb2Rpbmc6IHV0Zi04IC0qLQ0KZnJvbSBfX2Z1dHVyZV9fIGltcG9ydCBwcmludF9mdW5jdGlvbg0KaW1wb3J0IGlvDQppbXBvcnQgb3MNCmltcG9ydCBzeXMNCmltcG9ydCByZQ0KDQojIC0tLSAxLiBTdGFuZGFyZCBtZXRob2Q6IGltcG9ydCByZW5weSAtLS0NCnRyeToNCiAgICBpbXBvcnQgcmVucHkNCiAgICBwcmludChyZW5weS52ZXJzaW9uX3R1cGxlWzBdKQ0KICAgIHN5cy5leGl0KDApDQpleGNlcHQgRXhjZXB0aW9uOg0KICAgIHBhc3MgICMgZmFsbGJhY2sgYmVsb3cNCg0KDQpkZWYgZGV0ZWN0X2Zyb21fc2NyaXB0X3ZlcnNpb24oZ2FtZV9kaXIpOg0KICAgICMgMSkgUmVuJ1B5IDcvOCA6IHNjcmlwdF92ZXJzaW9uLnR4dA0KICAgIHBhdGggPSBvcy5wYXRoLmpvaW4oZ2FtZV9kaXIsICJzY3JpcHRfdmVyc2lvbi50eHQiKQ0KICAgIGlmIG9zLnBhdGguaXNmaWxlKHBhdGgpOg0KICAgICAgICB0cnk6DQogICAgICAgICAgICB3aXRoIGlvLm9wZW4ocGF0aCwgInIiLCBlbmNvZGluZz0idXRmLTgiLCBlcnJvcnM9Imlnbm9yZSIpIGFzIGY6DQogICAgICAgICAgICAgICAgY29udGVudCA9IGYucmVhZCgpLnN0cmlwKCkNCg0KICAgICAgICAgICAgIyBUdXBsZSBmb3JtYXQgOiAoOCwgMSwgMCkNCiAgICAgICAgICAgIG0gPSByZS5zZWFyY2gocidcKFxzKihcZCspXHMqLCcsIGNvbnRlbnQpDQogICAgICAgICAgICBpZiBtOg0KICAgICAgICAgICAgICAgIHJldHVybiBpbnQobS5ncm91cCgxKSkNCg0KICAgICAgICAgICAgIyBTaW1wbGUgZm9ybWF0IDogOC4xLjAgb3UgOA0KICAgICAgICAgICAgbSA9IHJlLm1hdGNoKHInXHMqKFxkKyknLCBjb250ZW50KQ0KICAgICAgICAgICAgaWYgbToNCiAgICAgICAgICAgICAgICByZXR1cm4gaW50KG0uZ3JvdXAoMSkpDQoNCiAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgICAgIHBhc3MNCg0KICAgICMgMikgUmVuJ1B5IDYgOiByZW5weS92ZXJzaW9uLnB5DQogICAgdmVyc2lvbl9weSA9IG9zLnBhdGguam9pbihnYW1lX2RpciwgInJlbnB5IiwgInZlcnNpb24ucHkiKQ0KICAgIGlmIG9zLnBhdGguaXNmaWxlKHZlcnNpb25fcHkpOg0KICAgICAgICB0cnk6DQogICAgICAgICAgICB3aXRoIGlvLm9wZW4odmVyc2lvbl9weSwgInIiLCBlbmNvZGluZz0idXRmLTgiLCBlcnJvcnM9Imlnbm9yZSIpIGFzIGY6DQogICAgICAgICAgICAgICAgY29udGVudCA9IGYucmVhZCgpDQoNCiAgICAgICAgICAgICMgdmVyc2lvbiA9ICI2Ljk5LjE0Ig0KICAgICAgICAgICAgbSA9IHJlLnNlYXJjaChyJ3ZlcnNpb25ccyo9XHMqIihcZCspJywgY29udGVudCkNCiAgICAgICAgICAgIGlmIG06DQogICAgICAgICAgICAgICAgcmV0dXJuIGludChtLmdyb3VwKDEpKQ0KDQogICAgICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgICAgICBwYXNzDQoNCiAgICByZXR1cm4gTm9uZQ0KDQoNCmRlZiBkZXRlY3RfZnJvbV9ycHljKGdhbWVfZGlyKToNCiAgICAiIiINCiAgICBSZWFkcyB0aGUgbWFnaWMgbnVtYmVyIG9mIC5ycHljIC8gLnJweW1jIGZpbGVzLg0KICAgIFJlbidQeSA2OiBtYWdpYyAiUkVOUFkgUlBDMSIgIC0+IG1ham9yIDYgKGFuZCBzb21lIGVhcmx5IDcpDQogICAgUmVuJ1B5IDc6IG1hZ2ljICJSRU5QWSBSUEMyIiAgLT4gbWFqb3IgNw0KICAgIFJlbidQeSA4OiBtYWdpYyAiUkVOUFkgUlBDMiIgIHdpdGggUHl0aG9uIDMgKGNhbm5vdCBiZSBlYXNpbHkgZGlzdGluZ3Vpc2hlZA0KICAgICAgICAgICAgICAgIGZyb20gNyB1c2luZyBtYWdpYyBhbG9uZSwgb3RoZXIgbWV0aG9kcyBhcmUgdXNlZCB0byBjb21wbGV0ZSB0aGUgcHJvY2VzcykNCiAgICBOb3RlOiBzb21lIGVhcmx5IFJlbidQeSA3IG1heSBzdGlsbCB1c2UgIlJFTlBZIFJQQzEiIG1hZ2ljLCBidXQgdGhleSBhcmUgcmFyZSBhbmQgd2UgcHJpb3JpdGl6ZSB0aGUgbW9yZSBjb21tb24gY2FzZS4NCiAgICAiIiINCiAgICBtYWdpY19tYXAgPSB7DQogICAgICAgIGIiUkVOUFkgUlBDMSI6IDYsDQogICAgICAgIGIiUkVOUFkgUlBDMiI6IDcsICAjIGNhbiBhbHNvIGJlIDgNCiAgICB9DQogICAgZm9yIHJvb3QsIGRpcnMsIGZpbGVzIGluIG9zLndhbGsoZ2FtZV9kaXIpOg0KICAgICAgICBmb3IgZm5hbWUgaW4gZmlsZXM6DQogICAgICAgICAgICBpZiBmbmFtZS5lbmRzd2l0aCgiLnJweWMiKSBvciBmbmFtZS5lbmRzd2l0aCgiLnJweW1jIik6DQogICAgICAgICAgICAgICAgZnBhdGggPSBvcy5wYXRoLmpvaW4ocm9vdCwgZm5hbWUpDQogICAgICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgICAgICB3aXRoIG9wZW4oZnBhdGgsICJyYiIpIGFzIGY6DQogICAgICAgICAgICAgICAgICAgICAgICBoZWFkZXIgPSBmLnJlYWQoMTApDQogICAgICAgICAgICAgICAgICAgIGZvciBtYWdpYywgbWFqb3IgaW4gbWFnaWNfbWFwLml0ZW1zKCk6DQogICAgICAgICAgICAgICAgICAgICAgICBpZiBoZWFkZXIuc3RhcnRzd2l0aChtYWdpYyk6DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgcmV0dXJuIG1ham9yDQogICAgICAgICAgICAgICAgZXhjZXB0IEV4Y2VwdGlvbjoNCiAgICAgICAgICAgICAgICAgICAgY29udGludWUNCiAgICByZXR1cm4gTm9uZQ0KDQoNCmRlZiBkZXRlY3RfZnJvbV9leGVjdXRhYmxlKGdhbWVfZGlyKToNCiAgICAiIiINCiAgICBMb29rIGZvciB2ZXJzaW9uIGNsdWVzIGluIHRoZSBleGVjdXRhYmxlcy9saWJzIHByZXNlbnQNCiAgICBpbiB0aGUgZ2FtZSBmb2xkZXIgKHN0cmluZ3MgIjcuIiBvciAiOC4iIGNsb3NlIHRvICJSZW4nUHkiKS4NCiAgICAiIiINCiAgICBiYXNlID0gb3MucGF0aC5kaXJuYW1lKGdhbWVfZGlyKSAgIyBwYXJlbnQgZm9sZGVyIG9mIHRoZSBnYW1lLyBmb2xkZXINCiAgICBzZWFyY2hfZGlycyA9IFtiYXNlLCBnYW1lX2Rpcl0NCiAgICBwYXR0ZXJucyA9IFsNCiAgICAgICAgcmUuY29tcGlsZShyIlJlbi4/UHlccysoXGQpXC5cZCIpLA0KICAgICAgICByZS5jb21waWxlKHIicmVucHlbX1wtXShcZClcLlxkIiwgcmUuSUdOT1JFQ0FTRSksDQogICAgXQ0KICAgIGZvciBzZGlyIGluIHNlYXJjaF9kaXJzOg0KICAgICAgICBpZiBub3Qgb3MucGF0aC5pc2RpcihzZGlyKToNCiAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgIGZvciBmbmFtZSBpbiBvcy5saXN0ZGlyKHNkaXIpOg0KICAgICAgICAgICAgZnBhdGggPSBvcy5wYXRoLmpvaW4oc2RpciwgZm5hbWUpDQogICAgICAgICAgICBpZiBub3Qgb3MucGF0aC5pc2ZpbGUoZnBhdGgpOg0KICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICAjIE9ubHkgc21hbGwgdGV4dCBvciBsb2cgZmlsZXMgYXJlIHJlYWQuDQogICAgICAgICAgICBpZiBmbmFtZS5lbmRzd2l0aCgoIi50eHQiLCAiLmxvZyIsICIuaW5pIiwgIi5jZmciLCAiLmpzb24iKSk6DQogICAgICAgICAgICAgICAgdHJ5Og0KICAgICAgICAgICAgICAgICAgICB3aXRoIGlvLm9wZW4oZnBhdGgsICJyIiwgZW5jb2Rpbmc9InV0Zi04IiwgZXJyb3JzPSJpZ25vcmUiKSBhcyBmOg0KICAgICAgICAgICAgICAgICAgICAgICAgY29udGVudCA9IGYucmVhZCg0MDk2KQ0KICAgICAgICAgICAgICAgICAgICBmb3IgcGF0IGluIHBhdHRlcm5zOg0KICAgICAgICAgICAgICAgICAgICAgICAgbSA9IHBhdC5zZWFyY2goY29udGVudCkNCiAgICAgICAgICAgICAgICAgICAgICAgIGlmIG06DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgbWFqb3IgPSBpbnQobS5ncm91cCgxKSkNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBpZiBtYWpvciBpbiAoNiwgNywgOCk6DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIHJldHVybiBtYWpvcg0KICAgICAgICAgICAgICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgICAgICAgICAgICAgIHBhc3MNCiAgICByZXR1cm4gTm9uZQ0KDQoNCmRlZiBkZXRlY3RfZnJvbV9hcmNoaXZlKGdhbWVfZGlyKToNCiAgICAiIiINCiAgICBJbnNwZWN0IHRoZSAucnBhIGFyY2hpdmVzIHRvIGRldGVjdCB0aGUgdmVyc2lvbi4NCiAgICBSUEEtMS4wIC0+IFJlbidQeSA2IGVhcmx5DQogICAgUlBBLTIuMCAtPiBSZW4nUHkgNg0KICAgIFJQQS0zLjAgLT4gUmVuJ1B5IDYvNw0KICAgIFJQQU4zLjAgLT4gUmVuJ1B5IDggKG5ldyBuZXV0cm9uIGFyY2hpdmUpDQogICAgWmlYLTEyQSAtPiBSZW4nUHkgOCAobmV3IG5ldXRyb24gYXJjaGl2ZSkNCiAgICBaaVgtMTJCIC0+IFJlbidQeSA4IChuZXcgbmV1dHJvbiBhcmNoaXZlKQ0KICAgICIiIg0KICAgIHJwYV9tYWpvcl9tYXAgPSB7DQogICAgICAgIGIiUlBBLTEuMCI6IDYsDQogICAgICAgIGIiUlBBLTIuMCI6IDYsDQogICAgICAgIGIiUlBBLTMuMCI6IDcsICAgIyBNYXliZSA2IGFzIHdlbGwsIGJ1dCB3ZSdsbCByZWZpbmUgaXQgbGF0ZXIuDQogICAgICAgIGIiUlBBTjMuMCI6IDgsDQogICAgICAgIGIiWmlYLTEyQSI6IDgsDQogICAgICAgIGIiWmlYLTEyQiI6IDgsDQogICAgfQ0KICAgIGZvdW5kID0gTm9uZQ0KICAgIGZvciBmbmFtZSBpbiBvcy5saXN0ZGlyKGdhbWVfZGlyKToNCiAgICAgICAgaWYgbm90IGZuYW1lLmVuZHN3aXRoKCIucnBhIik6DQogICAgICAgICAgICBjb250aW51ZQ0KICAgICAgICBmcGF0aCA9IG9zLnBhdGguam9pbihnYW1lX2RpciwgZm5hbWUpDQogICAgICAgIHRyeToNCiAgICAgICAgICAgIHdpdGggb3BlbihmcGF0aCwgInJiIikgYXMgZjoNCiAgICAgICAgICAgICAgICBoZWFkZXIgPSBmLnJlYWQoOCkNCiAgICAgICAgICAgIGZvciBtYWdpYywgbWFqb3IgaW4gcnBhX21ham9yX21hcC5pdGVtcygpOg0KICAgICAgICAgICAgICAgIGlmIGhlYWRlci5zdGFydHN3aXRoKG1hZ2ljKToNCiAgICAgICAgICAgICAgICAgICAgIyBXZSBrZWVwIHRoZSBoaWdoZXN0IG1ham9yIGZvdW5kLg0KICAgICAgICAgICAgICAgICAgICBpZiBmb3VuZCBpcyBOb25lIG9yIG1ham9yID4gZm91bmQ6DQogICAgICAgICAgICAgICAgICAgICAgICBmb3VuZCA9IG1ham9yDQogICAgICAgIGV4Y2VwdCBFeGNlcHRpb246DQogICAgICAgICAgICBwYXNzDQogICAgcmV0dXJuIGZvdW5kDQoNCg0KZGVmIGRldGVjdF9yZW5weV9tYWpvcihnYW1lX3BhdGgpOg0KICAgICIiIg0KICAgIERldGVjdHMgdGhlIG1ham9yIFJlbidQeSB2ZXJzaW9uICg2LCA3LCBvciA4KSBmcm9tIHRoZSBnYW1lIHBhdGguDQogICAgZ2FtZV9wYXRoIGNhbiBiZSB0aGUgZ2FtZSdzIHJvb3QgZm9sZGVyIG9yIHRoZSAiZ2FtZS8iIHN1YmZvbGRlci4NCiAgICAiIiINCiAgICBnYW1lX3BhdGggPSBvcy5wYXRoLm5vcm1wYXRoKG9zLnBhdGguYWJzcGF0aChnYW1lX3BhdGgpKQ0KICAgIGlmIG9zLnBhdGguYmFzZW5hbWUoZ2FtZV9wYXRoKS5sb3dlcigpID09ICJnYW1lIjoNCiAgICAgICAgZ2FtZV9kaXIgPSBnYW1lX3BhdGgNCiAgICBlbHNlOg0KICAgICAgICBjYW5kaWRhdGUgPSBvcy5wYXRoLmpvaW4oZ2FtZV9wYXRoLCAiZ2FtZSIpDQogICAgICAgIGlmIG9zLnBhdGguaXNkaXIoY2FuZGlkYXRlKToNCiAgICAgICAgICAgIGdhbWVfZGlyID0gY2FuZGlkYXRlDQogICAgICAgIGVsc2U6DQogICAgICAgICAgICBnYW1lX2RpciA9IGdhbWVfcGF0aCAgIyB3ZSB0cnkgZGlyZWN0bHkNCg0KICAgIGlmIG5vdCBvcy5wYXRoLmlzZGlyKGdhbWVfZGlyKToNCiAgICAgICAgcHJpbnQodSJFUlJPUjogZGlyZWN0b3J5IG5vdCBmb3Vu"
    <nul set /p="ZDoge30iLmZvcm1hdChnYW1lX2RpciksIGZpbGU9c3lzLnN0ZGVycikNCiAgICAgICAgc3lzLmV4aXQoMSkNCg0KICAgICMgMS4gc2NyaXB0X3ZlcnNpb24udHh0IChwcmlvcml0eSBidXQgb3B0aW9uYWwpDQogICAgbWFqb3IgPSBkZXRlY3RfZnJvbV9zY3JpcHRfdmVyc2lvbihnYW1lX2RpcikNCiAgICBpZiBtYWpvciBpcyBub3QgTm9uZToNCiAgICAgICAgcmV0dXJuIG1ham9yDQoNCiAgICAjIDIuIEFyY2hpdmVzIC5ycGEgKFJlbGlhYmxlIHNpZ25hdHVyZXMgZm9yIFJlbidQeSA4KQ0KICAgIG1ham9yID0gZGV0ZWN0X2Zyb21fYXJjaGl2ZShnYW1lX2RpcikNCiAgICBpZiBtYWpvciBpcyBub3QgTm9uZToNCiAgICAgICAgIyBSUEEtMy4wIGNhbiBiZSA2IG9yIDc7IHdlIHJlZmluZSBpdCB3aXRoIHRoZSAucnB5YyBmaWxlcy4NCiAgICAgICAgaWYgbWFqb3IgPT0gNzoNCiAgICAgICAgICAgIHJweWNfbWFqb3IgPSBkZXRlY3RfZnJvbV9ycHljKGdhbWVfZGlyKQ0KICAgICAgICAgICAgaWYgcnB5Y19tYWpvciBpcyBub3QgTm9uZToNCiAgICAgICAgICAgICAgICByZXR1cm4gcnB5Y19tYWpvcg0KICAgICAgICByZXR1cm4gbWFqb3INCg0KICAgICMgMy4gLnJweWMgZmlsZXMgKHZlcnkgcmVsaWFibGUgZm9yIFJlbidQeSA2IGFuZCA3LCBidXQgZG8gbm90IGRpc3Rpbmd1aXNoIGJldHdlZW4gNyBhbmQgOCk6DQogICAgbWFqb3IgPSBkZXRlY3RfZnJvbV9ycHljKGdhbWVfZGlyKQ0KICAgIGlmIG1ham9yIGlzIG5vdCBOb25lOg0KICAgICAgICByZXR1cm4gbWFqb3INCg0KICAgICMgNC4gVGV4dCBmaWxlcyBpbiB0aGUgcm9vdCBmb2xkZXIgKG1heSBjb250YWluIHZlcnNpb24gaW5mbywgZXNwZWNpYWxseSBmb3IgUmVuJ1B5IDgpOg0KICAgIG1ham9yID0gZGV0ZWN0X2Zyb21fZXhlY3V0YWJsZShnYW1lX2RpcikNCiAgICBpZiBtYWpvciBpcyBub3QgTm9uZToNCiAgICAgICAgcmV0dXJuIG1ham9yDQoNCiAgICByZXR1cm4gTm9uZQ0KDQoNCmRlZiBtYWluKCk6DQogICAgaWYgbGVuKHN5cy5hcmd2KSA8IDI6DQogICAgICAgIHByaW50KHUiVXNhZ2U6IHt9IDxnYW1lX3BhdGg+Ii5mb3JtYXQoc3lzLmFyZ3ZbMF0pLCBmaWxlPXN5cy5zdGRlcnIpDQogICAgICAgIHN5cy5leGl0KDEpDQoNCiAgICBnYW1lX3BhdGggPSBzeXMuYXJndlsxXQ0KDQogICAgbWFqb3IgPSBkZXRlY3RfcmVucHlfbWFqb3IoZ2FtZV9wYXRoKQ0KDQogICAgaWYgbWFqb3IgaXMgTm9uZToNCiAgICAgICAgcHJpbnQodSJFUlJPUjogaW1wb3NzaWJsZSB0byBkZXRlY3QgUmVuJ1B5IHZlcnNpb24gaW4gOiB7fSIuZm9ybWF0KGdhbWVfcGF0aCksIGZpbGU9c3lzLnN0ZGVycikNCiAgICAgICAgc3lzLmV4aXQoMSkNCg0KICAgIGlmIG1ham9yIG5vdCBpbiAoNiwgNywgOCk6DQogICAgICAgIHByaW50KHUiRVJST1I6IHVuZXhwZWN0ZWQgUmVuJ1B5IHZlcnNpb24gZGV0ZWN0ZWQgOiB7fSIuZm9ybWF0KG1ham9yKSwgZmlsZT1zeXMuc3RkZXJyKQ0KICAgICAgICBzeXMuZXhpdCgxKQ0KDQogICAgcHJpbnQobWFqb3IpDQoNCg0KaWYgX19uYW1lX18gPT0gIl9fbWFpbl9fIjoNCiAgICBtYWluKCkNCg=="
)

set "UNREN_A1=!renpyvers2.%LNG%!..."
set "UNREN_A2=!detect_renpy_version!"
call :pwsh_exp
if not exist "!detect_renpy_version!" (
    set "UNREN_A1=!NOK!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=!FCREATE.%LNG%! !YEL!!detect_renpy_version!!RES!. !UNACONT.%LNG%!"
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    set "UNREN_A1=."
    set "UNREN_A2="
    set "UNREN_A3="
    call :elog
    pause>nul|set /p=".      !ANYKEY.%LNG%!..."

    set "UNREN_A1=3"
    call :exitn
) else (
    echo("!PYTHONGAME!" !PYNOASSERT! -c "!UNREN_PYBOOT!" "!detect_renpy_version!" "!WORKDIR_ARG!" >> "!UNRENLOG!"
    "!PYTHONGAME!" !PYNOASSERT! -c "!UNREN_PYBOOT!" "!detect_renpy_version!" "!WORKDIR_ARG!" > "!UNREN_TMP!\renpy_version.tmp" 2>>"!UNRENLOG!"
    set "unren_rv_rc=!errorlevel!"
    set "renpyversion="
    if !unren_rv_rc! EQU 0 if exist "!UNREN_TMP!\renpy_version.tmp" (
        set /p "renpyversion="<"!UNREN_TMP!\renpy_version.tmp"
    )
    if exist "!UNREN_TMP!\renpy_version.tmp" del /f /q "!UNREN_TMP!\renpy_version.tmp" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    if not "!renpyversion!" == "6" if not "!renpyversion!" == "7" if not "!renpyversion!" == "8" set "renpyversion="
    if not defined renpyversion (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=    !renpyvers3.%LNG%!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=    !renpyvers4.%LNG%!. !UNACONT.%LNG%!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        pause>nul|set /p=".      !ANYKEY.%LNG%!..."

        set "UNREN_A1=3"
        call :exitn
    ) else (
        set "UNREN_A1=!OK!"
        set "UNREN_A2=!renpyvers1.%LNG%! !YEL!!renpyversion!!RES!"
        set "UNREN_A3="
        call :elog
    )
)
echo(del /f /q "!detect_renpy_version!" >> "!UNRENLOG!"
del /f /q "!detect_renpy_version!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"

set "renpyvers5.en=You have launched !SCRIPTNAME! but Ren'Py !renpyversion! is found. Please use UnRen-legacy.bat instead."
set "renpyvers5.fr=Vous avez lancé !SCRIPTNAME! mais Ren'Py !renpyversion! a été trouvé. Veuillez utiliser UnRen-legacy.bat à la place."
set "renpyvers5.es=Ha iniciado !SCRIPTNAME! pero se ha encontrado Ren'Py !renpyversion!. Utilice UnRen-legacy.bat en su lugar."
set "renpyvers5.it=Hai avviato !SCRIPTNAME! ma è stato trovato Ren'Py !renpyversion!. Usa invece UnRen-legacy.bat."
set "renpyvers5.de=Sie haben !SCRIPTNAME! gestartet, aber Ren'Py !renpyversion! wurde gefunden. Bitte verwenden Sie stattdessen UnRen-legacy.bat."
set "renpyvers5.ru=Вы запустили !SCRIPTNAME!, но найден Ren'Py !renpyversion!. Пожалуйста, используйте UnRen-legacy.bat вместо этого."
set "renpyvers5.zh=您已启动 !SCRIPTNAME! 但检测到 Ren'Py !renpyversion!。请改用 UnRen-legacy.bat。"

set "renpyvers6.en=You have launched !SCRIPTNAME! but Ren'Py !renpyversion! is found. Please use UnRen-current.bat instead."
set "renpyvers6.fr=Vous avez lancé !SCRIPTNAME! mais Ren'Py !renpyversion! a été trouvé. Veuillez utiliser UnRen-current.bat à la place."
set "renpyvers6.es=Ha iniciado !SCRIPTNAME! pero se ha encontrado Ren'Py !renpyversion!. Utilice UnRen-current.bat en su lugar."
set "renpyvers6.it=Hai avviato !SCRIPTNAME! ma è stato trovato Ren'Py !renpyversion!. Usa invece UnRen-current.bat."
set "renpyvers6.de=Sie haben !SCRIPTNAME! gestartet, aber Ren'Py !renpyversion! wurde gefunden. Bitte verwenden Sie stattdessen UnRen-current.bat."
set "renpyvers6.ru=Вы запустили !SCRIPTNAME!, но найден Ren'Py !renpyversion!. Пожалуйста, используйте UnRen-current.bat вместо этого."
set "renpyvers6.zh=您已启动 !SCRIPTNAME! 但检测到 Ren'Py !renpyversion!。请改用 UnRen-current.bat。"
:: Unified script supports both Ren'Py <= 7 and Ren'Py >= 8
endlocal & set "RENPYVERSION=%renpyversion%"
exit /b


:: elog  —  Enhanced echo with optional no-newline mode
::
:: Usage:
::   call :elog .                         Print an empty line
::   call :elog "msg"                     Print msg with newline
::   call :elog "msg" "msg2"              Print msg and msg2 with newline
::   call :elog -n "module" "msg"         Print [module] msg without newline, store module and msg for next call
::   call :elog "status"                  After -n: replace [module] with [status], reprint msg, add newline
::   call :elog "status" "supplement"     After -n: replace [module] with [status], reprint msg and supplement, add newline
::   call :elog .                         After -n: clear the line and reprint msg alone, without the module
::
:: Where module/status is one of: %EMPTY%, %OK%, %NOK%, %SKIP%
::
:: ANSI codes are stripped when writing to the log file.
:: Arguments arrive through the environment, never through CALL's second parse.
:elog
if "!UNREN_A1!" == "-n" (
    <nul set /p="[2K[1000D!UNREN_A2! !UNREN_A3!"
    set "PREVMOD=!UNREN_A2!" & set "PREVMSG=!UNREN_A3!"
    exit /b
)

set "msg=!UNREN_A1!"
set "msg2=!UNREN_A2!"

:: Calculation of cleanmsg (without ANSI codes)
if defined PREVMOD (
    if defined msg2 (
        set "cleanmsg=!UNREN_A1! !PREVMSG! !UNREN_A2!"
    ) else (
        set "cleanmsg=!UNREN_A1! !PREVMSG!"
    )
) else (
    if defined msg2 (
        set "cleanmsg=!UNREN_A1! !UNREN_A2!"
    ) else (
        set "cleanmsg=!UNREN_A1!"
    )
)

:: Strip ANSI codes from cleanmsg
set "cleanmsg=!cleanmsg:%GRY%=!"
set "cleanmsg=!cleanmsg:%RED%=!"
set "cleanmsg=!cleanmsg:%ORG%=!"
set "cleanmsg=!cleanmsg:%GRE%=!"
set "cleanmsg=!cleanmsg:%YEL%=!"
set "cleanmsg=!cleanmsg:%MAG%=!"
set "cleanmsg=!cleanmsg:%CYA%=!"
set "cleanmsg=!cleanmsg:%RES%=!"

:: Console display
if "!msg!" == "." (
    if defined PREVMOD (
        <nul set /p="[2K[1000D!PREVMSG!"
        echo.
        if exist "!UNRENLOG!" >> "!UNRENLOG!" echo(!cleanmsg!
    ) else (
        echo.
        if exist "!UNRENLOG!" >> "!UNRENLOG!" echo.
    )
    set "PREVMOD=" & set "PREVMSG="
    exit /b
)

if defined PREVMOD (
    if defined msg2 (
        <nul set /p="[2K[1000D!msg! !PREVMSG! !msg2!"
    ) else (
        <nul set /p="[2K[1000D!msg! !PREVMSG!"
    )
    echo.
    if exist "!UNRENLOG!" >> "!UNRENLOG!" echo(!cleanmsg!
    set "PREVMOD=" & set "PREVMSG="
    exit /b
)

if defined msg2 (
    echo(!msg! !msg2!
) else (
    echo(!msg!
)
if exist "!UNRENLOG!" >> "!UNRENLOG!" echo(!cleanmsg!
set "PREVMOD=" & set "PREVMSG="
exit /b


:: Auto centering message
:center
setlocal Enabledelayedexpansion
set "msg=!UNREN_A1!"

:: Strip color variables for logging
set "cleanmsg=!msg!"
set "cleanmsg=!cleanmsg:%GRY%=!"
set "cleanmsg=!cleanmsg:%RED%=!"
set "cleanmsg=!cleanmsg:%ORG%=!"
set "cleanmsg=!cleanmsg:%GRE%=!"
set "cleanmsg=!cleanmsg:%YEL%=!"
set "cleanmsg=!cleanmsg:%MAG%=!"
set "cleanmsg=!cleanmsg:%CYA%=!"
set "cleanmsg=!cleanmsg:%RES%=!"

set "len=0"
for /l %%i in (0,1,300) do (
    if "!cleanmsg:~%%i,1!"=="" (
        set "len=%%i"
        goto :len_done
    )
)

:len_done
:: Calculating left padding
set /a pad=(!NEW_COLS! - len) / 2
if !pad! LSS 0 set "pad=0"

:: Space Design
set "spaces="
for /l %%i in (1,1,!pad!) do set "spaces=!spaces! "

echo(!spaces!!msg!

endlocal
exit /b


:: Call :exitn for cleanup only or goto :exitn for ending script
:exitn
set "val=!UNREN_A1!"

if exist "!UNREN_TMP!\b64decode.py" (
    echo(del /f /q "!UNREN_TMP!\b64decode.py" >> "!UNRENLOG!"
    del /f /q "!UNREN_TMP!\b64decode.py" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
)
if exist "!UNREN_TMP!\choiceEx.py" (
    echo(del /f /q "!UNREN_TMP!\choiceEx.py" >> "!UNRENLOG!"
    del /f /q "!UNREN_TMP!\choiceEx.py" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
)
if exist "!UNREN_TMP!\unren_rpa.py" del /f /q "!UNREN_TMP!\unren_rpa.py" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if exist "!UNREN_TMP!\rpa_list.txt" del /f /q "!UNREN_TMP!\rpa_list.txt" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
if exist "!UNREN_TMP!\unren_rpyc_runner.py" del /f /q "!UNREN_TMP!\unren_rpyc_runner.py" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"

if exist "!UNRENLOG!" (
    echo(=== Runtime diagnostics ===
    echo(Version=!VERSION!
    echo(Python=!pythonvers!
    echo(=== Runtime diagnostics ===
) >> "!UNRENLOG!"

:: Restore modified configuration and we exit with the appropriate code
if defined OLD_CP "!SystemRoot!\System32\chcp.com" !OLD_CP! 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"

:: Restore original console mode
if not defined WT_SESSION if defined ORIG_COLS if defined ORIG_LINES (
    echo("!SystemRoot!\System32\mode.com" con: cols=!ORIG_COLS! lines=!ORIG_LINES! >> "!UNRENLOG!"
    "!SystemRoot!\System32\mode.com" con: cols=!ORIG_COLS! lines=!ORIG_LINES! 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
)

:: Remove old bug entries
"!REGEXE!" delete "HKCU\Console\MyScript" /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
"!REGEXE!" delete "HKCU\Console\UnRen-forall.bat" /f 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"

if defined UNREN_TMP if exist "!UNREN_TMP!\." rd /s /q "!UNREN_TMP!" >nul 2>&1

if not defined val set "val=0"
if not "!val!" == "0" (
    echo(Fatal error. UnRen stopped with status !val!.
    pause
)
for %%E in (!val!) do endlocal & endlocal & exit %%E

:unren_probe_python
setlocal EnableDelayedExpansion
if not exist "!UNREN_CANDIDATE!" (
    endlocal
    exit /b
)
set "unren_allowed=!UNREN_CANDIDATE:WindowsApps=!"
if not "!unren_allowed!" == "!UNREN_CANDIDATE!" (
    endlocal
    exit /b
)
"!UNREN_CANDIDATE!" -V >"!UNREN_TMP!\unren_probe.txt" 2>&1
set "unren_version="
for /f "usebackq tokens=2" %%V in ("!UNREN_TMP!\unren_probe.txt") do set "unren_version=%%V"
for /f "tokens=1,2 delims=." %%M in ("!unren_version!") do (
    if "%%M" == "2" if "%%N" == "7" if "!UNREN_REQUIRED_PYTHON!" == "2" if not defined pythonv2 (
        set "pythonv2=!UNREN_CANDIDATE!"
        set "pythonv2opts=-E"
    )
    if "%%M" == "3" if "!UNREN_REQUIRED_PYTHON!" == "3" (
        for /f "tokens=1 delims=abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ+-_ " %%X in ("%%N") do set "unren_minor_num=%%X"
        set "unren_minor_ok=1"
        if not defined unren_minor_num set "unren_minor_ok=0"
        if defined unren_minor_num for /f "delims=0123456789" %%D in ("!unren_minor_num!") do set "unren_minor_ok=0"
        if "!unren_minor_ok!" == "1" if !unren_minor_num! GEQ 9 if not defined pythonv3 (
            set "pythonv3=!UNREN_CANDIDATE!"
            set "pythonv3opts=-E"
        )
        set "unren_minor_num="
        set "unren_minor_ok="
    )
)
del /q "!UNREN_TMP!\unren_probe.txt" >nul 2>&1
setlocal DisableDelayedExpansion
set "unren_probe_pythonv2="
set "unren_probe_pythonv3="
set "unren_probe_pythonv2opts="
set "unren_probe_pythonv3opts="
if defined pythonv2 set "unren_probe_pythonv2=%pythonv2%"
if defined pythonv3 set "unren_probe_pythonv3=%pythonv3%"
if defined pythonv2opts set "unren_probe_pythonv2opts=%pythonv2opts%"
if defined pythonv3opts set "unren_probe_pythonv3opts=%pythonv3opts%"
endlocal & endlocal & set "pythonv2=%unren_probe_pythonv2%" & set "pythonv3=%unren_probe_pythonv3%" & set "pythonv2opts=%unren_probe_pythonv2opts%" & set "pythonv3opts=%unren_probe_pythonv3opts%"
exit /b

:unren_select_archives
if exist "!rpa_listfile!" del /f /q "!rpa_listfile!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
set "selected_count=0"
set "prevDir="
set "unren_paths_src=!rpa_pathsfile!"
setlocal DisableDelayedExpansion
for /f "usebackq delims=" %%f in ("%unren_paths_src%") do (
    set "currDir=%%~dpf"
    set "rpafile=%%f"
    set "rpasize=%%~zf"
    set "relativePath=%%f"
    call :unren_select_record
)
endlocal & set "selected_count=%selected_count%"
set "unren_paths_src="
exit /b

:unren_select_record
setlocal EnableDelayedExpansion
        set "relativePath=!relativePath:~%UNREN_PREFIX_LEN%!"
        if exist "!rpafile!" if /I not "!relativePath!" == "saves\persistent" (
            if not "!prevDir!" == "!currDir!" (
                set "UNREN_A1=."
                set "UNREN_A2="
                set "UNREN_A3="
                call :elog
                set "UNREN_A1=!MTITLE1.%LNG%! !YEL!!currDir!!RES!"
                set "UNREN_A2="
                set "UNREN_A3="
                call :elog
                set "prevDir=!currDir!"
            )
            set "UNREN_A1=."
            set "UNREN_A2="
            set "UNREN_A3="
            call :elog
            set "qmark=?"
            if /i "!LNG!" == "fr" set "qmark= ?"
            echo(!extm16.%LNG%! !relativePath! - !rpasize! !UNIT.%LNG%!!qmark! >> "!UNRENLOG!"
            set "UNREN_A1=!extm16.%LNG%! !YEL!!relativePath!!RES! - !YEL!!rpasize!!RES! !UNIT.%LNG%!!qmark! !ENTERYN.%LNG%! "
            set "UNREN_A2=OSJYN"
            set "UNREN_A3=N"
            set "UNREN_A4=!CTIME!"
            set "UNREN_A5=-rawMsg"
            call :choiceEx
            if not defined UNREN_CHOICE_OK exit /b 1
            if errorlevel 5 (
                set "UNREN_A1=!SKIP!"
                set "UNREN_A2=!YEL!!relativePath!!RES!"
                set "UNREN_A3="
                call :elog
            ) else (
                >> "!rpa_listfile!" echo(!rpafile!
                set /a selected_count+=1
            )
        )
        setlocal DisableDelayedExpansion
set "unren_out_selected_count=%selected_count%"
set "unren_out_prevDir="
if defined prevDir set "unren_out_prevDir=%prevDir%"
endlocal & endlocal & set "selected_count=%unren_out_selected_count%" & set "prevDir=%unren_out_prevDir%"
exit /b

:unren_restore_record
setlocal EnableDelayedExpansion
    set "dstfilename=!filename:~0,-4!"
    set "dstfile=!orgfile:~0,-4!"

    set "rmsg.en=Moving !YEL!!filename!!RES! to !YEL!!dstfilename!!RES!"
    set "rmsg.fr=Renommage de !YEL!!filename!!RES! en !YEL!!dstfilename!!RES!"
    set "rmsg.es=Cambio de nombre de !YEL!!filename!!RES! a !YEL!!dstfilename!!RES!"
    set "rmsg.it=Rinominare !YEL!!filename!!RES! in !YEL!!dstfilename!!RES!"
    set "rmsg.de=Umbenennung von !YEL!!filename!!RES! in !YEL!!dstfilename!!RES!"
    set "rmsg.ru=Переименование !YEL!!filename!!RES! в !YEL!!dstfilename!!RES!"
    set "rmsg.zh=將 !YEL!!filename!!RES! 重新命名為 !YEL!!dstfilename!!RES!"

    if not "!prevDir!" == "!currDir!" (
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=!MTITLE1.%LNG%! !YEL!!currDir!!RES!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        set "prevDir=!currDir!"
    )

    if exist "!orgfile!" (
        set "file_found=1"
    )

    set "UNREN_A1=-n"
    set "UNREN_A2=!EMPTY!"
    set "UNREN_A3=!rmsg.%LNG%!"
    call :elog
    move /y "!orgfile!" "!dstfile!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    if not exist "!dstfile!" (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!FMOVE.%LNG%! !YEL!!filename!!RES! -> !YEL!!dstfilename!!RES!"
        set "UNREN_A3="
        call :elog
    ) else (
        set "UNREN_A1=!OK!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    )
    setlocal DisableDelayedExpansion
set "unren_out_file_found=%file_found%"
set "unren_out_prevDir="
if defined prevDir set "unren_out_prevDir=%prevDir%"
endlocal & endlocal & set "file_found=%unren_out_file_found%" & set "prevDir=%unren_out_prevDir%"
exit /b

:unren_delete_record
setlocal EnableDelayedExpansion

    set "dmsg.en=Deleting !YEL!!filename!!RES!"
    set "dmsg.fr=Suppression de !YEL!!filename!!RES!"
    set "dmsg.es=Eliminación de !YEL!!filename!!RES!"
    set "dmsg.it=Eliminazione de !YEL!!filename!!RES!"
    set "dmsg.de=Löschen von !YEL!!filename!!RES!"
    set "dmsg.ru=Удаление !YEL!!filename!!RES!"
    set "dmsg.zh=刪除 !YEL!!filename!!RES!"

    if not "!prevDir!" == "!currDir!" (
        set "UNREN_A1=."
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        set "UNREN_A1=!MTITLE1.%LNG%! !YEL!!currDir!!RES!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
        set "prevDir=!currDir!"
    )

    if exist "!orgfile!" (
        set "file_found=1"
    )

    set "UNREN_A1=-n"
    set "UNREN_A2=!EMPTY!"
    set "UNREN_A3=!dmsg.%LNG%!"
    call :elog
    del /f /q "!orgfile!" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
    if exist "!orgfile!" (
        set "UNREN_A1=!NOK!"
        set "UNREN_A2=!FDELETE.%LNG%! !YEL!!orgfile!!RES!"
        set "UNREN_A3="
        call :elog
    ) else (
        set "UNREN_A1=!OK!"
        set "UNREN_A2="
        set "UNREN_A3="
        call :elog
    )
    setlocal DisableDelayedExpansion
set "unren_out_file_found=%file_found%"
set "unren_out_prevDir="
if defined prevDir set "unren_out_prevDir=%prevDir%"
endlocal & endlocal & set "file_found=%unren_out_file_found%" & set "prevDir=%unren_out_prevDir%"
exit /b

:unren_load_config
setlocal DisableDelayedExpansion
set "unren_cfg_file=%UNREN_CFG%"
for /f "usebackq tokens=1,* delims== " %%A in ("%unren_cfg_file%") do (
    set "UNREN_CONFIG_KIND=%%A"
    set "UNREN_CONFIG_ENTRY=%%B"
    call :unren_config_entry
)
set "unren_out_LNG="
set "unren_out_MDEFS="
set "unren_out_MDEFS2="
set "unren_out_CTIME="
set "unren_out_PROCESSALL="
set "unren_out_OVERWRITE="
set "unren_out_NOBACKUP="
set "unren_out__7ZIPLOC="
if defined LNG set "unren_out_LNG=%LNG:^=^^%"
if defined unren_out_LNG set "unren_out_LNG=%unren_out_LNG:!=^!%"
if defined MDEFS set "unren_out_MDEFS=%MDEFS:^=^^%"
if defined unren_out_MDEFS set "unren_out_MDEFS=%unren_out_MDEFS:!=^!%"
if defined MDEFS2 set "unren_out_MDEFS2=%MDEFS2:^=^^%"
if defined unren_out_MDEFS2 set "unren_out_MDEFS2=%unren_out_MDEFS2:!=^!%"
if defined CTIME set "unren_out_CTIME=%CTIME:^=^^%"
if defined unren_out_CTIME set "unren_out_CTIME=%unren_out_CTIME:!=^!%"
if defined PROCESSALL set "unren_out_PROCESSALL=%PROCESSALL:^=^^%"
if defined unren_out_PROCESSALL set "unren_out_PROCESSALL=%unren_out_PROCESSALL:!=^!%"
if defined OVERWRITE set "unren_out_OVERWRITE=%OVERWRITE:^=^^%"
if defined unren_out_OVERWRITE set "unren_out_OVERWRITE=%unren_out_OVERWRITE:!=^!%"
if defined NOBACKUP set "unren_out_NOBACKUP=%NOBACKUP:^=^^%"
if defined unren_out_NOBACKUP set "unren_out_NOBACKUP=%unren_out_NOBACKUP:!=^!%"
if defined _7ZIPLOC set "unren_out__7ZIPLOC=%_7ZIPLOC:^=^^%"
if defined unren_out__7ZIPLOC set "unren_out__7ZIPLOC=%unren_out__7ZIPLOC:!=^!%"
endlocal & set "LNG=%unren_out_LNG%"!UNREN_EMPTY! & set "MDEFS=%unren_out_MDEFS%"!UNREN_EMPTY! & set "MDEFS2=%unren_out_MDEFS2%"!UNREN_EMPTY! & set "CTIME=%unren_out_CTIME%"!UNREN_EMPTY! & set "PROCESSALL=%unren_out_PROCESSALL%"!UNREN_EMPTY! & set "OVERWRITE=%unren_out_OVERWRITE%"!UNREN_EMPTY! & set "NOBACKUP=%unren_out_NOBACKUP%"!UNREN_EMPTY! & set "_7ZIPLOC=%unren_out__7ZIPLOC%"!UNREN_EMPTY!
set "unren_cfg_file="
exit /b

:unren_remove_shell_launcher
"!PWRSHELL!" -NoProfile -Command "$ErrorActionPreference='Stop'; $k='HKCU:\Software\Classes\Directory\shell\Run'+$env:SCRIPTNAME; $v=Get-ItemProperty -LiteralPath $k -Name UnRenLauncher -ErrorAction SilentlyContinue; if($v){$p=$v.UnRenLauncher; $base=[IO.Path]::GetFullPath((Join-Path $env:LOCALAPPDATA 'UnRen')); $d=[IO.Path]::GetDirectoryName($p); if(([IO.Path]::GetDirectoryName($d) -eq $base) -and ([IO.Path]::GetFileName($d) -match '^[0-9a-f]{32}$') -and ([IO.Path]::GetFileName($p) -eq 'launch.ps1')){ $di=Get-Item -LiteralPath $d -ErrorAction SilentlyContinue; $fi=Get-Item -LiteralPath $p -ErrorAction SilentlyContinue; if($di -and $fi -and -not (($di.Attributes -bor $fi.Attributes) -band [IO.FileAttributes]::ReparsePoint)){if([IO.File]::ReadLines($p)|Select-Object -First 1|Where-Object {$_ -eq '# UnRen owned Explorer launcher v1'}){Remove-Item -LiteralPath $p; [IO.Directory]::Delete($d,$false)}}}}" 1>>"!DEBUG_STDOUT!" 2>>"!UNRENLOG!"
exit /b
:unren_config_entry
setlocal EnableDelayedExpansion
if /i not "!UNREN_CONFIG_KIND!" == "set" (
    endlocal
    exit /b
)
if not defined UNREN_CONFIG_ENTRY (
    endlocal
    exit /b
)
set "unren_cfg_entry=!UNREN_CONFIG_ENTRY:"=!"
for /f "tokens=1,* delims==" %%K in ("!unren_cfg_entry!") do (
    endlocal
    set "unren_cfg_name=%%K"
    set "unren_cfg_val=%%L"
    goto :unren_config_parsed
)
endlocal
exit /b

:unren_config_parsed
setlocal EnableDelayedExpansion
set "unren_cfg_canonical="
for %%N in (LNG MDEFS MDEFS2 CTIME PROCESSALL OVERWRITE NOBACKUP _7ZIPLOC) do (
    if /i "!unren_cfg_name!" == "%%N" set "unren_cfg_canonical=%%N"
)
if not defined unren_cfg_canonical (
    endlocal
    set "unren_cfg_name="
    set "unren_cfg_val="
    exit /b
)
set "unren_cfg_num_ok=1"
for %%N in (CTIME PROCESSALL OVERWRITE NOBACKUP) do (
    if "!unren_cfg_canonical!" == "%%N" (
        if not defined unren_cfg_val set "unren_cfg_num_ok=0"
        if defined unren_cfg_val for /f "delims=0123456789" %%D in ("!unren_cfg_val!") do set "unren_cfg_num_ok=0"
    )
)
if "!unren_cfg_num_ok!" == "0" (
    endlocal
    set "unren_cfg_name="
    set "unren_cfg_val="
    exit /b
)
for /f "delims=" %%C in ("!unren_cfg_canonical!") do endlocal & set "%%C=%unren_cfg_val%"
set "unren_cfg_name="
set "unren_cfg_val="
exit /b

:unren_update_metadata
set "forall_url="
if not defined UNREN_UPDATE_META exit /b
if not exist "!UNREN_UPDATE_META!" exit /b
set "UNREN_UPDATE_URL=!UNREN_TMP!\UnRen-link.url"
if exist "!UNREN_UPDATE_URL!" del /q "!UNREN_UPDATE_URL!" >nul 2>&1
"!PWRSHELL!" -NoProfile -Command "$ErrorActionPreference='Stop'; $item=Get-Item -LiteralPath $env:UNREN_UPDATE_META; if ($item.Length -le 0 -or $item.Length -gt 65536) { exit 1 }; $url=$null; foreach ($line in [IO.File]::ReadAllLines($env:UNREN_UPDATE_META)) { $t=$line.Trim(); if (-not $t) { continue }; if ($t -cmatch '^set \x22forall_url=(https://github\.com/Lurmel/UnRen-forall/releases/download/[A-Za-z0-9_-][A-Za-z0-9._-]*/[A-Za-z0-9_-][A-Za-z0-9._-]*\.zip)\x22\z') { if ($url -or $Matches[1].Contains('..')) { exit 1 }; $url=$Matches[1] } }; if (-not $url) { exit 1 }; [IO.File]::WriteAllText($env:UNREN_UPDATE_URL, $url, [Text.Encoding]::ASCII)" 2>>"!UNRENLOG!"
if not errorlevel 1 if exist "!UNREN_UPDATE_URL!" set /p "forall_url="<"!UNREN_UPDATE_URL!"
if exist "!UNREN_UPDATE_URL!" del /q "!UNREN_UPDATE_URL!" >nul 2>&1
set "UNREN_UPDATE_URL="
exit /b
