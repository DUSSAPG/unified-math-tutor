param([Parameter(Mandatory=$true)][string]$GradleExecutable)
$ErrorActionPreference='Stop'
$repo=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$out=Join-Path $repo 'build/mi_parent03/guards'
New-Item -ItemType Directory -Force -Path $out | Out-Null
$defines=@('ENV=dev','MI_PARENT_PILOT=true','MI_PARENT_ANDROID_LAB=true')
$properties=@('-PmiParent03=true','-Ptarget=lib/main_parent_intelligence_lab.dart')
$cases=@(
 @{name='valid_debug';tasks=@(':app:assembleDebug');properties=$properties;defines=$defines;expected=$null},
 @{name='property_false';tasks=@(':app:assembleDebug');properties=@('-PmiParent03=false');defines=@();expected='miParent03 must'},
 @{name='normal_identity';tasks=@(':app:assembleDebug');properties=@('-Ptarget=lib/main.dart');defines=$defines;expected='require the isolated parent identity'},
 @{name='wrong_target';tasks=@(':app:assembleDebug');properties=@('-PmiParent03=true','-Ptarget=lib/main.dart');defines=$defines;expected='dedicated lib/main_parent'},
 @{name='production_env';tasks=@(':app:assembleDebug');properties=$properties;defines=@('ENV=prod','MI_PARENT_PILOT=true','MI_PARENT_ANDROID_LAB=true');expected='exactly ENV=dev'},
 @{name='uat_env';tasks=@(':app:assembleDebug');properties=$properties;defines=@('ENV=uat','MI_PARENT_PILOT=true','MI_PARENT_ANDROID_LAB=true');expected='exactly ENV=dev'},
 @{name='extra_feature';tasks=@(':app:assembleDebug');properties=$properties;defines=($defines+@('FLIGHT_PATH_3D_PROTOTYPE=true'));expected='exactly ENV=dev'},
 @{name='missing_lab_flag';tasks=@(':app:assembleDebug');properties=$properties;defines=$defines[0..1];expected='exactly ENV=dev'},
 @{name='duplicate_flag';tasks=@(':app:assembleDebug');properties=$properties;defines=($defines+@('ENV=dev'));expected='exactly ENV=dev'},
 @{name='mixed_identities';tasks=@(':app:assembleDebug');properties=($properties+@('-PmiProduct01=true'));defines=$defines;expected='mutually exclusive'},
 @{name='release';tasks=@(':app:assembleRelease');properties=$properties;defines=$defines;expected='assembleDebug only'},
 @{name='profile';tasks=@(':app:assembleProfile');properties=$properties;defines=$defines;expected='assembleDebug only'},
 @{name='mixed_tasks';tasks=@(':app:assembleDebug',':app:assembleRelease');properties=$properties;defines=$defines;expected='assembleDebug only'}
)
$results=@()
foreach($case in $cases){
 $encoded=($case.defines | ForEach-Object {[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($_))}) -join ','
 $arguments=@('-p',(Join-Path $repo 'android'),'--offline','--daemon','--console=plain')+$case.tasks+@('--dry-run')+$case.properties+@("-Pdart-defines=$encoded")
 $log=Join-Path $out ($case.name+'.log')
 & $GradleExecutable @arguments *> $log
 $code=$LASTEXITCODE;$text=Get-Content -LiteralPath $log -Raw
 $passed=if($null -eq $case.expected){$code -eq 0 -and $text.Contains('BUILD SUCCESSFUL')}else{$code -ne 0 -and $text.Contains('MI-PARENT-03:') -and $text.Contains($case.expected)}
 $results+=@{case=$case.name;passed=$passed;exit_code=$code;dry_run=$true}
 if(-not $passed){$results | ConvertTo-Json | Set-Content (Join-Path $out 'results.json');Get-Content $log -Tail 18;throw "Build guard failed: $($case.name)"}
 Write-Output "$($case.name): PASS"
}
$results | ConvertTo-Json | Set-Content (Join-Path $out 'results.json')
# No install/uninstall, adb, release compilation, settings or device operation.
