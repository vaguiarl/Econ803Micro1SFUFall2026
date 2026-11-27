"""Insert or refresh the Codex household lab in the course PDF (ReportLab and pypdf).

Run from any directory: python3 slides/update_prompt_pdf.py
Use --source and --output for a separate copy. The original slides are never rasterized.
"""
import argparse
from io import BytesIO
import json
import os
from pathlib import Path
from string import ascii_uppercase
import tempfile

from pypdf import PdfReader, PdfWriter
from pypdf.constants import PageLabelStyle
from pypdf.generic import NameObject, TextStringObject
from reportlab.lib.colors import HexColor
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfgen.canvas import Canvas

from archive_pdf import search_font


HERE = Path(__file__).resolve().parent
DECK = HERE.parent / 'ECON803_Lean_Household_Bargaining_Slides.pdf'
SITE = 'https://vaguiarl.github.io/Econ803Micro1SFUFall2026/'
STARTER = ('https://raw.githubusercontent.com/vaguiarl/Econ803Micro1SFUFall2026/main/'
           'course/lean_workshop_2026_11_27/ECON803_Household_Lean_Starter.zip')
MARKER = '/ECON803ProofLab'
INSERT_AT = 23
W, H = 960, 540
PAPER, INK, TEAL = '#F7F3E9', '#152F33', '#006B61'
MUTED, RULE, BOX = '#476468', '#BBCAC5', '#E5F0EA'


def wrap(text, font, size, width):
    lines = []
    for paragraph in text.split('\n'):
        line = ''
        for word in paragraph.split():
            candidate = f'{line} {word}' if line else word
            if line and pdfmetrics.stringWidth(candidate, font, size) > width:
                lines.append(line)
                line = word
            else:
                line = candidate
        lines.append(line)
    return lines


def fitted(text, font, size, min_size, width, height):
    while size >= min_size:
        lines = wrap(text, font, size, width)
        if (len(lines) * size * 1.25 <= height and
                all(pdfmetrics.stringWidth(s, font, size) <= width for s in lines)):
            return lines, size
        size -= 0.5
    raise ValueError(f'Text does not fit its slide at {min_size} pt: {text}')


def text_block(c, text, x, top, width, height, font, size, min_size, color=INK, copy=False):
    lines, size = fitted(text, font, size, min_size, width, height)
    c.setFillColor(HexColor(color))
    c.setFont(font, size)
    if copy:
        # Copying a complete prompt retains the original paragraphs and punctuation.
        utf16 = 'FEFF' + text.encode('utf-16-be').hex()
        c.addLiteral(f'/Span << /ActualText <{utf16}> >> BDC')
    for i, line in enumerate(lines):
        c.drawString(x, H - top - size - i * size * 1.25, line)
    if copy:
        c.addLiteral('EMC')
    return top + len(lines) * size * 1.25


def box(c, x, top, width, height, color):
    c.setFillColor(HexColor(color))
    c.rect(x, H - top - height, width, height, stroke=0, fill=1)


def model_body(c, item, top, font):
    """Lay out the model primitives and close with a question students answer."""
    qlines, qsize = fitted(item['question'], font, 17, 15, 842, 65)
    qtop = 478 - (34 + len(qlines)*qsize*1.25)
    blocks = item['blocks']
    for size in (18, 17, 16, 15):
        heights = [max(len(wrap(b['text'], font, size, 665))*size*1.25,
                       len(wrap(b['heading'], 'Helvetica-Bold', 15, 184))*15*1.25) + 20
                   for b in blocks]
        if sum(heights) <= qtop - top - 8:
            break
    else:
        raise ValueError(f"Model text exceeds the page on {item['title']}")
    for b, height in zip(blocks, heights):
        box(c, 40, top, 880, 1, RULE)
        text_block(c, b['heading'], 42, top+8, 184, height-13,
                   'Helvetica-Bold', 15, 15, TEAL)
        text_block(c, b['text'], 250, top+8, 665, height-13, font, size, size)
        top += height
    box(c, 40, qtop, 880, 478-qtop, BOX)
    text_block(c, 'Before you state the theorem', 57, qtop+6, 843, 19,
               'Helvetica-Bold', 13, 13, TEAL)
    text_block(c, item['question'], 57, qtop+25, 842, 478-qtop-26, font, qsize, qsize)


