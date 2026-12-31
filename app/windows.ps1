param([switch]$Test)
$ErrorActionPreference = 'Stop'

function Run {
    & $args[0] $args[1..$args.Count]
    if ($LASTEXITCODE) { throw "$args ended with $LASTEXITCODE" }
}

function Rewrite($file, $change) {
    $text = [IO.File]::ReadAllText($file)
    [IO.File]::WriteAllText($file, (& $change $text))
}

$root = Split-Path $PSScriptRoot
$work = Join-Path ([IO.Path]::GetTempPath()) "bloodline-$([IO.Path]::GetRandomFileName())"
$hash = (Select-String -Path "$root/package.lock" -Pattern 'name: "ui.desktop"' -Context 0, 6).Context.PostContext -match 'hash:' -replace '.*blake3:([0-9a-f]+).*', '$1'
Push-Location
try {
    New-Item -ItemType Directory "$work/desk" | Out-Null
    Set-Location $root
    Run blood pkg fetch
    $cache = if ($env:LOCALAPPDATA) { "$env:LOCALAPPDATA/blood/cache/v1/pkgs" } else { "$HOME/.cache/blood/v1/pkgs" }
    Copy-Item *.blood, package.lock, LICENSE, app $work -Recurse
    Copy-Item "$cache/$hash/*" "$work/desk" -Recurse
    Set-Location $work
    Get-ChildItem -Recurse -File | ForEach-Object { $_.IsReadOnly = $false }
    Remove-Item desk/*_tests.blood

    Rewrite "$work/desk/win/desktop_win.c" {
        $args[0].Replace("#include <wchar.h>`n", '').Replace("if (wmemchr(wpath, L'\0', wlen) != NULL) return false;", "for (size_t i = 0u; i < wlen; i++) if (wpath[i] == L'\0') return false;")
    }
    if ([IO.File]::ReadAllText("$work/desk/win/desktop_win.c") -match 'wmemchr|<wchar.h>') { throw 'desktop_win.c is not the one this script knows' }
    Get-ChildItem *.blood, desk/*.blood | ForEach-Object { Rewrite $_.FullName { $args[0].Replace('ui.desktop', 'desk') } }
    Rewrite "$work/package.blood" {
        $args[0].Replace('Dep { name: "desk", source: .Blood', 'Dep { name: "desk", source: .Path { path: "desk" }') -replace '(?m)^\s*toolchain:.*\n', ''
    }
    Rewrite "$work/desk/package.blood" { $args[0] -replace '(?m)^\s*toolchain:.*\n', '' }
    [IO.File]::WriteAllText("$work/workspace.blood", "Workspace {`n    members: [`".`", `"desk`"]`n    toolchain: `"0.0.28`"`n}`n")
    Run blood pkg lock
    if ($Test) {
        Run blood test
        return
    }
    $exe = if ($IsLinux -or $IsMacOS) { 'bloodline' } else { 'bloodline.exe' }
    Run blood build bloodline.main -o $exe
    Copy-Item $exe $root
    $version = (Select-String -Path package.blood -Pattern '^\s*version: "([^"]+)"').Matches[0].Groups[1].Value
    $name = "bloodline-$version-windows-x86_64.zip"
    Compress-Archive -Force -Path $exe, LICENSE, app/THIRD-PARTY.txt -DestinationPath "$root/$name"
    Write-Output $name
} finally {
    Pop-Location
    Remove-Item -Recurse -Force $work
}
