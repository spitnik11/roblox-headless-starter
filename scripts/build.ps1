#Requires -Version 7.2
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Push-Location $root
try {
    & "$PSScriptRoot/setup.ps1"
    $bin = Join-Path $root '.tools'
    $run = "build/run-$([guid]::NewGuid().ToString('N'))"
    New-Item -ItemType Directory -Path $run -Force | Out-Null

    function Invoke-Tool([string]$Name, [string[]]$Arguments) {
        Write-Host "$Name $($Arguments -join ' ')"
        & "$bin/$Name.exe" @Arguments
        if ($LASTEXITCODE -ne 0) { throw "$Name failed with exit code $LASTEXITCODE" }
    }

    Invoke-Tool stylua @('--check', 'src', 'tests')
    Invoke-Tool selene @('src', 'tests')
    Invoke-Tool rojo @('sourcemap', 'default.project.json', '--output', "$run/sourcemap.json")
    Invoke-Tool luau-lsp @('analyze', '--definitions=.tools/globalTypes.d.luau', "--sourcemap=$run/sourcemap.json", 'src')
    Invoke-Tool lune @('run', 'tests/score.luau')
    foreach ($format in 'rbxl', 'rbxlx') {
        Invoke-Tool rojo @('build', 'default.project.json', '-o', "$run/ThreeStars.$format")
    }
    Invoke-Tool lune @('run', 'tests/place.luau', "$run/ThreeStars.rbxl", "$run/ThreeStars.rbxlx")

    $pointer = "$run/latest.json"
    @{ path = $run } | ConvertTo-Json | Set-Content $pointer
    [IO.File]::Move((Resolve-Path $pointer).Path, (Join-Path $root 'build/latest.json'), $true)
    Write-Host "PASS: $run"
} finally {
    Pop-Location
}
