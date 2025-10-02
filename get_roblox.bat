@ECHO OFF
REM Устанавливаем кодировку консоли в UTF-8 для корректного отображения кириллицы
CHCP 65001 > NUL
REM Устанавливаем локализацию для корректной работы с переменными, содержащими пробелы
SETLOCAL ENABLEDELAYEDEXPANSION

TITLE Roblox ADB Pull Utility

echo.
echo === Starting ADB and Device Connection Check ===

:: ---------------------------------
:: 1. Check for ADB existence
:: ---------------------------------
adb version > nul 2>&1
if Errorlevel 1 goto ADB_ERROR_HANDLER

echo "SUCCESS: ADB found."

:: ---------------------------------
:: 2. Check for connected and authorized device
:: ---------------------------------
:: Attempt to run a simple shell command on the device.
:: This command will return Errorlevel 1 (fail) if no device is connected or if it's unauthorized.
adb shell echo TestDeviceConnection > nul 2>&1

if Errorlevel 1 goto DEVICE_ERROR_HANDLER

echo "SUCCESS: ADB device connected and authorized."

:: ---------------------------------
:: 3. Continuation
:: ---------------------------------
goto SCRIPT_SUCCESS

:: ===========================================
:: ERROR HANDLERS (Termination)
:: ===========================================

:ADB_ERROR_HANDLER
echo.
echo "!!! ERROR: ADB (Android Debug Bridge) not found."
echo "Please ensure ADB is installed and added to the system PATH."
echo.
pause
goto :eof

:DEVICE_ERROR_HANDLER
echo.
echo "!!! ERROR: ADB device is not connected or unauthorized."
echo "Please verify:"
echo "1. Device is plugged in."
echo "2. USB Debugging is ON."
echo "3. You accepted the RSA key prompt on the device."
echo.
pause
goto :eof

:: ===========================================
:: SUCCESS EXECUTION (Continuation)
:: ===========================================

:SCRIPT_SUCCESS
echo.
echo "----------------------------------------------------"
echo "!!! All checks passed successfully! Running main script..."
echo "----------------------------------------------------"
echo.

:: *** ВАШ ОСНОВНОЙ КОД НАЧИНАЕТСЯ ЗДЕСЬ ***

REM -----------------------------------------------------------
REM 1. Определение целевой папки
REM -----------------------------------------------------------
SET "DEST_DIR="

IF "%~1" NEQ "" (
REM Если указан аргумент, используем его как целевую папку
SET "DEST_DIR=%~1"
) ELSE (
REM Если аргумент не указан, используем текущую папку
SET "DEST_DIR=%CD%"
)

ECHO.
ECHO =========================================================
ECHO Целевая папка для сохранения файлов: "%DEST_DIR%"
ECHO =========================================================
ECHO.

REM Проверка и создание целевой папки
IF NOT EXIST "%DEST_DIR%" (
ECHO Создание целевой папки...
MKDIR "%DEST_DIR%"
IF ERRORLEVEL 1 (
ECHO [ОШИБКА] Не удалось создать папку "%DEST_DIR%". Проверьте права доступа.
GOTO :END
)
)

REM -----------------------------------------------------------
REM 2. Получение путей и выгрузка файлов
REM -----------------------------------------------------------

ECHO Получение путей к файлам com.roblox.client с устройства...

REM Выполняем команду adb shell и обрабатываем вывод построчно.
REM FOR /F:
REM - 'tokens=2' берет только вторую часть строки (сам путь).
REM - 'delims=:' использует двоеточие как разделитель (отделяет 'package' от пути).
FOR /F "tokens=2 delims=:" %%B IN ('adb shell pm path com.roblox.client 2^>NUL') DO (

SET "FULL_PATH=%%B"

REM Удаляем возможные пробелы, которые adb иногда добавляет в начале пути
IF "!FULL_PATH:~0,1!"==" " SET "FULL_PATH=!FULL_PATH:~1!"

REM Извлекаем имя файла (например, base.apk или split_config.arm64_v8a.apk)
REM Используем FOR для извлечения имени файла из полного пути
FOR %%F IN ("!FULL_PATH!") DO SET "FILENAME=%%~nxF"

REM Полный путь на устройстве, который будем использовать для adb pull
SET "SOURCE_PATH=!FULL_PATH!"

ECHO.
ECHO Найдено: !FILENAME!
ECHO Исходный путь: !SOURCE_PATH!
ECHO Сохранение в: "%DEST_DIR%\!FILENAME!"

REM Выполняем команду adb pull
adb pull "!SOURCE_PATH!" "%DEST_DIR%\!FILENAME!"

IF ERRORLEVEL 1 (
    ECHO [ОШИБКА] Не удалось выгрузить файл !FILENAME!. Убедитесь, что adb работает и устройство авторизовано.
) ELSE (
    ECHO [УСПЕХ] Файл !FILENAME! успешно сохранен.
)

)

ECHO.
ECHO =========================================================
:END
ECHO Файлы выгружены. Нажмите любую клавишу для выхода...
PAUSE >NUL
ENDLOCAL

:eof