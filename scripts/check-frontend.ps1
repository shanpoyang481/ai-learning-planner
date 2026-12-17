$ErrorActionPreference = "Continue"

$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$files = Get-ChildItem -Path "entry/src/main/ets" -Recurse -Filter "*.ets" |
    ForEach-Object { $_.FullName.Replace((Get-Location).Path + "\", "") }

devecocli check arkts @files
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

devecocli build
exit $LASTEXITCODE
