$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ProjectRoot

Write-Host "===============================================" -ForegroundColor Cyan
Write-Host " FixTrack - Repair dan Run untuk Windows" -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan

# Gunakan Pub Cache pada drive yang sama dengan project. Ini mencegah error:
# "this and base files have different roots" pada Kotlin incremental cache.
$DriveRoot = (Get-Item $ProjectRoot).PSDrive.Root
$LocalPubCache = Join-Path $DriveRoot "FlutterPubCache"
$env:PUB_CACHE = $LocalPubCache
[Environment]::SetEnvironmentVariable("PUB_CACHE", $LocalPubCache, "User")
New-Item -ItemType Directory -Force -Path $LocalPubCache | Out-Null
Write-Host "PUB_CACHE: $LocalPubCache" -ForegroundColor Green

# Hentikan daemon Gradle sebelum membersihkan file yang mungkin terkunci.
if (Test-Path ".\android\gradlew.bat") {
    Push-Location ".\android"
    try {
        & .\gradlew.bat --stop 2>$null
    } catch {
        Write-Host "Tidak ada Gradle daemon aktif." -ForegroundColor DarkGray
    }
    Pop-Location
}

# Hentikan proses compiler/build yang sering mengunci .cxx dan cache Kotlin.
$BuildProcesses = @("java", "javaw", "kotlin-daemon", "gradle", "cmake", "ninja")
foreach ($ProcessName in $BuildProcesses) {
    Get-Process -Name $ProcessName -ErrorAction SilentlyContinue |
        Stop-Process -Force -ErrorAction SilentlyContinue
}
Start-Sleep -Seconds 2

# Bersihkan hasil build dan metadata dependency lama.
$ProjectCaches = @(
    ".\build",
    ".\.dart_tool",
    ".\.gradle",
    ".\android\.gradle",
    ".\android\app\build",
    ".\pubspec.lock"
)
foreach ($Cache in $ProjectCaches) {
    if (Test-Path $Cache) {
        Remove-Item -Recurse -Force $Cache -ErrorAction SilentlyContinue
    }
}

# Bersihkan cache CMake JNI lama pada Pub Cache global, bila masih ada.
$OldJniCxx = Join-Path $env:LOCALAPPDATA "Pub\Cache\hosted\pub.dev\jni-1.0.0\android\.cxx"
if (Test-Path $OldJniCxx) {
    Remove-Item -Recurse -Force $OldJniCxx -ErrorAction SilentlyContinue
}

Write-Host "Membersihkan project Flutter..." -ForegroundColor Yellow
& flutter clean
if ($LASTEXITCODE -ne 0) { throw "flutter clean gagal." }

Write-Host "Mengambil dependency yang sudah dikunci..." -ForegroundColor Yellow
& flutter pub get
if ($LASTEXITCODE -ne 0) { throw "flutter pub get gagal." }

Write-Host "Menjalankan FixTrack..." -ForegroundColor Yellow
& flutter run
if ($LASTEXITCODE -ne 0) { throw "flutter run gagal." }
