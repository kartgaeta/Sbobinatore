@echo off
:: Disabilita gli avvisi sui symlink di Hugging Face su Windows
set HF_HUB_DISABLE_SYMLINKS_WARNING=1

:: TRUCCO: Riavvia se stesso a finestra INGRANDITA (massimizzata) se non lo e' gia'
if /i "%~1"=="max" goto GIA_MASSIMIZZATO
:: (v17) Con Windows Terminal (Windows 11 e chi l'ha installato) si apre con wt -M: finestra ingrandita che tiene la barra
::       in alto con i pulsanti riduci a icona / chiudi (prima era wt -F, schermo intero senza pulsanti).
:: "call" davanti al nome: funziona anche se il file si chiama per esempio "avvio (1).bat".
:: (cartelle di rete \\server\... : Windows Terminal non le apre, si usa la finestra classica)
set "CARTELLA_AVVIO=%~dp0"
if "%CARTELLA_AVVIO:~0,2%"=="\\" goto APRI_CLASSICA
where wt.exe >nul 2>&1 || goto APRI_CLASSICA
start "" wt.exe -M -d "%~dp0." cmd /k call "%~nx0" max wt
exit /b
:APRI_CLASSICA
:: cmd /k (non /c): se qualcosa va storto la finestra resta aperta e si legge l'errore, invece di chiudersi da sola.
:: Le doppie virgolette ""..."" servono per le cartelle con spazi, parentesi o & nel nome.
start "" /MAX cmd /k ""%~f0" max"
exit /b
:GIA_MASSIMIZZATO
:: (v15) Windows 10: la "Modalita' modifica rapida" mette in PAUSA la finestra appena ci clicchi dentro (si sbloccava solo
:: premendo un tasto, per esempio freccia destra). La spengo per questa finestra, cosi' non si blocca piu'.
if not defined WT_SESSION powershell -NoProfile -Command "$d='[DllImport(\"kernel32.dll\")] public static extern System.IntPtr GetStdHandle(int n); [DllImport(\"kernel32.dll\")] public static extern bool GetConsoleMode(System.IntPtr h, out uint m); [DllImport(\"kernel32.dll\")] public static extern bool SetConsoleMode(System.IntPtr h, uint m);'; $k=Add-Type -MemberDefinition $d -Name Console -Namespace SbobinaModificaRapida -PassThru; $h=$k::GetStdHandle(-10); [uint32]$m=0; if ($k::GetConsoleMode($h, [ref]$m)) { [void]$k::SetConsoleMode($h, [uint32](($m -bor 0x80) -band 0xFFFFFFBF)) }" >nul 2>&1
:: (v17) finestra classica (senza Windows Terminal): solo massimizzata, senza piu' ALT+INVIO, cosi' restano i pulsanti
:: riduci a icona e chiudi (ALT+INVIO metteva lo schermo intero vero, che li toglie)
if /i not "%~2"=="wt" if not defined WT_SESSION powershell -NoProfile -Command "$s='[DllImport(\"kernel32.dll\")] public static extern System.IntPtr GetConsoleWindow(); [DllImport(\"user32.dll\")] public static extern System.IntPtr GetForegroundWindow(); [DllImport(\"user32.dll\")] public static extern bool ShowWindow(System.IntPtr h, int n);'; $w=Add-Type -MemberDefinition $s -Name Finestra -Namespace SbobinaV15 -PassThru; $h=$w::GetConsoleWindow(); [void]$w::ShowWindow($h, 3)" >nul 2>&1

:: pushd (non cd): funziona anche se la cartella e' su un disco di rete (\\server\...)
pushd "%~dp0"

:: (OTA) Se sono la NUOVA versione appena scaricata: cancello il vecchio avvio.bat, prendo il suo posto e riparto da li'
if /i "%~nx0"=="avvio_nuovo.bat" if not defined OTA_VECCHIO set "OTA_VECCHIO=%~dp0avvio.bat"
if /i "%~nx0"=="avvio_nuovo.bat" (
    echo        Installazione del nuovo avvio.bat...
    timeout /t 2 /nobreak >nul
    attrib -h "%OTA_VECCHIO%" >nul 2>&1
    del /f /q "%OTA_VECCHIO%" >nul 2>&1
    copy /y "%~f0" "%OTA_VECCHIO%" >nul
    start "" cmd /c ""%OTA_VECCHIO%""
    exit
)
:: (OTA) Se sono il nuovo avvio.bat appena installato: tolgo la copia temporanea
if exist "avvio_nuovo.bat" del /f /q "avvio_nuovo.bat" >nul 2>&1
if exist "avvio_nuovo.tmp" del /f /q "avvio_nuovo.tmp" >nul 2>&1

:: ===================== AGGIORNAMENTO AUTOMATICO (OTA) =====================
:: Repository GitHub PUBBLICO da cui arrivano gli aggiornamenti (va bene sia utente/nome sia il link completo).
:: Ad ogni avvio confronta i file qui sotto con quelli su GitHub: se sono identici non scarica nulla,
:: se su GitHub ce n'e' uno piu' recente lo scarica, lo controlla e lo installa (la versione vecchia va in backup_versioni).
:: I file che non esistono su GitHub vengono ignorati. Per disattivare l'aggiornamento lascia vuoto OTA_REPO.
set "OTA_REPO=https://github.com/kartgaeta/Sbobinatore.git"
set "OTA_BRANCH=main"
set "OTA_FILES=sbobina.pyc sbobina.py avvio.bat"
:: Per sbobina.pyc: se manca viene scaricato e basta; se quello su GitHub e' piu' recente chiede
:: CTRL+INVIO (aggiorna) / CTRL+CANC (no); se il tuo e' piu' recente propone il downgrade con CTRL+D entro 10 secondi.
:: =========================================================================

title Sbobina IA Launcher
color 0B

echo ========================================================
echo    AVVIO SBOBINA IA - PREPARAZIONE AMBIENTE
echo    By KartGaeta
echo ========================================================
echo.

:: CONTROLLO PRIMO AVVIO
set REF_NUOVA=0
if not exist "REFERENCE" (
    mkdir "REFERENCE"
    set REF_NUOVA=1
)

echo [1/5] Verifica e creazione cartelle di lavoro...
if not exist "VIDEO" mkdir "VIDEO"
if not exist "log" mkdir "log"
if not exist "frames_estratti" mkdir "frames_estratti"
if not exist "MD" mkdir "MD"
if not exist "TEX" mkdir "TEX"
if not exist "Frame scartati" mkdir "Frame scartati"
if not exist "pdf" mkdir "pdf"
if not exist "pdf\Riassunto_lezione" mkdir "pdf\Riassunto_lezione"
if not exist "pdf\Sbobina_pura_ita" mkdir "pdf\Sbobina_pura_ita"
if not exist "pdf\Appunti_di_studio" mkdir "pdf\Appunti_di_studio"
if not exist "pdf\sbobina_lezione" mkdir "pdf\sbobina_lezione"
if not exist "pdf\Lezione_spiegata" mkdir "pdf\Lezione_spiegata"
if not exist "pdf\Documento_Personalizzato" mkdir "pdf\Documento_Personalizzato"
if not exist "pdf\Spiegazione_Semplice_Globale" mkdir "pdf\Spiegazione_Semplice_Globale"

echo [2/5] Pulizia visiva (nascondo i file tecnici)...
attrib +h "log" >nul 2>&1
attrib +h "frames_estratti" >nul 2>&1
attrib +h "MD" >nul 2>&1
attrib +h "TEX" >nul 2>&1
attrib +h "Frame scartati" >nul 2>&1
for /d %%I in ("pdf\*") do attrib +h "%%I" >nul 2>&1
attrib +h "config.json" >nul 2>&1
attrib +h "Aconfig.json" >nul 2>&1
attrib +h "Mconfig.json" >nul 2>&1
attrib +h "*.wav" >nul 2>&1
attrib +h "sbobina.pyc" >nul 2>&1
attrib +h "sbobina.py" >nul 2>&1
attrib +h "Sbobinatore.exe" >nul 2>&1

:: (v36) L'unione dei video parte SOLO se nella cartella VIDEO ci sono esattamente questi video.
::       Con un numero diverso AVVIO si ferma, dice quanti e quali video ha trovato e non tocca nessun file.
set "VIDEO_RICHIESTI=6"

:: FERMA SE E' IL PRIMO AVVIO
if "%REF_NUOVA%"=="1" (
    echo.
    echo ========================================================
    echo    Reference creato e programma pronto!
    echo    Inserisci i tuoi pdf di riferimento nella cartella. 
    echo    Se hai video da unire, mettine ESATTAMENTE %VIDEO_RICHIESTI% nella
    echo    cartella VIDEO: con un numero diverso l'unione non parte.
    echo    Premi INVIO per chiudere. Alla prossima apertura 
    echo    di AVVIO si avviera' direttamente il programma.
    echo ========================================================
    echo.
    pause
    exit
)

echo [3/5] Controllo installazione Python...
set "PY_TENTATO="
:CERCA_PYTHON
set "PYCMD="
python --version >nul 2>&1 && set "PYCMD=python"
if not defined PYCMD py --version >nul 2>&1 && set "PYCMD=py"
if defined PYCMD goto PYTHON_OK
:: appena installato: la finestra non vede ancora il nuovo PATH, quindi si cerca nelle cartelle standard
for %%V in (313 312 311 310) do if not defined PYCMD if exist "%LOCALAPPDATA%\Programs\Python\Python%%V\python.exe" set "PATH=%LOCALAPPDATA%\Programs\Python\Python%%V;%LOCALAPPDATA%\Programs\Python\Python%%V\Scripts;%PATH%" & set "PYCMD=python"
for %%V in (313 312 311 310) do if not defined PYCMD if exist "%ProgramFiles%\Python%%V\python.exe" set "PATH=%ProgramFiles%\Python%%V;%ProgramFiles%\Python%%V\Scripts;%PATH%" & set "PYCMD=python"
if defined PYCMD goto PYTHON_OK
if defined PY_TENTATO goto PYTHON_FALLITO
set "PY_TENTATO=1"
echo.
echo [ATTENZIONE] Python non e' installato: lo installo adesso (qualche minuto)...
where winget >nul 2>&1 && winget install -e --id Python.Python.3.12 --scope user --accept-package-agreements --accept-source-agreements
python --version >nul 2>&1 && goto CERCA_PYTHON
if exist "%LOCALAPPDATA%\Programs\Python\Python312\python.exe" goto CERCA_PYTHON
echo        winget non disponibile o non riuscito: scarico l'installatore ufficiale da python.org...
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}; $f = Join-Path $env:TEMP 'python-installer.exe'; Invoke-WebRequest -UseBasicParsing -Uri 'https://www.python.org/ftp/python/3.12.10/python-3.12.10-amd64.exe' -OutFile $f; Start-Process -Wait -FilePath $f -ArgumentList '/quiet','InstallAllUsers=0','PrependPath=1','Include_launcher=1'"
goto CERCA_PYTHON
:PYTHON_FALLITO
echo.
echo ========================================================
echo    [ERRORE] Non sono riuscito a installare Python da solo.
echo    1) Scaricalo da https://www.python.org/downloads/
echo    2) Durante l'installazione spunta "Add python.exe to PATH"
echo    3) Riapri avvio.bat
echo ========================================================
pause
exit
:PYTHON_OK
echo        Python trovato: %PYCMD%

