[CmdletBinding()]
param(
    [string]$RomPath,
    [string]$OutputDirectory,
    [string]$ExistingBuild,
    [ValidateRange(1,16)][int]$Jobs = 2,
    [switch]$PrepareOnly,
    [switch]$CheckOnly
)
$ErrorActionPreference = 'Stop'
if (!$OutputDirectory) { $OutputDirectory = Join-Path $PSScriptRoot 'build\SonicRush' }
if ($env:OS -ne 'Windows_NT' -or $env:PROCESSOR_ARCHITECTURE -ne 'AMD64') {
    throw 'Build Sonic Rush with 64-bit PowerShell on Windows x64.'
}
if (($PrepareOnly -and $CheckOnly) -or ($ExistingBuild -and ($PrepareOnly -or $CheckOnly))) {
    throw 'Choose just one of CheckOnly, PrepareOnly, or ExistingBuild.'
}
if (!$RomPath) {
    Add-Type -AssemblyName System.Windows.Forms
    $dialog = New-Object Windows.Forms.OpenFileDialog
    $dialog.Title = 'Select your Sonic Rush (USA) cartridge dump'
    $dialog.Filter = 'Nintendo DS ROM (*.nds)|*.nds'
    try {
        if ($dialog.ShowDialog() -ne 'OK') { Write-Host 'Build canceled.'; return }
        $RomPath = $dialog.FileName
    } finally { $dialog.Dispose() }
}
function Get-LocalDigest([string]$Path,[string]$Algorithm) {
    $stream=[IO.File]::OpenRead($Path)
    try {
        $hasher=if ($Algorithm -eq 'SHA1') { [Security.Cryptography.SHA1]::Create() } else { [Security.Cryptography.SHA256]::Create() }
        try { ([BitConverter]::ToString($hasher.ComputeHash($stream))).Replace('-','') }
        finally { $hasher.Dispose() }
    } finally { $stream.Dispose() }
}
$ProgressPreference = 'SilentlyContinue'
$rom=Get-Item -LiteralPath $RomPath
if ($rom -isnot [IO.FileInfo] -or $rom.Extension -ine '.nds' -or $rom.Length -ne 67108864 -or (Get-LocalDigest $rom.FullName SHA1) -cne 'BC617530BB9B6E4179F2E54D7816C38676812DDE') {
    throw 'Unsupported ROM. This native Windows build currently supports only Sonic Rush (USA), revision 0.'
}
if ($CheckOnly) { Write-Host 'Verified: Sonic Rush (USA), revision 0.'; return }
$destination = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputDirectory)
if (!$PrepareOnly -and (Test-Path -LiteralPath $destination)) {
    throw "Output folder already exists: $destination. Use your existing build or choose a new -OutputDirectory."
}
function Export-SonicGame([string]$sourceDir,[string]$targetDir) {
    $sourceDir = (Get-Item -LiteralPath $sourceDir -ErrorAction Stop).FullName
    $files = 'SonicRush.exe','SDL3.dll','game.toml'
    foreach ($name in $files) {
        if (!(Test-Path -LiteralPath (Join-Path $sourceDir $name) -PathType Leaf)) { throw "Missing $name in $sourceDir." }
    }
    $parent = Split-Path -Parent $targetDir
    $null = [IO.Directory]::CreateDirectory($parent)
    $staging = Join-Path $parent ('.sonic-build-' + [guid]::NewGuid().ToString('N'))
    $null = New-Item -ItemType Directory -Path $staging
    foreach ($name in $files) {
        Copy-Item -LiteralPath (Join-Path $sourceDir $name) -Destination (Join-Path $staging $name)
    }
    $exe = Join-Path $staging 'SonicRush.exe'
    $check = Start-Process -FilePath $exe -ArgumentList ('--check-rom "'+$rom.FullName+'"') -WorkingDirectory $staging -WindowStyle Hidden -Wait -PassThru
    if ($check.ExitCode -ne 0) { throw "The exported executable did not accept your ROM (exit $($check.ExitCode)). No final folder was created." }
    [IO.Directory]::Move($staging,$targetDir)
    Write-Host "Build ready. Open: $(Join-Path $targetDir 'SonicRush.exe')"
}
if ($ExistingBuild) { Export-SonicGame $ExistingBuild $destination; return }

