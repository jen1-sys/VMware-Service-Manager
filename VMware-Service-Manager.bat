@echo off
setlocal EnableExtensions EnableDelayedExpansion

title VMware Service Manager
color 0A

:: ============================================================
:: VMware Service Manager by Jen1
:: ============================================================

:: ------------------------------------------------------------
:: Run as Administrator
:: ------------------------------------------------------------
>nul 2>&1 fltmc
if errorlevel 1 (
    echo Requesting Administrator privileges...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:: ------------------------------------------------------------
:: Check PnPUtil
:: ------------------------------------------------------------
where pnputil >nul 2>&1
if errorlevel 1 (
    cls
    echo ==================================================
    echo                    ERROR
    echo ==================================================
    echo.
    echo PnPUtil was not found on this Windows installation.
    echo VMware network adapter device control cannot be performed.
    echo.
    pause
    exit /b 1
)

:: ============================================================
:: MAIN MENU
:: ============================================================

:menu
cls
echo ==================================================
echo                VMware Service Manager
echo ==================================================
echo.
echo   [1] Start core VMware services and drivers
echo   [2] Stop core VMware services and drivers
echo   [3] Start VMware networking (NAT only)
echo   [4] Stop VMware networking
echo   [5] Start VMware USB support
echo   [6] Stop VMware USB support
echo   [7] Start everything (NAT default)
echo   [8] Stop everything
echo   [9] Show status
echo   [B] Start VMware bridged networking only
echo   [N] Start VMware networking (NAT + Bridge)
echo   [R] Restart everything (NAT default)
echo   [M] Miscellaneous
echo   [0] Exit
echo.

choice /c 123456789BNRM0 /n /m "Choose an option: "

if errorlevel 14 goto end
if errorlevel 13 goto miscellaneous
if errorlevel 12 goto restart_all
if errorlevel 11 goto start_network_full
if errorlevel 10 goto start_bridge
if errorlevel 9 goto show_status
if errorlevel 8 goto stop_all
if errorlevel 7 goto start_all
if errorlevel 6 goto stop_usb
if errorlevel 5 goto start_usb
if errorlevel 4 goto stop_network
if errorlevel 3 goto start_network
if errorlevel 2 goto stop_core
if errorlevel 1 goto start_core
goto menu

:: ============================================================
:: MISCELLANEOUS MENU
:: ============================================================

:miscellaneous
cls
echo ==================================================
echo                Miscellaneous
echo ==================================================
echo.
echo   [1] Driver startup options
echo   [2] Logs
echo   [3] Memfile
echo   [4] Scoreboard
echo   [5] Network Adapters
echo   [0] Back
echo.

choice /c 123450 /n /m "Choose an option: "
if errorlevel 6 goto menu
if errorlevel 5 goto network_adapters_menu
if errorlevel 4 goto scoreboard_menu
if errorlevel 3 goto memfile_menu
if errorlevel 2 goto logs_menu
if errorlevel 1 goto driver_startup_menu
goto miscellaneous


:driver_startup_menu
cls
echo ==================================================
echo             Driver Startup Options
echo ==================================================
echo.
echo   [1] Show current startup status
echo   [2] Set driver startup to Manual
echo   [3] Restore driver default startup settings
echo   [0] Back
echo.

choice /c 1230 /n /m "Choose an option: "
if errorlevel 4 goto miscellaneous
if errorlevel 3 goto driver_restore_defaults
if errorlevel 2 goto driver_set_manual
if errorlevel 1 goto driver_show_startup
goto driver_startup_menu


:driver_show_startup
cls
echo ==================================================
echo          Current Driver Startup Status
echo ==================================================
echo.
call :show_driver_startup_status "VMAuthdService" "VMware Authorization Service"
call :show_driver_startup_status "vmx86" "VMware VMX86 driver"
call :show_driver_startup_status "VMnetuserif" "VMware Network Adapter UI"
call :show_driver_startup_status "VMnetDHCP" "VMware DHCP Service"
call :show_driver_startup_status "VMware NAT Service" "VMware NAT Service"
call :show_driver_startup_status "VMnetBridge" "VMware Bridge Service"
call :show_driver_startup_status "hcmon" "VMware USB monitor driver"
call :show_driver_startup_status "VMUSBArbService" "VMware USB Arbitration Service"
echo.
call :wait_key
goto driver_startup_menu


:driver_set_manual
cls
echo ==================================================
echo       Setting VMware Drivers to Manual Startup
echo ==================================================
echo.
call :set_driver_start "VMAuthdService" "VMware Authorization Service" 3
call :set_driver_start "vmx86" "VMware VMX86 driver" 3
call :set_driver_start "VMnetuserif" "VMware Network Adapter UI" 3
call :set_driver_start "VMnetDHCP" "VMware DHCP Service" 3
call :set_driver_start "VMware NAT Service" "VMware NAT Service" 3
call :set_driver_start "VMnetBridge" "VMware Bridge Service" 3
call :set_driver_start "hcmon" "VMware USB monitor driver" 3
call :set_driver_start "VMUSBArbService" "VMware USB Arbitration Service" 3
echo.
call :wait_key
goto driver_startup_menu


:driver_restore_defaults
cls
echo ==================================================
echo       Restoring VMware Driver Default Startup
echo ==================================================
echo.
call :set_driver_start "VMAuthdService" "VMware Authorization Service" 2
call :set_driver_start "vmx86" "VMware VMX86 driver" 2
call :set_driver_start "VMnetuserif" "VMware Network Adapter UI" 2
call :set_driver_start "VMnetDHCP" "VMware DHCP Service" 2
call :set_driver_start "VMware NAT Service" "VMware NAT Service" 2
call :set_driver_start "VMnetBridge" "VMware Bridge Service" 2
call :set_driver_start "hcmon" "VMware USB monitor driver" 2
call :set_driver_start "VMUSBArbService" "VMware USB Arbitration Service" 2
echo.
call :wait_key
goto driver_startup_menu


:: ============================================================
:: LOGS MENU
:: ============================================================

:logs_menu
cls
echo ==================================================
echo                    Logs
echo ==================================================
echo.
echo   [1] Show logs status
echo   [2] Enable logs
echo   [3] Disable logs
echo   [0] Back
echo.

choice /c 1230 /n /m "Choose an option: "
if errorlevel 4 goto miscellaneous
if errorlevel 3 goto logs_disable
if errorlevel 2 goto logs_enable
if errorlevel 1 goto logs_show_status
goto logs_menu


:logs_show_status
cls
echo ==================================================
echo                Logs Status
echo ==================================================
echo.
call :show_logs_status
call :wait_key
goto logs_menu


:logs_enable
cls
echo ==================================================
echo                  Enable Logs
echo ==================================================
echo.
call :enable_vmware_logs
echo.
call :wait_key
goto logs_menu


:logs_disable
cls
echo ==================================================
echo                  Disable Logs
echo ==================================================
echo.
call :disable_vmware_logs
echo.
call :wait_key
goto logs_menu


:: ============================================================
:: MEMFILE MENU
:: ============================================================

:memfile_menu
cls
echo ==================================================
echo                   Memfile
echo ==================================================
echo.
echo   [1] Show Memfile status
echo   [2] Enable Memfile
echo   [3] Disable Memfile
echo   [0] Back
echo.

choice /c 1230 /n /m "Choose an option: "
if errorlevel 4 goto miscellaneous
if errorlevel 3 goto memfile_disable
if errorlevel 2 goto memfile_enable
if errorlevel 1 goto memfile_show_status
goto memfile_menu


:memfile_show_status
cls
echo ==================================================
echo                 Memfile Status
echo ==================================================
echo.
call :show_memfile_status
echo.
call :wait_key
goto memfile_menu


:memfile_enable
cls
echo ==================================================
echo                  Enable Memfile
echo ==================================================
echo.
call :enable_memfile
echo.
call :wait_key
goto memfile_menu


:memfile_disable
cls
echo ==================================================
echo                 Disable Memfile
echo ==================================================
echo.
call :disable_memfile
echo.
call :wait_key
goto memfile_menu


:: ============================================================
:: SCOREBOARD MENU
:: ============================================================

:scoreboard_menu
cls
echo ==================================================
echo                 Scoreboard
echo ==================================================
echo.
echo   [1] Show Scoreboard status
echo   [2] Enable Scoreboard
echo   [3] Disable Scoreboard
echo   [0] Back
echo.

choice /c 1230 /n /m "Choose an option: "
if errorlevel 4 goto miscellaneous
if errorlevel 3 goto scoreboard_disable
if errorlevel 2 goto scoreboard_enable
if errorlevel 1 goto scoreboard_show_status
goto scoreboard_menu


:scoreboard_show_status
cls
echo ==================================================
echo               Scoreboard Status
echo ==================================================
echo.
call :show_scoreboard_status
echo.
call :wait_key
goto scoreboard_menu


:scoreboard_enable
cls
echo ==================================================
echo                Enable Scoreboard
echo ==================================================
echo.
call :enable_scoreboard
echo.
call :wait_key
goto scoreboard_menu


:scoreboard_disable
cls
echo ==================================================
echo               Disable Scoreboard
echo ==================================================
echo.
call :disable_scoreboard
echo.
call :wait_key
goto scoreboard_menu


:: ============================================================
:: NETWORK ADAPTERS MENU
:: ============================================================

:network_adapters_menu
cls
echo ==================================================
echo               Network Adapters
echo ==================================================
echo.
echo   [1] Show adapter status
echo   [2] Disable VMnet1 + VMnet8
echo   [3] Enable VMnet1 + VMnet8
echo   [0] Back
echo.

choice /c 1230 /n /m "Choose an option: "
if errorlevel 4 goto miscellaneous
if errorlevel 3 goto network_adapters_enable
if errorlevel 2 goto network_adapters_disable
if errorlevel 1 goto network_adapters_show
goto network_adapters_menu

:network_adapters_show
cls
echo ==================================================
echo            VMware Network Adapter Status
echo ==================================================
echo.
call :show_network_adapter_status "ROOT\VMWARE\0000" "VMnet1"
call :show_network_adapter_status "ROOT\VMWARE\0001" "VMnet8"
echo.
call :wait_key
goto network_adapters_menu

:network_adapters_disable
cls
echo ==================================================
echo          Disable VMware Network Adapters
echo ==================================================
echo.
call :set_network_adapter_state "ROOT\VMWARE\0000" "VMnet1" disable
call :set_network_adapter_state "ROOT\VMWARE\0001" "VMnet8" disable
echo.
call :wait_key
goto network_adapters_menu

:network_adapters_enable
cls
echo ==================================================
echo           Enable VMware Network Adapters
echo ==================================================
echo.
call :set_network_adapter_state "ROOT\VMWARE\0000" "VMnet1" enable
call :set_network_adapter_state "ROOT\VMWARE\0001" "VMnet8" enable
echo.
call :wait_key
goto network_adapters_menu

:: ============================================================
:: MENU ACTIONS
:: ============================================================

:start_core
cls
echo Starting core VMware services and drivers...
echo.
call :start_core_group
call :wait_key
goto menu


:stop_core
cls
echo Stopping core VMware services and drivers...
echo.
call :is_vm_running
if not errorlevel 1 (
    echo [INFO] A VMware virtual machine is currently running ^(vmware-vmx.exe detected^).
    echo [INFO] Core VMware services and drivers will not be stopped.
    call :wait_key
    goto menu
)

call :stop_core_group
call :wait_key
goto menu


:start_network
cls
echo Starting VMware networking (NAT only)...
echo.
call :start_network_group
call :wait_key
goto menu


:stop_network
cls
echo Stopping VMware networking...
echo.
call :stop_network_group
call :wait_key
goto menu


:start_usb
cls
echo Starting VMware USB support...
echo.
call :start_usb_group
call :wait_key
goto menu


:stop_usb
cls
echo Stopping VMware USB support...
echo.
call :stop_usb_group
call :wait_key
goto menu


:start_all
cls
echo Starting all VMware components (NAT default)...
echo.
call :start_all_group
call :wait_key
goto menu


:stop_all
cls
echo Stopping all VMware components...
echo.
call :stop_all_group
call :wait_key
goto menu


:start_bridge
cls
echo Starting VMware bridged networking only...
echo.
call :start_bridge_group
call :wait_key
goto menu


:start_network_full
cls
echo Starting VMware networking (NAT + Bridge)...
echo.
call :start_network_group
call :start_bridge_group
call :wait_key
goto menu


:restart_all
cls
echo Restarting all VMware components (NAT default)...
echo.
call :stop_all_group
timeout /t 3 /nobreak >nul
call :start_all_group
call :wait_key
goto menu


:show_status
cls
echo ==================================================
echo               VMware Component Status
echo ==================================================
echo.

echo [Core]
call :print_status "VMAuthdService" "VMware Authorization Service"
call :print_status "vmx86" "VMware VMX86 driver"

echo.
echo [Networking]
call :print_status "VMnetuserif" "VMware Network Adapter UI"
call :print_status "VMnetDHCP" "VMware DHCP Service"
call :print_status "VMware NAT Service" "VMware NAT Service"
call :print_status "VMnetBridge" "VMware Bridge Service"

echo.
echo [USB]
call :print_status "hcmon" "VMware USB monitor driver"
call :print_status "VMUSBArbService" "VMware USB Arbitration Service"

echo.
call :wait_key
goto menu

:: ============================================================
:: GROUP ACTIONS
:: ============================================================

:start_all_group
call :start_core_group
call :start_network_group
call :start_usb_group
exit /b


:stop_all_group
call :stop_usb_group
call :stop_network_group

call :is_vm_running
if not errorlevel 1 (
    echo [INFO] A VMware virtual machine is currently running ^(vmware-vmx.exe detected^).
    echo [INFO] Skipping core VMware services and drivers.
    exit /b
)

call :stop_core_group
exit /b


:: ============================================================
:: CORE VMware COMPONENTS
:: ============================================================

:start_core_group
echo.
echo --- Starting VMware VMX86 ---
call :service_action start "vmx86" "VMware VMX86 driver"

echo.
echo --- Starting VMware Authorization ---
call :service_action start "VMAuthdService" "VMware Authorization Service"

exit /b


:stop_core_group
echo.
echo --- Stopping VMware Authorization ---
call :service_action stop "VMAuthdService" "VMware Authorization Service"

echo.
echo --- Stopping VMware VMX86 ---
call :service_action stop "vmx86" "VMware VMX86 driver"

exit /b


:: ============================================================
:: NETWORKING
:: ============================================================

:start_network_group
call :service_action start "VMnetuserif" "VMware Network Adapter UI"
call :service_action start "VMnetDHCP" "VMware DHCP Service"
call :service_action start "VMware NAT Service" "VMware NAT Service"
exit /b


:stop_network_group
call :service_action stop "VMnetDHCP" "VMware DHCP Service"
call :service_action stop "VMware NAT Service" "VMware NAT Service"
call :service_action stop "VMnetBridge" "VMware Bridge Service"

timeout /t 3 /nobreak >nul

call :service_action stop "VMnetuserif" "VMware Network Adapter UI"
exit /b


:start_bridge_group
call :service_action start "VMnetBridge" "VMware Bridge Service"
exit /b


:: ============================================================
:: USB
:: ============================================================

:start_usb_group
call :service_action start "hcmon" "VMware USB monitor driver"
call :service_action start "VMUSBArbService" "VMware USB Arbitration Service"
exit /b


:stop_usb_group
call :is_vm_usb_in_use
if not errorlevel 1 (
    echo [INFO] A VMware USB device appears to be connected to a virtual machine ^(vmusb driver is running^).
    echo [INFO] Remove/disconnect the USB device from the VM first. USB support will not be stopped.
    exit /b
)

call :service_action stop "VMUSBArbService" "VMware USB Arbitration Service"
call :service_action stop "hcmon" "VMware USB monitor driver"
exit /b


:: ============================================================
:: DRIVER STARTUP SETTINGS
:: ============================================================

:show_driver_startup_status
set "DRV_NAME=%~1"
set "DRV_FRIENDLY=%~2"
set "DRV_START="
sc qc "%DRV_NAME%" >"%TEMP%\vmware_startup_qc.txt" 2>&1
if errorlevel 1 (
    echo [MISSING] %DRV_FRIENDLY% ^(%DRV_NAME%^).
    del /q "%TEMP%\vmware_startup_qc.txt" >nul 2>&1
    exit /b
)
for /f "tokens=1,* delims=:" %%A in ('findstr /I /C:"START_TYPE" "%TEMP%\vmware_startup_qc.txt"') do set "DRV_START_RAW=%%B"
for /f "tokens=1" %%A in ("%DRV_START_RAW%") do set "DRV_START=%%A"
if "%DRV_START%"=="" (
    echo [UNKNOWN] %DRV_FRIENDLY% ^(%DRV_NAME%^).
) else if "%DRV_START%"=="0" (
    echo [SYSTEM]  %DRV_FRIENDLY% ^(%DRV_NAME%^): SYSTEM ^(0^)
) else if "%DRV_START%"=="1" (
    echo [SYSTEM]  %DRV_FRIENDLY% ^(%DRV_NAME%^): SYSTEM ^(1^)
) else if "%DRV_START%"=="2" (
    echo [AUTOMATIC] %DRV_FRIENDLY% ^(%DRV_NAME%^): AUTOMATIC ^(2^)
) else if "%DRV_START%"=="3" (
    echo [MANUAL] %DRV_FRIENDLY% ^(%DRV_NAME%^): MANUAL ^(3^)
) else if "%DRV_START%"=="4" (
    echo [DISABLED] %DRV_FRIENDLY% ^(%DRV_NAME%^): DISABLED ^(4^)
) else (
    echo [UNKNOWN] %DRV_FRIENDLY% ^(%DRV_NAME%^): %DRV_START%
)
del /q "%TEMP%\vmware_startup_qc.txt" >nul 2>&1
exit /b


:set_driver_start
set "DRV_NAME=%~1"
set "DRV_FRIENDLY=%~2"
set "DRV_TARGET=%~3"
sc qc "%DRV_NAME%" >nul 2>&1
if errorlevel 1 (
    echo [MISSING] %DRV_FRIENDLY% ^(%DRV_NAME%^) .
    exit /b
)
reg add "HKLM\SYSTEM\CurrentControlSet\Services\%DRV_NAME%" /v Start /t REG_DWORD /d %DRV_TARGET% /f >nul 2>&1
if errorlevel 1 (
    echo [WARN] Could not change %DRV_FRIENDLY% ^(%DRV_NAME%^) startup.
) else if "%DRV_TARGET%"=="3" (
    echo [OK] %DRV_FRIENDLY% ^(%DRV_NAME%^) set to MANUAL ^(3^).
) else if "%DRV_TARGET%"=="2" (
    echo [OK] %DRV_FRIENDLY% ^(%DRV_NAME%^) restored to AUTOMATIC ^(2^).
) else if "%DRV_TARGET%"=="0" (
    echo [OK] %DRV_FRIENDLY% ^(%DRV_NAME%^) restored to SYSTEM ^(0^).
) else (
    echo [OK] %DRV_FRIENDLY% ^(%DRV_NAME%^) startup value set to %DRV_TARGET%.
)
exit /b


:: ============================================================
:: MEMFILE CONTROL
:: ============================================================

:show_memfile_status
set "VMWARE_CONFIG=%ProgramData%\VMware\VMware Workstation\config.ini"
if not exist "%VMWARE_CONFIG%" (
    echo [MISSING] %VMWARE_CONFIG%
    exit /b
)

findstr /I /C:"mainMem.useNamedFile" "%VMWARE_CONFIG%" 2>nul | findstr /I /C:"FALSE" >nul 2>&1
if not errorlevel 1 (
    echo [DISABLED] Memfile is disabled globally in config.ini.
) else (
    echo [ENABLED] Memfile is not disabled globally in config.ini.
)
exit /b


:disable_memfile
set "VMWARE_CONFIG=%ProgramData%\VMware\VMware Workstation\config.ini"
if not exist "%VMWARE_CONFIG%" (
    echo [WARN] VMware config.ini was not found: %VMWARE_CONFIG%
    exit /b
)

findstr /I /C:"mainMem.useNamedFile" "%VMWARE_CONFIG%" 2>nul | findstr /I /C:"FALSE" >nul 2>&1
if not errorlevel 1 (
    echo [OK] config.ini already contains mainMem.useNamedFile = "FALSE".
) else (
    >>"%VMWARE_CONFIG%" echo mainMem.useNamedFile = "FALSE"
    echo [OK] Added mainMem.useNamedFile = "FALSE" to config.ini.
)
exit /b


:enable_memfile
set "VMWARE_CONFIG=%ProgramData%\VMware\VMware Workstation\config.ini"
set "VMWARE_CONFIG_TMP=%TEMP%\vmware_config_no_memfile.tmp"

if not exist "%VMWARE_CONFIG%" (
    echo [WARN] VMware config.ini was not found: %VMWARE_CONFIG%
    exit /b
)

findstr /I /C:"mainMem.useNamedFile" "%VMWARE_CONFIG%" >nul 2>&1
if errorlevel 1 (
    echo [OK] config.ini already has no mainMem.useNamedFile entry.
    exit /b
)

findstr /I /V /C:"mainMem.useNamedFile" "%VMWARE_CONFIG%" >"%VMWARE_CONFIG_TMP%" 2>&1
if not exist "%VMWARE_CONFIG_TMP%" (
    echo [WARN] Could not process config.ini.
    exit /b
)

move /Y "%VMWARE_CONFIG_TMP%" "%VMWARE_CONFIG%" >nul 2>&1
if errorlevel 1 (
    echo [WARN] Could not replace config.ini after removing the Memfile setting.
) else (
    echo [OK] Removed mainMem.useNamedFile from config.ini.
)
if exist "%VMWARE_CONFIG_TMP%" del /q "%VMWARE_CONFIG_TMP%" >nul 2>&1
exit /b


:: ============================================================
:: SCOREBOARD CONTROL
:: ============================================================

:show_scoreboard_status
set "VMWARE_CONFIG=%ProgramData%\VMware\VMware Workstation\config.ini"
if not exist "%VMWARE_CONFIG%" (
    echo [MISSING] %VMWARE_CONFIG%
    exit /b
)

findstr /I /C:"vmx.scoreboard.enabled" "%VMWARE_CONFIG%" 2>nul | findstr /I /C:"FALSE" >nul 2>&1
if not errorlevel 1 (
    echo [DISABLED] Scoreboard is disabled globally in config.ini.
) else (
    echo [ENABLED] Scoreboard is not disabled globally in config.ini.
)
exit /b


:disable_scoreboard
set "VMWARE_CONFIG=%ProgramData%\VMware\VMware Workstation\config.ini"
if not exist "%VMWARE_CONFIG%" (
    echo [WARN] VMware config.ini was not found: %VMWARE_CONFIG%
    exit /b
)

findstr /I /C:"vmx.scoreboard.enabled" "%VMWARE_CONFIG%" 2>nul | findstr /I /C:"FALSE" >nul 2>&1
if not errorlevel 1 (
    echo [OK] config.ini already contains vmx.scoreboard.enabled = "FALSE".
) else (
    >>"%VMWARE_CONFIG%" echo vmx.scoreboard.enabled = "FALSE"
    echo [OK] Added vmx.scoreboard.enabled = "FALSE" to config.ini.
)
exit /b


:enable_scoreboard
set "VMWARE_CONFIG=%ProgramData%\VMware\VMware Workstation\config.ini"
set "VMWARE_CONFIG_TMP=%TEMP%\vmware_config_no_scoreboard.tmp"

if not exist "%VMWARE_CONFIG%" (
    echo [WARN] VMware config.ini was not found: %VMWARE_CONFIG%
    exit /b
)

findstr /I /C:"vmx.scoreboard.enabled" "%VMWARE_CONFIG%" >nul 2>&1
if errorlevel 1 (
    echo [OK] config.ini already has no vmx.scoreboard.enabled entry.
    exit /b
)

findstr /I /V /C:"vmx.scoreboard.enabled" "%VMWARE_CONFIG%" >"%VMWARE_CONFIG_TMP%" 2>&1
if not exist "%VMWARE_CONFIG_TMP%" (
    echo [WARN] Could not process config.ini.
    exit /b
)

move /Y "%VMWARE_CONFIG_TMP%" "%VMWARE_CONFIG%" >nul 2>&1
if errorlevel 1 (
    echo [WARN] Could not replace config.ini after removing the Scoreboard setting.
) else (
    echo [OK] Removed vmx.scoreboard.enabled from config.ini.
)
if exist "%VMWARE_CONFIG_TMP%" del /q "%VMWARE_CONFIG_TMP%" >nul 2>&1
exit /b


:: ============================================================
:: LOGGING CONTROL
:: ============================================================

:show_logs_status
set "VMWARE_CONFIG=%ProgramData%\VMware\VMware Workstation\config.ini"
set "VMWARE_LOG_REG=HKLM\SOFTWARE\VMware, Inc."
set "VMNETDHCP_LOG_REG=HKLM\SYSTEM\ControlSet001\Services\VMnetDHCP\Parameters"
set "VMWARE_USB_CONFIG=%ProgramData%\VMware\VMware USB Arbitration Service\config.ini"

if not exist "%VMWARE_CONFIG%" (
    echo [MISSING] %VMWARE_CONFIG%
    echo.
) else (
    findstr /I /R /C:"^[ ]*logging[ ]*=[ ]*\"FALSE\"[ ]*$" "%VMWARE_CONFIG%" >nul 2>&1
    if not errorlevel 1 (
        echo [DISABLED] Virtual machine logs are disabled globally in config.ini.
    ) else (
        echo [ENABLED] Virtual machine logs are not disabled globally in config.ini.
    )
)

findstr /I /R /C:"^[ ]*log\.fileLevel[ ]*=[ ]*\"NONE\"[ ]*$" "%VMWARE_CONFIG%" >nul 2>&1
if errorlevel 2 (
    echo [ERROR] Could not read VMware UI log setting in config.ini.
) else if errorlevel 1 (
    echo [ENABLED] VMware UI log level is not set to NONE.
) else (
    echo [DISABLED] VMware UI log level is NONE.
)

findstr /I /R /C:"^[ ]*mks\.sandbox\.log\.disableSandboxLogging[ ]*=[ ]*\"TRUE\"[ ]*$" "%VMWARE_CONFIG%" >nul 2>&1
if errorlevel 2 (
    echo [ERROR] Could not read MKS sandbox log setting in config.ini.
) else if errorlevel 1 (
    echo [ENABLED] MKS sandbox logging is enabled.
) else (
    echo [DISABLED] MKS sandbox logging is disabled ^(mksSandbox.log^).
)

reg query "%VMWARE_LOG_REG%" /v LogLevel >"%TEMP%\vmware_loglevel.txt" 2>&1
if errorlevel 1 (
    echo [ENABLED] vminst.log is enabled ^(LogLevel value does not exist^).
) else (
    set "VMWARE_LOGLEVEL="
    for /f "tokens=3" %%A in ('findstr /I /C:"LogLevel" "%TEMP%\vmware_loglevel.txt"') do set "VMWARE_LOGLEVEL=%%A"
    if /I "!VMWARE_LOGLEVEL!"=="0x0" (
        echo [DISABLED] vminst.log is disabled ^(LogLevel = 0^).
    ) else if "!VMWARE_LOGLEVEL!"=="0" (
        echo [DISABLED] vminst.log is disabled ^(LogLevel = 0^).
    ) else (
        echo [ENABLED] vminst.log is enabled ^(LogLevel = !VMWARE_LOGLEVEL!^).
    )
)
del /q "%TEMP%\vmware_loglevel.txt" >nul 2>&1

reg query "%VMNETDHCP_LOG_REG%" /v LogLevel >"%TEMP%\vmware_vmnetdhcp_loglevel.txt" 2>&1
if errorlevel 1 (
    echo [DEFAULT] VMnetDHCP LogLevel does not exist.
) else (
    set "VMNETDHCP_LOGLEVEL="
    for /f "tokens=3" %%A in ('findstr /I /C:"LogLevel" "%TEMP%\vmware_vmnetdhcp_loglevel.txt"') do set "VMNETDHCP_LOGLEVEL=%%A"
    if /I "!VMNETDHCP_LOGLEVEL!"=="0x0" (
        echo [DISABLED] VMnetDHCP logging marker is present ^(LogLevel = 0^).
    ) else if "!VMNETDHCP_LOGLEVEL!"=="0" (
        echo [DISABLED] VMnetDHCP logging marker is present ^(LogLevel = 0^).
    ) else (
        echo [INFO] VMnetDHCP LogLevel exists with value !VMNETDHCP_LOGLEVEL!.
    )
)
del /q "%TEMP%\vmware_vmnetdhcp_loglevel.txt" >nul 2>&1

if not exist "%VMWARE_USB_CONFIG%" (
    echo [ENABLED] VMware USB Arbitration logging override is not configured.
) else (
    findstr /I /C:"usbarb.log.fileName = NUL" "%VMWARE_USB_CONFIG%" >nul 2>&1
    if errorlevel 1 (
        echo [ENABLED] VMware USB Arbitration log is not redirected to NUL.
    ) else (
        echo [DISABLED] VMware USB Arbitration log is redirected to NUL.
    )
)

exit /b


:disable_vmware_logs
set "VMWARE_CONFIG=%ProgramData%\VMware\VMware Workstation\config.ini"
set "VMWARE_LOG_REG=HKLM\SOFTWARE\VMware, Inc."
set "VMNETDHCP_LOG_REG=HKLM\SYSTEM\ControlSet001\Services\VMnetDHCP\Parameters"
set "VMWARE_USB_CONFIG=%ProgramData%\VMware\VMware USB Arbitration Service\config.ini"

if not exist "%VMWARE_CONFIG%" (
    echo [WARN] VMware config.ini was not found: %VMWARE_CONFIG%
) else (
    findstr /I /R /C:"^[ ]*logging[ ]*=[ ]*\"FALSE\"[ ]*$" "%VMWARE_CONFIG%" >nul 2>&1
    if errorlevel 1 (
        >>"%VMWARE_CONFIG%" echo logging = "FALSE"
        echo [OK] Added logging = "FALSE" to config.ini.
    ) else (
        echo [OK] config.ini already contains logging = "FALSE".
    )
)

if exist "%VMWARE_CONFIG%" (
    findstr /I /R /C:"^[ ]*log\.fileLevel[ ]*=[ ]*\"NONE\"[ ]*$" "%VMWARE_CONFIG%" >nul 2>&1
    if errorlevel 1 (
        >>"%VMWARE_CONFIG%" echo log.fileLevel = "NONE"
        echo [OK] Added log.fileLevel = "NONE" to config.ini.
    ) else (
        echo [OK] config.ini already contains log.fileLevel = "NONE".
    )
)

if exist "%VMWARE_CONFIG%" (
    findstr /I /R /C:"^[ ]*mks\.sandbox\.log\.disableSandboxLogging[ ]*=[ ]*\"TRUE\"[ ]*$" "%VMWARE_CONFIG%" >nul 2>&1
    if errorlevel 1 (
        >>"%VMWARE_CONFIG%" echo mks.sandbox.log.disableSandboxLogging = "TRUE"
        echo [OK] Added mks.sandbox.log.disableSandboxLogging = "TRUE" to config.ini.
    ) else (
        echo [OK] config.ini already contains mks.sandbox.log.disableSandboxLogging = "TRUE".
    )
)

if not exist "%VMWARE_USB_CONFIG%" (
    mkdir "%ProgramData%\VMware\VMware USB Arbitration Service" >nul 2>&1
    >"%VMWARE_USB_CONFIG%" echo usbarb.log.fileName = NUL
    if exist "%VMWARE_USB_CONFIG%" (
        echo [OK] Created VMware USB Arbitration config.ini with usbarb.log.fileName = NUL.
    ) else (
        echo [WARN] Could not create VMware USB Arbitration config.ini.
    )
) else (
    findstr /I /R /C:"^[ ]*usbarb\.log\.fileName[ ]*=[ ]*NUL[ ]*$" "%VMWARE_USB_CONFIG%" >nul 2>&1
    if errorlevel 1 (
        >>"%VMWARE_USB_CONFIG%" echo usbarb.log.fileName = NUL
        echo [OK] Added usbarb.log.fileName = NUL to USB Arbitration config.ini.
    ) else (
        echo [OK] USB Arbitration config.ini already contains usbarb.log.fileName = NUL.
    )
)

reg add "%VMWARE_LOG_REG%" /v LogLevel /t REG_DWORD /d 0 /f >nul 2>&1
if errorlevel 1 (
    echo [WARN] Could not set HKLM\SOFTWARE\VMware, Inc.\LogLevel to 0.
) else (
    echo [OK] vminst.log disabled ^(LogLevel = 0^).
)

reg add "%VMNETDHCP_LOG_REG%" /v LogLevel /t REG_DWORD /d 0 /f >nul 2>&1
if errorlevel 1 (
    echo [WARN] Could not set VMnetDHCP LogLevel to 0.
) else (
    echo [OK] VMnetDHCP LogLevel set to 0.
)
exit /b


:enable_vmware_logs
set "VMWARE_CONFIG=%ProgramData%\VMware\VMware Workstation\config.ini"
set "VMWARE_LOG_REG=HKLM\SOFTWARE\VMware, Inc."
set "VMNETDHCP_LOG_REG=HKLM\SYSTEM\ControlSet001\Services\VMnetDHCP\Parameters"
set "VMWARE_USB_CONFIG=%ProgramData%\VMware\VMware USB Arbitration Service\config.ini"

if not exist "%VMWARE_CONFIG%" (
    echo [WARN] VMware config.ini was not found: %VMWARE_CONFIG%
) else (
    set "VMWARE_CONFIG_TMP=%TEMP%\vmware_config_no_logging.tmp"
    findstr /I /R /V /C:"^[ ]*logging[ ]*=[ ]*\"FALSE\"[ ]*$" "%VMWARE_CONFIG%" >"%VMWARE_CONFIG_TMP%" 2>&1
    move /Y "%VMWARE_CONFIG_TMP%" "%VMWARE_CONFIG%" >nul 2>&1
    if errorlevel 1 (
        echo [WARN] Could not remove logging = "FALSE" from config.ini.
    ) else (
        echo [OK] Removed logging = "FALSE" from config.ini.
    )
    if exist "%VMWARE_CONFIG_TMP%" del /q "%VMWARE_CONFIG_TMP%" >nul 2>&1

    set "VMWARE_CONFIG_TMP=%TEMP%\vmware_config_no_loglevel.tmp"
    findstr /I /R /V /C:"^[ ]*log\.fileLevel[ ]*=[ ]*\"NONE\"[ ]*$" "%VMWARE_CONFIG%" >"%VMWARE_CONFIG_TMP%" 2>&1
    move /Y "%VMWARE_CONFIG_TMP%" "%VMWARE_CONFIG%" >nul 2>&1
    if errorlevel 1 (
        echo [WARN] Could not remove log.fileLevel = "NONE" from config.ini.
    ) else (
        echo [OK] Removed log.fileLevel = "NONE" from config.ini.
    )
    if exist "%VMWARE_CONFIG_TMP%" del /q "%VMWARE_CONFIG_TMP%" >nul 2>&1

    set "VMWARE_CONFIG_TMP=%TEMP%\vmware_config_no_mks_sandbox.tmp"
    findstr /I /R /V /C:"^[ ]*mks\.sandbox\.log\.disableSandboxLogging[ ]*=[ ]*\"TRUE\"[ ]*$" "%VMWARE_CONFIG%" >"%VMWARE_CONFIG_TMP%" 2>&1
    move /Y "%VMWARE_CONFIG_TMP%" "%VMWARE_CONFIG%" >nul 2>&1
    if errorlevel 1 (
        echo [WARN] Could not remove mks.sandbox.log.disableSandboxLogging = "TRUE" from config.ini.
    ) else (
        echo [OK] Removed mks.sandbox.log.disableSandboxLogging = "TRUE" from config.ini.
    )
    if exist "%VMWARE_CONFIG_TMP%" del /q "%VMWARE_CONFIG_TMP%" >nul 2>&1
)

if not exist "%VMWARE_USB_CONFIG%" (
    echo [OK] VMware USB Arbitration config.ini is already absent.
) else (
    set "VMWARE_USB_TMP=%TEMP%\vmware_usbarb_no_nul.tmp"
    findstr /I /R /V /C:"^[ ]*usbarb\.log\.fileName[ ]*=[ ]*NUL[ ]*$" "%VMWARE_USB_CONFIG%" >"%VMWARE_USB_TMP%" 2>&1
    move /Y "%VMWARE_USB_TMP%" "%VMWARE_USB_CONFIG%" >nul 2>&1
    if errorlevel 1 (
        echo [WARN] Could not remove usbarb.log.fileName = NUL from USB Arbitration config.ini.
    ) else (
        echo [OK] Removed usbarb.log.fileName = NUL from USB Arbitration config.ini.
    )
    if exist "%VMWARE_USB_TMP%" del /q "%VMWARE_USB_TMP%" >nul 2>&1
)

reg delete "%VMWARE_LOG_REG%" /v LogLevel /f >nul 2>&1
if errorlevel 1 (
    reg query "%VMWARE_LOG_REG%" /v LogLevel >nul 2>&1
    if errorlevel 1 (
        echo [OK] vminst.log LogLevel is already absent.
    ) else (
        echo [WARN] Could not delete vminst.log LogLevel.
    )
) else (
    echo [OK] Removed vminst.log LogLevel ^(default is enabled^).
)

reg delete "%VMNETDHCP_LOG_REG%" /v LogLevel /f >nul 2>&1
if errorlevel 1 (
    reg query "%VMNETDHCP_LOG_REG%" /v LogLevel >nul 2>&1
    if errorlevel 1 (
        echo [OK] VMnetDHCP LogLevel is already absent.
    ) else (
        echo [WARN] Could not delete VMnetDHCP LogLevel.
    )
) else (
    echo [OK] Removed VMnetDHCP LogLevel.
)
exit /b


:: ============================================================
:: GENERIC SERVICE CONTROL
:: ============================================================

:service_action
set "ACTION=%~1"
set "SERVICE_NAME=%~2"
set "FRIENDLY_NAME=%~3"
set "STATE="

sc query "%SERVICE_NAME%" >nul 2>&1 || (
    echo [SKIP] !FRIENDLY_NAME! - not installed on this system.
    exit /b
)

for /f "tokens=4" %%S in ('sc query "%SERVICE_NAME%" ^| findstr /R /C:"STATE *:"') do set "STATE=%%S"

if /I "%ACTION%"=="start" if /I "!STATE!"=="RUNNING" (
    echo [OK] !FRIENDLY_NAME! is already running.
    exit /b
)

if /I "%ACTION%"=="stop" if /I "!STATE!"=="STOPPED" (
    echo [OK] !FRIENDLY_NAME! is already stopped.
    exit /b
)

sc %ACTION% "%SERVICE_NAME%" >nul 2>&1

if errorlevel 1 (
    if /I "%ACTION%"=="start" (
        echo [WARN] Could not start !FRIENDLY_NAME!.
    ) else (
        echo [WARN] Could not stop !FRIENDLY_NAME!.
    )
) else (
    if /I "%ACTION%"=="start" (
        echo [OK] Started !FRIENDLY_NAME!.
    ) else (
        echo [OK] Stopped !FRIENDLY_NAME!.
    )
)

exit /b


:: ============================================================
:: CHECK FOR RUNNING VM
:: ============================================================

:is_vm_running
tasklist /FI "IMAGENAME eq vmware-vmx.exe" 2>nul | find /I "vmware-vmx.exe" >nul
exit /b


:: ============================================================
:: CHECK FOR VM USB USAGE
:: ============================================================

:is_vm_usb_in_use
set "STATE="

sc query "vmusb" >nul 2>&1 || exit /b 1

for /f "tokens=4" %%S in ('sc query "vmusb" ^| findstr /R /C:"STATE *:"') do set "STATE=%%S"

if /I "!STATE!"=="RUNNING" exit /b 0

exit /b 1


:: ============================================================
:: PRINT SERVICE STATUS
:: ============================================================

:print_status
set "SERVICE_NAME=%~1"
set "FRIENDLY_NAME=%~2"
set "STATE=UNKNOWN"

sc query "%SERVICE_NAME%" >nul 2>&1 || (
    echo [MISSING] !FRIENDLY_NAME! ^(%SERVICE_NAME%^)
    exit /b
)

for /f "tokens=4" %%S in ('sc query "%SERVICE_NAME%" ^| findstr /R /C:"STATE *:"') do set "STATE=%%S"

echo [!STATE!] !FRIENDLY_NAME! ^(%SERVICE_NAME%^)
exit /b


:: ============================================================
:: PAUSE
:: ============================================================

:show_network_adapter_status
set "NET_ID=%~1"
set "NET_NAME=%~2"
pnputil /enum-devices /instanceid "%NET_ID%" >"%TEMP%\vmware_net_status.txt" 2>&1
if errorlevel 1 (
    echo [WARN] %NET_NAME% device was not found: %NET_ID%
    del /q "%TEMP%\vmware_net_status.txt" >nul 2>&1
    exit /b 1
)
findstr /I /C:"Disabled" "%TEMP%\vmware_net_status.txt" >nul 2>&1
if not errorlevel 1 (
    echo [DISABLED] %NET_NAME% ^(%NET_ID%^)
) else (
    echo [ENABLED]  %NET_NAME% ^(%NET_ID%^)
)
del /q "%TEMP%\vmware_net_status.txt" >nul 2>&1
exit /b 0

:set_network_adapter_state
set "NET_ID=%~1"
set "NET_NAME=%~2"
set "NET_ACTION=%~3"
pnputil /enum-devices /instanceid "%NET_ID%" >nul 2>&1
if errorlevel 1 (
    echo [WARN] Could not find %NET_NAME% ^(%NET_ID%^) .
    exit /b 1
)
if /I "%NET_ACTION%"=="disable" (
    pnputil /disable-device "%NET_ID%" >nul
) else (
    pnputil /enable-device "%NET_ID%" >nul
)
if errorlevel 1 (
    echo [WARN] Could not %NET_ACTION% %NET_NAME% ^(%NET_ID%^) .
) else (
    echo [OK] %NET_NAME% %NET_ACTION%d.
)
exit /b 0

:wait_key
echo.
pause
exit /b


:: ============================================================
:: EXIT
:: ============================================================

:end
endlocal
exit /b