:: (v14) Git: installato se manca (serve per scaricare progetti da GitHub)
where git >nul 2>&1 && goto GIT_OK
if exist "%ProgramFiles%\Git\cmd\git.exe" set "PATH=%ProgramFiles%\Git\cmd;%PATH%" & goto GIT_OK
echo        Git non trovato: lo installo (serve per scaricare progetti da GitHub)...
where winget >nul 2>&1 || goto GIT_MANUALE
winget install -e --id Git.Git --silent --accept-package-agreements --accept-source-agreements
if exist "%ProgramFiles%\Git\cmd\git.exe" set "PATH=%ProgramFiles%\Git\cmd;%PATH%" & goto GIT_OK
if exist "%LOCALAPPDATA%\Programs\Git\cmd\git.exe" set "PATH=%LOCALAPPDATA%\Programs\Git\cmd;%PATH%" & goto GIT_OK
:GIT_MANUALE
echo        [!] Git non installato in automatico: puoi scaricarlo da https://git-scm.com/download/win
echo            Il programma funziona lo stesso (gli aggiornamenti usano PowerShell).
:GIT_OK

:: ===================== AGGIORNAMENTO AUTOMATICO (OTA) =====================
:: Il codice PowerShell che fa il controllo e' in fondo a questo file, dopo la riga #==OTAPS==#
if "%OTA_REPO%"=="" goto OTA_FINE
echo [OTA] Controllo aggiornamenti su GitHub...
set "OTA_BAT=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$t=[IO.File]::ReadAllText($env:OTA_BAT); $i=$t.LastIndexOf('#==OTA'+'PS==#'); Invoke-Expression $t.Substring($i+11)"
set "OTA_ESITO=%errorlevel%"
if "%OTA_ESITO%"=="0" echo        Programma gia' aggiornato all'ultima versione.
if "%OTA_ESITO%"=="2" echo        GitHub non raggiungibile: uso la versione gia' presente.
if "%OTA_ESITO%"=="3" echo        Uso la versione gia' presente.
:OTA_FINE
if exist ".ota_tmp" rmdir /s /q ".ota_tmp"
attrib +h ".ota_stato.txt" >nul 2>&1
attrib +h "backup_versioni" >nul 2>&1
attrib +h "sbobina.py" >nul 2>&1
attrib +h "sbobina.pyc" >nul 2>&1
:: se hai accettato il nuovo avvio.bat: si chiude questo, si apre quello nuovo, che poi cancella questo e ne prende il posto
if exist "avvio_nuovo.bat" ( echo        Apro il nuovo avvio.bat... & set "OTA_VECCHIO=%~f0" & start "" cmd /c ""%~dp0avvio_nuovo.bat"" & exit )

:: (v37) L'unione dei video si fa DOPO il controllo degli aggiornamenti: se c'e' un avvio.bat nuovo si installa
::       e riparte prima di unire, cosi' l'unione usa sempre le regole nuove (prima l'avvio.bat vecchio univa
::       i video e solo dopo si aggiornava).
echo [4/5] Controllo cartella VIDEO e file video esistenti...

:: CONTROLLO PREVENTIVO: Se esiste gia' un file .mp4 o "Video_unito.mp4" nella cartella corrente, salta l'unione
if exist "Video_unito.mp4" (
    echo        Trovato "Video_unito.mp4" esistente. Salto l'unione dei video.
    set "OUT=Video_unito.mp4"
    goto FINE_VIDEO
)
:: Controlla se esiste un qualsiasi altro file .mp4 nella cartella principale
for %%f in (*.mp4) do (
    echo        Trovato il file video esistente "%%f". Salto l'unione dei video.
    set "OUT=%%f"
    goto FINE_VIDEO
)

:: Conta i video con ordinamento numerico corretto tramite PowerShell
for /f "delims=" %%a in ('powershell -NoProfile -Command "$exts = @('.mp4','.mkv','.mov','.avi','.webm','.m4v','.wmv','.flv','.ts','.mpg','.mpeg'); $files = Get-ChildItem -Path 'VIDEO' -File | Where-Object { ($exts -contains $_.Extension.ToLower()) -and ($_.BaseName -notlike '_v[0-9][0-9][0-9][0-9]') } | Sort-Object { [regex]::Replace($_.BaseName, '\d+', { param($m) $m.Value.PadLeft(30, '0') }) }, Name; Write-Output $files.Count"') do set "VIDEO_N=%%a"

if "%VIDEO_N%"=="" set "VIDEO_N=0"
if %VIDEO_N% equ 0 (
        echo        Nessun video da unire.
        goto FINE_VIDEO
)
if %VIDEO_N% equ %VIDEO_RICHIESTI% goto VIDEO_NUMERO_OK

