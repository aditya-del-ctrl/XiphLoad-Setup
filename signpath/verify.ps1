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
# Inno pads string resources. Its helper retains Inno's own file version.
$expectedFile = if ($item.Name -eq 'XiphLoad-Uninstall.exe') { '51.1054.0.0' } else { $Version }
$productVersion = "$($info.ProductMajorPart).$($info.ProductMinorPart).$($info.ProductBuildPart).$($info.ProductPrivatePart)"
$fileVersion = "$($info.FileMajorPart).$($info.FileMinorPart).$($info.FileBuildPart).$($info.FilePrivatePart)"
Write-Host "$($item.Name) $($info.ProductName.Trim()) $($info.CompanyName.Trim()) product=$productVersion file=$fileVersion"
if ($info.ProductName.Trim() -ne 'XiphLoad' -or $info.CompanyName.Trim() -ne 'XiphLoad Contributors' -or
    $productVersion -ne $Version -or $fileVersion -ne $expectedFile -or
    $info.ProductVersion.Trim() -ne $Version -or $info.FileVersion.Trim() -ne $expectedFile) {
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
