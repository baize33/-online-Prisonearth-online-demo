$ErrorActionPreference = "Stop"

$root = Resolve-Path (Join-Path $PSScriptRoot "..")
$distRoot = Join-Path $root "dist"
$packageDir = Join-Path $distRoot "dijiu-online-win"
$exePath = Join-Path $distRoot "DijiuOnline-demo.exe"
$sedPath = Join-Path $distRoot "dijiu-online.sed"

if (Test-Path $packageDir) {
  Remove-Item $packageDir -Recurse -Force
}
New-Item -ItemType Directory -Force $packageDir | Out-Null
New-Item -ItemType Directory -Force (Join-Path $packageDir "icons") | Out-Null
New-Item -ItemType Directory -Force (Join-Path $packageDir "tests") | Out-Null

$files = @(
  "app.js",
  "characters.js",
  "index.html",
  "manifest.webmanifest",
  "package.json",
  "server.mjs",
  "styles.css",
  "sw.js",
  "icons\app-icon.svg"
)

foreach ($file in $files) {
  $source = Join-Path $root $file
  $target = Join-Path $packageDir $file
  Copy-Item $source $target -Force
}

$nodePath = (Get-Command node.exe).Source
Copy-Item $nodePath (Join-Path $packageDir "node.exe") -Force

@"
@echo off
cd /d "%~dp0"
set PORT=4173
start "Dijiu Online Server" /min "%~dp0node.exe" "%~dp0server.mjs"
timeout /t 1 /nobreak >nul
start "" "http://localhost:4173/?demo=gui-demo-1"
"@ | Set-Content -Encoding ASCII (Join-Path $packageDir "start.cmd")

@"
[Version]
Class=IEXPRESS
SEDVersion=3
[Options]
PackagePurpose=InstallApp
ShowInstallProgramWindow=0
HideExtractAnimation=1
UseLongFileName=1
InsideCompressed=0
CAB_FixedSize=0
CAB_ResvCodeSigning=0
RebootMode=N
InstallPrompt=
DisplayLicense=
FinishMessage=
TargetName=$exePath
FriendlyName=地囚 Online Demo
AppLaunched=start.cmd
PostInstallCmd=<None>
AdminQuietInstCmd=
UserQuietInstCmd=
SourceFiles=SourceFiles
[SourceFiles]
SourceFiles0=$packageDir\
[SourceFiles0]
app.js=
characters.js=
index.html=
manifest.webmanifest=
package.json=
server.mjs=
styles.css=
sw.js=
node.exe=
start.cmd=
icons\app-icon.svg=
"@ | Set-Content -Encoding ASCII $sedPath

iexpress.exe /N /Q $sedPath

for ($attempt = 0; $attempt -lt 20 -and !(Test-Path $exePath); $attempt++) {
  Start-Sleep -Milliseconds 500
}

if (!(Test-Path $exePath)) {
  throw "EXE build failed: $exePath was not created."
}

Write-Host "Built $exePath"
