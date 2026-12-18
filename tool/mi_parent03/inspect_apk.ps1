param([Parameter(Mandatory=$true)][string]$Apk,[Parameter(Mandatory=$true)][string]$BuildTools)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$out=Join-Path $root 'build/mi_parent03/inspection'
New-Item -ItemType Directory -Force -Path $out | Out-Null
$resolved=(Resolve-Path -LiteralPath $Apk).Path
$appId='com.quantumlab.mathtutor.gb.parentlab03'
& (Join-Path $BuildTools 'apksigner.bat') verify --verbose --print-certs $resolved *> (Join-Path $out 'signing.txt')
if($LASTEXITCODE -ne 0){throw 'APK signature verification failed'}
& (Join-Path $BuildTools 'aapt2.exe') dump badging $resolved *> (Join-Path $out 'badging.txt')
if($LASTEXITCODE -ne 0){throw 'APK badging failed'}
& (Join-Path $BuildTools 'aapt2.exe') dump xmltree $resolved --file AndroidManifest.xml *> (Join-Path $out 'manifest.txt')
if($LASTEXITCODE -ne 0){throw 'Manifest inspection failed'}
& (Join-Path $BuildTools 'aapt2.exe') dump xmltree $resolved --file res/xml/mi_parent03_data_extraction_rules.xml *> (Join-Path $out 'backup_rules.txt')
if($LASTEXITCODE -ne 0){throw 'Backup rule inspection failed'}
$badging=Get-Content (Join-Path $out 'badging.txt') -Raw
$manifest=Get-Content (Join-Path $out 'manifest.txt') -Raw
$rules=Get-Content (Join-Path $out 'backup_rules.txt') -Raw
$signing=Get-Content (Join-Path $out 'signing.txt') -Raw
if(-not $badging.Contains("package: name='$appId'")){throw 'Wrong package identity'}
if(-not $badging.Contains("application-label:'MI Parent Lab 03'")){throw 'Wrong lab label'}
if($manifest -match 'sharedUserId'){throw 'Shared user identity not allowed'}
foreach($attribute in @('allowBackup','fullBackupContent','usesCleartextTraffic')){
 if($manifest -notmatch "${attribute}\([^\r\n]*\)=(?:false|0x0)[ \t]*(?:\r?\n|$)"){throw "Required false manifest attribute missing: $attribute"}
}
if($manifest -notmatch 'debuggable[^\r\n]*(?:0xffffffff|true)'){throw 'APK is not debuggable'}
if($rules -notmatch 'cloud-backup' -or $rules -notmatch 'device-transfer'){throw 'Incomplete backup exclusions'}
foreach($domain in @('root','file','database','sharedpref','external')){
 if([regex]::Matches($rules,'domain="'+$domain+'"').Count -ne 2){throw "Missing compiled backup exclusion: $domain"}
}
if([regex]::Matches($rules,'path="\."').Count -ne 10){throw 'Backup exclusions must cover the whole domain'}
if($badging -match 'READ_EXTERNAL_STORAGE|WRITE_EXTERNAL_STORAGE|MANAGE_EXTERNAL_STORAGE|READ_CONTACTS|ACCESS_FINE_LOCATION|RECORD_AUDIO'){throw 'Unexpected sensitive permission'}
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip=[IO.Compression.ZipFile]::OpenRead($resolved)
try {
 $names=@($zip.Entries | ForEach-Object FullName)
 $engineAbis=@($names | Where-Object {$_ -match '^lib/[^/]+/libflutter\.so$'} | ForEach-Object {($_ -split '/')[1]})
 $names | Set-Content (Join-Path $out 'apk_entries.txt')
 if($names | Where-Object {$_ -match '(?i)research_private|candidate-package|lesson_bank|source_inventory|parent_education|\.(epub|djvu|pdf)$'}){throw 'Forbidden private/candidate/book asset'}
 if(-not ($names -contains 'assets/flutter_assets/kernel_blob.bin')){throw 'Expected debug kernel missing'}
 $stream=$zip.GetEntry('assets/flutter_assets/kernel_blob.bin').Open()
 $memory=[IO.MemoryStream]::new();$stream.CopyTo($memory);$stream.Dispose()
 $kernel=[Text.Encoding]::UTF8.GetString($memory.ToArray());$memory.Dispose()
 if(-not $kernel.Contains('main_parent_intelligence_lab.dart') -or -not $kernel.Contains('parent03_ada')){throw 'Dedicated synthetic entrypoint not found'}
} finally {$zip.Dispose()}
$authorities=@([regex]::Matches($manifest,'authorities\([^\r\n]*?\)="([^"]+)"') | ForEach-Object {$_.Groups[1].Value})
if($authorities.Count -eq 0 -or @($authorities | Where-Object {-not $_.StartsWith($appId+'.')}).Count -ne 0){throw 'Provider authorities not isolated'}
$minimum=[regex]::Match($badging,"minSdkVersion:'([^']+)'").Groups[1].Value
$target=[regex]::Match($badging,"targetSdkVersion:'([^']+)'").Groups[1].Value
$nativeCode=[regex]::Match($badging,'native-code:[^\r\n]*').Value
$certificate=[regex]::Match($signing,'Signer #1 certificate SHA-256 digest:\s*([0-9a-fA-F]+)').Groups[1].Value
if($certificate.Length -ne 64){throw 'Signer digest missing'}
$package=[regex]::Match($badging,"package: name='[^']+' versionCode='([^']+)' versionName='([^']+)'")
$permissions=@([regex]::Matches($badging,"uses-permission[^\r\n]*name='([^']+)'") | ForEach-Object {$_.Groups[1].Value})
$result=[ordered]@{apk=$resolved;sha256=(Get-FileHash -LiteralPath $resolved -Algorithm SHA256).Hash.ToLowerInvariant();bytes=(Get-Item -LiteralPath $resolved).Length;package=$appId;versionCode=$package.Groups[1].Value;versionName=$package.Groups[2].Value;certificateSha256=$certificate.ToLowerInvariant();minSdk=$minimum;targetSdk=$target;nativeCode=$nativeCode;flutterEngineAbis=$engineAbis;providerAuthorities=$authorities;debuggable=$true;backupDisabled=$true;transferExcluded=$true;sharedUserIdAbsent=$true;privateBookAssetsAbsent=$true;dedicatedSyntheticKernelPresent=$true;permissions=$permissions;deviceInstalled=$false}
$result | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $out 'artifact_identity.json')
$result | ConvertTo-Json -Depth 5
