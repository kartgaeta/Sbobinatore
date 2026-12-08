@echo off
:: Disabilita gli avvisi sui symlink di Hugging Face su Windows
set HF_HUB_DISABLE_SYMLINKS_WARNING=1

:: TRUCCO: Riavvia se stesso a TUTTO SCHERMO se non lo e' gia'
if not "%1" == "max" (
    start /MAX cmd /c "%~f0" max
    exit /b
)

cd /d "%~dp0"
:: ===================== AGGIORNAMENTO AUTOMATICO (OTA) =====================
:: Metti qui il TUO repository GitHub (deve essere PUBBLICO) nel formato utente/nome-repository
:: e il ramo. Nel repository servono: versione.txt + i file elencati in OTA_FILES.
:: Quando pubblichi una modifica, cambia il numero in versione.txt: chi avvia avvio.bat la riceve da solo.
:: Per disattivare l'aggiornamento automatico lascia vuoto OTA_REPO.
set "OTA_REPO=https://github.com/kartgaeta/Sbobinatore.git"
set "OTA_BRANCH=main"
set "OTA_FILES=sbobina.py avvio.bat"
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

:: FERMA SE E' IL PRIMO AVVIO
if "%REF_NUOVA%"=="1" (
    echo.
    echo ========================================================
    echo    Reference creato e programma pronto!
    echo    Inserisci i tuoi pdf di riferimento nella cartella. 
    echo    Se hai piu' video da unire, mettili nella cartella VIDEO.
    echo    Premi INVIO per chiudere. Alla prossima apertura 
    echo    di AVVIO si avviera' direttamente il programma.
    echo ========================================================
    echo.
    pause
    exit
)

echo [3/5] Controllo cartella VIDEO e file video esistenti...

:: CONTROLLO PREVENTIVO: Se esiste già un file .mp4 o "Video_unito.mp4" nella cartella corrente, salta l'unione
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
for /f "delims=" %%a in ('powershell -NoProfile -Command "$exts = @('.mp4','.mkv','.mov','.avi','.webm','.m4v','.wmv','.flv','.ts','.mpg','.mpeg'); $files = Get-ChildItem -Path 'VIDEO' -File | Where-Object { $exts -contains $_.Extension.ToLower() } | Sort-Object { [int]($_.BaseName -replace '\D','') }; Write-Output $files.Count"') do set "VIDEO_N=%%a"

if "%VIDEO_N%"=="" set "VIDEO_N=0"
if %VIDEO_N% equ 0 (
        echo        Nessun video da unire.
        goto FINE_VIDEO
)

        echo        Trovati %VIDEO_N% video da unire.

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
echo.
        echo        Preparazione sequenza video in corso...
powershell -NoProfile -Command "$exts = @('.mp4','.mkv','.mov','.avi','.webm','.m4v','.wmv','.flv','.ts','.mpg','.mpeg'); $files = Get-ChildItem -Path 'VIDEO' -File | Where-Object { $exts -contains $_.Extension.ToLower() } | Sort-Object { [int]($_.BaseName -replace '\D','') }; $n = 0; $list = ''; foreach($f in $files){ $n++; $nuovo = '_v{0:D4}{1}' -f $n, $f.Extension; $list += \"file '$nuovo'`r`n\"; Copy-Item -LiteralPath $f.FullName -Destination (Join-Path 'VIDEO' $nuovo); Write-Host ('       {0} - \"{1}\"' -f $n, $f.Name) } Set-Content -Path 'VIDEO\_lista.txt' -Value $list -NoNewline -Encoding ascii"

echo.
        echo        Unione in corso con FFmpeg (modalità iper-sicura, ricodifica totale)...
:: Modalità iper-sicura: ricodifica completa per azzerare qualsiasi disallineamento audio/video tra file diversi
ffmpeg -nostdin -y -hide_banner -loglevel info -stats -f concat -safe 0 -i "VIDEO\_lista.txt" -c:v libx264 -preset veryfast -crf 20 -fps_mode cfr -c:a aac -b:a 192k -ar 44100 "%OUT%"

if %errorlevel% equ 0 if exist "%OUT%" goto UNITO_OK

:: Errore: pulizia e non cancella nulla dai file originali
echo.
    echo        [ERRORE] Unione non riuscita. I tuoi video originali in VIDEO sono salvi.