:: (v36) Numero di video sbagliato: si ferma qui, senza unire e senza toccare nessun file
set /a VIDEO_MANCANO=VIDEO_RICHIESTI-VIDEO_N
set /a VIDEO_TROPPI=VIDEO_N-VIDEO_RICHIESTI
echo.
echo ========================================================
echo    [ATTENZIONE] Nella cartella VIDEO ci sono %VIDEO_N% video.
echo    L'unione parte SOLO con esattamente %VIDEO_RICHIESTI% video.
echo ========================================================
echo.
echo        Video trovati nella cartella VIDEO, nell'ordine in cui verrebbero uniti:
powershell -NoProfile -Command "$exts = @('.mp4','.mkv','.mov','.avi','.webm','.m4v','.wmv','.flv','.ts','.mpg','.mpeg'); $files = Get-ChildItem -Path 'VIDEO' -File | Where-Object { ($exts -contains $_.Extension.ToLower()) -and ($_.BaseName -notlike '_v[0-9][0-9][0-9][0-9]') } | Sort-Object { [regex]::Replace($_.BaseName, '\d+', { param($m) $m.Value.PadLeft(30, '0') }) }, Name; $n = 0; foreach($f in $files){ $n++; Write-Host ('         {0} - {1}' -f $n, $f.Name) }; $altri = @(Get-ChildItem -Path 'VIDEO' -File | Where-Object { -not ($exts -contains $_.Extension.ToLower()) -and ($_.Name -ne '_lista.txt') -and ($_.Name -ne '_originali.txt') }); if ($altri.Count -gt 0) { Write-Host ''; Write-Host '       File ignorati, non sono video riconosciuti:'; foreach($a in $altri){ Write-Host ('         ' + $a.Name) } }"
echo.
if %VIDEO_N% lss %VIDEO_RICHIESTI% echo        Ne devi aggiungere %VIDEO_MANCANO%, poi riapri AVVIO.
if %VIDEO_N% gtr %VIDEO_RICHIESTI% echo        Ne devi togliere %VIDEO_TROPPI%, poi riapri AVVIO.
echo        Se hai un solo video .mp4 gia' pronto, mettilo accanto ad avvio.bat e non nella cartella VIDEO.
echo        Non ho unito niente e non ho toccato nessun file.
echo.
pause
exit

:VIDEO_NUMERO_OK
        echo        Trovati %VIDEO_N% video da unire.
        echo        Se l'unione riesce, i video originali vanno nel Cestino di Windows.

:: --- Controllo FFmpeg (lo installa da solo se manca) ---
where ffmpeg >nul 2>&1
if %errorlevel% equ 0 goto FFMPEG_OK
set "PATH=%PATH%;%LOCALAPPDATA%\Microsoft\WinGet\Links"
where ffmpeg >nul 2>&1
if %errorlevel% equ 0 goto FFMPEG_OK
echo.
        echo        FFmpeg non trovato. Installazione automatica in corso...
winget install -e --id Gyan.FFmpeg --accept-package-agreements --accept-source-agreements
set "PATH=%PATH%;%LOCALAPPDATA%\Microsoft\WinGet\Links"
where ffmpeg >nul 2>&1
if %errorlevel% equ 0 goto FFMPEG_OK
echo.
    echo        [ERRORE] Impossibile installare FFmpeg automaticamente.
    echo        Installalo a mano da https://ffmpeg.org e riavvia AVVIO.
    echo        I video in VIDEO non sono stati toccati.
echo.
pause
goto FINE_VIDEO
:FFMPEG_OK

