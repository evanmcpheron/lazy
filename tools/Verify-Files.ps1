[CmdletBinding()]
param([switch]$PrepareDirectories, [string]$ConfigDirectory = (Split-Path -Parent $PSScriptRoot))
$ErrorActionPreference = 'Stop'
$root = (Get-Item -LiteralPath $ConfigDirectory).FullName
$utf8 = New-Object System.Text.UTF8Encoding($false, $true)
$hash = [Security.Cryptography.SHA256]::Create()
function Get-TextHash([string]$Path) {
    $bytes = [IO.File]::ReadAllBytes($Path)
    $normalized = $utf8.GetString($bytes).Replace("`r`n", "`n")
    [BitConverter]::ToString($hash.ComputeHash($utf8.GetBytes($normalized))).Replace('-', '').ToLowerInvariant()
}
try {
    $manifest = Join-Path $root 'MANIFEST.tsv'
    $expected = ([IO.File]::ReadAllText((Join-Path $root 'MANIFEST.sha256')) -split '\s+')[0]
    if ($expected -ne (Get-TextHash $manifest)) { throw 'MANIFEST.tsv checksum mismatch' }
    $count = 0
    $errors = 0
    foreach ($row in (Import-Csv -LiteralPath $manifest -Delimiter "`t" -Encoding UTF8)) {
        if ($row.destination -match '(^[\\/]|[:\\]|(^|/)\.\.(/|$))' -or $row.sha256_lf -notmatch '^[a-f0-9]{64}$') {
            throw "Invalid manifest entry $($row.destination)"
        }
        $path = Join-Path $root $row.destination
        if ($PrepareDirectories) {
            [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path))
        } elseif (![IO.File]::Exists($path)) {
            Write-Output "MISSING $($row.destination)"
            $errors++
        } else {
            try { $actual = Get-TextHash $path } catch { $actual = 'unreadable or invalid UTF-8' }
            if ($actual -ne $row.sha256_lf) {
                Write-Output "INCORRECT $($row.destination)"
                $errors++
            }
        }
        $count++
    }
    if ($errors) { throw "$errors of $count files need attention." }
    if ($PrepareDirectories) { Write-Output "Directories ready for $count files." }
    else { Write-Output "Verified $count files and the manifest." }
} finally {
    $hash.Dispose()
}
