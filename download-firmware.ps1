<#
.SYNOPSIS
    Download Sony's official DSC-RX100 firmware 1.10 updater and verify it.

.DESCRIPTION
    Fetches the official updater from Sony's Akamai CDN (the same file the
    download page serves), then checks:
      * the exact file size,
      * the Authenticode signature (must be valid and signed by Sony),
      * the SHA-256 digest.

    No Sony binary is stored in this repository; this script downloads it from
    Sony's own host at the moment you run it.

.PARAMETER Region
    cn = China build  (119,461,904 bytes)
    jp = Japan build  ( 87,437,400 bytes)

.PARAMETER OutDir
    Folder for the downloaded file. Defaults to .\downloads

.EXAMPLE
    pwsh -File .\download-firmware.ps1 -Region cn
#>
[CmdletBinding()]
param(
    [ValidateSet('cn', 'jp')]
    [string]$Region = 'cn',
    [string]$OutDir = (Join-Path (Get-Location) 'downloads')
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'Continue'

$known = @{
    cn = @{
        Url    = 'https://di.update.sony.net/IMT/Update_DSCRX100V110.exe'
        Size   = 119461904
        Sha256 = '7FC73AD23F5E1872FEAB55B4BAA774B969ADB52775BBA5A2365D15035BFFA155'
        Name   = 'Update_DSCRX100V110.exe'
    }
    jp = @{
        Url    = 'https://di.update.sony.net/DSC/hekyNbsViU/Update_DSCRX100V110.exe'
        Size   = 87437400
        Sha256 = '0FC233E9CD6C582A39386838E255C92232DD7B057080EAF79EC2D1D79AE1DD8B'
        Name   = 'Update_DSCRX100V110-jp.exe'
    }
}

$item = $known[$Region]
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$out = Join-Path $OutDir $item.Name

Write-Host "Region : $Region"
Write-Host "Source : $($item.Url)"
Write-Host "Target : $out"

if (Test-Path -LiteralPath $out) {
    $existing = Get-Item -LiteralPath $out
    if ($existing.Length -eq $item.Size) {
        Write-Host "Already present with the expected size, verifying instead of downloading."
    } else {
        Write-Host "Existing file has a different size, downloading again."
        Remove-Item -LiteralPath $out -Force
    }
}

if (-not (Test-Path -LiteralPath $out)) {
    Invoke-WebRequest -Uri $item.Url -OutFile $out -UserAgent 'Mozilla/5.0' -MaximumRedirection 10
}

$file = Get-Item -LiteralPath $out
if ($file.Length -ne $item.Size) {
    throw "Size mismatch: got $($file.Length) bytes, expected $($item.Size)."
}

$sig = Get-AuthenticodeSignature -LiteralPath $out
if ($sig.Status -ne 'Valid') {
    throw "Authenticode status is '$($sig.Status)', expected 'Valid'."
}
if ($sig.SignerCertificate.Subject -notmatch 'Sony Corporation') {
    throw "Unexpected signer: $($sig.SignerCertificate.Subject)"
}

$hash = (Get-FileHash -LiteralPath $out -Algorithm SHA256).Hash
if ($hash -ne $item.Sha256) {
    throw "SHA-256 mismatch: got $hash, expected $($item.Sha256)."
}

Write-Host ''
Write-Host 'OK' -ForegroundColor Green
Write-Host "  size    : $($file.Length) bytes"
Write-Host "  signer  : $($sig.SignerCertificate.Subject)"
Write-Host "  sha256  : $hash"
Write-Host ''
Write-Host 'Next: read README.md (Windows 11 procedure) before running the updater.'
