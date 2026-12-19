#!/usr/bin/env python3
"""Rebuild common/globe/ (only needed to change the map or the shader). Needs Pillow and qt6-shadertools.

usage: tools/make-globe.py [ne_50m_admin_0_countries.geojson]   (without it, only the shader)
Map data: https://github.com/nvkelso/natural-earth-vector (public domain)

world.png is equirectangular: R = land (darker on borders), G and B = the two letters
of the country's ISO code (A=1..Z=26, times 9), so the shader can match a country.
"""
import json, pathlib, subprocess, sys
from PIL import Image, ImageDraw

W, H, SS = 2048, 1024, 2  # SS: supersampling of the land channel
OUT = pathlib.Path(__file__).resolve().parent.parent / "common" / "globe"


def points(ring, scale):
    return [((lon + 180) / 360 * W * scale, (90 - lat) / 180 * H * scale) for lon, lat, *_ in ring]


def on_map_edge(a, b):  # cuts at the antimeridian and the south pole are not real borders
    return (abs(a[0]) > 179.9 and abs(b[0]) > 179.9) or (a[1] < -89.9 and b[1] < -89.9)


def build_map(path):
    land = Image.new("L", (W * SS, H * SS))
    first, second = Image.new("L", (W, H)), Image.new("L", (W, H))
    borders = []

    for feature in json.load(open(path))["features"]:
        code = feature["properties"]["ISO_A2_EH"]
        letters = [(ord(c) - 64) * 9 for c in code] if code.isalpha() and len(code) == 2 else [0, 0]
        geometry = feature["geometry"]
        polygons = geometry["coordinates"] if geometry["type"] == "MultiPolygon" else [geometry["coordinates"]]
        for rings in polygons:
            for scale, targets in ((SS, [(land, 255)]), (1, [(first, letters[0]), (second, letters[1])])):
                mask = Image.new("1", (W * scale, H * scale))
                draw = ImageDraw.Draw(mask)
                for i, ring in enumerate(rings):  # first ring is the outline, the rest are holes
                    draw.polygon(points(ring, scale), fill=int(i == 0))
                for image, value in targets:
                    image.paste(value, mask=mask)
            borders += rings

    draw = ImageDraw.Draw(land)
    for ring in borders:
        for a, b in zip(ring, ring[1:]):
            if not on_map_edge(a, b):
                draw.line(points([a, b], SS), fill=90, width=3)

    land = land.resize((W, H), Image.LANCZOS)
    Image.merge("RGB", (land, first, second)).save(OUT / "world.png", optimize=True)


if len(sys.argv) > 1:
    build_map(sys.argv[1])
subprocess.run(["/usr/lib/qt6/bin/qsb", "--glsl", "100 es,120,150", "--hlsl", "50", "--msl", "12",
                "-o", OUT / "globe.frag.qsb", OUT / "globe.frag"], check=True)