:: --- Nome del file finale (non sovrascrive mai un video gia' esistente) ---
set "OUT=Video_unito.mp4"
set "K=1"
:NOME_LIBERO
if not exist "%OUT%" goto NOME_OK
set /a K+=1
set "OUT=Video_unito_%K%.mp4"
goto NOME_LIBERO
:NOME_OK

:: --- Preparazione: ordinamento naturale e copia temporanea sicura (senza perdere i nomi originali) ---
:: (v29) ordine naturale: ogni numero nel nome conta come numero intero (1, 2, ... 10, 24), anche se nel nome
::       ci sono altre cifre come la data. Prima si univano tutte le cifre in un numero troppo grande e l'ordine saltava.
echo.
        echo        Preparazione sequenza video in corso...
powershell -NoProfile -Command "$exts = @('.mp4','.mkv','.mov','.avi','.webm','.m4v','.wmv','.flv','.ts','.mpg','.mpeg'); $files = Get-ChildItem -Path 'VIDEO' -File | Where-Object { ($exts -contains $_.Extension.ToLower()) -and ($_.BaseName -notlike '_v[0-9][0-9][0-9][0-9]') } | Sort-Object { [regex]::Replace($_.BaseName, '\d+', { param($m) $m.Value.PadLeft(30, '0') }) }, Name; $n = 0; $list = ''; foreach($f in $files){ $n++; $nuovo = '_v{0:D4}{1}' -f $n, $f.Extension; $list += \"file '$nuovo'`r`n\"; Copy-Item -LiteralPath $f.FullName -Destination (Join-Path 'VIDEO' $nuovo); Write-Host ('       {0} - \"{1}\"' -f $n, $f.Name) } Set-Content -Path 'VIDEO\_lista.txt' -Value $list -NoNewline -Encoding ascii; Set-Content -Path 'VIDEO\_originali.txt' -Value @($files.FullName) -Encoding UTF8"

:: (v29.1) Codifica accelerata: CPU Intel -> Quick Sync (QSV); altrimenti GPU NVIDIA -> NVENC; altrimenti CPU (libx264).
::        Ogni scelta viene prima provata su 1 secondo di video finto: se il driver non la supporta si passa alla successiva.
::        Se l'unione vera con l'acceleratore fallisce, si rifa' da sola con la CPU.
set "VENC=-c:v libx264 -preset veryfast -crf 20"
set "VENC_NOME=CPU (libx264)"
echo %PROCESSOR_IDENTIFIER% | find /i "Intel" >nul 2>&1
if errorlevel 1 goto PROVA_NVENC
ffmpeg -nostdin -hide_banner -loglevel error -f lavfi -i color=c=black:s=640x360:r=25:d=1 -c:v h264_qsv -preset veryfast -global_quality 20 -pix_fmt nv12 -f null - >nul 2>&1
if errorlevel 1 goto PROVA_NVENC
set "VENC=-c:v h264_qsv -preset veryfast -global_quality 20 -pix_fmt nv12"
set "VENC_NOME=Intel Quick Sync (QSV)"
goto VENC_SCELTO
:PROVA_NVENC
ffmpeg -nostdin -hide_banner -loglevel error -f lavfi -i color=c=black:s=640x360:r=25:d=1 -c:v h264_nvenc -preset p4 -rc vbr -cq 20 -b:v 0 -pix_fmt yuv420p -f null - >nul 2>&1
if errorlevel 1 goto VENC_SCELTO
set "VENC=-c:v h264_nvenc -preset p4 -rc vbr -cq 20 -b:v 0 -pix_fmt yuv420p"
set "VENC_NOME=GPU NVIDIA (NVENC)"
:VENC_SCELTO

echo.
        echo        Unione in corso con FFmpeg (ricodifica totale, codifica: %VENC_NOME%)...
:: Modalita' iper-sicura: ricodifica completa per azzerare qualsiasi disallineamento audio/video tra file diversi
ffmpeg -nostdin -y -hide_banner -loglevel info -stats -f concat -safe 0 -i "VIDEO\_lista.txt" %VENC% -fps_mode cfr -c:a aac -b:a 192k -ar 44100 "%OUT%"

if %errorlevel% equ 0 if exist "%OUT%" goto UNITO_OK
if "%VENC_NOME%"=="CPU (libx264)" goto UNIONE_FALLITA
echo.
        echo        La codifica con %VENC_NOME% non e' riuscita: rifaccio l'unione con la CPU.
if exist "%OUT%" del "%OUT%" >nul 2>&1
ffmpeg -nostdin -y -hide_banner -loglevel info -stats -f concat -safe 0 -i "VIDEO\_lista.txt" -c:v libx264 -preset veryfast -crf 20 -fps_mode cfr -c:a aac -b:a 192k -ar 44100 "%OUT%"
if %errorlevel% equ 0 if exist "%OUT%" goto UNITO_OK
:UNIONE_FALLITA

:: Errore: pulizia e non cancella nulla dai file originali
echo.
    echo        [ERRORE] Unione non riuscita. I tuoi video originali in VIDEO sono salvi.
if exist "%OUT%" del "%OUT%" >nul 2>&1
del /q "VIDEO\_v*.mp4" >nul 2>&1
del /q "VIDEO\_v*.mkv" >nul 2>&1
del /q "VIDEO\_v*.webm" >nul 2>&1
if exist "VIDEO\_lista.txt" for /f "tokens=2 delims='" %%X in (VIDEO\_lista.txt) do del /q "VIDEO\%%X" >nul 2>&1
del "VIDEO\_lista.txt" >nul 2>&1
del "VIDEO\_originali.txt" >nul 2>&1
echo.
pause
goto FINE_VIDEO

:UNITO_OK
:: Unione riuscita: rimuove le copie temporanee _v* (i loro nomi sono in _lista.txt)
del /q "VIDEO\_v*.mp4" >nul 2>&1
del /q "VIDEO\_v*.mkv" >nul 2>&1
del /q "VIDEO\_v*.webm" >nul 2>&1
for /f "tokens=2 delims='" %%X in (VIDEO\_lista.txt) do del /q "VIDEO\%%X" >nul 2>&1
del "VIDEO\_lista.txt" >nul 2>&1
echo.
        echo        Video unito creato con successo: %OUT%
        echo        Cartella VIDEO ripulita dai file temporanei.
:: (v38) i video originali appena uniti vanno nel Cestino di Windows (recuperabili), solo se il video unito
::       dura quanto gli originali messi insieme. Il codice PowerShell e' in fondo, tra le righe CESTINOPS.
set "CESTINO_BAT=%~f0"
set "CESTINO_OUT=%OUT%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$t=[IO.File]::ReadAllText($env:CESTINO_BAT); $i=$t.IndexOf('#==CESTI'+'NOPS==#'); $j=$t.IndexOf('#==CESTI'+'NOPS_FINE==#'); if ($i -ge 0 -and $j -gt $i) { Invoke-Expression $t.Substring($i, $j-$i) }"
timeout /t 3 >nul
:FINE_VIDEO

echo [5/5] Controllo librerie IA e supporto GPU CUDA (potrebbe richiedere qualche minuto al primo avvio)...
:: Verifica librerie base e versione av 14.x (separato dal controllo GPU: su PC senza NVIDIA non reinstalla a ogni avvio)
%PYCMD% -c "import av, faster_whisper, questionary, scenedetect, pymupdf, litellm, cv2, psutil, pdfplumber, pypdf, ctranslate2; assert av.__version__.startswith('14.')" >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo ========================================================
    echo    Librerie mancanti o non allineate.
    echo    Installazione / riparazione in corso...
    echo    Attendi, lo fara' solo questa volta.
    echo ========================================================
    %PYCMD% -m pip install --upgrade pip
    %PYCMD% -m pip install "av==14.0.1" "faster-whisper>=1.1.0" "huggingface-hub<2.0" "filelock<4.0" scenedetect opencv-python psutil questionary pymupdf litellm requests pdfplumber pypdf
    %PYCMD% -m pip install nvidia-cublas-cu12 nvidia-cudnn-cu12 nvidia-cuda-runtime-cu12 nvidia-cuda-nvrtc-cu12
    %PYCMD% -m pip install torch --index-url https://download.pytorch.org/whl/cu124
    %PYCMD% -m pip install --force-reinstall pydantic pydantic-core litellm
)
:: Controllo GPU CUDA separato (B88): senza GPU NVIDIA avvisa soltanto senza reinstallare le librerie
%PYCMD% -c "import ctranslate2; assert ctranslate2.get_cuda_device_count() > 0" >nul 2>&1
if %errorlevel% neq 0 (
    echo    [INFO] Nessuna GPU NVIDIA CUDA rilevata: Whisper usera' la CPU.
)
:: (v9) librerie opzionali: ricerca DuckDuckGo e OCR veloce delle pagine stampate
%PYCMD% -c "import ddgs, pytesseract" >nul 2>&1 || %PYCMD% -m pip install -q ddgs pytesseract
:: (v9) Tesseract OCR: se manca chiede se installarlo (se rispondi N non lo richiede piu')
set "TESS_OK="
where tesseract >nul 2>&1 && set "TESS_OK=1"
if exist "%ProgramFiles%\Tesseract-OCR\tesseract.exe" set "TESS_OK=1"
if exist "%ProgramFiles(x86)%\Tesseract-OCR\tesseract.exe" set "TESS_OK=1"
if exist "%LOCALAPPDATA%\Programs\Tesseract-OCR\tesseract.exe" set "TESS_OK=1"
if not defined TESS_OK if not exist ".tesseract_no" call :CHIEDI_TESSERACT

:: Aggiunge al PATH le DLL CUDA/cuDNN installate via pip in site-packages\nvidia\*\bin
for /f "delims=" %%P in ('%PYCMD% -c "import os, site; paths = [site.getusersitepackages()] + site.getsitepackages(); bins = [os.path.join(p, 'nvidia', sub, 'bin') for p in paths for sub in ('cublas', 'cudnn', 'cuda_runtime', 'cuda_nvrtc') if os.path.isdir(os.path.join(p, 'nvidia', sub, 'bin'))]; print(';'.join(dict.fromkeys(bins)))"') do set "NVIDIA_BINS=%%P"
if not "%NVIDIA_BINS%"=="" set "PATH=%NVIDIA_BINS%;%PATH%"

cls
echo ========================================================
echo    AVVIO SBOBINA IA 
echo    By KartGaeta
echo ========================================================
echo.
echo    [..] Caricamento motori IA in memoria (PyTorch, Whisper, Vision)...
echo         L'operazione richiede dai 5 ai 15 secondi a seconda del PC.
echo         Attendi l'avvio dell'interfaccia.
echo.

if exist "sbobina.pyc" (
    %PYCMD% sbobina.pyc
) else (
    %PYCMD% sbobina.py
)

pause >nul
popd
exit

:CHIEDI_TESSERACT
echo.
echo [?] Tesseract OCR non e' installato.
echo     Serve a leggere MOLTO piu' in fretta le pagine stampate dei PDF: senza, vanno tutte
echo     all'IA Vision, che e' molto piu' lenta. E' gratuito e pesa circa 50 MB.
choice /c SN /n /m "    Vuoi installarlo adesso? [S/N] "
if errorlevel 2 goto TESSERACT_NO
echo     Installazione di Tesseract OCR in corso (Windows potrebbe chiederti il permesso)...
winget install -e --id UB-Mannheim.TesseractOCR --accept-package-agreements --accept-source-agreements
if exist "%ProgramFiles%\Tesseract-OCR\tesseract.exe" goto TESSERACT_OK
if exist "%ProgramFiles(x86)%\Tesseract-OCR\tesseract.exe" goto TESSERACT_OK
echo     [ATTENZIONE] Installazione non riuscita: il programma funziona lo stesso, solo piu' lento sui PDF.
echo     Te lo richiedero' al prossimo avvio.
goto :eof
:TESSERACT_OK
echo     Tesseract installato: le pagine stampate ora vengono lette senza IA.
goto :eof
:TESSERACT_NO
echo     OK, non lo installo e non te lo chiedero' piu'.
echo     Se cambi idea cancella il file nascosto .tesseract_no in questa cartella.
echo no> ".tesseract_no"
attrib +h ".tesseract_no" >nul 2>&1
goto :eof

#==CESTINOPS==#
# (v38) Dopo un'unione riuscita i video originali vanno nel Cestino di Windows (si possono recuperare da li').
#       Lanciato da avvio.bat, che non esegue mai queste righe da solo. Prima controlla con ffprobe che il video unito
#       duri quanto gli originali messi insieme: se no, o se non riesce a leggerlo, non tocca niente.
#       Se un video e' troppo grande per il Cestino, Windows chiede se cancellarlo per sempre: se rispondi no, resta dov'e'.
$ErrorActionPreference = 'Continue'
$elenco = 'VIDEO\_originali.txt'
if (-not (Test-Path -LiteralPath $elenco)) { exit 0 }
$orig = @(Get-Content -LiteralPath $elenco -Encoding UTF8 | ForEach-Object { $_.Trim() } | Where-Object { $_ -and (Test-Path -LiteralPath $_) })
if ($orig.Count -eq 0) { Remove-Item -LiteralPath $elenco -Force -ErrorAction SilentlyContinue; exit 0 }
function Get-Durata([string]$f) {
    try {
        $righe = @(& ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 -i $f 2>$null)
        if ($LASTEXITCODE -ne 0) { return -1.0 }
        $d = @($righe | Where-Object { ([string]$_).Trim() })
        if ($d.Count -eq 0) { return -1.0 }
        return [double]::Parse(([string]$d[0]).Trim(), [Globalization.CultureInfo]::InvariantCulture)
    } catch { return -1.0 }
}
if (Get-Command ffprobe -ErrorAction SilentlyContinue) {
    $dUnito = Get-Durata $env:CESTINO_OUT
    $somma = 0.0
    $letti = $true
    foreach ($f in $orig) { $x = Get-Durata $f; if ($x -lt 0) { $letti = $false; break }; $somma += $x }
    $motivo = $null
    if ($dUnito -lt 0) { $motivo = 'non riesco a leggere la durata del video unito' }
    elseif (-not $letti) { $motivo = 'non riesco a leggere la durata di uno dei video originali' }
    elseif ($dUnito -lt ($somma * 0.98 - 5)) { $motivo = ('il video unito dura ' + [math]::Round($dUnito / 60) + ' min, ma gli originali insieme ' + [math]::Round($somma / 60) + ' min') }
    if ($motivo) {
        Write-Host ('       [ATTENZIONE] ' + $motivo + '.')
        Write-Host '       Per sicurezza i video originali restano nella cartella VIDEO: controlla il video unito.'
        Write-Host '       Prima della prossima unione toglili tu dalla cartella VIDEO, altrimenti AVVIO li conta di nuovo.'
        Remove-Item -LiteralPath $elenco -Force -ErrorAction SilentlyContinue
        exit 1
    }
}
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class CestinoSbobina {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    private struct SHFILEOPSTRUCT {
        public IntPtr hwnd;
        public uint wFunc;
        public string pFrom;
        public string pTo;
        public ushort fFlags;
        public bool fAnyOperationsAborted;
        public IntPtr hNameMappings;
        public string lpszProgressTitle;
    }
    [DllImport("shell32.dll", CharSet = CharSet.Unicode)]
    private static extern int SHFileOperation(ref SHFILEOPSTRUCT op);
    // FO_DELETE con FOF_ALLOWUNDO (Cestino) + FOF_NOCONFIRMATION + FOF_SILENT + FOF_WANTNUKEWARNING
    // (FOF_WANTNUKEWARNING: se il file non puo' andare nel Cestino Windows chiede prima di cancellarlo per sempre)
    public static int Cestina(string percorso) {
        SHFILEOPSTRUCT op = new SHFILEOPSTRUCT();
        op.wFunc = 3;
        op.pFrom = percorso + "\0";
        op.pTo = null;
        op.fFlags = (ushort)(0x0040 | 0x0010 | 0x0004 | 0x4000);
        return SHFileOperation(ref op);
    }
}
'@
$spostati = 0
$rimasti = @()
foreach ($f in $orig) {
    try { [void][CestinoSbobina]::Cestina([IO.Path]::GetFullPath($f)) } catch {}
    if (Test-Path -LiteralPath $f) { $rimasti += $f } else { $spostati++ }
}
if ($spostati -gt 0) { Write-Host ('       Video originali appena uniti spostati nel Cestino di Windows: ' + $spostati + " (se serve li recuperi da li').") }
if ($rimasti.Count -gt 0) {
    Write-Host '       [ATTENZIONE] Questi video originali sono rimasti nella cartella VIDEO:'
    foreach ($f in $rimasti) { Write-Host ('         ' + [IO.Path]::GetFileName($f)) }
    Write-Host '       Toglili tu prima della prossima unione, altrimenti AVVIO li conta di nuovo.'
}
Remove-Item -LiteralPath $elenco -Force -ErrorAction SilentlyContinue
exit 0
#==CESTINOPS_FINE==#

#==OTAPS==#
# Aggiornamento automatico da GitHub (lanciato da avvio.bat, che non esegue mai queste righe da solo)
# (v19) Versione e novita' di avvio.bat: le legge anche l'avvio.bat vecchio prima di aggiornarlo. Non cambiarne il formato;
#       a ogni versione nuova di avvio.bat si alza il numero e si aggiunge una riga di novita' (testo senza accenti).
# AVVIO_VERSIONE=39.0|FINE
# AVVIO_NOVITA|17|La finestra si apre ingrandita ma tiene in alto i pulsanti riduci a icona e chiudi (prima lo schermo intero li toglieva).|FINE
# AVVIO_NOVITA|19|Prima di aggiornare avvio.bat ti mostra cosa cambia, come gia' fa per il programma. Dopo un aggiornamento di avvio.bat le novita' te le mostra una volta sola, al primo avvio.|FINE
# AVVIO_NOVITA|29|I video della cartella VIDEO si uniscono nell'ordine giusto (1, 2, 3 ... 10, 24) anche quando nel nome c'e' una data o altre cifre.|FINE
# AVVIO_NOVITA|30|Unione dei video piu' veloce: su CPU Intel usa Quick Sync, altrimenti la GPU NVIDIA (NVENC), altrimenti la CPU; se l'acceleratore non va si rifa' da sola con la CPU.|FINE
# AVVIO_NOVITA|36|L'unione dei video parte solo con esattamente 6 video nella cartella VIDEO: con un numero diverso AVVIO si ferma, ti dice quanti e quali video ha trovato e non tocca nessun file.|FINE
# AVVIO_NOVITA|37|Prima controlla gli aggiornamenti e solo dopo unisce i video: se arriva un avvio.bat nuovo, l'unione usa gia' le regole nuove (prima univa con quelle vecchie e si aggiornava dopo).|FINE
# AVVIO_NOVITA|38|Dopo un'unione riuscita i video originali vanno nel Cestino di Windows (si possono recuperare), cosi' la cartella VIDEO e' pronta per la lezione dopo. Prima controlla che il video unito duri quanto gli originali: se no, non tocca niente.|FINE
# AVVIO_NOVITA|39|Controllo delle librerie separato da quello della GPU CUDA: sui PC senza scheda NVIDIA non reinstalla piu' le librerie a ogni avvio (Whisper usa la CPU).|FINE
# Uscite: 0 = tutto gia' aggiornato, 2 = GitHub non raggiungibile, 3 = aggiornamento annullato, 10 = aggiornato
$ErrorActionPreference = 'Stop'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}
$repo   = ($env:OTA_REPO.Trim() -replace '^https?://(www\.)?github\.com/', '' -replace '\.git$', '').Trim('/')
$branch = $env:OTA_BRANCH
$files  = @($env:OTA_FILES -split '\s+' | Where-Object { $_ })
$py     = $env:PYCMD
$stato  = '.ota_stato.txt'
$tmp    = '.ota_tmp'

