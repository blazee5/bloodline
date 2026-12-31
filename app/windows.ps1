$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
blood build -o bloodline.exe
if ($LASTEXITCODE) { exit $LASTEXITCODE }
$version = (Select-String -Path package.blood -Pattern '^\s*version: "([^"]+)"').Matches[0].Groups[1].Value
$name = "bloodline-$version-windows-x86_64.zip"
Compress-Archive -Force -Path bloodline.exe, LICENSE -DestinationPath $name
Write-Output $name
