$ErrorActionPreference = 'Stop'
if (Test-Path 'tools/godot/Godot_v4.8-stable_win64.exe') {
    New-Item -ItemType File -Force tools/godot/_sc_ | Out-Null
}
if (Test-Path 'tools/blender/blender.exe') {
    New-Item -ItemType Directory -Force tools/blender/portable | Out-Null
}

# The headless editor can leave the display scale unset on the first import.
$slider = 'game/addons/terrain_3d/src/double_slider.gd'
if (Test-Path $slider) {
    $path = (Resolve-Path $slider).Path
    $original = [IO.File]::ReadAllText($path)
    $updated = $original.Replace('var ds: int = es.get_setting("interface/editor/display_scale")', 'var ds: int = int(es.get_setting("interface/editor/display_scale"))')
    if ($original -ne $updated) {
        [IO.File]::WriteAllText($path, $updated)
    }
}
