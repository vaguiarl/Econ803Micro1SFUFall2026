"""Build portable PNGs for the editable presentation. The HTML uses the original SVGs.

Run python3 slides/build_display_images.py with Playwright and Chrome or Chromium.
"""
import base64
import json
from pathlib import Path
from xml.etree import ElementTree

from playwright.sync_api import sync_playwright


def main():
    src = Path(__file__).resolve().parent
    slides = json.loads((src / "content_research.json").read_text())
    formulas = {slide[key] for slide in slides for key in ("formula", "secondFormula") if key in slide}
    sources = sorted(src / "formulas" / (name + ".svg") for name in formulas)
    sources.extend(sorted((src / "classroom_figures").glob("*.svg")))
    out = src / "display_images"
    out.mkdir(exist_ok=True)
    with sync_playwright() as playwright:
        if Path(playwright.chromium.executable_path).is_file():
            browser = playwright.chromium.launch()
        else:
            browser = playwright.chromium.launch(channel="chrome")
        page = browser.new_page()
        for source in sources:
            svg = source.read_bytes()
            _, _, width, height = map(float, ElementTree.fromstring(svg).attrib["viewBox"].split())
            pixels = 2200 if source.parent.name == "formulas" else 1450
            png = page.evaluate("""async ({svg, width, height}) => {
              const image = new Image();
              image.src = 'data:image/svg+xml;base64,' + svg;
              await image.decode();
              const canvas = document.createElement('canvas');
              canvas.width = width;
              canvas.height = height;
              canvas.getContext('2d').drawImage(image, 0, 0, width, height);
              return canvas.toDataURL('image/png').split(',')[1];
            }""", {"svg": base64.b64encode(svg).decode(), "width": pixels,
                   "height": max(1, round(pixels * height / width))})
            (out / source.with_suffix(".png").name).write_bytes(base64.b64decode(png))
        browser.close()
    print(f"Prepared {len(sources)} classroom images.")


if __name__ == "__main__":
    main()
