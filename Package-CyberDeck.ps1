# Make and verify an unsigned, per-user MSI from a Build-CyberDeck output.
[CmdletBinding()]
param([Parameter(Mandatory)][string]$PortableDirectory,
      [Parameter(Mandatory)][string]$Wix)
$ErrorActionPreference = 'Stop'
$wixPath = (Get-Item -LiteralPath $Wix).FullName
$dir = (Get-Item -LiteralPath $PortableDirectory).FullName
$files = [ordered]@{
    CyberDeckExe='CyberDeck.exe'
    License0='UPSTREAM-LICENSE.txt'
    License1='DEPENDENCIES.txt'
    License2='README.txt'
    License3='LICENSE.txt'
}
if ((Get-ChildItem -LiteralPath $dir -Force).Count -ne $files.Count) {throw 'Unexpected portable directory'}
$info = (Get-Item -LiteralPath "$dir/CyberDeck.exe").VersionInfo
if ($info.ProductName -ne 'CyberDeck' -or $info.FileVersion -ne '1.3.2') {throw 'Unexpected executable identity'}
$stage = (New-Item -ItemType Directory -Path (Join-Path (Split-Path $dir) ("msi-" + [guid]::NewGuid().ToString('N')))).FullName
$msi = "$stage/CyberDeck-Preview-1.3.2-x64.msi"
$zip = [IO.Compression.ZipFile]::OpenRead("$dir.zip")
try {
    if ($zip.Entries.Count -ne $files.Count) {throw 'Unexpected archive entry count'}
    foreach ($name in $files.Values) {
        $stream = $zip.GetEntry($name).Open()
        try {
            $digest = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($stream))
            if ($digest -ne (Get-FileHash -LiteralPath "$dir/$name").Hash) {throw "Archive mismatch for $name"}
        } finally { $stream.Dispose() }
    }
} finally { $zip.Dispose() }
& $wixPath build "$PSScriptRoot/packaging/windows/CyberDeck.wxs" -d "Payload=$dir" -arch x64 -o $msi
if ($LASTEXITCODE) {throw 'MSI build failed'}
& $wixPath msi decompile $msi -x "$stage/inspect" -o "$stage/package.wxs"
if ($LASTEXITCODE) {throw 'MSI inspection failed'}
[xml]$xml = Get-Content -LiteralPath "$stage/package.wxs" -Raw
$package = $xml.Wix.Package
if ($package.Name -ne 'CyberDeck Preview' -or $package.Version -ne '1.3.2' -or $package.Scope -ne 'perUser') {
    throw 'Incorrect MSI product, version or scope'
}
if ($xml.SelectNodes("//*[local-name()='CustomAction' or local-name()='ServiceInstall']").Count) {
    throw 'Unexpected custom action or service'
}
if ((Get-ChildItem -LiteralPath "$stage/inspect/File" -Force).Count -ne $files.Count) {throw 'Unexpected MSI file count'}
foreach ($id in $files.Keys) {
    if ((Get-FileHash -LiteralPath "$stage/inspect/File/$id").Hash -ne (Get-FileHash -LiteralPath "$dir/$($files[$id])").Hash) {
        throw "MSI mismatch for $id"
    }
}
"$((Get-FileHash -LiteralPath $msi).Hash)  $([IO.Path]::GetFileName($msi))" | Set-Content "$msi.sha256" -Encoding ascii
"PASS per-user MSI, no custom actions or services, five matching ZIP and MSI payloads"
"Verified installer at $msi"
