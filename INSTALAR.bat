@echo off
chcp 65001 >nul 2>&1
setlocal enabledelayedexpansion
cd /d "%~dp0"

title PLANILLA - Instalacion y arranque

echo ============================================================
echo    PLANILLA  -  Instalacion y arranque automatico
echo ============================================================
echo.
echo Carpeta: %CD%
echo.

rem ------------------------------------------------------------
rem 0. Fix de OpenSSL: en algunas placas la aceleracion por
rem    hardware de AES-GCM falla y npm revienta con
rem    ERR_SSL_CIPHER_OPERATION_FAILED. Forzamos software.
rem ------------------------------------------------------------
set "OPENSSL_ia32cap=~0x200000200000000"

rem Conexiones lentas: evitar que el socket se cierre a mitad
call npm config set fetch-retries 10 >nul 2>&1
call npm config set fetch-retry-maxtimeout 120000 >nul 2>&1
call npm config set fetch-timeout 600000 >nul 2>&1

rem ------------------------------------------------------------
rem 1. Verificar que Node.js este instalado
rem ------------------------------------------------------------
where node >nul 2>&1
if errorlevel 1 (
    echo [FALTA] No encontre Node.js en esta computadora.
    echo.
    echo         Descargalo desde  https://nodejs.org
    echo         Elegi la version LTS y ejecuta el instalador.
    echo         Despues vuelve a hacer doble clic en este archivo.
    echo.
    pause
    exit /b 1
)

echo [OK] Node.js instalado:
node -v
echo.

rem ------------------------------------------------------------
rem 2. Verificar o instalar las dependencias
rem ------------------------------------------------------------
if exist "node_modules\next\package.json" goto :deps_ok

echo [..] Instalando las dependencias. Tarda unos minutos.
echo         No cierres esta ventana.
echo.

rem Si quedo una instalacion a medias, se limpia y se empieza de cero
if exist "node_modules" (
    echo [..] Encontre una carpeta node_modules incompleta. La limpio.
    rd /s /q "node_modules" >nul 2>&1
    timeout /t 2 /nobreak >nul
)

call npm install --no-audit --no-fund
if errorlevel 1 goto :install_error

echo.
echo [OK] Dependencias instaladas.
echo.
goto :start

:install_error
echo.
echo ============================================================
echo [ERROR] La instalacion fallo.
echo ============================================================
echo.
echo La causa mas comun en Windows es que OneDrive o el antivirus
echo estan bloqueando archivos de la carpeta.
echo.
echo Hace esto, en orden:
echo.
echo   1. Cierra el Explorador de archivos y OneDrive.
echo   2. Corre estos dos comandos y despues volvi a ejecutar
echo      este archivo:
echo.
echo        npm cache clean --force
echo        rd /s /q node_modules
echo.
echo   3. Si sigue fallando, mueve la carpeta fuera de Documentos
echo      (por ejemplo a C:\presentismo) y ejecutalo desde ahi.
echo.
pause
exit /b 1

:deps_ok
echo [OK] Dependencias ya instaladas.
echo.

:start
rem ------------------------------------------------------------
rem 3. Buscar la IP local, para abrirlo desde el celular
rem ------------------------------------------------------------
set "IPLAN="
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /i "IPv4"') do (
    set "TMP=%%a"
    set "TMP=!TMP: =!"
    echo !TMP! | findstr /b "192. 10. 172." >nul && if not defined IPLAN set "IPLAN=!TMP!"
)

echo ============================================================
echo    Para usarlo desde el CELULAR
echo ============================================================
echo.
if defined IPLAN (
    echo    1. Dejo esta ventana abierta.
    echo    2. El celular tiene que estar en la MISMA WiFi.
    echo    3. En el navegador del celular abri:
    echo.
    echo          http://%IPLAN%:3000
    echo.
    echo       (tambien podes escanear el codigo QR que aparece
    echo        en la seccion INSTALAR, si abris la IP de arriba
    echo        en esta computadora)
    echo.
    echo    4. Android:  tres puntos - Instalar aplicacion
    echo       iPhone:   Compartir - Aadir a pantalla de inicio
) else (
    echo    No pude detectar la IP automaticamente.
    echo    En otra terminal, corra  ipconfig  y busque la linea
    echo    "IPv4" del adaptador conectado. Luego use:
    echo.
    echo          http://ESA_IP:3000
)
echo ============================================================
echo.

rem ------------------------------------------------------------
rem 4. Arrancar el sistema
rem ------------------------------------------------------------
echo [..] Preparando el servidor...
echo.

start "PLANILLA - servidor" cmd /k "npm run dev"

echo         Esperando a que el servidor levante...
timeout /t 12 /nobreak >nul

start "" "http://localhost:3000"

echo.
echo ============================================================
echo    Listo. Abri http://localhost:3000 en el navegador
echo    (si no se abrio solo, escribilo a mano).
echo ============================================================
echo.
echo - La ventana "PLANILLA - servidor" es el sistema. No la
echo   cierres mientras lo estes usando.
echo.
echo - Para detenerlo: apreta Ctrl+C en esa ventana.
echo.
echo - La primera vez tarda unos segundos en cargar.
echo.
pause
