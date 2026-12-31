# Bangladesh Bus Simulator

- Phase 0 covers the toolchain, data inventory, license records and environment checks. Wait for explicit scope before adding scenes, gameplay, world generation or simulation.
- Use Godot 4 Standard, GDScript, Forward+ and Jolt Physics. Keep tools, caches and raw sources outside `game/`. Run `setup.bat` after changing dependencies and `check.bat` before reporting a working environment.
- Preserve the original game design. Do not copy proprietary simulator assets or obtain Google Maps or Street View content.
- Preserve source URLs, snapshots, checksums, layer-specific licenses and attribution with every imported dataset. Maintain the provenance of derived assets and acquire permissions for publishing restricted sources.
- Design later world data for 1:1 scale in meters. Preserve source CRS and vertical datum, use projected tile-local coordinates, and plan origin rebasing. Require explicit conversion between source coordinates and Godot coordinates.
- Target Windows 10 x64 on the i7-11800H, RTX 3050 Laptop GPU with 4 GiB VRAM and 8 GB RAM. Use bounded I/O and windowed raster reads, and profile RAM, VRAM and frame times on target hardware. Keep streaming, LOD and simulation scope configurable.
- Preserve survey year, station, road link, direction, classes, times and sampling periods when processing historical counts. Document assumptions for historical traffic and calendar variation where measurements are missing.
- Pin downloads from official sources and verify integrity before extracting. Use project-relative paths, script exit codes and resumable operations. Use portable tools and host commands already available. Keep credentials and generated caches out of version control.
