from importlib.metadata import version
from pathlib import Path

import cv2
import numpy as np
import osmium
from PIL import Image
import pyogrio
from pyproj import Transformer
import rasterio
from shapely.geometry import Point

for package in ("numpy", "osmium", "pyproj", "shapely", "rasterio", "pyogrio", "opencv-python-headless", "pillow"):
    print(f"{package} {version(package)}")
assert Point(0, 0).distance(Point(3, 4)) == 5
east, north = Transformer.from_crs(4326, 32646, always_xy=True).transform(90.4, 23.8)
assert east > 200_000 and north > 2_000_000
assert Image.fromarray(cv2.cvtColor(np.zeros((8, 8, 3), dtype=np.uint8), cv2.COLOR_BGR2GRAY)).size == (8, 8)

pbf = Path("data/osm/bangladesh-261229.osm.pbf")
with osmium.io.Reader(str(pbf)) as reader:
    print(f"OSM source generator {reader.header().get('generator')}")
for first in osmium.FileProcessor(pbf):
    print(f"OSM first object {first.type_str()} {first.id}")
    break
else:
    raise AssertionError("OSM extract contains no entities")

districts = pyogrio.read_info("data/boundaries/bgd-adm2.geojson")
assert districts["features"] == 64, districts["features"]
print("District layer has 64 features")

tiles = sorted(Path("data/dem").glob("*.tif"))
assert tiles, "DEM tiles missing"
for tile in tiles:
    with rasterio.open(tile) as dataset:
        assert dataset.crs.to_epsg() == 4326 and dataset.count == 1
        assert dataset.read(1, window=((32, 34), (32, 34))).size == 4
print(f"Read {len(tiles)} DEM tiles. GDAL {rasterio.__gdal_version__} raster, {pyogrio.__gdal_version_string__} vector.")
