<#
.SYNOPSIS
    Verify a local Sony DSC-RX100 firmware 1.10 updater file.

.DESCRIPTION
    Checks the file size, the Authenticode signature (valid, signed by Sony)
    and, when -Sha256 is given, the digest.

.PARAMETER Path
    Path to Update_DSCRX100V110.exe (China or Japan build).

.PARAMETER Sha256
    Optional expected SHA-256 digest.

.EXAMPLE
    pwsh -File .\verify-firmware.ps1 -Path .\downloads\Update_DSCRX100V110.exe
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Path,
    [string]$Sha256
)

$ErrorActionPreference = 'Stop'

$knownSizes = @{
    '119461904' = 'China build'
    '87437400'  = 'Japan build'
}

if (-not (Test-Path -LiteralPath $Path)) {
    throw "File not found: $Path"
}

$file = Get-Item -LiteralPath $Path
$label = $knownSizes[[string]$file.Length]
if (-not $label) {
    throw "Unknown size $($file.Length) bytes. Expected 119,461,904 (CN) or 87,437,400 (JP)."
}

$sig = Get-AuthenticodeSignature -LiteralPath $Path
if ($sig.Status -ne 'Valid') {
    throw "Authenticode status is '$($sig.Status)', expected 'Valid'."
}
if ($sig.SignerCertificate.Subject -notmatch 'Sony Corporation') {
    throw "Unexpected signer: $($sig.SignerCertificate.Subject)"
}

$hash = (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
if ($Sha256 -and $hash -ne $Sha256) {
    throw "SHA-256 mismatch: got $hash, expected $Sha256."
}

Write-Host 'OK' -ForegroundColor Green
Write-Host "  build   : $label"
Write-Host "  size    : $($file.Length) bytes"
Write-Host "  signer  : $($sig.SignerCertificate.Subject)"
Write-Host "  sha256  : $hash"
