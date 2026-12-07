[CmdletBinding()]
param(
    [switch]$Check,
    [switch]$Smoke,
    [string]$ProfileDirectory = (Join-Path $env:LOCALAPPDATA 'StandaloneNeovimProfile'),
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$Files
)
$ErrorActionPreference = 'Stop'
$config = Get-Item -LiteralPath (Join-Path $PSScriptRoot '..')
$sessionEnv = @{
    NVIM_APPNAME = $config.Name
    XDG_CONFIG_HOME = $config.Parent.FullName
    XDG_DATA_HOME = Join-Path $ProfileDirectory 'data'
    XDG_STATE_HOME = Join-Path $ProfileDirectory 'state'
    XDG_CACHE_HOME = Join-Path $ProfileDirectory 'cache'
    XDG_CONFIG_DIRS = Join-Path $ProfileDirectory 'system-config'
    XDG_DATA_DIRS = Join-Path $ProfileDirectory 'system-data'
    VIMINIT = $null
    EXINIT = $null
    MYVIMRC = $null
    VIM = $null
    VIMRUNTIME = $null
    LUA_PATH = $null
    LUA_CPATH = $null
    NODE_PATH = $null
    NODE_OPTIONS = $null
    NVIM_LOG_FILE = $null
}
$saved = @{}
try {
    foreach ($key in $sessionEnv.Keys) {
        $saved[$key] = [Environment]::GetEnvironmentVariable($key, 'Process')
        [Environment]::SetEnvironmentVariable($key, $sessionEnv[$key], 'Process')
    }
    if ($Check) {
        & nvim --headless "+lua print(vim.fn.stdpath('config')); print(vim.env.MYVIMRC); print(vim.fn.stdpath('data')); print(vim.g.colors_name)" '+qa!'
    } elseif ($Smoke) {
        & nvim --headless "+lua dofile(vim.fn.stdpath('config')..'/tests/smoke.lua')"
    } else {
        & nvim @Files
    }
    if ($LASTEXITCODE -ne 0) { throw "Neovim exited with code $LASTEXITCODE" }
} finally {
    foreach ($key in $saved.Keys) {
        [Environment]::SetEnvironmentVariable($key, $saved[$key], 'Process')
    }
}
