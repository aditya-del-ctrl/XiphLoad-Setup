param(
    [Parameter(Mandatory)][string]$File,
    [Parameter(Mandatory)][string]$Version,
    [switch]$Unsigned,
    [switch]$Desktop
)
$ErrorActionPreference = 'Stop'
if ($Version -notmatch '^\d+\.\d+\.\d+\.0$') { throw 'Invalid version' }
$item = Get-Item -LiteralPath $File
$info = $item.VersionInfo
Write-Host "$($item.Name) $($info.ProductName) $($info.ProductVersion) $($info.FileVersion)"
if ($info.ProductName -ne 'XiphLoad' -or $info.CompanyName -ne 'XiphLoad Contributors' -or
    $info.ProductVersion -ne $Version -or $info.FileVersion -ne $Version) {
    throw 'Unexpected product metadata'
}
if ($Desktop -and $info.OriginalFilename -ne 'XiphLoad.exe') { throw 'Wrong desktop executable' }
$sig = Get-AuthenticodeSignature -LiteralPath $item.FullName
if ($Unsigned) {
    if ($sig.Status -ne 'NotSigned') { throw 'Expected an unsigned build' }
} elseif (!$env:EXPECTED_SUBJECT -or $sig.Status -ne 'Valid' -or !$sig.TimeStamperCertificate -or
          $sig.SignerCertificate.Subject -ne $env:EXPECTED_SUBJECT -or
          $sig.SignerCertificate.Subject -eq $sig.SignerCertificate.Issuer) {
    throw 'Authenticode signature, publisher or timestamp check failed'
}
