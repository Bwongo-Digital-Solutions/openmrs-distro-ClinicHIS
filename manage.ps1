[CmdletBinding()]
param(
    [Parameter(Position=0)][string]$Command = "menu",
    [Parameter(Position=1)][string]$Argument
)
$ErrorActionPreference = "Stop"
Set-Location -LiteralPath $PSScriptRoot

function Invoke-Compose {
    param([string[]]$ComposeArgs)
    & docker compose @ComposeArgs
    if ($LASTEXITCODE -ne 0) { throw "docker compose failed (exit $LASTEXITCODE)." }
}
function Invoke-SslCompose {
    param([string[]]$ComposeArgs)
    & docker compose -f docker-compose.yml -f docker-compose.override.yml -f docker-compose.ssl.yml @ComposeArgs
    if ($LASTEXITCODE -ne 0) { throw "SSL docker compose failed (exit $LASTEXITCODE)." }
}
function Build-Stack { Write-Host "[INFO] Building images..."; Invoke-Compose @("build"); Write-Host "[OK] Build completed." }
function Start-Stack { Invoke-Compose @("up","-d"); Write-Host "[OK] ClinicHIS started." }
function Build-Start { Invoke-Compose @("up","-d","--build"); Write-Host "[OK] ClinicHIS built and started." }
function Rebuild-Stack { Invoke-Compose @("up","-d","--build","--force-recreate"); Write-Host "[OK] ClinicHIS rebuilt and recreated." }
function Stop-Stack { Invoke-Compose @("stop"); Write-Host "[OK] Containers stopped; volumes preserved." }
function Restart-Stack { Invoke-Compose @("restart"); Write-Host "[OK] Containers restarted." }
function Show-Logs([bool]$Follow=$false, [string]$Service="") {
    $a = @("logs","--tail=100")
    if ($Follow) { $a += "-f" }
    if ($Service) { $a += $Service }
    Invoke-Compose $a
}
function Open-Shell([string]$Service) {
    if ($Service -notin @("db","backend","frontend","gateway")) { throw "Usage: .\manage.ps1 shell <db|backend|frontend|gateway>" }
    Invoke-Compose @("exec",$Service,"sh")
}
function Start-Ssl {
    if (-not (Test-Path "docker-compose.ssl.yml")) { throw "docker-compose.ssl.yml is missing." }
    Invoke-SslCompose @("up","-d","--build")
    Write-Host "[OK] SSL stack started."
}
function Stop-Ssl {
    if (-not (Test-Path "docker-compose.ssl.yml")) { throw "docker-compose.ssl.yml is missing." }
    Invoke-SslCompose @("stop")
    Write-Host "[OK] SSL stack stopped; volumes preserved."
}
function Clean-Stack {
    Write-Warning "This removes containers and networks but preserves named data volumes."
    $confirm = Read-Host "Continue? [y/N]"
    if ($confirm -match '^[Yy]$') { Invoke-Compose @("down"); Write-Host "[OK] Containers removed; data volumes preserved." }
    else { Write-Host "Cancelled." }
}
function Show-Help {
@"
ClinicHIS Docker manager

Usage: .\manage.ps1 [command] [argument]
  menu                 Interactive menu (default)
  build                Build frontend, backend and gateway
  start                Start the stack
  build-start          Build and start
  rebuild              Rebuild and recreate
  stop                 Stop containers
  restart              Restart containers
  logs [-f] [service]  Show logs
  status               Show container status
  shell <service>      Open shell (db, backend, frontend, gateway)
  start-ssl            Start with SSL
  stop-ssl             Stop SSL stack
  clean                Remove containers; preserve named data volumes
  help                 Show help

Development mode is unavailable (no docker-compose.dev.yml).
Push/tag and destructive volume/image cleanup are intentionally omitted.
"@
}
function Show-Menu {
    while ($true) {
        Write-Host ""
        Write-Host "ClinicHIS - Docker Management"
        Write-Host " 1) Build images"
        Write-Host " 2) Start containers"
        Write-Host " 3) Build and start"
        Write-Host " 4) Rebuild and recreate"
        Write-Host " 5) Stop containers"
        Write-Host " 6) Restart containers"
        Write-Host " 7) Container status"
        Write-Host " 8) View logs"
        Write-Host " 9) Follow logs"
        Write-Host "10) Shell access"
        Write-Host "11) Start with SSL"
        Write-Host "12) Stop SSL stack"
        Write-Host "13) Clean containers (preserve data)"
        Write-Host " 0) Exit"
        $choice = Read-Host "Select"
        switch ($choice) {
            "1" { Build-Stack }
            "2" { Start-Stack }
            "3" { Build-Start }
            "4" { Rebuild-Stack }
            "5" { Stop-Stack }
            "6" { Restart-Stack }
            "7" { Invoke-Compose @("ps") }
            "8" { Show-Logs }
            "9" { Show-Logs $true }
            "10" { $svc = Read-Host "Service (db/backend/frontend/gateway)"; Open-Shell $svc }
            "11" { Start-Ssl }
            "12" { Stop-Ssl }
            "13" { Clean-Stack }
            "0" { return }
            default { Write-Warning "Invalid selection." }
        }
    }
}
try {
    if (-not (Get-Command docker -ErrorAction SilentlyContinue)) { throw "Docker is not installed or not in PATH." }
    if (-not (Test-Path "docker-compose.yml")) { throw "Run this script from the ClinicHIS repository." }
    switch ($Command.ToLowerInvariant()) {
        "menu" { Show-Menu }
        "-i" { Show-Menu }
        "build" { Build-Stack }
        "start" { Start-Stack }
        "build-start" { Build-Start }
        "rebuild" { Rebuild-Stack }
        "stop" { Stop-Stack }
        "restart" { Restart-Stack }
        "logs" {
            $follow = ($Argument -eq "-f" -or $Argument -eq "--follow")
            $service = if ($follow) { "" } else { $Argument }
            Show-Logs $follow $service
        }
        "status" { Invoke-Compose @("ps") }
        "shell" { Open-Shell $Argument }
        "start-ssl" { Start-Ssl }
        "stop-ssl" { Stop-Ssl }
        "clean" { Clean-Stack }
        "help" { Show-Help }
        "-h" { Show-Help }
        "--help" { Show-Help }
        "dev" { throw "Development mode is unavailable: docker-compose.dev.yml is not present." }
        "dev-logs" { throw "Development mode is unavailable: docker-compose.dev.yml is not present." }
        "stop-dev" { throw "Development mode is unavailable: docker-compose.dev.yml is not present." }
        "push" { throw "Image push is omitted because Compose uses upstream OpenMRS image names." }
        "tag" { throw "Image tagging is omitted because Compose uses upstream OpenMRS image names." }
        "clean-volumes" { throw "Destructive volume cleanup is intentionally not provided." }
        "clean-all" { throw "Destructive image/volume cleanup is intentionally not provided." }
        default { Show-Help; throw "Unknown command: $Command" }
    }
} catch {
    Write-Error $_
    exit 1
}
