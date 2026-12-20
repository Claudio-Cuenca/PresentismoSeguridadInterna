@echo off
chcp 65001 >nul 2>&1
setlocal
cd /d "%~dp0"

title PLANILLA - Preparar subida a GitHub

set "DEST=%~dp0subir-github"

echo ============================================================
echo    PLANILLA  -  Preparar archivos para GitHub
echo ============================================================
echo.
echo Carpeta origen: %CD%
echo Carpeta destino: %DEST%
echo.

rem ------------------------------------------------------------
rem 1. Crear carpeta limpia
rem ------------------------------------------------------------
echo [1/4] Creando carpeta limpia...
if exist "%DEST%" rd /s /q "%DEST%" >nul 2>&1
mkdir "%DEST%" 2>nul
if not exist "%DEST%" (
    echo.
    echo    [ERROR] No pude crear la carpeta de destino.
    pause
    exit /b 1
)
echo       OK
echo.

rem ------------------------------------------------------------
rem 2. Copiar solo lo que se sube
rem ------------------------------------------------------------
echo [2/4] Copiando el codigo...
echo         src\
xcopy /e /i /y "%~dp0src" "%DEST%\src" >nul
echo         public\
xcopy /e /i /y "%~dp0public" "%DEST%\public" >nul

for %%F in (
    package.json
    package-lock.json
    tsconfig.json
    next.config.ts
    drizzle.config.ts
    postcss.config.mjs
    eslint.config.mjs
    next-env.d.ts
    .gitignore
    .env.example
    INSTALAR.bat
    REPARAR.bat
    PUBLICAR.bat
) do (
    if exist "%~dp0%%F" copy /y "%~dp0%%F" "%DEST%\" >nul
)

echo       OK
echo.

rem ------------------------------------------------------------
rem 3. Verificar que NO se colo algo que no debe
rem ------------------------------------------------------------
echo [3/4] Verificando que no haya datos privados...

set "MALO=0"
if exist "%DEST%\node_modules" ( echo       [PELIGRO] node_modules copiada & set "MALO=1" )
if exist "%DEST%\data"        ( echo       [PELIGRO] data copiada - ES TU BASE DE DATOS & set "MALO=1" )
if exist "%DEST%\.env"        ( echo       [PELIGRO] .env copiada - TIENE TU CONTRASENA & set "MALO=1" )
if exist "%DEST%\.next"       ( echo       [PELIGRO] .next copiada & set "MALO=1" )

if "%MALO%"=="1" (
    echo.
    echo    Hay algo que no debe subirse. No continues.
    pause
    exit /b 1
)
echo       OK - no hay datos privados ni dependencias
echo.

rem ------------------------------------------------------------
rem 4. Contar y abrir
rem ------------------------------------------------------------
echo [4/4] Listando archivos...

set /a CONT=0
for /r "%DEST%" %%F in (*) do set /a CONT+=1

echo ============================================================
echo    LISTO: %CONT% archivos preparados
echo ============================================================
echo.
echo    Ahora, en tu navegador:
echo.
    echo      1. Entra al repositorio en GitHub
echo      2. Add file  ^>  Upload files
echo      3. Arrastra TODOS los archivos de la carpeta
echo         que se acaba de abrir
echo      4. Commit changes
echo.
echo    Esa carpeta NO contiene node_modules, data ni .env:
echo    es imposible que subas algo privado por error.
echo.

start "" "%DEST%"

pause