def lab_pages(spec):
    font = search_font()
    output = BytesIO()
    c = Canvas(output, pagesize=(W, H), invariant=1)
    slides = [('start', spec['intro'])] + [(entry['id'], entry)
              for entry in [*spec.get('model', []), *spec['steps']]]
    if len(slides) > len(ascii_uppercase) or len({name for name, _ in slides}) != len(slides):
        raise ValueError('Expected unique lab slide identifiers and at most 26 lab pages')
    for i, (name, item) in enumerate(slides):
        box(c, 0, 0, W, H, PAPER)
        text_block(c, 'The collective household   /   Codex and Lean', 40, 15, 740, 25,
                   'Helvetica-Bold', 12, 12, TEAL)
        c.setFillColor(HexColor(MUTED))
        c.setFont('Helvetica', 12)
        c.drawRightString(W-40, H-27, 'Lab ' + ascii_uppercase[i])
        box(c, 40, 39, 880, 1, RULE)
        y = text_block(c, item['title'], 40, 49, 880, 64, 'Times-Bold', 34, 24)
        y = text_block(c, item['lead'], 40, y+8, 870, 76, font, 17, 14) + 18
        if i == 0:
            for point in item['points']:
                box(c, 42, y+10, 11, 2, TEAL)
                y = text_block(c, point, 67, y, 835, 60, font, 18, 14) + 13
            y += 3
            box(c, 40, y, 880, 479-y, BOX)
            text_block(c, 'Open the student project', 56, y+9, 845, 21,
                       'Helvetica-Bold', 13, 13, TEAL)
            text_block(c, item['setup'], 56, y+32, 845, 475-y-32, font, 16, 12)
        elif 'blocks' in item:
            model_body(c, item, y, font)
        else:
            # Lay out the prompt and its checkpoint from their measured lengths.
            checks, check_size = fitted(item['check'], font, 16, 14, 860, 69)
            check_height = len(checks)*check_size*1.25
            check_top = 477 - check_height - 20
            panel_end = check_top - 17
            box(c, 40, y, 880, panel_end-y, BOX)
            box(c, 40, y, 4, panel_end-y, TEAL)
            text_block(c, 'Paste into Codex', 58, y+12, 840, 25,
                       'Helvetica-Bold', 14, 14, TEAL)
            text_block(c, item['prompt'], 58, y+40, 842, panel_end-y-48,
                       font, 20, 15, copy=True)
            text_block(c, 'Check your result', 40, check_top, 850, 18,
                       'Helvetica-Bold', 13, 13, TEAL)
            text_block(c, item['check'], 40, check_top+20, 860, check_height+.1,
                       font, check_size, check_size)
        box(c, 40, 495, 880, 1, RULE)
        c.setFont('Helvetica', 12)
        c.setFillColor(HexColor(TEAL))
        link_text = 'Copy this prompt in your browser' if 'prompt' in item else 'Open this slide in your browser'
        links = [(40, link_text, SITE+'#lab-'+name)]
        if i == 0:
            links.append((250, 'Download the Lean starter', STARTER))
        c.setStrokeColor(HexColor(TEAL))
        for x, text, url in links:
            link_width = pdfmetrics.stringWidth(text, 'Helvetica', 12)
            c.drawString(x, 22, text)
            c.line(x, 20, x+link_width, 20)
            c.linkURL(url, (x-1, 18, x+link_width+3, 34), relative=0, thickness=0)
        c.showPage()
    c.save()
    return PdfReader(output), [s[0] for s in slides]


def update(source, destination, prompts):
    original = PdfReader(BytesIO(source.read_bytes()))
    keep = [i for i, p in enumerate(original.pages) if MARKER not in p]
    if len(keep) != 52:
        raise ValueError(f'Expected 52 original lecture slides, found {len(keep)}')
    inserted, ids = lab_pages(json.loads(prompts.read_text()))
    writer = PdfWriter()
    writer.append(original, pages=keep)
    if original.metadata:
        writer.add_metadata(original.metadata)
    for i, (page, name) in enumerate(zip(inserted.pages, ids)):
        page[NameObject(MARKER)] = TextStringObject(name)
        writer.insert_page(page, INSERT_AT+i)
    end = INSERT_AT + len(ids)
    writer.set_page_label(0, INSERT_AT-1, PageLabelStyle.DECIMAL, start=1)
    writer.set_page_label(INSERT_AT, end-1, PageLabelStyle.UPPERCASE_LETTER, prefix='Lab ', start=1)
    writer.set_page_label(end, len(writer.pages)-1, PageLabelStyle.DECIMAL, start=INSERT_AT+1)
    # Explicit named destinations remain usable when physical PDF page numbers move.
    names = original.named_destinations
    for i in range(len(keep)):
        name = f'slide-{i+1}'
        if name not in names:
            writer.add_named_destination(name, i if i<INSERT_AT else i+len(ids))
    for i, name in enumerate(ids):
        writer.add_named_destination('lab-'+name, INSERT_AT+i)
    with tempfile.NamedTemporaryFile(dir=destination.parent, suffix='.pdf', delete=False) as f:
        tmp = Path(f.name)
    try:
        writer.write(tmp)
        os.chmod(tmp, destination.stat().st_mode & 0o777 if destination.exists() else 0o644)
        tmp.replace(destination)
    finally:
        tmp.unlink(missing_ok=True)
    return len(writer.pages)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', type=Path, default=DECK)
    parser.add_argument('--output', type=Path, default=DECK)
    parser.add_argument('--prompts', type=Path, default=HERE/'household_proof_prompts.json')
    args = parser.parse_args()
    print(f'{update(args.source, args.output, args.prompts)} slides written to {args.output}')
