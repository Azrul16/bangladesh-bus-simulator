param([switch]$SkipGraphics)
$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
. "$PSScriptRoot\common.ps1"
Set-LocalEnvironment
Get-CimInstance Win32_OperatingSystem | Select-Object Caption, BuildNumber | Format-List
Get-CimInstance Win32_Processor | Select-Object Name, NumberOfCores, NumberOfLogicalProcessors | Format-List
$ram = (Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory
Write-Host ('Usable physical RAM: {0:N2} GiB' -f ($ram / 1GB))
Get-CimInstance Win32_VideoController | Select-Object Name, DriverVersion | Format-Table
if (Get-Command nvidia-smi.exe -ErrorAction SilentlyContinue) {
    & nvidia-smi.exe --query-gpu=name,driver_version,memory.total --format=csv
}
$failed = [System.Collections.Generic.List[string]]::new()
function Test-Command($Label, $Command, $Arguments) {
    try {
        Write-Host "== $Label =="
        & $Command @Arguments
        if ($LASTEXITCODE -ne 0) { throw "Exit $LASTEXITCODE" }
    } catch { $failed.Add("$Label ($_)") }
}
$godot = (Join-Path $PWD 'tools/godot/Godot_v4.8-stable_win64_console.exe')
Test-Command Godot $godot @('--version')
if (Test-Path 'game/addons/terrain_3d/plugin.cfg') {
    Get-Content game/addons/terrain_3d/plugin.cfg | Select-String '^version=' | ForEach-Object { Write-Host "Terrain3D $($_.Line)" }
}
$importLog = & $godot --headless --path game --editor --import 2>&1
if ($LASTEXITCODE -or ($importLog | Select-String 'SCRIPT ERROR|ERROR:')) {
    $importLog | ForEach-Object { Write-Host $_ }
    $failed.Add('Godot editor import')
}
Test-Command 'Godot and Terrain3D' $godot @('--headless','--path','game','--script',(Join-Path $PSScriptRoot 'godot-smoke.gd'))
if (!$SkipGraphics) {
    Test-Command 'Vulkan Forward+ and Terrain3D' $godot @('--path','game','--rendering-method','forward_plus','--rendering-driver','vulkan','--script',(Join-Path $PSScriptRoot 'godot-smoke.gd'))
}
$templates = 'tools/godot/editor_data/export_templates/4.8.stable'
foreach ($template in @('windows_debug_x86_64.exe','windows_release_x86_64.exe','windows_debug_x86_64_console.exe','windows_release_x86_64_console.exe','linux_debug.x86_64','linux_release.x86_64','version.txt')) {
    if (!(Test-Path "$templates/$template" -PathType Leaf)) { $failed.Add("Template $template missing") }
}
if ((Test-Path "$templates/version.txt") -and ((Get-Content "$templates/version.txt" -Raw).Trim() -ne '4.8.stable')) {
    $failed.Add('Export template version mismatch')
}
Test-Command 'Windows debug template' "./$templates/windows_debug_x86_64_console.exe" @('--version')
Test-Command 'Windows release template' "./$templates/windows_release_x86_64_console.exe" @('--version')
foreach ($file in @("$templates/linux_debug.x86_64", "$templates/linux_release.x86_64")) {
    if (Test-Path $file) {
        $stream = [IO.File]::OpenRead((Resolve-Path $file).Path)
        try {
            $header = New-Object byte[] 20
            $length = $stream.Read($header, 0, $header.Length)
            if ($length -ne 20 -or [BitConverter]::ToString($header, 0, 6) -ne '7F-45-4C-46-02-01' -or $header[18] -ne 62 -or $header[19] -ne 0) {
                $failed.Add("Invalid Linux x86-64 ELF header: $file")
            }
        } finally { $stream.Dispose() }
    }
}
$env:BLENDER_USER_RESOURCES = Join-Path $PWD 'tools/blender/portable'
Test-Command 'Blender Python' './tools/blender/blender.exe' @('--background','--factory-startup','--python-exit-code','1','--python-expr','import bpy, sys; print(bpy.app.version_string, sys.version); assert bpy.data.scenes')
Test-Command 'FFmpeg version' './tools/ffmpeg/bin/ffmpeg.exe' @('-version')
Test-Command 'FFmpeg encode' './tools/ffmpeg/bin/ffmpeg.exe' @('-hide_banner','-f','lavfi','-i','color=size=32x32:rate=1','-frames:v','1','-c:v','libx264','-f','null','-')
Test-Command uv './tools/uv/uv.exe' @('--version')
Test-Command Python './python.bat' @('--version')
Test-Command 'Python GIS and data' './python.bat' @('scripts/python-smoke.py')
foreach ($tool in @('git','node','codex')) {
    Test-Command $tool $tool @('--version')
}
foreach ($dataset in (Get-Content scripts/datasets.json -Raw | ConvertFrom-Json)) {
    if (!(Test-Path $dataset.file) -or (Get-FileHash $dataset.file -Algorithm $dataset.algorithm).Hash -ne $dataset.hash) {
        $failed.Add("Data checksum: $($dataset.file)")
    }
}
foreach ($folder in @('tools', 'game', 'data', '.cache')) {
    if (Test-Path $folder) {
        $size = (Get-ChildItem $folder -Recurse -Force -File | Measure-Object -Property Length -Sum).Sum
        Write-Host ('{0,-8} {1,8:N2} GiB logical size' -f $folder, ($size / 1GB))
    }
}
if ($failed.Count) {
    $failed | ForEach-Object { Write-Warning $_ }
    exit 1
}
Write-Host 'All Phase 0 checks passed.'