$root=Join-Path $env:LOCALAPPDATA 'SonicRushTJS\native-7719d80'
# Reuse pinned archives and tools on PCs that tested the earlier beta.
$legacyRoot=Join-Path $env:LOCALAPPDATA 'TJS-DS-Launcher\native-7719d80'
if ((Test-Path -LiteralPath (Join-Path $legacyRoot 'downloads') -PathType Container) -and !(Test-Path -LiteralPath $root)) { $root=$legacyRoot }
$cache=Join-Path $root 'downloads'
$deps=Join-Path $root 'tools'
$work=Join-Path $root ('build-'+[guid]::NewGuid().ToString('N').Substring(0,8))
New-Item -ItemType Directory -Force -Path $cache,$deps | Out-Null
function Get-Pinned([string]$Name,[string]$Url,[string]$Sha) {
    $file=Join-Path $cache $Name
    if ((Test-Path -LiteralPath $file -PathType Leaf) -and (Get-LocalDigest $file SHA256) -ceq $Sha) { return $file }
    Write-Host "Downloading and verifying $Name"
    $temp="$file.$([guid]::NewGuid().ToString('N')).partial"
    Invoke-WebRequest -UseBasicParsing -Uri $Url -OutFile $temp
    if ((Get-LocalDigest $temp SHA256) -cne $Sha) {
        Remove-Item -LiteralPath $temp
        throw "The download checksum for $Name did not match. The build was stopped."
    }
    Move-Item -LiteralPath $temp -Destination $file -Force
    $file
}
function Expand-Checked([string]$Archive,[string]$Name,[string]$Expected) {
    $out=Join-Path $deps $Name
    if (Test-Path -LiteralPath (Join-Path $out $Expected) -PathType Leaf) { return $out }
    if (Test-Path -LiteralPath $out) { throw "Incomplete tool directory: $out. Rename it before retrying." }
    $stage=New-Item -ItemType Directory -Path "$out-$([guid]::NewGuid().ToString('N').Substring(0,8))"
    if ($Archive.EndsWith('.zip')) {
        Expand-Archive -LiteralPath $Archive -DestinationPath $stage.FullName
    } else {
        & (Join-Path $env:SystemRoot 'System32\tar.exe') -xf $Archive -C $stage.FullName
        if ($LASTEXITCODE -ne 0) { throw "Unable to extract $Archive with Windows tar." }
    }
    if (!(Test-Path -LiteralPath (Join-Path $stage.FullName $Expected) -PathType Leaf)) { throw "Missing $Expected after extraction." }
    Move-Item -LiteralPath $stage.FullName -Destination $out
    $out
}
$sourceZip=Get-Pinned 'rush05-recomp-7719d803715a71ace02a83cddddbb4483956abb1.zip' 'https://codeload.github.com/Fantasy003/rush05-recomp/zip/7719d803715a71ace02a83cddddbb4483956abb1' 'DA03C108D7DE439DF16129C8149AAAE2AF01A445943A32441ACEA912E4D94DD5'
$source=Join-Path (Expand-Checked $sourceZip 'source' 'rush05-recomp-7719d803715a71ace02a83cddddbb4483956abb1\scripts\build_windows.py') 'rush05-recomp-7719d803715a71ace02a83cddddbb4483956abb1'
$pythonZip=Get-Pinned 'python-3.13.14-embed-amd64.zip' 'https://www.python.org/ftp/python/3.13.14/python-3.13.14-embed-amd64.zip' '90B4E5B9898B72D744650524BFF92377C367F44BD5FBD09E3148656C080AD907'
$python=Join-Path (Expand-Checked $pythonZip 'python' 'python.exe') 'python.exe'
$gitZip=Get-Pinned 'MinGit-2.56.1.2-64-bit.zip' 'https://github.com/git-for-windows/git/releases/download/v2.56.1.windows.2/MinGit-2.56.1.2-64-bit.zip' 'E9A9CAD9BE796C049D2BF709AADB728D85615011675B8E0C67548BDA66F30D28'
$git=Join-Path (Expand-Checked $gitZip 'git' 'cmd\git.exe') 'cmd'
$w64=Get-Pinned 'w64devkit-x64-2.11.0.7z.exe' 'https://github.com/skeeto/w64devkit/releases/download/v2.11.0/w64devkit-x64-2.11.0.7z.exe' '54C2BB9962E8A30C8270E34C5EFC3D5FEE579F53087FA7D435B95FBBA2AF7B2B'
$toolchain=Join-Path (Expand-Checked $w64 'compiler' 'w64devkit\bin\cmake.exe') 'w64devkit'
$analysis=Get-Pinned 'rushrecomp-3068839d2291b019d7728100f6305765de1972f8.zip' 'https://codeload.github.com/Tekkra-Pi/rushrecomp/zip/3068839d2291b019d7728100f6305765de1972f8' '4D1128B0C6405CDEBB50CFE0C2DC49DC7A9AD78F13A58FE51E4F1D76EEF757BF'
$config=Join-Path (Expand-Checked $analysis 'arm-config' 'rushrecomp-3068839d2291b019d7728100f6305765de1972f8\ndsrecomp_title\configs\arm9.toml') 'rushrecomp-3068839d2291b019d7728100f6305765de1972f8\ndsrecomp_title\configs'
$toml=Get-Pinned 'toml.hpp' 'https://raw.githubusercontent.com/marzer/tomlplusplus/v3.4.0/toml.hpp' '6B5172AD4DD6519AEC67B919181FA7A38A2234131E5B2AFA232DFE444819783E'
$null=Get-Pinned 'ndsrecomp-f6f136774f43093cd9f60cf3794f82495fb3da2b.zip' 'https://codeload.github.com/RetroPortingToolKit/ndsrecomp/zip/f6f136774f43093cd9f60cf3794f82495fb3da2b' '1FF153D565871F9A3EABFA738861440328B9BE89A962C08221DD7F9F5C8CDFA9'
$null=Get-Pinned 'arm-recomp-core-705e71b8aff3ad64fe78f77c3c94bd93158554dd.zip' 'https://codeload.github.com/mstan/arm-recomp-core/zip/705e71b8aff3ad64fe78f77c3c94bd93158554dd' '7C015E15481A75903FE56F936421ECA308F1CDE80128A6E0B49539ABEF9568D9'
$null=Get-Pinned 'recomp-ui-01bff9477e6847b2281260f0a9526a85e45b8ba2.zip' 'https://codeload.github.com/RetroPortingToolKit/recomp-ui/zip/01bff9477e6847b2281260f0a9526a85e45b8ba2' '1A4828B0E9DA48A2547C0725D0E93B61E6E8C449574AB7572AF1CB67F48DB415'
$null=Get-Pinned 'SDL3-devel-3.4.20-mingw.zip' 'https://github.com/libsdl-org/SDL/releases/download/release-3.4.20/SDL3-devel-3.4.20-mingw.zip' '5D321D3D2D499CFABAD3023921E4B56BBEC03558060F4E195CE626D200126442'
$env:PATH="$git;$env:PATH"
& (Join-Path $git 'git.exe') --version
if ($LASTEXITCODE -ne 0) { throw 'Portable Git did not start.' }
& $python --version
if ($LASTEXITCODE -ne 0) { throw 'Portable Python did not start.' }
if ($PrepareOnly) { Write-Host 'All build inputs verified and staged.'; return }
& $python (Join-Path $source 'scripts\build_windows.py') --rom $rom.FullName --archives $cache --rush-config-dir $config --toml-header $toml --toolchain $toolchain --work-dir $work --jobs $Jobs
if ($LASTEXITCODE -ne 0) { throw "The Windows build failed. Build folder: $work" }
Export-SonicGame (Join-Path $work 'SonicRush') $destination
