# Bangladesh Bus Simulator

Phase 0 prepares a portable Windows x64 workspace for an original 3D simulator. The Godot project opens in the editor with Forward+, Vulkan, Jolt Physics and Terrain3D.

## Start here

1. Run `setup.bat` from a writable folder. Use Windows 10 x64 or newer with PowerShell 5.1, `curl.exe` and `tar.exe`. Allow 10 GiB of free space for downloads, extracted tools and caches.
2. Run `check.bat`. It checks the machine, Vulkan Forward+, the Terrain3D native class, the export templates, Blender Python, FFmpeg encoding, Python GIS operations and dataset checksums. For a machine without a graphics session, use `check.bat -SkipGraphics`.
3. Run `editor.bat`. On a hybrid GPU laptop, the Vulkan check reports which GPU Godot selected. Use Windows Graphics settings to assign the high-performance GPU if needed.
4. `run.bat` launches a future Windows build from `builds/windows/BangladeshBusSimulator.exe`. It currently reports that the Phase 0 workspace has no playable build.

Use `python.bat script.py` or `python.bat -m module` for the isolated GIS stack. Its interpreter and packages live under `tools/`. For Blender, run `tools\blender\blender.exe`. Its `portable` folder stores user resources locally. Godot stores editor data in `tools/godot/editor_data/`.

## Pinned tools

| Tool | Pin | Distribution |
|---|---|---|
| Godot Standard and export templates | 4.8 stable | [Official release](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable) |
| Terrain3D | 1.1.0 stable | [Tokisan Games release](https://github.com/TokisanGames/Terrain3D/releases/tag/v1.1.0-stable) |
| Blender | 4.5.9 LTS | [Blender ZIP and checksums](https://download.blender.org/release/Blender4.5/) |
| FFmpeg | 9.1 Essentials | [Gyan Windows builds linked by FFmpeg](https://ffmpeg.org/download.html#build-windows) |
| uv and CPython | 0.14.0 and 3.12.16 | [uv release](https://github.com/astral-sh/uv/releases/tag/0.14.0) |
| GIS wheels | Exact versions and hashes in `scripts/requirements.lock` | [PyPI](https://pypi.org/) |
| Git, Node.js, Codex CLI | Existing commands take precedence. Local fallback pins are 2.54.0, 24.17.0 and 0.180.0 | [Git for Windows](https://github.com/git-for-windows/git/releases/tag/v2.54.0.windows.1), [Node.js](https://nodejs.org/dist/v24.17.0/), [Codex](https://github.com/openai/codex/releases/tag/rust-v0.180.0) |

The GIS stack uses Rasterio for GDAL raster operations and Pyogrio for GDAL vector operations. PyOsmium reads PBF streams, and OpenCV uses the headless wheel. The Python target installs wheel packages only and disables the user site. Blender uses its bundled Python.

Setup retains partial downloads and verifies archives against the pinned upstream SHA-256 values. uv uses its pinned managed CPython distribution and checks the wheel hashes. Only the Windows and Linux x86-64 debug and release templates are extracted from the verified Godot bundle. Rerun setup after a network interruption. `.cache/` retains downloaded archives for repeat installs. Copy the whole workspace to move the environment. Codex authentication, Windows drivers and Windows GPU preferences depend on the host.

Terrain3D 1.1.0 gets a small setup-time compatibility patch for its display scale setting on first headless import. The source archive checksum still refers to the upstream release.

## Data and performance

See [data sources and redistribution terms](data/README.md) before using or distributing any source or derived asset. The raw data directories sit outside `game/` to avoid Godot importing the country-scale sources.

The project defaults to a 1280×720 viewport, MSAA disabled and a 2048-pixel directional shadow atlas. The target is the i7-11800H, RTX 3050 Laptop GPU with 4 GiB VRAM and 8 GB RAM. Future work should profile on this hardware and budget for streaming, texture mipmaps, limited collision activation and small processing windows. Run large data jobs separately from Blender and Godot on this machine.

## Phase 0 verification

On 31 December 2026, `setup.bat` completed and `check.bat` passed on Windows 10 Pro build 19045, with 7.71 GiB usable RAM and NVIDIA driver 610.78. Godot selected the RTX 3050 for Vulkan Forward+. Debug and release exports succeeded for Windows and Linux x86-64 using a temporary smoke project, and the Windows release executable started. FFmpeg encoded a synthetic test frame, Blender ran its bundled Python 3.11.11, and the GIS environment read the PBF, 64 district features and all 27 Copernicus tiles.

The installed GIS packages are NumPy 2.6.0, PyOsmium 4.4.0, PyProj 3.8.0, Shapely 2.2.0, Rasterio 1.5.2, Pyogrio 0.13.0, OpenCV Headless 5.1.0.95 and Pillow 13.0.0. Rasterio reports GDAL 3.12.2 and Pyogrio reports GDAL 3.12.4. Existing Git 2.54.0.windows.1, Node.js 24.17.0 and Codex CLI 0.180.0 passed version checks.

The workspace uses 2.71 GiB for the tools, project and verified data, plus 5.01 GiB of download and smoke-test cache. The large transfers were retried and the required checksums passed. GLO-90 was selected as the smaller nationwide elevation baseline after GLO-30 transfers stalled. RHD station-level data remains reference-only pending reuse terms.