if exist "%OUT%" del "%OUT%" >nul 2>&1
del /q "VIDEO\_v*.mp4" >nul 2>&1
del /q "VIDEO\_v*.mkv" >nul 2>&1
del /q "VIDEO\_v*.webm" >nul 2>&1
del "VIDEO\_lista.txt" >nul 2>&1
echo.
pause
goto FINE_VIDEO

:UNITO_OK
:: Unione riuscita: rimuove i file temporanei _v* e i video originali appena uniti
del /q "VIDEO\_v*.mp4" >nul 2>&1
del /q "VIDEO\_v*.mkv" >nul 2>&1
del /q "VIDEO\_v*.webm" >nul 2>&1
for /f "tokens=2 delims='" %%X in (VIDEO\_lista.txt) do del /q "VIDEO\%%X" >nul 2>&1
del "VIDEO\_lista.txt" >nul 2>&1
echo.
        echo        Video unito creato con successo: %OUT%
        echo        Cartella VIDEO ripulita dai file temporanei.
timeout /t 3 >nul
:FINE_VIDEO

echo [4/5] Controllo installazione Python...
set PYCMD=python
python --version >nul 2>&1
if %errorlevel% neq 0 (
    set PYCMD=py
    py --version >nul 2>&1
    if %errorlevel% neq 0 (
        echo.
        echo [ATTENZIONE] Python non e' installato! Download in automatico...
        winget install -e --id Python.Python.3.11 --accept-package-agreements --accept-source-agreements >nul
        start /MAX cmd /c "%~f0" max
        exit
    )
)

