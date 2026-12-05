"""Build and stamp Figure Atlas before publishing on GitHub Pages."""

import json
from pathlib import Path
import re
import time

from build_static import build_static_site


ROOT = Path(__file__).resolve().parent.parent
HOMEPAGE = ROOT / "index.html"
MANIFEST = ROOT / "version.json"
ASSETS = ("base.css", "style.css", "layout.css", "figures.js", "app.js", "update.js")


def stamp_release():
    previous = json.loads(MANIFEST.read_text(encoding="utf-8"))["version"]
    version = max(int(time.time()), previous + 1)
    html = HOMEPAGE.read_text(encoding="utf-8")
    markers = [r'(<meta name="figure-atlas-version" content=")\d+(?=")']
    markers.extend(rf'("(?:assets/{re.escape(name)})\?v=)\d+(?=")' for name in ASSETS)
    for pattern in markers:
        html, count = re.subn(pattern, lambda match: f"{match[1]}{version}", html)
        if count != 1:
            raise RuntimeError(f"Expected one release marker, found {count}: {pattern}")
    html = build_static_site(html, version)
    HOMEPAGE.write_text(html, encoding="utf-8")
    MANIFEST.write_text(f'{{"version":{version}}}\n', encoding="utf-8")
    print(f"Figure Atlas version {version}")


if __name__ == "__main__":
    stamp_release()
