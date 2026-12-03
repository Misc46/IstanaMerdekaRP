$ErrorActionPreference = "Stop"
$env:Path = "$env:USERPROFILE\.rokit\bin;$env:USERPROFILE\.local\bin;$env:Path"

Write-Host "=== 1. STYLUA FORMAT CHECK ==="
stylua --check src tools tests
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "=== 2. SELENE LINT ==="
selene src
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "=== 3. LUNE UNIT TESTS ==="
lune run tests/run_tests.luau
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "=== 4. ROJO BUILD BASE PLACE ==="
rojo build default.project.json -o build/base.rbxl
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "=== 5. LUNE WORLD & VEHICLE BAKER ==="
lune run tools/build_world.luau
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "=== 6. VERIFY DIST PLACE ==="
lune run tools/verify_place.luau
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "=== ALL CHECKS PASSED ==="
