@echo off
echo ========================================
echo Face PLC - Instalacion y Configuracion
echo ========================================
echo.

echo [1/5] Verificando Flutter...
flutter --version
if %errorlevel% neq 0 (
    echo ERROR: Flutter no esta instalado o no esta en el PATH
    echo Por favor instale Flutter desde: https://flutter.dev/docs/get-started/install
    pause
    exit /b 1
)

echo.
echo [2/5] Limpiando proyecto...
flutter clean

echo.
echo [3/5] Instalando dependencias...
flutter pub get
if %errorlevel% neq 0 (
    echo ERROR: Error al instalar dependencias
    pause
    exit /b 1
)

echo.
echo [4/5] Verificando dispositivos conectados...
flutter devices

echo.
echo [5/5] Compilando aplicacion...
echo.
echo NOTA: Si hay errores de compilacion, ejecute:
echo flutter pub upgrade
echo flutter clean
echo flutter pub get
echo.
flutter build apk --debug

if %errorlevel% equ 0 (
    echo.
    echo ========================================
    echo COMPILACION EXITOSA!
    echo ========================================
    echo.
    echo Para instalar en el dispositivo conectado:
    echo flutter install
    echo.
    echo Para ejecutar en modo debug:
    echo flutter run
    echo.
    echo Para configurar Node-RED, vea el README.md
) else (
    echo.
    echo ========================================
    echo ERROR EN LA COMPILACION
    echo ========================================
    echo.
    echo Revise los errores arriba y consulte el README.md
    echo para solucion de problemas.
)

echo.
pause




