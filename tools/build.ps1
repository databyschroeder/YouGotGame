# Packages the game into export/.
#   powershell -File tools\build.ps1            Windows build
#   powershell -File tools\build.ps1 -Android   Android build (needs the Android SDK, Java, and Android export templates)
param(
    [string]$Godot = "C:\Users\jacki\AppData\Local\Godot\4.8\Godot_v4.8-stable_win64_console.exe",
    [switch]$Android
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$presets = Join-Path $root 'export_presets.cfg'

function Preset($n, $name, $platform, $path, $options) {
@"
[preset.$n]

name="$name"
platform="$platform"
runnable=true
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter=""
exclude_filter="tools/*, *.md"
export_path="$path"

[preset.$n.options]

$options

"@
}

if (-not (Test-Path $presets)) {
    $win = Preset 0 'Windows Desktop' 'Windows Desktop' 'export/windows/DistressCall.exe' @'
binary_format/embed_pck=true
binary_format/architecture="x86_64"
texture_format/s3tc_bptc=true
texture_format/etc2_astc=false
application/modify_resources=false
application/product_name="Distress Call"
codesign/enable=false
'@
    $droid = Preset 1 'Android' 'Android' 'export/android/DistressCall.apk' @'
gradle_build/use_gradle_build=false
architectures/arm64-v8a=true
package/unique_name="com.yougotgame.rescue"
package/name="Distress Call"
screen/immersive_mode=true
'@
    [IO.File]::WriteAllText($presets, $win + $droid)
}

if ($Android) {
    $dir = Join-Path $root 'export\android'
    $out = Join-Path $dir 'DistressCall.apk'
    $args2 = @('--headless', '--path', $root, '--export-debug', 'Android', $out)
} else {
    $dir = Join-Path $root 'export\windows'
    $out = Join-Path $dir 'DistressCall.exe'
    $args2 = @('--headless', '--path', $root, '--export-release', 'Windows Desktop', $out)
}
New-Item -ItemType Directory -Force $dir | Out-Null
New-Item -ItemType File -Force (Join-Path $root 'export\.gdignore') | Out-Null
if (Test-Path $out) { Remove-Item $out }
$ErrorActionPreference = 'Continue'
& $Godot @args2
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $out)) { throw "Export failed." }
$ErrorActionPreference = 'Stop'
if (-not $Android) {
    Copy-Item (Join-Path $root 'README.md') (Join-Path $dir 'How to play.md') -Force
    Remove-Item (Join-Path $dir 'YouGotGame.exe') -ErrorAction SilentlyContinue
    Remove-Item (Join-Path $root 'export\YouGotGame-windows.zip') -ErrorAction SilentlyContinue
    Compress-Archive -Path "$dir\*" -DestinationPath (Join-Path $root 'export\DistressCall-windows.zip') -Force
}
Write-Output "Built $out"
