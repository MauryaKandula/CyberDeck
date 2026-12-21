# Run only file-manager unit groups from the current rf-app libtest executable.
[CmdletBinding()]
param([Parameter(Mandatory)][string]$Binary, [Parameter(Mandatory)][string]$Scratch)
$ErrorActionPreference = 'Stop'
$exe = (Resolve-Path -LiteralPath $Binary).Path
$base = (Resolve-Path -LiteralPath $Scratch).Path
$area = (New-Item -ItemType Directory (Join-Path $base ("suite-" + [guid]::NewGuid().ToString('N')))).FullName
$groups = 'folder_view workspace quick_search places archive_view nav_touch search_pipe ops preview theme icon_theme settings settings_merge deck_layout brand select_arg_tests layouts actions picker ctx_menu status_center properties_view rtl hover_tip archive_dialog spring_load tags fluent_menu liquid image_cache'.Split(' ')
$exclude = '::disk_tree_tests::','through_a_symlink'
$env:TEMP = $env:TMP = $env:LOCALAPPDATA = $env:APPDATA = $env:RUSTYFILES_CONFIG_DIR = $area
$env:USERPROFILE = $env:HOME = $area
$env:CYBERDECK_REVIEW = $env:RUSTYFILES_MULTI_INSTANCE = $env:PROPTEST_DISABLE_FAILURE_PERSISTENCE = '1'
Set-Location $area
$all = & $exe --list --format terse
if ($LASTEXITCODE) {throw 'Test discovery failed'}
$names = @($all | Where-Object {$_ -match ': test$' -and ($_ -split '::')[0] -in $groups} | ForEach-Object {$_ -replace ': test$',''})
foreach ($pattern in $exclude) { $names = @($names | Where-Object {!$_.Contains($pattern)}) }
foreach ($group in $groups) {
    if (!($names -like "$($group)::*")){throw "Missing group $group"}
}
"Test executable SHA256 $((Get-FileHash $exe).Hash)"
"Selected $($names.Count) exact test names"
for ($i=0; $i -lt $names.Count; $i+=80) {
    $batch = $names[$i..([Math]::Min($i+79,$names.Count-1))]
    & $exe --exact --test-threads=2 @batch
    if ($LASTEXITCODE) {throw "Test batch failed at offset $i"}
}
