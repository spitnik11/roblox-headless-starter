#Requires -Version 7.2
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$cache = Join-Path $root '.tools'
New-Item -ItemType Directory -Path $cache -Force | Out-Null

function Assert-Hash($Path, $Expected) {
    if ((Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash -ne $Expected) {
        throw "SHA256 mismatch: $Path. Remove the invalid file and rerun setup."
    }
}

function Get-PinnedFile($Url, $Path, $Hash) {
    if (!(Test-Path -LiteralPath $Path)) {
        $temp = "$Path.download"
        Invoke-WebRequest -Uri $Url -OutFile $temp
        Assert-Hash $temp $Hash
        Move-Item -LiteralPath $temp -Destination $Path
    }
    Assert-Hash $Path $Hash
}

$tools = Get-Content "$PSScriptRoot/tools.json" -Raw | ConvertFrom-Json
foreach ($tool in $tools) {
    $exe = Join-Path $cache $tool.exe
    if (!(Test-Path -LiteralPath $exe)) {
        $archive = Join-Path $cache $tool.file
        $url = "https://github.com/$($tool.repo)/releases/download/$($tool.tag)/$($tool.file)"
        Get-PinnedFile $url $archive $tool.sha256
        $stage = Join-Path $cache ([guid]::NewGuid().ToString())
        Expand-Archive -LiteralPath $archive -DestinationPath $stage
        $binary = Get-ChildItem -LiteralPath $stage -Recurse -File -Filter $tool.exe
        if (@($binary).Count -ne 1) { throw "Expected one $($tool.exe)" }
        Assert-Hash $binary.FullName $tool.exeHash
        Move-Item -LiteralPath $binary.FullName -Destination $exe
        Remove-Item -LiteralPath $stage -Recurse
    }
    Assert-Hash $exe $tool.exeHash
    Write-Host "Verified $($tool.exe) $($tool.tag)"
}
$revision = 'e9088064488d411ba20a41a17ac349fbcc86135e'
$definitions = "https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/$revision/scripts/globalTypes.d.luau"
Get-PinnedFile $definitions "$cache/globalTypes.d.luau" 'C3E6361AECB4155E9C9CEAAE09E9FE9BE199596C737DB7A10A9D72ADCA0A797A'
