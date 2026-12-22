# Build an independent Windows x64 portable application. No registration or installs.
[CmdletBinding()]
param([switch]$Offline, [switch]$Test, [ValidateRange(1,128)][int]$Jobs=4)
$ErrorActionPreference = 'Stop'
if (!$IsWindows -or [Runtime.InteropServices.RuntimeInformation]::OSArchitecture -ne 'X64') {
    throw 'Use PowerShell 7 on Windows x64.'
}
Push-Location $PSScriptRoot
try {
    $options = @('--locked','--profile','fast','-j',"$Jobs")
    if ($Offline) { $options += '--offline' }
    if ($Test) {
        $tmp = (New-Item -ItemType Directory -Path (Join-Path ([IO.Path]::GetTempPath()) ("CyberDeck-" + [guid]::NewGuid().ToString('N')))).FullName
        $prior = @{}
        try {
            foreach ($name in 'TEMP','TMP','RUSTYFILES_CONFIG_DIR','RUSTYFILES_MULTI_INSTANCE','PROPTEST_DISABLE_FAILURE_PERSISTENCE') {
                $prior[$name] = [Environment]::GetEnvironmentVariable($name)
                $value = if ($name -in 'TEMP','TMP','RUSTYFILES_CONFIG_DIR') { $tmp } else { '1' }
                [Environment]::SetEnvironmentVariable($name,$value)
            }
            & cargo test @options -p rf-core --lib
            if ($LASTEXITCODE) {throw 'Core tests failed'}
            & cargo test @options -p rf-archive --lib -- archive_collision volume::tests:: split_part_in_the_input --test-threads=1
            if ($LASTEXITCODE) {throw 'Archive collision tests failed'}
            # The Windows transfer tests use disposable trees beneath TEMP.
            # Run serially because the recovery journal directory is process-wide.
            & cargo test @options -p rf-win --lib -- fastcopy:: --test-threads=1
            if ($LASTEXITCODE) {throw 'Windows transfer tests failed'}
            & cargo test @options -p rf-app --lib -- deck_layout::tests date_group_tests:: workspace::tests::crumbs brand::tests select_arg_tests::
            if ($LASTEXITCODE) {throw 'Application tests failed'}
        } finally {
            foreach ($name in $prior.Keys) { [Environment]::SetEnvironmentVariable($name,$prior[$name]) }
        }
    }
    & cargo build @options -p rf-app --bin rustyfiles
    if ($LASTEXITCODE) {throw 'Build failed'}
    $target = if ($env:CARGO_TARGET_DIR) { $env:CARGO_TARGET_DIR } else { 'target' }
    $binary = Get-Item -LiteralPath (Join-Path $target 'fast/rustyfiles.exe')
    if ($binary.VersionInfo.ProductName -ne 'CyberDeck') {throw 'Unexpected Windows product name'}
    $dir = (New-Item -ItemType Directory -Path ("dist/CyberDeck-" + [guid]::NewGuid().ToString('N').Substring(0,10))).FullName
    Copy-Item -LiteralPath $binary.FullName -Destination "$dir/CyberDeck.exe"
    Copy-Item LICENSE "$dir/LICENSE.txt"
    Copy-Item PORTABLE.txt "$dir/README.txt"
    Copy-Item UPSTREAM-LICENSE.txt,DEPENDENCIES.txt -Destination $dir
    $zip = "$dir.zip"
    Compress-Archive -Path "$dir/*" -DestinationPath $zip
    Get-FileHash -LiteralPath "$dir/CyberDeck.exe",$zip | ForEach-Object { "$($_.Hash)  $([IO.Path]::GetRelativePath($PSScriptRoot,$_.Path))" } | Set-Content "$dir.sha256" -Encoding ascii
    Write-Output "Portable application at $dir/CyberDeck.exe"
    Write-Output "Archive at $zip"
} finally { Pop-Location }