function Get-InfoVersione([string]$p) {
    # (v14) versione e novita' scritte nel programma (righe SBOBINA_VERSIONE / SBOBINA_NOVITA, anche dentro il .pyc)
    $info = @{ versione = $null; novita = @() }
    if (-not (Test-Path -LiteralPath $p)) { return $info }
    $t = [Text.Encoding]::UTF8.GetString([IO.File]::ReadAllBytes((Resolve-Path -LiteralPath $p).Path))
    $t = $t -replace '"\s*\r?\n\s*"', ''          # nel .py le righe lunghe sono spezzate su piu' righe
    $v = [regex]::Matches($t, 'SBOBINA_VERSIONE=([0-9][0-9.]*)\|FINE') | ForEach-Object { [version]($_.Groups[1].Value + '.0') } | Sort-Object -Descending | Select-Object -First 1
    if ($v) { $info.versione = $v }          # le versioni fino alla 13 non hanno il numero scritto
    foreach ($m in [regex]::Matches($t, 'SBOBINA_NOVITA\|([0-9]+)\|(.*?)\|FINE')) {
        $info.novita += [pscustomobject]@{ v = [int]$m.Groups[1].Value; testo = $m.Groups[2].Value }
    }
    $info.novita = @($info.novita | Sort-Object v -Unique)
    return $info
}
function Testo-Versione($v) { if ($v) { return 'v' + $v.Major + '.' + $v.Minor } else { return 'v13 o precedente' } }
function Scrivi-A-Capo([string]$testo, [string]$rientro, [string]$rientroDopo) {
    # (v15) va a capo tra una parola e l'altra, mai a meta' parola, e tiene il rientro anche sulle righe seguenti
    $larg = 80
    try { $larg = [Console]::WindowWidth } catch {}
    if ($larg -lt 40) { $larg = 80 }
    $max = $larg - 1
    $riga = $rientro
    foreach ($p in ($testo -split '\s+' | Where-Object { $_ })) {
        if ($riga.Trim().Length -gt 0 -and ($riga.Length + 1 + $p.Length) -gt $max) { Write-Host $riga.TrimEnd(); $riga = $rientroDopo }
        if ($riga.Trim().Length -gt 0) { $riga += ' ' }
        $riga += $p
    }
    if ($riga.Trim().Length -gt 0) { Write-Host $riga.TrimEnd() }
}
function Get-InfoAvvio([string]$p) {
    # (v19) versione e novita' di avvio.bat (righe AVVIO_VERSIONE e AVVIO_NOVITA in cima al codice PowerShell)
    $info = @{ versione = $null; novita = @() }
    if (-not $p -or -not (Test-Path -LiteralPath $p)) { return $info }
    $t = [IO.File]::ReadAllText((Resolve-Path -LiteralPath $p).Path)
    $v = [regex]::Matches($t, 'AVVIO_VERSIONE=([0-9][0-9.]*)\|FINE') | ForEach-Object { [version]($_.Groups[1].Value + '.0') } | Sort-Object -Descending | Select-Object -First 1
    if ($v) { $info.versione = $v }          # gli avvio.bat fino alla v17 non hanno il numero scritto
    foreach ($m in [regex]::Matches($t, 'AVVIO_NOVITA\|([0-9]+)\|(.*?)\|FINE')) {
        $info.novita += [pscustomobject]@{ v = [int]$m.Groups[1].Value; testo = $m.Groups[2].Value }
    }
    $info.novita = @($info.novita | Sort-Object v -Unique)
    return $info
}
function Testo-Avvio($v) { if ($v) { return 'v' + $v.Major + '.' + $v.Minor } else { return 'versione precedente alla 19' } }
function Scrivi-Novita($lista) {
    # (v19) novita' a elenco puntato: una frase per punto, a capo tra le parole
    foreach ($n in $lista) {
        Write-Host ('         v' + $n.v + ':')
        foreach ($f in ([regex]::Split($n.testo, '(?<=[.;])\s+(?=[A-Z])') | Where-Object { $_.Trim() })) {
            Scrivi-A-Capo ('- ' + $f.Trim()) '           ' '             '
        }
    }
}
function Get-StatoOta {
    $h = @{}
    if (Test-Path -LiteralPath $stato) {
        foreach ($r in (Get-Content -LiteralPath $stato)) {
            $p = $r -split ' ', 2
            if ($p.Count -eq 2) { $h[$p[0].ToLower()] = $p[1].Trim() }
        }
    }
    return $h
}
function Get-InfoLocale {
    if (Test-Path -LiteralPath 'sbobina.pyc') { $i = Get-InfoVersione 'sbobina.pyc'; if ($i.versione) { return $i } }
    return (Get-InfoVersione 'sbobina.py')
}
$locale = Get-InfoLocale
Write-Host ('       Versione installata: ' + (Testo-Versione $locale.versione))

