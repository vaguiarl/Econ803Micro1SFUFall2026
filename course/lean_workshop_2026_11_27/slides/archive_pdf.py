"""Build the course PDF archive from reviewed high resolution slide renders.

Usage: python3 archive_pdf.py RENDER_DIRECTORY OUTPUT.pdf
The editable presentation supplies the base slides. Requires reportlab and pypdf.
"""
from pathlib import Path
import argparse
import json
import os
import shutil
import subprocess
from reportlab import rl_config
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen import canvas
from reportlab.lib.utils import ImageReader


PAGE_SIZE = (960, 540)


def search_font():
    """Prefer a Unicode mathematics font. Vera ships with ReportLab."""
    candidates = [Path(root) / 'DejaVuSans.ttf' for root in rl_config.TTFSearchPath]
    candidates.append(Path('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'))
    kpse = shutil.which('kpsewhich')
    if kpse:
        found = subprocess.run([kpse, 'DejaVuSans.ttf'], capture_output=True, text=True)
        if found.stdout.strip():
            candidates.append(Path(found.stdout.strip()))
    candidates.extend([Path('/System/Library/Fonts/Supplemental/Arial Unicode.ttf'),
                       Path(os.environ.get('WINDIR', 'C:/Windows')) / 'Fonts/arial.ttf'])
    font = next((str(p) for p in candidates if p.is_file()), 'Vera.ttf')
    pdfmetrics.registerFont(TTFont('SlideSearch', font))
    return 'SlideSearch'


def invisible_line(pdf, text, x, baseline, width, size, font, alignment='left'):
    if not text.strip():
        return
    advance = pdfmetrics.stringWidth(text, font, size)
    positioned_width = min(advance, width)
    if alignment == 'right':
        x += width - positioned_width
    elif alignment == 'center':
        x += (width - positioned_width) / 2
    line = pdf.beginText(x, baseline)
    line.setTextRenderMode(3)
    line.setFont(font, size)
    if advance > width:
        line.setHorizScale(100 * width / advance)
    # ActualText also preserves Unicode if the local font lacks a glyph.
    utf16 = 'FEFF' + text.encode('utf-16-be').hex()
    pdf.addLiteral(f'/Span << /ActualText <{utf16}> >> BDC')
    line.textOut(text)
    pdf.drawText(line)
    pdf.addLiteral('EMC')


def add_search_layer(pdf, layout_path, font):
    if not layout_path.is_file():
        return
    layout = json.loads(layout_path.read_text(encoding='utf-8'))
    slide = layout['slide']['position']
    width, height = slide['width'], slide['height']
    elements = [e for e in layout['elements']
                if e.get('kind') in ('textbox', 'table') and e.get('text', '').strip()]
    if not elements:
        return
    # Slide authors place body elements in reading order. The running header
    # and slide number sometimes precede the title in the drawing order.
    headings = [e for e in elements if e['kind'] == 'textbox'
                and e['position']['top'] < height / 3]
    if headings:
        title = max(headings, key=lambda e: e.get('style', {}).get('fontSize', 0))
        elements.remove(title)
        elements.insert(0, title)
    pdf.saveState()
    pdf.scale(PAGE_SIZE[0] / width, PAGE_SIZE[1] / height)
    for e in elements:
        rect = e['position']
        x, top, w, h = (rect[k] for k in ('left', 'top', 'width', 'height'))
        lines = e['text'].splitlines()
        if e['kind'] == 'table':
            rows = [row.split('\t') for row in lines]
            row_height = h / len(rows)
            cell_width = w / max(len(row) for row in rows)
            size = min(24, row_height * .6)
            for i, row in enumerate(rows):
                baseline = height - top - (i + .5) * row_height - size * .3
                for j, cell in enumerate(row):
                    invisible_line(pdf, cell, x + j * cell_width + 5, baseline,
                                   cell_width - 10, size, font)
        else:
            style = e.get('style', {})
            size = style.get('fontSize', 22)
            leading = min(1.2 * size, h / len(lines))
            for i, line in enumerate(lines):
                invisible_line(pdf, line, x, height - top - i * leading - size,
                               w, size, font, style.get('alignment'))
    pdf.restoreState()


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
    pdf = canvas.Canvas(str(args.output), pagesize=PAGE_SIZE, pageCompression=1)
    pdf.setTitle('Lean and the Collective Household')
    pdf.setAuthor('Victor Aguiar')
    pdf.setSubject('ECON 803 research lecture and Lean lab, November 27, 2026')
    font = search_font()
    for frame in frames:
        pdf.drawImage(ImageReader(str(frame)), 0, 0, width=960, height=540)
        add_search_layer(pdf, frame.with_suffix('.layout.json'), font)
        pdf.showPage()
    pdf.save()
    from update_prompt_pdf import update
    update(args.output, args.output, Path(__file__).with_name('household_proof_prompts.json'))


if __name__ == '__main__':
    main()
