# One command, short output: format + analyze + test.
Set-Location (Join-Path $PSScriptRoot "..")
dart format lib test | Out-Null
Write-Host "== analyze =="
flutter analyze --no-pub --fatal-infos 2>&1 | Select-Object -Last 40
$a = $LASTEXITCODE
Write-Host "== test =="
flutter test --no-pub --reporter expanded 2>&1 | Select-Object -Last 25
$t = $LASTEXITCODE
if ($a -eq 0 -and $t -eq 0) { Write-Host "CHECK: PASS"; exit 0 } else { Write-Host "CHECK: FAIL (analyze=$a test=$t)"; exit 1 }
