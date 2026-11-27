"""Build the course PDF archive from reviewed high resolution slide renders.

Usage: python3 archive_pdf.py RENDER_DIRECTORY OUTPUT.pdf
The editable presentation remains the authoring source. Requires reportlab.
"""
from pathlib import Path
import argparse
import json
from reportlab.pdfgen import canvas
from reportlab.lib.utils import ImageReader


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('render_directory', type=Path)
    parser.add_argument('output', type=Path)
    args = parser.parse_args()
    content = Path(__file__).with_name('content_research.json')
    slide_count = 1 + len(json.loads(content.read_text()))  # Cover plus content slides.
    frames = [args.render_directory / f'slide-{i}.png' for i in range(1, slide_count + 1)]
    if not all(p.is_file() for p in frames):
        parser.error(f'Expected reviewed slide-1.png through slide-{slide_count}.png.')
    pdf = canvas.Canvas(str(args.output), pagesize=(960, 540), pageCompression=1)
    pdf.setTitle('Lean, MathEconLib, and Household Bargaining')
    pdf.setAuthor('Victor Aguiar')
    pdf.setSubject('ECON 803 research lecture and Lean lab, November 27, 2026')
    for frame in frames:
        pdf.drawImage(ImageReader(str(frame)), 0, 0, width=960, height=540)
        pdf.showPage()
    pdf.save()


if __name__ == '__main__':
    main()
