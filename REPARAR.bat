@echo off
chcp 65001 >nul 2>&1
setlocal
cd /d "%~dp0"

title PLANILLA - Reparacion npm

echo ============================================================
echo    PLANILLA  -  Reparacion de la instalacion
echo ============================================================
echo.
echo Sintoma:  ERR_SSL_CIPHER_OPERATION_FAILED
echo           ossl_gcm_stream_update: cipher operation failed
echo.
echo Causa:    Node.js usa una instruccion del procesador
echo           (AES-GCM) que falla en algunas placas. No es
echo           el antivirus ni OneDrive: es un bug de Node.
echo.
echo Solucion: forzar la implementacion por software.
echo.

rem ------------------------------------------------------------
rem 1. EL FIX: desactivar la aceleracion AES-GCM rota
rem ------------------------------------------------------------
echo [1/7] Aplicando el fix de OpenSSL...
set "OPENSSL_ia32cap=~0x200000200000000"
echo       OPENSSL_ia32cap = %OPENSSL_ia32cap%
echo       (esto hace que npm descifre por software en vez de
echo        por hardware, que es donde falla)
echo.

rem ------------------------------------------------------------
rem 2. Cerrar procesos
rem ------------------------------------------------------------
echo [2/7] Cerrando procesos...
taskkill /f /im node.exe >nul 2>&1
taskkill /f /im npm.exe  >nul 2>&1
taskkill /f /im npx.exe  >nul 2>&1
timeout /t 2 /nobreak >nul
echo       Listo.
echo.

rem ------------------------------------------------------------
rem 3. Configurar npm para conexiones lentas o inestables
rem     (la otra causa: el socket se cierra a mitad del TLS)
rem ------------------------------------------------------------
echo [3/7] Configurando npm para tolerar una red lenta...
call npm config set fetch-retries 10 >nul 2>&1
call npm config set fetch-retry-mintimeout 20000 >nul 2>&1
call npm config set fetch-retry-maxtimeout 120000 >nul 2>&1
call npm config set fetch-timeout 600000 >nul 2>&1
call npm config set registry https://registry.npmjs.org/ >nul 2>&1
call npm config delete proxy >nul 2>&1
call npm config delete https-proxy >nul 2>&1
echo       Listo (reintentos x10, espera maxima 10 min).
echo.

rem ------------------------------------------------------------
rem 4. Limpiar la cache
rem ------------------------------------------------------------
echo [4/7] Limpiando la cache de npm...
set "CACHE=%LOCALAPPDATA%\npm-cache"
if exist "%CACHE%" (
    rd /s /q "%CACHE%" >nul 2>&1
    timeout /t 2 /nobreak >nul
    if exist "%CACHE%" rd /s /q "%CACHE%" >nul 2>&1
)
if exist "%CACHE%" (
    echo       [AVISO] La cache quedo bloqueada, pero seguimos:
    echo               el fix de OpenSSL no depende de ella.
) else (
    echo       [OK] Cache limpia.
)
echo.

rem ------------------------------------------------------------
rem 5. Limpiar el proyecto
rem ------------------------------------------------------------
echo [5/7] Limpiando la carpeta del proyecto...
if exist "node_modules" (
    rd /s /q "node_modules" >nul 2>&1
    timeout /t 2 /nobreak >nul
    if exist "node_modules" (
        echo       [BLOQUEADA] node_modules no se puede borrar.
        echo       Cerra el Explorador de archivos y cualquier
        echo       editor, y volvi a ejecutar el script.
        echo.
        pause
        exit /b 1
    )
)
if exist ".next" rd /s /q ".next" >nul 2>&1
echo       [OK] Limpio.
echo.

rem ------------------------------------------------------------
rem 6. Verificar Node
rem ------------------------------------------------------------
echo [6/7] Revisando Node.js...
where node >nul 2>&1
if errorlevel 1 (
    echo       [FALTA] No hay Node.js. Bajalo de https://nodejs.org
    echo       version LTS y volvi a ejecutar el script.
    echo.
    pause
    exit /b 1
)
for /f "delims=" %%v in ('node -v') do set "NODEV=%%v"
echo       Version: %NODEV%
echo.

rem ------------------------------------------------------------
rem 7. Instalar con el fix activo
rem ------------------------------------------------------------
echo [7/7] Instalando. Tarda varios minutos.
echo       No cierres esta ventana.
echo.

call npm install --no-audit --no-fund
if errorlevel 1 goto :segundo_intento

echo.
echo ============================================================
echo    [OK] Instalacion terminada.
echo ============================================================
echo.
echo         Ejecuta ahora  INSTALAR.bat  para arrancar.
echo.
pause
exit /b 0

:segundo_intento
echo.
echo [7/7] Primer intento fallido. Reintento con cache previa
echo       eliminada y modo estricto relajado...
echo.
call npm config set strict-ssl false >nul 2>&1
call npm cache clean --force >nul 2>&1
call npm install --no-audit --no-fund --force
if errorlevel 1 goto :fallo

echo.
echo ============================================================
echo    [OK] Instalacion terminada en el segundo intento.
echo ============================================================
echo.
echo         Ejecuta ahora  INSTALAR.bat  para arrancar.
echo.
pause
exit /b 0

:fallo
echo.
echo ============================================================
echo    [ERROR] Sigue fallando.
echo ============================================================
echo.
echo El fix de OpenSSL ya estaba activo, asi que la causa es
echo la otra: la conexion se corta a mitad del descifrado.
echo.
echo Prueba, en este orden:
echo.
echo  1. CAMBIAR DE RED.  Es lo que mas veces lo resuelve:
echo     apaga el WiFi y prendelo, o usa el hotspot del
echo     celular. Si usas cable, desconectalo 10 segundos.
echo.
echo  2. REINICIAR LA PC.  Deja limpio el estado de red.
echo.
echo  3. CONFIGURACION DE RED DE WINDOWS:
echo     Ajustes ^> Red e Internet ^> Red ^> Restablecer
echo     red ^> Restablecer ahora.  Despues reinicia.
echo.
echo  4. NODE.JS OTRA VERSION:
echo     Si nada de lo anterior sirve, desinstala Node.js,
echo     reinicia y instala la version 20 LTS desde
echo     https://nodejs.org
echo.
echo El paso 1 es el que mas personas reportan como solucion.
echo.
pause
exit /b 1
