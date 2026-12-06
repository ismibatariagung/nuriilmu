# Membangun NurIlmu untuk Windows: versi rilis, ZIP portabel, dan installer.
# Jalankan dari folder proyek:  powershell -ExecutionPolicy Bypass -File tool\build_windows.ps1
# Syarat: Visual Studio / Build Tools dengan workload "Desktop development with C++".
# Installer dibuat hanya bila Inno Setup 6 terpasang.

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

# Versi dari pubspec.yaml (mis. "1.0.0+1" -> "1.0.0")
$versionLine = Select-String -Path pubspec.yaml -Pattern '^version:\s*(\S+)' | Select-Object -First 1
$version = ($versionLine.Matches[0].Groups[1].Value -split '\+')[0]
Write-Host "== NurIlmu $version untuk Windows ==" -ForegroundColor Green

flutter build windows --release
if ($LASTEXITCODE -ne 0) { throw 'flutter build windows gagal' }

$release = Join-Path $root 'build\windows\x64\runner\Release'

# Sertakan Visual C++ Runtime agar berjalan di laptop yang belum memilikinya.
foreach ($dll in 'msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll') {
    $src = Join-Path $env:WINDIR "System32\$dll"
    if (Test-Path $src) { Copy-Item $src $release -Force } else { Write-Warning "$dll tidak ditemukan" }
}

# ZIP portabel (cukup diekstrak lalu jalankan nurilmu.exe)
$outDir = Join-Path $root 'build\windows\installer'
New-Item -ItemType Directory -Force $outDir | Out-Null
$zip = Join-Path $outDir "NurIlmu-$version-portabel.zip"
if (Test-Path $zip) { Remove-Item $zip -Force }
Compress-Archive -Path (Join-Path $release '*') -DestinationPath $zip
Write-Host "ZIP portabel : $zip"

# Installer (Inno Setup 6 atau 7). Lokasi bisa dipaksa lewat variabel $env:ISCC.
$kandidat = @()
if ($env:ISCC) { $kandidat += $env:ISCC }
$cmd = Get-Command ISCC.exe -ErrorAction SilentlyContinue
if ($cmd) { $kandidat += $cmd.Source }
$dasar = @(${env:ProgramFiles(x86)}, $env:ProgramFiles, "$env:LOCALAPPDATA\Programs") +
    (Get-PSDrive -PSProvider FileSystem | ForEach-Object { $_.Root })
foreach ($d in $dasar) {
    foreach ($v in '7', '6') { if ($d) { $kandidat += Join-Path $d "Inno Setup $v\ISCC.exe" } }
}
$iscc = $kandidat | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
if ($iscc) {
    Write-Host "Inno Setup   : $iscc"
    & $iscc "/DAppVersion=$version" (Join-Path $root 'windows\installer\nurilmu.iss')
    if ($LASTEXITCODE -ne 0) { throw 'Inno Setup gagal membuat installer' }
    Write-Host "Installer    : $(Join-Path $outDir "NurIlmu-Setup-$version.exe")"
} else {
    Write-Warning 'Inno Setup tidak ditemukan; hanya ZIP portabel yang dibuat.'
}
