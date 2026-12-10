# Run once in PowerShell with a pre-approved Windows-native C toolchain on PATH.
# Open an appropriate Developer PowerShell when using MSVC or clang-cl.
[CmdletBinding()]
param(
    [string]$Site = (Join-Path $env:LOCALAPPDATA 'nvim-work-parsers'),
    [string]$Compiler
)
$ErrorActionPreference = 'Stop'
$cc = $null
$candidates = if ($Compiler) { @($Compiler) } else { @('clang.exe', 'gcc.exe', 'clang-cl.exe', 'cl.exe') }
foreach ($candidate in $candidates) {
    $cc = Get-Command $candidate -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cc) { break }
}
if (!$cc) {
    throw 'Provide an approved native Windows C compiler matching Neovim, or set NVIM_WORK_SITE to a site containing prebuilt parser DLLs.'
}
$config = Split-Path -Parent $PSScriptRoot
$grammar = Join-Path $config 'node_modules'
$src = [ordered]@{
    typescript = 'tree-sitter-typescript\typescript\src'
    tsx = 'tree-sitter-typescript\tsx\src'
    javascript = 'tree-sitter-javascript\src'
}
$dest = Join-Path ([IO.Path]::GetFullPath($Site)) 'parser'
$build = Join-Path ([IO.Path]::GetTempPath()) ('nvim-work-parser-' + [guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($build)
Push-Location -LiteralPath $build
try {
    foreach ($name in $src.Keys) {
        $include = Join-Path $grammar $src[$name]
        $parser = Join-Path $include 'parser.c'
        if (!(Test-Path -LiteralPath $parser)) {
            throw "Missing parser source $parser. Run npm ci in $config before building the parsers."
        }
        $scanner = Join-Path $include 'scanner.c'
        $output = Join-Path $build "$name.dll"
        if ($cc.Name -in @('cl.exe', 'clang-cl.exe')) {
            & $cc.Path /nologo /std:c11 /LD /O2 /utf-8 "/I$include" $parser $scanner /link "/OUT:$output"
        } else {
            & $cc.Path -std=c11 -O2 -shared "-I$include" $parser $scanner -o $output
        }
        if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath $output)) {
            throw "Could not build $name. Use a Windows-targeting compiler and SDK matching your Neovim architecture."
        }
    }
    [void][IO.Directory]::CreateDirectory($dest)
    foreach ($name in $src.Keys) {
        Copy-Item -LiteralPath (Join-Path $build "$name.dll") -Destination $dest -Force
    }
    Write-Output "Built three parser DLLs in $dest. Set NVIM_WORK_SITE to $Site before launch."
} finally {
    Pop-Location
    [IO.Directory]::Delete($build, $true)
}
