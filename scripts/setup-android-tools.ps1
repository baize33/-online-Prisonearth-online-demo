$ErrorActionPreference = "Stop"

$root = Resolve-Path (Join-Path $PSScriptRoot "..")
$toolsRoot = Join-Path $root ".tools"
$downloadRoot = Join-Path $toolsRoot "downloads"
$jdkRoot = Join-Path $toolsRoot "jdk"
$androidRoot = Join-Path $toolsRoot "android"
$sdkRoot = Join-Path $androidRoot "sdk"
$cmdlineRoot = Join-Path $sdkRoot "cmdline-tools"
$latestCmdline = Join-Path $cmdlineRoot "latest"

New-Item -ItemType Directory -Force $downloadRoot | Out-Null
New-Item -ItemType Directory -Force $toolsRoot | Out-Null
New-Item -ItemType Directory -Force $sdkRoot | Out-Null

$jdkZip = Join-Path $downloadRoot "temurin17.zip"
$cmdlineZip = Join-Path $downloadRoot "android-commandlinetools.zip"

if (!(Test-Path $jdkRoot)) {
  Invoke-WebRequest `
    -Uri "https://api.adoptium.net/v3/binary/latest/17/ga/windows/x64/jdk/hotspot/normal/eclipse" `
    -OutFile $jdkZip
  Expand-Archive $jdkZip -DestinationPath $toolsRoot -Force
  $extractedJdk = Get-ChildItem $toolsRoot -Directory | Where-Object { $_.Name -like "jdk-17*" } | Select-Object -First 1
  if (!$extractedJdk) {
    throw "Could not find extracted JDK."
  }
  Rename-Item $extractedJdk.FullName $jdkRoot
}

if (!(Test-Path $latestCmdline)) {
  Invoke-WebRequest `
    -Uri "https://dl.google.com/android/repository/commandlinetools-win-11076708_latest.zip" `
    -OutFile $cmdlineZip
  Expand-Archive $cmdlineZip -DestinationPath $cmdlineRoot -Force
  $rawCmdline = Join-Path $cmdlineRoot "cmdline-tools"
  if (!(Test-Path $rawCmdline)) {
    throw "Could not find extracted Android command line tools."
  }
  Rename-Item $rawCmdline $latestCmdline
}

$env:JAVA_HOME = $jdkRoot
$env:ANDROID_SDK_ROOT = $sdkRoot
$sdkManager = Join-Path $latestCmdline "bin\sdkmanager.bat"

1..20 | ForEach-Object { "y" } | & $sdkManager --sdk_root=$sdkRoot --licenses

@("platform-tools", "platforms;android-35", "build-tools;35.0.0") | ForEach-Object {
  & $sdkManager --sdk_root=$sdkRoot $_
}

Write-Host "Android tools are ready in $toolsRoot"