function Get-BlobSha([string]$p) {
    # stessa impronta che GitHub usa per i file (git blob SHA-1): se coincide il file e' identico
    $b = [IO.File]::ReadAllBytes((Resolve-Path -LiteralPath $p).Path)
    $h = [Text.Encoding]::ASCII.GetBytes('blob ' + $b.Length + [char]0)
    $s = [Security.Cryptography.SHA1]::Create()
    [void]$s.TransformBlock($h, 0, $h.Length, $null, 0)
    [void]$s.TransformFinalBlock($b, 0, $b.Length)
    return (($s.Hash | ForEach-Object { $_.ToString('x2') }) -join '')
}
function Show-Nascosto([string]$p) {
    if (Test-Path -LiteralPath $p) { (Get-Item -LiteralPath $p -Force).Attributes = 'Normal' }
}
function Get-DataPyc([string]$p) {
    # data di compilazione scritta nell'intestazione del .pyc (byte 8-11); $null se il file non la contiene
    $b = [IO.File]::ReadAllBytes((Resolve-Path -LiteralPath $p).Path)
    if ($b.Length -lt 16 -or [BitConverter]::ToUInt32($b, 4) -ne 0) { return $null }
    return [DateTimeOffset]::FromUnixTimeSeconds([BitConverter]::ToUInt32($b, 8)).LocalDateTime
}
function Barra-Tempo([double]$resto, [double]$totale) {
    # (v15) barra che si svuota col passare del tempo: [##########-----]
    $n = 15
    $pieni = [int][Math]::Round($n * [Math]::Max(0, [Math]::Min(1, $resto / [Math]::Max(0.1, $totale))))
    return '[' + ([string][char]0x2588 * $pieni) + ([string][char]0x2591 * ($n - $pieni)) + ']'
}
function Wait-Scelta([int]$secondi, [string]$modo) {
    # downgrade: Ctrl+D entro $secondi -> 'si', altrimenti 'tempo'
    # upgrade:   Ctrl+Invio -> 'si', Ctrl+Canc (o Ctrl+Backspace) -> 'no'; aspetta senza limite
    try {
        while ([Console]::KeyAvailable) { [void][Console]::ReadKey($true) }   # ignora tasti premuti prima della domanda
        $fine = (Get-Date).AddSeconds($secondi)
        $ultimo = -1
        while ($secondi -le 0 -or (Get-Date) -lt $fine) {
            if ($secondi -gt 0) {
                $resto = [int][Math]::Ceiling(($fine - (Get-Date)).TotalSeconds)
                $barra = Barra-Tempo (($fine - (Get-Date)).TotalSeconds) $secondi
                if (($barra + $resto) -ne $ultimo) { Write-Host -NoNewline ("`r       " + $barra + ' Tempo rimasto: ' + $resto + 's  '); $ultimo = $barra + $resto }
            }
            if ([Console]::KeyAvailable) {
                $k = [Console]::ReadKey($true)
                $ctrl = ($k.Modifiers -band [ConsoleModifiers]::Control) -ne 0
                if ($modo -eq 'sn') {
                    if ($k.KeyChar -eq 's' -or $k.KeyChar -eq 'S') { Write-Host 'S'; return 'si' }
                    if ($k.KeyChar -eq 'n' -or $k.KeyChar -eq 'N') { Write-Host 'N'; return 'no' }
                } elseif ($modo -eq 'downgrade') {
                    if (($ctrl -and $k.Key -eq [ConsoleKey]::D) -or $k.KeyChar -eq [char]4) { Write-Host ''; return 'si' }
                } else {
                    if (($ctrl -and $k.Key -eq [ConsoleKey]::Enter) -or $k.KeyChar -eq [char]10) { return 'si' }
                    if (($ctrl -and ($k.Key -eq [ConsoleKey]::Delete -or $k.Key -eq [ConsoleKey]::Backspace)) -or $k.KeyChar -eq [char]127) { return 'no' }
                }
            }
            Start-Sleep -Milliseconds 50
        }
        if ($secondi -gt 0) { Write-Host '' }
        return 'tempo'
    } catch { return 'no' }   # nessuna tastiera disponibile: non si cambia nulla
}
function Conferma-Scelta([string]$testo) {
    # (v15) tasto sbagliato? 5 secondi per tornare alla domanda con ESC o BACKSPACE (INVIO conferma subito)
    Write-Host ''
    Write-Host ('       Hai scelto: ' + $testo + '.')
    Write-Host '       Tasto sbagliato? Premi ESC o BACKSPACE per tornare alla domanda (INVIO = conferma subito).'
    try {
        while ([Console]::KeyAvailable) { [void][Console]::ReadKey($true) }
        $fine = (Get-Date).AddSeconds(5)
        $ultimo = -1
        while ((Get-Date) -lt $fine) {
            $resto = [int][Math]::Ceiling(($fine - (Get-Date)).TotalSeconds)
            $barra = Barra-Tempo (($fine - (Get-Date)).TotalSeconds) 5
            if (($barra + $resto) -ne $ultimo) { Write-Host -NoNewline ("`r       " + $barra + ' Confermo tra ' + $resto + 's  '); $ultimo = $barra + $resto }
            if ([Console]::KeyAvailable) {
                $k = [Console]::ReadKey($true)
                if ($k.Key -eq [ConsoleKey]::Escape -or $k.Key -eq [ConsoleKey]::Backspace) {
                    Write-Host ''
                    Write-Host '       OK, torno alla domanda.'
                    return $false
                }
                if ($k.Key -eq [ConsoleKey]::Enter) { break }
            }
            Start-Sleep -Milliseconds 50
        }
        Write-Host ("`r       Confermato." + (' ' * 40))
        return $true
    } catch { return $true }
}