:: ===================== AGGIORNAMENTO AUTOMATICO (OTA) =====================
if "%OTA_REPO%"=="" goto OTA_FINE
echo [OTA] Controllo aggiornamenti su GitHub (%OTA_REPO%)...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $base='https://raw.githubusercontent.com/%OTA_REPO%/%OTA_BRANCH%'; $tmp='.ota_tmp'; if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }; New-Item -ItemType Directory $tmp | Out-Null; try { Invoke-WebRequest -UseBasicParsing -TimeoutSec 20 -Uri ($base + '/versione.txt') -OutFile ($tmp + '\versione.txt') } catch { exit 2 }; $r=(Get-Content ($tmp + '\versione.txt') -Raw).Trim(); $l=''; if (Test-Path 'versione.txt') { $l=(Get-Content 'versione.txt' -Raw).Trim() }; $manca=$false; foreach ($f in '%OTA_FILES%'.Split(' ')) { if ($f -and -not (Test-Path $f)) { $manca=$true } }; if ($r -eq $l -and -not $manca) { exit 0 }; if ($l) { $vecchia=$l } else { $vecchia='nessuna' }; Write-Host ('       Nuova versione disponibile: ' + $r + ' (installata: ' + $vecchia + ')'); foreach ($f in '%OTA_FILES%'.Split(' ')) { if ($f) { try { Invoke-WebRequest -UseBasicParsing -TimeoutSec 120 -Uri ($base + '/' + $f) -OutFile ($tmp + '\' + $f); if ($f -like '*.bat') { $p=(Resolve-Path ($tmp + '\' + $f)).Path; $t=[IO.File]::ReadAllText($p); $t=$t -replace '(?<!\r)\n', ([string][char]13 + [char]10); [IO.File]::WriteAllText($p, $t) } } catch { Write-Host ('       [ERRORE] Download di ' + $f + ' non riuscito.'); exit 3 } } }; exit 10"
set "OTA_ESITO=%errorlevel%"
if "%OTA_ESITO%"=="0" echo        Programma gia' aggiornato.
if "%OTA_ESITO%"=="2" echo        GitHub non raggiungibile o repository non trovato: uso la versione gia' presente.
if "%OTA_ESITO%"=="3" echo        Aggiornamento non completato: uso la versione gia' presente.
if not "%OTA_ESITO%"=="10" goto OTA_FINE
if exist ".ota_tmp\sbobina.py" (
    %PYCMD% -m py_compile ".ota_tmp\sbobina.py" >nul 2>&1
    if errorlevel 1 (
        echo        [ERRORE] La nuova versione di sbobina.py contiene errori: aggiornamento annullato.
        goto OTA_FINE
    )
)
for /f %%T in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "OTA_TS=%%T"
if not exist "backup_versioni" mkdir "backup_versioni"
mkdir "backup_versioni\prima_OTA_%OTA_TS%" >nul 2>&1
for %%F in (%OTA_FILES% versione.txt sbobina.pyc) do if exist "%%F" (
    attrib -h "%%F" >nul 2>&1
    copy /y "%%F" "backup_versioni\prima_OTA_%OTA_TS%\" >nul
)
for %%F in (%OTA_FILES%) do if /i not "%%F"=="avvio.bat" if exist ".ota_tmp\%%F" copy /y ".ota_tmp\%%F" "%%F" >nul
copy /y ".ota_tmp\versione.txt" "versione.txt" >nul
:: il vecchio sbobina.pyc avrebbe la precedenza sul nuovo sbobina.py: si toglie (la copia e' nel backup)
echo %OTA_FILES% | find /i "sbobina.pyc" >nul || if exist ".ota_tmp\sbobina.py" if exist "sbobina.pyc" del /f /q "sbobina.pyc" >nul 2>&1
echo        Aggiornato! La versione precedente e' in backup_versioni\prima_OTA_%OTA_TS%
if exist ".ota_tmp\avvio.bat" copy /y ".ota_tmp\avvio.bat" "avvio_nuovo.tmp" >nul
:OTA_FINE
if exist ".ota_tmp" rmdir /s /q ".ota_tmp"
attrib +h "versione.txt" >nul 2>&1
attrib +h "backup_versioni" >nul 2>&1
attrib +h "sbobina.py" >nul 2>&1
:: se e' arrivato un nuovo avvio.bat lo sostituisce e riparte (tutto su una riga: cmd la legge per intero prima di eseguirla)
if exist "avvio_nuovo.tmp" ( echo        Riavvio con il nuovo avvio... & attrib -h "%~f0" >nul 2>&1 & move /y "avvio_nuovo.tmp" "%~f0" >nul & start "" /MAX cmd /c "%~f0" max & exit )

echo [5/5] Controllo librerie IA e supporto GPU CUDA (potrebbe richiedere qualche minuto al primo avvio)...
:: Verifica librerie base, versione av 14.x e presenza effettiva di CUDA per faster-whisper
%PYCMD% -c "import av, faster_whisper, questionary, scenedetect, pymupdf, litellm, cv2, psutil, pdfplumber, pypdf, ctranslate2; assert av.__version__.startswith('14.'); assert ctranslate2.get_cuda_device_count() > 0" >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo ========================================================
    echo    Librerie mancanti, non allineate o supporto GPU assente.
    echo    Installazione / riparazione in corso...
    echo    Attendi, lo fara' solo questa volta.
    echo ========================================================
    %PYCMD% -m pip install --upgrade pip
    %PYCMD% -m pip install "av==14.0.1" "faster-whisper>=1.1.0" "huggingface-hub<2.0" "filelock<4.0" scenedetect opencv-python psutil questionary pymupdf litellm requests pdfplumber pypdf
    %PYCMD% -m pip install nvidia-cublas-cu12 nvidia-cudnn-cu12 nvidia-cuda-runtime-cu12 nvidia-cuda-nvrtc-cu12
    %PYCMD% -m pip install torch --index-url https://download.pytorch.org/whl/cu124
    %PYCMD% -m pip install --force-reinstall pydantic pydantic-core litellm
)
:: (v9) librerie opzionali: ricerca DuckDuckGo e OCR veloce delle pagine stampate
%PYCMD% -c "import ddgs, pytesseract" >nul 2>&1 || %PYCMD% -m pip install -q ddgs pytesseract

:: Aggiunge al PATH le DLL CUDA/cuDNN installate via pip in site-packages\nvidia\*\bin
for /f "delims=" %%P in ('%PYCMD% -c "import os, site; paths = [site.getusersitepackages()] + site.getsitepackages(); bins = [os.path.join(p, 'nvidia', sub, 'bin') for p in paths for sub in ('cublas', 'cudnn', 'cuda_runtime', 'cuda_nvrtc') if os.path.isdir(os.path.join(p, 'nvidia', sub, 'bin'))]; print(';'.join(dict.fromkeys(bins)))"') do set "NVIDIA_BINS=%%P"
if not "%NVIDIA_BINS%"=="" set "PATH=%NVIDIA_BINS%;%PATH%"

cls
echo ========================================================
echo    AVVIO SBOBINA IA 
echo    By KartGaeta
echo ========================================================
echo.
echo    [⏳] Caricamento motori IA in memoria (PyTorch, Whisper, Vision)...
echo         L'operazione richiede dai 5 ai 15 secondi a seconda del PC.
echo         Attendi l'avvio dell'interfaccia.
echo.

if exist "sbobina.pyc" (
    %PYCMD% sbobina.pyc
) else (
    %PYCMD% sbobina.py
)

pause >nul
goto :eof