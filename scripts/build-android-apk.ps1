$ErrorActionPreference = "Stop"

$root = Resolve-Path (Join-Path $PSScriptRoot "..")
$androidRoot = Join-Path $root "android-demo"
$toolsRoot = Join-Path $root ".tools\android"
$jdkRoot = Join-Path $root ".tools\jdk"
$sdkRoot = Join-Path $toolsRoot "sdk"
$buildTools = Join-Path $sdkRoot "build-tools\35.0.0"
$platformJar = Join-Path $sdkRoot "platforms\android-35\android.jar"
$distRoot = Join-Path $root "dist"
$workRoot = Join-Path $distRoot "android-build"
$assetsRoot = Join-Path $androidRoot "assets\www"
$unsignedApk = Join-Path $workRoot "unsigned.apk"
$alignedApk = Join-Path $workRoot "aligned.apk"
$apkPath = Join-Path $distRoot "DijiuOnline-demo.apk"
$keyStore = Join-Path $workRoot "debug.keystore"

$java = Join-Path $jdkRoot "bin\java.exe"
$javac = Join-Path $jdkRoot "bin\javac.exe"
$jar = Join-Path $jdkRoot "bin\jar.exe"
$aapt2 = Join-Path $buildTools "aapt2.exe"
$d8 = Join-Path $buildTools "d8.bat"
$zipalign = Join-Path $buildTools "zipalign.exe"
$apksigner = Join-Path $buildTools "apksigner.bat"

foreach ($required in @($java, $javac, $jar, $aapt2, $d8, $zipalign, $apksigner, $platformJar)) {
  if (!(Test-Path $required)) {
    throw "Missing Android build dependency: $required. Run scripts\setup-android-tools.ps1 first."
  }
}

$env:JAVA_HOME = $jdkRoot
$env:PATH = "$(Join-Path $jdkRoot "bin");$env:PATH"

if (Test-Path $workRoot) {
  Remove-Item $workRoot -Recurse -Force
}
if (Test-Path $assetsRoot) {
  Remove-Item $assetsRoot -Recurse -Force
}
New-Item -ItemType Directory -Force $workRoot | Out-Null
New-Item -ItemType Directory -Force $assetsRoot | Out-Null
New-Item -ItemType Directory -Force $distRoot | Out-Null

foreach ($file in @("index.html", "styles.css", "app.js", "characters.js", "manifest.webmanifest", "sw.js")) {
  Copy-Item (Join-Path $root $file) (Join-Path $assetsRoot $file) -Force
}
New-Item -ItemType Directory -Force (Join-Path $assetsRoot "icons") | Out-Null
Copy-Item (Join-Path $root "icons\app-icon.svg") (Join-Path $assetsRoot "icons\app-icon.svg") -Force

& $aapt2 compile --dir (Join-Path $androidRoot "res") -o (Join-Path $workRoot "compiled.zip")
& $aapt2 link `
  -o $unsignedApk `
  -I $platformJar `
  --manifest (Join-Path $androidRoot "AndroidManifest.xml") `
  -A (Join-Path $androidRoot "assets") `
  --java (Join-Path $workRoot "r") `
  --min-sdk-version 23 `
  --target-sdk-version 35 `
  (Join-Path $workRoot "compiled.zip")

$classOut = Join-Path $workRoot "classes"
New-Item -ItemType Directory -Force $classOut | Out-Null
& $javac -encoding UTF-8 -source 1.8 -target 1.8 -bootclasspath $platformJar -d $classOut (Join-Path $androidRoot "src\com\dijiu\online\MainActivity.java")
if ($LASTEXITCODE -ne 0) { throw "javac failed" }
& $d8 --lib $platformJar --output $workRoot (Join-Path $classOut "com\dijiu\online\MainActivity.class")
if ($LASTEXITCODE -ne 0) { throw "d8 failed" }

Push-Location $workRoot
try {
  & $jar uf $unsignedApk classes.dex
} finally {
  Pop-Location
}

$assetZipRoot = Join-Path $workRoot "asset-zip-root"
$assetZipWww = Join-Path $assetZipRoot "assets\www"
New-Item -ItemType Directory -Force $assetZipWww | Out-Null
Copy-Item (Join-Path $assetsRoot "*") $assetZipWww -Recurse -Force
Push-Location $assetZipRoot
try {
  Get-ChildItem "assets\www" -Recurse -File | ForEach-Object {
    $entry = $_.FullName.Substring($assetZipRoot.Length + 1)
    & $jar uf $unsignedApk $entry
  }
} finally {
  Pop-Location
}

& $zipalign -f 4 $unsignedApk $alignedApk

& keytool -genkeypair `
  -keystore $keyStore `
  -storepass android `
  -keypass android `
  -alias dijiu-demo `
  -keyalg RSA `
  -keysize 2048 `
  -validity 10000 `
  -dname "CN=Dijiu Online Demo,O=Dijiu,C=CN"

& $apksigner sign --ks $keyStore --ks-pass pass:android --key-pass pass:android --out $apkPath $alignedApk
& $apksigner verify $apkPath

Write-Host "Built $apkPath"
