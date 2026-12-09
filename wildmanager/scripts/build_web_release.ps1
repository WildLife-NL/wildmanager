# Web release build: version = builddatum (vYYYYMMDD), daarna flutter build web --release.
$ErrorActionPreference = "Stop"
& "$PSScriptRoot\set_version_to_date.ps1"
Set-Location $PSScriptRoot\..

$baseUrl = $env:DEV_BASE_URL
$cartoApiKey = $env:CARTO_API_KEY
if (Test-Path .env) {
  Get-Content .env | ForEach-Object {
    if ([string]::IsNullOrWhiteSpace($baseUrl) -and $_ -match '^\s*DEV_BASE_URL\s*=\s*(.+)$') {
      $baseUrl = $matches[1].Trim()
    }
    if ([string]::IsNullOrWhiteSpace($cartoApiKey) -and $_ -match '^\s*CARTO_API_KEY\s*=\s*(.+)$') {
      $cartoApiKey = $matches[1].Trim()
    }
  }
}
if ([string]::IsNullOrWhiteSpace($baseUrl)) {
  throw "DEV_BASE_URL ontbreekt in de omgeving en in .env"
}

$createdEnvFile = -not (Test-Path .env)
if ($createdEnvFile) {
  New-Item -ItemType File -Path .env | Out-Null
}

try {
  flutter build web --release "--dart-define=DEV_BASE_URL=$baseUrl" "--dart-define=CARTO_API_KEY=$cartoApiKey"
  if ($LASTEXITCODE -ne 0) {
    throw "Flutter web build failed with exit code $LASTEXITCODE"
  }
  Write-Host "Web release build done. API: $baseUrl"
}
finally {
  if ($createdEnvFile) {
    Remove-Item .env
  }
}
