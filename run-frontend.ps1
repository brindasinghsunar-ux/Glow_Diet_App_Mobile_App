$ErrorActionPreference = 'Stop'
$frontendPath = Join-Path $PSScriptRoot 'frontend'

if (-not (Test-Path (Join-Path $frontendPath 'pubspec.yaml'))) {
    throw "Flutter project not found at '$frontendPath'."
}

Push-Location $frontendPath
try {
    & flutter pub get
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }

    & flutter run -d chrome
    exit $LASTEXITCODE
}
finally {
    Pop-Location
}
