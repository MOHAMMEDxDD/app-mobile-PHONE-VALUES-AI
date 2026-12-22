# Run once from the mobile/ folder (PowerShell):  .\setup_android.ps1
# Generates the Android project with YOUR installed Flutter, then enables HTTP to the backend.
$ErrorActionPreference = "Stop"
if (-not (Test-Path "android")) {
  flutter create . --platforms=android --project-name phonevalue_ai --org ma.phonevalue
}
$manifest = "android\app\src\main\AndroidManifest.xml"
$xml = Get-Content $manifest -Raw
if ($xml -notmatch "android.permission.INTERNET") {
  $xml = $xml -replace "<application", "<uses-permission android:name=`"android.permission.INTERNET`"/>`n    <application"
}
if ($xml -notmatch "usesCleartextTraffic") {
  $xml = $xml -replace "<application", "<application android:usesCleartextTraffic=`"true`""
}
Set-Content $manifest $xml
flutter pub get
Write-Host "Done. Run:  flutter run   (phone connected by USB, USB debugging ON)"
