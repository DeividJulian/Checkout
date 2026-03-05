param(
  [string]$PackageName = "com.example.checkout",
  [string]$OutputDir = "debug_db"
)

$projectRoot = Split-Path -Parent $PSScriptRoot
$fullOutputDir = Join-Path $projectRoot $OutputDir

if (-not (Test-Path $fullOutputDir)) {
  New-Item -Path $fullOutputDir -ItemType Directory | Out-Null
}

$dbPath = Join-Path $fullOutputDir "checkout.db"
$walPath = Join-Path $fullOutputDir "checkout.db-wal"
$shmPath = Join-Path $fullOutputDir "checkout.db-shm"

if (Test-Path $dbPath) { Remove-Item $dbPath -Force }
if (Test-Path $walPath) { Remove-Item $walPath -Force }
if (Test-Path $shmPath) { Remove-Item $shmPath -Force }

Write-Host "Copiando checkout.db..." -ForegroundColor Cyan
cmd /c "adb exec-out run-as $PackageName cat databases/checkout.db > `"$dbPath`""

Write-Host "Copiando checkout.db-wal (si existe)..." -ForegroundColor Cyan
cmd /c "adb exec-out run-as $PackageName cat databases/checkout.db-wal > `"$walPath`""

Write-Host "Copiando checkout.db-shm (si existe)..." -ForegroundColor Cyan
cmd /c "adb exec-out run-as $PackageName cat databases/checkout.db-shm > `"$shmPath`""

if (Test-Path $dbPath) {
  $dbSize = (Get-Item $dbPath).Length
  Write-Host "Base copiada en: $dbPath (bytes: $dbSize)" -ForegroundColor Green
  Write-Host "Abrela en DB Browser for SQLite o extension SQLite de VS Code." -ForegroundColor Green
} else {
  Write-Host "No se pudo copiar checkout.db." -ForegroundColor Yellow
  Write-Host "Verifica emulador encendido, app ejecutandose y al menos una compra guardada." -ForegroundColor Yellow
}
