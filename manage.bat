@echo off
setlocal EnableExtensions
cd /d "%~dp0"
if not exist docker-compose.yml (
  echo [ERROR] Run this script from the ClinicHIS repository.
  exit /b 1
)
where docker >nul 2>nul || (echo [ERROR] Docker is not installed or not in PATH.& exit /b 1)

set "CMD=%~1"
set "ARG=%~2"
if "%CMD%"=="" set "CMD=menu"

if /i "%CMD%"=="menu" goto menu
if /i "%CMD%"=="build" goto build
if /i "%CMD%"=="start" goto start
if /i "%CMD%"=="build-start" goto build_start
if /i "%CMD%"=="rebuild" goto build_start
if /i "%CMD%"=="stop" goto stop
if /i "%CMD%"=="restart" goto restart
if /i "%CMD%"=="logs" goto logs
if /i "%CMD%"=="status" goto status
if /i "%CMD%"=="shell" goto shell
if /i "%CMD%"=="start-ssl" goto start_ssl
if /i "%CMD%"=="stop-ssl" goto stop_ssl
if /i "%CMD%"=="clean" goto clean
if /i "%CMD%"=="help" goto help
if /i "%CMD%"=="-h" goto help
if /i "%CMD%"=="--help" goto help
if /i "%CMD%"=="dev" goto unsupported_dev
if /i "%CMD%"=="dev-logs" goto unsupported_dev
if /i "%CMD%"=="stop-dev" goto unsupported_dev
if /i "%CMD%"=="push" goto unsupported_push
if /i "%CMD%"=="tag" goto unsupported_push
if /i "%CMD%"=="clean-volumes" goto unsafe
if /i "%CMD%"=="clean-all" goto unsafe
echo [ERROR] Unknown command: %CMD%
goto help

:build
echo [INFO] Building images...
docker compose build
if errorlevel 1 exit /b 1
echo [OK] Build completed.
goto end

:start
echo [INFO] Starting ClinicHIS...
docker compose up -d
if errorlevel 1 exit /b 1
echo [OK] ClinicHIS started.
goto end

:build_start
echo [INFO] Building and starting ClinicHIS...
docker compose up -d --build --force-recreate
if errorlevel 1 exit /b 1
echo [OK] ClinicHIS built and started.
goto end

:stop
docker compose stop
if errorlevel 1 exit /b 1
echo [OK] Containers stopped; volumes preserved.
goto end

:restart
docker compose restart
if errorlevel 1 exit /b 1
echo [OK] Containers restarted.
goto end

:logs
if /i "%ARG%"=="-f" (
  docker compose logs --tail=100 -f
) else if not "%ARG%"=="" (
  docker compose logs --tail=100 %ARG%
) else (
  docker compose logs --tail=100
)
goto end

:status
docker compose ps
goto end

:shell
if "%ARG%"=="" (
  echo Usage: manage.bat shell ^<db^|backend^|frontend^|gateway^>
  exit /b 1
)
if /i not "%ARG%"=="db" if /i not "%ARG%"=="backend" if /i not "%ARG%"=="frontend" if /i not "%ARG%"=="gateway" (
  echo [ERROR] Unknown service: %ARG%
  exit /b 1
)
docker compose exec %ARG% sh
goto end

:start_ssl
if not exist docker-compose.ssl.yml (echo [ERROR] docker-compose.ssl.yml is missing.& exit /b 1)
docker compose -f docker-compose.yml -f docker-compose.override.yml -f docker-compose.ssl.yml up -d --build
if errorlevel 1 exit /b 1
echo [OK] SSL stack started.
goto end

:stop_ssl
if not exist docker-compose.ssl.yml (echo [ERROR] docker-compose.ssl.yml is missing.& exit /b 1)
docker compose -f docker-compose.yml -f docker-compose.override.yml -f docker-compose.ssl.yml stop
if errorlevel 1 exit /b 1
echo [OK] SSL stack stopped; volumes preserved.
goto end

:clean
echo [WARNING] This removes containers and networks but preserves named data volumes.
set /p CONFIRM="Continue? [y/N] "
if /i not "%CONFIRM%"=="y" goto end
docker compose down
if errorlevel 1 exit /b 1
echo [OK] Containers removed; data volumes preserved.
goto end

:unsupported_dev
echo [ERROR] Development mode is unavailable: docker-compose.dev.yml is not present.
exit /b 1

:unsupported_push
echo [ERROR] Push/tag is omitted because Compose uses upstream OpenMRS image names.
exit /b 1

:unsafe
echo [ERROR] Destructive volume/image cleanup is intentionally not provided.
exit /b 1

:help
echo ClinicHIS Docker manager
echo.
echo Usage: manage.bat [command] [argument]
echo   menu                 Interactive menu (default)
echo   build                Build frontend, backend and gateway
echo   start                Start the stack
echo   build-start          Build and start
echo   rebuild              Rebuild and recreate
echo   stop                 Stop containers
echo   restart              Restart containers
echo   logs [-f] [service]  Show logs
echo   status               Show container status
echo   shell ^<service^>      Open shell (db, backend, frontend, gateway)
echo   start-ssl            Start with SSL
echo   stop-ssl             Stop SSL stack
echo   clean                Remove containers; preserve named data volumes
echo.
echo Development mode is unavailable (no docker-compose.dev.yml).
echo Push/tag and destructive volume/image cleanup are omitted.
goto end

:menu
cls
echo ClinicHIS - Docker Management
echo  1^) Build images
echo  2^) Start containers
echo  3^) Build and start
echo  4^) Stop containers
echo  5^) Restart containers
echo  6^) Container status
echo  7^) View logs
echo  8^) Follow logs
echo  9^) Shell access
echo 10^) Start with SSL
echo 11^) Stop SSL stack
echo 12^) Clean containers (preserve data)
echo  0^) Exit
set /p CHOICE="Select: "
if "%CHOICE%"=="0" goto end
if "%CHOICE%"=="1" (set "CMD=build"& goto dispatch)
if "%CHOICE%"=="2" (set "CMD=start"& goto dispatch)
if "%CHOICE%"=="3" (set "CMD=build-start"& goto dispatch)
if "%CHOICE%"=="4" (set "CMD=stop"& goto dispatch)
if "%CHOICE%"=="5" (set "CMD=restart"& goto dispatch)
if "%CHOICE%"=="6" (set "CMD=status"& goto dispatch)
if "%CHOICE%"=="7" (set "CMD=logs"& set "ARG="& goto dispatch)
if "%CHOICE%"=="8" (set "CMD=logs"& set "ARG=-f"& goto dispatch)
if "%CHOICE%"=="9" (set /p ARG="Service (db/backend/frontend/gateway): "& set "CMD=shell"& goto dispatch)
if "%CHOICE%"=="10" (set "CMD=start-ssl"& goto dispatch)
if "%CHOICE%"=="11" (set "CMD=stop-ssl"& goto dispatch)
if "%CHOICE%"=="12" (set "CMD=clean"& goto dispatch)
echo Invalid selection.
pause
goto menu

:dispatch
call "%~f0" %CMD% %ARG%
if errorlevel 1 echo [ERROR] Command failed.
pause
goto menu

:end
endlocal
