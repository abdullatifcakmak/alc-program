# ALC Software kurulum dosyasını oluşturur.
#   1. app\pubspec.yaml'daki sürümü okur.
#   2. Sürüm derlemesini alır (flutter build windows --release; ilk deneme düşerse bir kez daha dener).
#   3. Inno Setup ile kurulum\cikti\ALC-Software-Kurulum-<sürüm>.exe dosyasını üretir.
#
# Kullanım (depo kökünden):  powershell -ExecutionPolicy Bypass -File kurulum\kurulum_olustur.ps1
# Derleme zaten alınmışsa:   ... -File kurulum\kurulum_olustur.ps1 -DerlemeyiAtla
param(
    [switch]$DerlemeyiAtla,
    [string]$Iscc = ''
)

$ErrorActionPreference = 'Stop'
$kurulum = $PSScriptRoot
$app = Join-Path (Split-Path $kurulum -Parent) 'app'

$satir = Select-String -Path (Join-Path $app 'pubspec.yaml') -Pattern '^version:\s*([0-9]+\.[0-9]+\.[0-9]+)' | Select-Object -First 1
if (-not $satir) { throw 'pubspec.yaml içinde sürüm bulunamadı.' }
$surum = $satir.Matches[0].Groups[1].Value
Write-Host "Sürüm: $surum"

if (-not $DerlemeyiAtla) {
    Push-Location $app
    try {
        flutter build windows --release
        if ($LASTEXITCODE -ne 0) {
            # flutter test'ten sonraki ilk derleme bazen ephemeral dosyalar eksik diye düşer; ikincisi geçer.
            Write-Host 'Derleme düştü, bir kez daha deneniyor...'
            flutter build windows --release
            if ($LASTEXITCODE -ne 0) { throw 'flutter build windows başarısız.' }
        }
    } finally {
        Pop-Location
    }
}

$exe = Join-Path $app 'build\windows\x64\runner\Release\alc_program.exe'
if (-not (Test-Path $exe)) { throw "Sürüm derlemesi yok: $exe" }

if (-not $Iscc) {
    $adaylar = @(
        (Join-Path $env:LOCALAPPDATA 'Programs\Inno Setup 6\ISCC.exe'),
        (Join-Path ${env:ProgramFiles(x86)} 'Inno Setup 6\ISCC.exe'),
        (Join-Path $env:ProgramFiles 'Inno Setup 6\ISCC.exe')
    )
    $Iscc = $adaylar | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
}
if (-not $Iscc) { throw 'Inno Setup 6 bulunamadı. Kur: winget install JRSoftware.InnoSetup' }

& $Iscc "/DSurum=$surum" (Join-Path $kurulum 'alc_software.iss')
if ($LASTEXITCODE -ne 0) { throw 'Inno Setup derlemesi başarısız.' }

$cikti = Join-Path $kurulum "cikti\ALC-Software-Kurulum-$surum.exe"
Write-Host "Hazır: $cikti"
