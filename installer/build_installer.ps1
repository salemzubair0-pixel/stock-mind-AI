param(
    [switch]$SkipFlutterBuild
)

$ErrorActionPreference = 'Stop'
$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

if (-not $SkipFlutterBuild) {
    Write-Host 'Building Flutter Windows Release...' -ForegroundColor Cyan
    flutter build windows --release
    if ($LASTEXITCODE -ne 0) {
        throw "flutter build windows --release failed with exit code $LASTEXITCODE"
    }
}

$ReleaseDir = Join-Path $ProjectRoot 'build\windows\x64\runner\Release'
if (-not (Test-Path (Join-Path $ReleaseDir 'stockmind_ai.exe'))) {
    throw "Release build not found at $ReleaseDir"
}

# Stage Microsoft VC++ 2015-2022 CRT runtime DLLs for app-local deployment
$RedistDest = Join-Path $PSScriptRoot 'redist'
New-Item -ItemType Directory -Force -Path $RedistDest | Out-Null

$CrtSource = Get-ChildItem -Path @(
    'C:\Program Files\Microsoft Visual Studio\2022\*\VC\Redist\MSVC\*\x64\Microsoft.VC143.CRT',
    'C:\Program Files (x86)\Microsoft Visual Studio\2022\*\VC\Redist\MSVC\*\x64\Microsoft.VC143.CRT'
) -Directory -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | Select-Object -First 1

if ($CrtSource) {
    $NeededDlls = @(
        'concrt140.dll',
        'msvcp140.dll',
        'msvcp140_1.dll',
        'msvcp140_2.dll',
        'msvcp140_atomic_wait.dll',
        'msvcp140_codecvt_ids.dll',
        'vccorlib140.dll',
        'vcruntime140.dll',
        'vcruntime140_1.dll',
        'vcruntime140_threads.dll'
    )
    foreach ($dll in $NeededDlls) {
        $srcFile = Join-Path $CrtSource.FullName $dll
        if (Test-Path $srcFile) {
            Copy-Item -Path $srcFile -Destination (Join-Path $RedistDest $dll) -Force
        }
    }
    Write-Host "Staged VC++ CRT DLLs from $($CrtSource.FullName)" -ForegroundColor Green
} else {
    Write-Warning 'VC++ CRT redistributable directory not found; installer will assume VC++ Redistributable is installed on target PCs.'
}

$IsccPath = @(
    'C:\Program Files (x86)\Inno Setup 6\ISCC.exe',
    'C:\Program Files\Inno Setup 6\ISCC.exe'
) | Where-Object { Test-Path $_ } | Select-Object -First 1

if (-not $IsccPath) {
    throw 'Inno Setup 6 (ISCC.exe) was not found.'
}

$IssPath = Join-Path $PSScriptRoot 'stockmind_ai.iss'
Write-Host "Compiling installer with $IsccPath..." -ForegroundColor Cyan
& $IsccPath $IssPath
if ($LASTEXITCODE -ne 0) {
    throw "ISCC.exe failed with exit code $LASTEXITCODE"
}

$InstallerExe = Join-Path $ProjectRoot 'dist\StockMind_AI_Setup_v1.0.0.exe'
if (-not (Test-Path $InstallerExe)) {
    throw "Expected installer was not created at $InstallerExe"
}

$Hash = (Get-FileHash -Path $InstallerExe -Algorithm SHA256).Hash
$ShaFile = "$InstallerExe.sha256"
"$Hash  StockMind_AI_Setup_v1.0.0.exe" | Set-Content -Path $ShaFile -Encoding ASCII

$SizeMb = [Math]::Round((Get-Item $InstallerExe).Length / 1MB, 2)
Write-Host "Created: $InstallerExe ($SizeMb MB)" -ForegroundColor Green
Write-Host "SHA-256: $Hash" -ForegroundColor Green
