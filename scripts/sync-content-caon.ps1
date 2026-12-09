param(
    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$ClipId,
    [switch]$Refresh
)

$repository = Split-Path -Parent $PSScriptRoot
if (-not (Test-Path -LiteralPath (Join-Path $repository '.git'))) {
    Write-Output 'Using the skill files in this folder.'
    exit 0
}

$sha256 = [System.Security.Cryptography.SHA256]::Create()
try {
    $identity = [System.Text.Encoding]::UTF8.GetBytes($ClipId.Trim().Normalize())
    $digest = [System.BitConverter]::ToString($sha256.ComputeHash($identity)).Replace('-', '').ToLowerInvariant()
} finally {
    $sha256.Dispose()
}

$syncKey = "content-caon.pulled-$digest"
$synced = git -C $repository config --local --get $syncKey
if (-not $Refresh -and $synced -eq 'true') {
    Write-Output 'This clip already uses the local skill snapshot.'
    exit 0
}

git -C $repository pull --ff-only
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

git -C $repository config --local $syncKey true
exit $LASTEXITCODE
