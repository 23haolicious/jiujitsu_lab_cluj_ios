$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) { throw 'Flutter nu este in PATH.' }
# Generate Android scaffolding with the installed Flutter SDK, without overwriting app source.
$temp = Join-Path ([System.IO.Path]::GetTempPath()) ('mma_gym_' + [guid]::NewGuid().ToString('N'))
flutter create --platforms=android --org com.mmagym --project-name app $temp
if ($LASTEXITCODE -ne 0) { throw 'flutter create failed' }
if (-not (Test-Path android)) { Copy-Item (Join-Path $temp 'android') . -Recurse }
foreach ($f in @('.metadata','.gitignore')) { if (-not (Test-Path $f)) { Copy-Item (Join-Path $temp $f) . } }
Remove-Item $temp -Recurse -Force
$manifest = 'android/app/src/main/AndroidManifest.xml'
$text = Get-Content $manifest -Raw
if ($text -notmatch 'android.permission.CAMERA') {
  $text = $text.Replace('<application', '<uses-permission android:name="android.permission.CAMERA"/><uses-permission android:name="android.permission.INTERNET"/><application')
}
if ($text -notmatch 'login-callback') {
  $text = $text.Replace('</activity>', '<intent-filter><action android:name="android.intent.action.VIEW"/><category android:name="android.intent.category.DEFAULT"/><category android:name="android.intent.category.BROWSABLE"/><data android:scheme="com.mmagym.app" android:host="login-callback"/></intent-filter></activity>')
}
Set-Content $manifest $text -Encoding UTF8
flutter pub get
if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed' }
flutter analyze