# 0) (v19) avvio.bat appena aggiornato: le sue novita' si mostrano una volta sola (anche se GitHub non risponde).
#    Prima installazione (nessuno stato salvato): niente da mostrare, si segna solo la versione.
$mioAvvio = Get-InfoAvvio $env:OTA_BAT
if ($mioAvvio.versione) {
    try {
        $primaVolta = -not (Test-Path -LiteralPath $stato)
        $st = Get-StatoOta
        $visto = $null
        try { if ($st['avvio_visto']) { $visto = [version]($st['avvio_visto'] + '.0') } } catch {}
        if (-not $visto -or $visto -lt $mioAvvio.versione) {
            $vVisto = 0; if ($visto) { $vVisto = $visto.Major }
            $nov = @($mioAvvio.novita | Where-Object { $_.v -gt $vVisto })
            if ($nov.Count -gt 0 -and -not $primaVolta) {
                Write-Host ''
                Write-Host ('       avvio.bat aggiornato alla ' + (Testo-Avvio $mioAvvio.versione) + '. Cosa cambia:')
                Scrivi-Novita $nov
                Write-Host ''
            }
            $st['avvio_visto'] = '' + $mioAvvio.versione.Major + '.' + $mioAvvio.versione.Minor
            Show-Nascosto $stato
            ($st.GetEnumerator() | ForEach-Object { $_.Key + ' ' + $_.Value }) | Set-Content -LiteralPath $stato -Encoding ASCII -Force
        }
    } catch {}
}

# 1) elenco dei file pubblicati su GitHub, con la loro impronta
try {
    $lista = Invoke-RestMethod -UseBasicParsing -TimeoutSec 20 -Headers @{ 'User-Agent' = 'Sbobinatore-OTA' } `
             -Uri ('https://api.github.com/repos/' + $repo + '/contents?ref=' + $branch)
} catch { exit 2 }
$remoti = @{}
foreach ($x in $lista) { if ($x.type -eq 'file') { $remoti[$x.name.ToLower()] = $x } }

# 2) cosa era stato installato l'ultima volta
$installati = @{}
if (Test-Path -LiteralPath $stato) {
    foreach ($r in (Get-Content -LiteralPath $stato)) {
        $p = $r -split ' ', 2
        if ($p.Count -eq 2) { $installati[$p[0].ToLower()] = $p[1].Trim() }
    }
}

# 3) confronto file per file: si scarica solo cio' che e' cambiato o manca
$daAggiornare = @()
$nuovoStato = @{}
if ($installati['avvio_visto']) { $nuovoStato['avvio_visto'] = $installati['avvio_visto'] }          # (v19)
foreach ($f in $files) {
    $r = $remoti[$f.ToLower()]
    if (-not $r) { continue }      # file non presente su GitHub: si lascia stare quello locale
    $k = $f.ToLower()
    $nuovoStato[$k] = $r.sha
    if (Test-Path -LiteralPath $f) {
        if ($installati[$k] -eq $r.sha) { continue }
        if ((Get-BlobSha $f) -eq $r.sha) { continue }
        # downgrade gia' rifiutato per questa stessa versione di GitHub: non si richiede ad ogni avvio
        if ($installati['rifiutato:' + $k] -eq $r.sha) {
            if ($installati[$k]) { $nuovoStato[$k] = $installati[$k] } else { $nuovoStato.Remove($k) }
            $nuovoStato['rifiutato:' + $k] = $r.sha
            continue
        }
    }
    $daAggiornare += $r
}
if ($daAggiornare.Count -eq 0) {
    Show-Nascosto $stato
    ($nuovoStato.GetEnumerator() | ForEach-Object { $_.Key + ' ' + $_.Value }) | Set-Content -LiteralPath $stato -Encoding ASCII -Force
    exit 0
}

# 4) download in una cartella temporanea e controllo che i file funzionino
if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force }
New-Item -ItemType Directory $tmp | Out-Null
foreach ($r in $daAggiornare) {
    $dest = Join-Path $tmp $r.name
    # scarica dall'API (sempre la versione appena pubblicata); se non va, dal link diretto
    $ok = $false
    try {
        Invoke-WebRequest -UseBasicParsing -TimeoutSec 300 -Uri $r.url -OutFile $dest `
            -Headers @{ 'User-Agent' = 'Sbobinatore-OTA'; 'Accept' = 'application/vnd.github.raw' }
        $ok = ((Get-BlobSha $dest) -eq $r.sha)
    } catch {}
    if (-not $ok) {
        try {
            Invoke-WebRequest -UseBasicParsing -TimeoutSec 300 -Headers @{ 'User-Agent' = 'Sbobinatore-OTA' } -Uri $r.download_url -OutFile $dest
            $ok = ((Get-BlobSha $dest) -eq $r.sha)
        } catch {}
    }
    if (-not $ok) { Write-Host ('       [ERRORE] Download di ' + $r.name + ' non riuscito: riprovo al prossimo avvio.'); exit 3 }
    $ErrorActionPreference = 'Continue'   # i messaggi di Python non devono fermare il controllo
    if ($r.name -like '*.py') {
        & $py -m py_compile $dest 2>$null
        if ($LASTEXITCODE -ne 0) { Write-Host ('       [ERRORE] ' + $r.name + ' su GitHub contiene errori: aggiornamento annullato.'); exit 3 }
    }
    if ($r.name -like '*.pyc') {
        & $py -c 'import importlib.util as u,sys; sys.exit(open(sys.argv[1],''rb'').read(4) != u.MAGIC_NUMBER)' $dest 2>$null
        if ($LASTEXITCODE -ne 0) {
            Write-Host ('       [ERRORE] ' + $r.name + ' su GitHub e'' compilato per una versione di Python diversa da quella di questo PC.')
            Write-Host '       Aggiornamento annullato: resta la versione gia'' presente.'
            exit 3
        }
    }
    $ErrorActionPreference = 'Stop'
    if ($r.name -like '*.bat') {
        $t = [IO.File]::ReadAllText((Resolve-Path -LiteralPath $dest).Path)
        if ($t -notmatch "`r`n") { [IO.File]::WriteAllText((Resolve-Path -LiteralPath $dest).Path, ($t -replace "`n", "`r`n")) }
    }
}

# 4a) (v15) PRIMA di tutto il nuovo avvio.bat: se si', si installa solo lui e si riparte con quello nuovo,
#     che poi mostra le novita' del programma a elenco puntato e chiede se aggiornarlo
foreach ($r in @($daAggiornare)) {
    if ($r.name -ine 'avvio.bat' -or -not (Test-Path -LiteralPath $r.name)) { continue }
    $k = $r.name.ToLower()
    # (v19) cosa cambia nel nuovo avvio.bat, a elenco puntato, come per il programma
    $nuovoAvvio = Get-InfoAvvio (Join-Path $tmp $r.name)
    $vMio = 0; if ($mioAvvio.versione) { $vMio = $mioAvvio.versione.Major }
    $novA = @($nuovoAvvio.novita | Where-Object { $_.v -gt $vMio })
    $piuVecchio = [bool]($mioAvvio.versione -and (-not $nuovoAvvio.versione -or $nuovoAvvio.versione -lt $mioAvvio.versione))
    Write-Host ''
    Write-Host ('       avvio.bat:  il tuo ' + (Testo-Avvio $mioAvvio.versione) + '   ->   su GitHub ' + (Testo-Avvio $nuovoAvvio.versione))
    if ($novA.Count -gt 0) {
        Write-Host '       Novita'' e correzioni rispetto al tuo avvio.bat:'
        Scrivi-Novita $novA
    } elseif ($piuVecchio) {
        Write-Host '       [!] L''avvio.bat su GitHub e'' PIU'' VECCHIO del tuo: se lo prendi perdi le novita'' qui sotto.'
        Scrivi-Novita @($mioAvvio.novita | Where-Object { -not $nuovoAvvio.versione -or $_.v -gt $nuovoAvvio.versione.Major })
    } else {
        Write-Host '       (nessuna descrizione delle novita'' per questa versione)'
    }
    do {
        Write-Host ''
        if ($piuVecchio) {
            Write-Host '       [!] Su GitHub c''e'' un avvio.bat PIU'' VECCHIO del tuo (la finestra che controlla e installa gli aggiornamenti).'
        } else {
            Write-Host '       [!] Su GitHub c''e'' una nuova versione di avvio.bat (la finestra che controlla e installa gli aggiornamenti).'
        }
        Write-Host '       Vuoi aggiornarlo adesso? Premi S per si'', N per no.'
        $scelta = Wait-Scelta 0 'sn'
        if ($scelta -eq 'si') { $testo = 'AGGIORNA avvio.bat' } else { $testo = 'TIENI l''avvio.bat attuale' }
    } while (-not (Conferma-Scelta $testo))
    if ($scelta -eq 'si') {
        $ts  = Get-Date -Format 'yyyyMMdd_HHmmss'
        $bak = Join-Path 'backup_versioni' ('prima_OTA_' + $ts)
        New-Item -ItemType Directory $bak -Force | Out-Null
        Copy-Item -LiteralPath $r.name -Destination $bak -Force
        Copy-Item -LiteralPath (Join-Path $tmp $r.name) -Destination 'avvio_nuovo.bat' -Force
        # nello stato cambia solo avvio.bat: il programma resta da aggiornare e lo propone il nuovo avvio.bat
        $solo = @{}
        foreach ($e in $installati.GetEnumerator()) { $solo[$e.Key] = $e.Value }
        $solo[$k] = $r.sha
        $solo.Remove('rifiutato:' + $k)
        if ($nuovoAvvio.versione) { $solo['avvio_visto'] = '' + $nuovoAvvio.versione.Major + '.' + $nuovoAvvio.versione.Minor }          # (v19) gia' viste qui sopra
        Show-Nascosto $stato
        ($solo.GetEnumerator() | ForEach-Object { $_.Key + ' ' + $_.Value }) | Set-Content -LiteralPath $stato -Encoding ASCII -Force
        Write-Host '       OK: riparto con il nuovo avvio.bat, poi ti mostro le novita'' del programma.'
        exit 10
    }
    Write-Host '       OK, resta l''avvio.bat attuale (per questa versione non te lo richiedo).'
    $daAggiornare = @($daAggiornare | Where-Object { $_.name -ne $r.name })
    if ($installati[$k]) { $nuovoStato[$k] = $installati[$k] } else { $nuovoStato.Remove($k) }
    $nuovoStato['rifiutato:' + $k] = $r.sha
}

# 4b) (v14) versione nuova del programma e cosa cambia rispetto a quella installata, a elenco puntato
foreach ($r in @($daAggiornare)) {
    if ($r.name -notlike 'sbobina.py*') { continue }
    $nuova = Get-InfoVersione (Join-Path $tmp $r.name)
    Write-Host ''
    Write-Host ('       ' + $r.name + ':  installata ' + (Testo-Versione $locale.versione) + '   ->   su GitHub ' + (Testo-Versione $nuova.versione))
    $vLoc = 0; if ($locale.versione) { $vLoc = $locale.versione.Major }
    $nov = @($nuova.novita | Where-Object { $_.v -gt $vLoc })
    if (-not $locale.versione) { $nov = @($nuova.novita | Where-Object { $_.v -ge 14 }) }
    if ($nov.Count -gt 0) {
        Write-Host '       Novita'' e correzioni rispetto alla tua versione:'
        foreach ($n in $nov) {
            Write-Host ('         v' + $n.v + ':')
            # una frase per punto, ognuna a capo tra le parole
            foreach ($f in ([regex]::Split($n.testo, '(?<=[.;])\s+(?=[A-Z])') | Where-Object { $_.Trim() })) {
                Scrivi-A-Capo ('- ' + $f.Trim()) '           ' '             '
            }
        }
    } elseif ($locale.versione -and $nuova.versione -and $nuova.versione -lt $locale.versione) {
        Write-Host '       [!] La versione su GitHub e'' PIU'' VECCHIA della tua.'
    } else {
        Write-Host '       (nessuna descrizione delle novita'' per questa versione)'
    }
}

# 4c) sbobina.pyc gia' presente ma diverso da GitHub: si chiede se aggiornare o tornare indietro
foreach ($r in @($daAggiornare)) {
    if ($r.name -notlike '*.pyc' -or -not (Test-Path -LiteralPath $r.name)) { continue }   # se manca si scarica e basta
    $k = $r.name.ToLower()
    $dLoc = Get-DataPyc $r.name
    $dGit = Get-DataPyc (Join-Path $tmp $r.name)
    $fmt = 'dd/MM/yyyy HH:mm'
    do {
        Write-Host ''
        if ($dLoc -and $dGit -and $dLoc -gt $dGit) {
            Write-Host ('       [!] Il tuo ' + $r.name + ' (' + $dLoc.ToString($fmt) + ') e'' PIU'' NUOVO di quello su GitHub (' + $dGit.ToString($fmt) + ').')
            Write-Host '       Per fare il DOWNGRADE alla versione di GitHub premi CTRL + D entro 10 secondi.'
            Write-Host '       Se non premi nulla resta la tua versione.'
            $scelta = Wait-Scelta 10 'downgrade'
            if ($scelta -ne 'si') { break }          # nessun tasto premuto: niente da confermare
            $testo = 'DOWNGRADE alla versione di GitHub'
        } else {
            if ($dLoc -and $dGit) { $info = ' (tuo: ' + $dLoc.ToString($fmt) + ', GitHub: ' + $dGit.ToString($fmt) + ')' } else { $info = '' }
            Write-Host ('       [!] Su GitHub c''e'' un ' + $r.name + ' piu'' recente' + $info + '.')
            Write-Host '       CTRL + INVIO = aggiorna        CTRL + CANC = tieni la versione attuale'
            $scelta = Wait-Scelta 0 'upgrade'
            if ($scelta -eq 'si') { $testo = 'AGGIORNA il programma' } else { $testo = 'TIENI la versione attuale' }
        }
    } while (-not (Conferma-Scelta $testo))
    if ($dLoc -and $dGit -and $dLoc -gt $dGit -and $scelta -ne 'si') { $nuovoStato['rifiutato:' + $k] = $r.sha }
    if ($scelta -eq 'si') {
        Write-Host '       OK, installo la versione di GitHub.'
    } else {
        Write-Host '       OK, resta la versione attuale.'
        $daAggiornare = @($daAggiornare | Where-Object { $_.name -ne $r.name })
        if ($installati[$k]) { $nuovoStato[$k] = $installati[$k] } else { $nuovoStato.Remove($k) }
    }
}
if ($daAggiornare.Count -eq 0) {
    Show-Nascosto $stato
    ($nuovoStato.GetEnumerator() | ForEach-Object { $_.Key + ' ' + $_.Value }) | Set-Content -LiteralPath $stato -Encoding ASCII -Force
    exit 0
}

# 5) copia di sicurezza della versione attuale, poi installazione
$ts  = Get-Date -Format 'yyyyMMdd_HHmmss'
$bak = Join-Path 'backup_versioni' ('prima_OTA_' + $ts)
New-Item -ItemType Directory $bak -Force | Out-Null
foreach ($f in ($files + 'sbobina.pyc' + 'sbobina.py' | Select-Object -Unique)) {
    if (Test-Path -LiteralPath $f) { Show-Nascosto $f; Copy-Item -LiteralPath $f -Destination $bak -Force }
}
foreach ($r in $daAggiornare) {
    $src = Join-Path $tmp $r.name
    if ($r.name -ieq 'avvio.bat') { Copy-Item -LiteralPath $src -Destination 'avvio_nuovo.bat' -Force; continue }
    Show-Nascosto $r.name
    Copy-Item -LiteralPath $src -Destination $r.name -Force
}
# il programma parte da sbobina.pyc se esiste: se e' arrivato solo un nuovo sbobina.py, il vecchio .pyc va tolto (la copia e' nel backup)
if (($daAggiornare | Where-Object { $_.name -ieq 'sbobina.py' }) -and -not $remoti['sbobina.pyc'] -and (Test-Path -LiteralPath 'sbobina.pyc')) {
    Show-Nascosto 'sbobina.pyc'; Remove-Item -LiteralPath 'sbobina.pyc' -Force
}
Show-Nascosto $stato
($nuovoStato.GetEnumerator() | ForEach-Object { $_.Key + ' ' + $_.Value }) | Set-Content -LiteralPath $stato -Encoding ASCII -Force
Write-Host ('       Aggiornato! La versione precedente e'' in ' + $bak)
exit 10
