"""Build the standalone lecture from the reviewed slide layouts and course artwork."""
import argparse
import base64
from html import escape
import io
import json
from pathlib import Path
import re

from PIL import Image
from prompt_lab_ui import LAB_CSS, LAB_JS, lab_pages, prompt_box

HERE = Path(__file__).resolve().parent
FIGURES = {10: 'afriat-budgets', 22: 'heat-envelope', 25: 'two-date-garp', 40: 'open-endpoint'}
PULL_REQUESTS = 'https://github.com/matheconlib/matheconlib'


def data_uri(content, mime):
    return f'data:{mime};base64,' + base64.b64encode(content).decode('ascii')


def position(rect):
    return ';'.join(f'{key}:{rect[key]:g}px' for key in ('left', 'top', 'width', 'height'))


def asset_paths(spec, number):
    paths = []
    if spec.get('image'):
        paths.append(HERE / 'lean_screens' / spec['image'])
    for field in ('formula', 'secondFormula'):
        if spec.get(field):
            paths.append(HERE / 'formulas' / (spec[field] + '.svg'))
    if number in FIGURES:
        paths.append(HERE / 'classroom_figures' / (FIGURES[number] + '.svg'))
    return paths


def image_tag(uri, alt, rect):
    return f'<img class="el artwork" style="{position(rect)}" src="{uri}" alt="{escape(alt, quote=True)}">'


def chart_image(frame, rect, size):
    with Image.open(frame) as image:
        sx, sy = image.width / size['width'], image.height / size['height']
        x, y = rect['left'], rect['top']
        chart = image.crop((round(x*sx), round(y*sy), round((x+rect['width'])*sx), round((y+rect['height'])*sy)))
        if chart.convert('RGB').getcolors(1) is not None:
            raise ValueError(f'Empty chart in {frame}')
        out = io.BytesIO()
        chart.save(out, 'PNG', optimize=True)
    return image_tag(data_uri(out.getvalue(), 'image/png'),
                     'With the second good fixed at 1, utility is the lower of q − 2 and 2q − 3. The two lines meet at q = 1.',
                     rect)


def table_element(el, number):
    rows = [row.split('\t') for row in el['text'].splitlines()]
    # The source layout exports the table's total extent and cell values.
    # These column proportions reproduce the original wide data and narrow trace tables.
    weights = {
        20: [.65,1.66,1.34,1.15,.8,.8], 24: [1.27,1,1],
        27: [.9,1.18,1.65], 29: [1.27,1,1], 30: [1.6,1,1,1],
        41: [.55,1.05,1.55,1.75,1.1,1.1],
    }.get(number, [1] * len(rows[0]))
    colgroup = ''.join(f'<col style="width:{100*w/sum(weights):.3f}%">' for w in weights)
    def cells(values, tag):
        return '<tr>' + ''.join(f'<{tag}>{escape(v)}</{tag}>' for v in values) + '</tr>'
    head = cells(rows[0], 'th')
    body = ''.join(cells(row, 'td') for row in rows[1:])
    size = 24 if el['position']['width'] > 700 else 19
    return (f'<div class="el tbl" style="{position(el["position"])};font-size:{size}px"><table>'
            f'<colgroup>{colgroup}</colgroup><thead>{head}</thead><tbody>{body}</tbody></table></div>')


def textbox(el, title, number):
    text, style = el['text'], el['style']
    rect = el['position']
    css = [position(rect), f'font-size:{style["fontSize"]}px',
           f'font-family:{style.get("typeface","Arial")},sans-serif',
           f'color:{style.get("color","#152F33")}', f'text-align:{style.get("alignment","left")}']
    tag, role = 'p', 'prose'
    if ' '.join(text.split()) == title:
        tag, role = ('h1' if number == 1 else 'h2'), 'heading'
    elif style.get('typeface') == 'Menlo':
        tag, role = 'pre', 'code'
    elif number > 1 and rect['top'] < 60:
        role = 'running'
        if re.fullmatch(r'\d+ / \d+', text):
            text = f'Slide {number}'
    elif style.get('bold') and style.get('typeface') == 'Georgia':
        tag, role = 'h3', 'subheading'
    if style.get('bold'):
        css.append('font-weight:bold')
    content = escape(text)
    if number == 16:
        for item in (201, 296, 304, 305):
            section = 'issues' if item == 201 else 'pull'
            content = content.replace(f'#{item}', f'<a href="{PULL_REQUESTS}/{section}/{item}">#{item}</a>')
    return f'<{tag} class="el txt {role}" style="{escape(";".join(css), quote=True)}">{content}</{tag}>'


def classroom_prompts(spec, number):
    if number == 17:
        example = json.loads((HERE / 'classroom_lean.json').read_text())['17']
        text = 'Open AfriatDemo.lean. ' + ' '.join(example['lines']).strip('“”')
        return prompt_box('demo-certificate-text', text, example['heading'], placement='lecture-prompt')
    if number == 26:
        search = json.loads((HERE / 'classroom_household.json').read_text())['26']
        return prompt_box('lindahl-search-text', search['prompt'], spec['title'], placement='lecture-prompt')
    if number == 50:
        follow = json.loads((HERE / 'classroom_research.json').read_text())['50']
        return (prompt_box('boundary-text', spec['text'], spec['title'], placement='lecture-prompt boundary-main')
                + prompt_box('boundary-premise-text', follow['prompt'], follow['heading'],
                             noun='question', placement='lecture-prompt boundary-followup'))
    return ''


def slide(render_dir, spec, number):
    raw = (render_dir / f'slide-{number}.layout.json').read_text()
    data = json.loads(raw)
    size = data['slide']['position']
    if (size['width'], size['height']) != (1280, 720):
        raise ValueError('Unexpected course slide dimensions')
    elements = data['elements']
    headings = [e for e in elements if e['kind'] == 'textbox' and e['position']['top'] < 230]
    heading = max(headings, key=lambda e: e['style']['fontSize'])
    title = ' '.join(heading['text'].split())
    images = asset_paths(spec, number)
    image_elements = [e for e in elements if e['kind'] == 'image']
    if len(images) != len(image_elements):
        raise ValueError(f'Slide {number}: {len(images)} source images for {len(image_elements)} positions')
    image_iter = iter(images)
    parts = []
    for el in elements:
        kind, rect = el['kind'], el['position']
        if kind == 'textbox':
            parts.append(textbox(el, title, number))
        elif kind == 'shape':
            parts.append(f'<div aria-hidden="true" class="el shape" style="{position(rect)};background:{el["fillColor"]}"></div>')
        elif kind == 'image':
            source = next(image_iter)
            mime = 'image/svg+xml' if source.suffix == '.svg' else 'image/png'
            alt = el.get('alt', '') or source.stem
            if source.parent.name == 'formulas':
                tex = source.with_suffix('.tex').read_text()
                math = re.search(r'\\displaystyle (.*?)\$\s*\\end\{document\}', tex, re.S)
                if math:
                    alt = f'{alt.replace("_"," ")}. {math.group(1)}'
            parts.append(image_tag(data_uri(source.read_bytes(), mime), alt, rect))
        elif kind == 'table':
            parts.append(table_element(el, number))
        elif kind == 'chart':
            parts.append(chart_image(render_dir / f'slide-{number}.png', rect, size))
        else:
            raise ValueError(f'Slide {number}: unhandled element {kind}')
    if number == 1:
        parts.append('<a class="el workshop-entry" href="#lab-start">Start the workshop in Codex →</a>')
    prompts = classroom_prompts(spec, number)
    if prompts:
        parts.append(prompts)
    bg = data['slide']['backgroundColor']
    label = escape(f'Slide {number}. {title}', quote=True)
    markup = f'<section class="slide" id="slide-{number}" aria-label="{label}" style="background:{bg}">' + '\n'.join(parts) + '</section>'
    return title, markup


CSS = """
:root{color-scheme:light;--ink:#152f33;--paper:#f7f3e9;--rule:#c7d0cb;--teal:#006b61}
*{box-sizing:border-box}
body{margin:0;background:#152f33;color:var(--ink);font-family:Arial,sans-serif}
button,select{font:inherit}
main{height:calc(100dvh - 54px);display:grid;grid-template: minmax(0,1fr) / minmax(0,1fr);place-items:center;overflow:hidden}
.slide{position:relative;width:1280px;height:720px;overflow:hidden;grid-area:1/1;transform:scale(var(--scale,1));transform-origin:center}
.slide[hidden]{display:none}
.el{position:absolute;margin:0}
.txt{white-space:pre-wrap;line-height:1.18;overflow:visible;font-weight:normal}
pre.txt{white-space:pre;font-variant-ligatures:none}
.artwork{object-fit:contain}
.tbl table{width:100%;height:100%;border-collapse:collapse;table-layout:fixed}
th,td{padding:5px 9px;text-align:left;border:1px solid #c3d4cf;font-weight:normal;line-height:1.15}
th{background:var(--teal);color:white;font-weight:bold}td{background:white}tr:nth-child(even) td{background:#f0f5f1}
a{color:inherit;text-decoration:underline;text-underline-offset:2px}
.workshop-entry{left:805px;top:642px;color:var(--teal);font:bold 23px/1.3 Arial,sans-serif;padding:5px 0}
.read .workshop-entry{display:inline-block;font-size:1.05rem}
@media print{.workshop-entry{display:none}}
nav{height:54px;display:flex;align-items:center;justify-content:center;gap:10px;background:#102628;color:white;padding:5px 10px}
button,select{border:1px solid #526968;border-radius:4px;color:#fff;background:#203e3c;padding:5px 10px;min-height:35px}
button{cursor:pointer}button:disabled{opacity:.42;cursor:default}button:focus-visible,select:focus-visible,a:focus-visible{outline:3px solid #eea868;outline-offset:2px}
select{max-width:min(40vw,31rem)} #count{font-variant-numeric:tabular-nums;white-space:nowrap}
body.read{background:var(--paper)}.read main{display:block;height:auto;overflow:visible;padding:18px max(4vw,12px) 76px}
.read .slide{width:min(100%,780px);height:auto;overflow:visible;transform:none;margin:auto;padding:16px 0 24px;background:transparent!important}
.read .el{position:static!important;width:auto!important;height:auto!important;max-width:100%;margin:0 0 .7em}
.read .shape,.read .running{display:none}.read .txt{font:normal 1.12rem/1.5 Arial,sans-serif!important;color:var(--ink)!important;text-align:left!important;white-space:normal}
.read .heading{font:bold 2rem/1.16 Georgia,serif!important}.read .subheading{font:bold 1.4rem/1.28 Georgia,serif!important;color:var(--teal)!important}
.read .code{font:1rem/1.45 ui-monospace,monospace!important;white-space:pre!important;overflow-x:auto;background:#e5ebe6;padding:1em;border-radius:3px}
.read .artwork{display:block;width:auto!important;max-width:100%;height:auto!important;max-height:460px;margin:1em auto}
.read .tbl{overflow-x:auto;font-size:1rem!important}.read .tbl table{min-width:min(570px,100%);table-layout:auto}
.read nav{position:fixed;bottom:0;left:0;right:0}.read .slide:not(:first-child){border-top:1px solid var(--rule)}
@media(max-width:620px){nav{gap:4px;padding:4px}button,select{padding:4px 7px;font-size:14px}select{max-width:27vw}#count{font-size:13px}}
@media print{@page{size:1280px 720px;margin:0}body,main{background:white}main{display:block;height:auto;overflow:visible}nav{display:none}.slide,.slide[hidden]{display:block;transform:none;page-break-after:always;break-after:page}.slide:last-child{break-after:auto;page-break-after:auto}*{print-color-adjust:exact;-webkit-print-color-adjust:exact}}
"""

JS = """
const slides = [...document.querySelectorAll('.slide')];
const picker = document.querySelector('#picker'), count = document.querySelector('#count');
const prev = document.querySelector('#prev'), next = document.querySelector('#next');
const read = document.querySelector('#read'), full = document.querySelector('#full');
const main = document.querySelector('main');
let index = 0, reading = matchMedia('(max-width: 650px) and (orientation: portrait)').matches;
function fromHash(){
  return Math.max(0, slides.findIndex(s=>s.id===location.hash.slice(1)));
}
function fit(){
  document.documentElement.style.setProperty('--scale', Math.min(main.clientWidth/1280, main.clientHeight/720));
}
function controls(){
  picker.selectedIndex=index; count.textContent=(index+1)+' / '+slides.length;
  prev.disabled=index===0; next.disabled=index===slides.length-1;
}
function show(i, update=false){
  index = Math.max(0, Math.min(slides.length-1, i));
  slides.forEach((s,j)=>s.hidden=!reading && j!==index);
  document.body.classList.toggle('read',reading);
  controls();
  read.textContent=reading?'Slides':'Read'; read.setAttribute('aria-pressed',String(reading));
  if(update && location.hash!=='#'+slides[index].id) history.pushState(null,'','#'+slides[index].id);
  if(reading) slides[index].scrollIntoView({block:'start'});
  else {window.scrollTo(0,0);fit();}
}
prev.addEventListener('click',()=>show(index-1,true));
next.addEventListener('click',()=>show(index+1,true));
picker.addEventListener('change',()=>show(picker.selectedIndex,true));
read.addEventListener('click',()=>{reading=!reading;show(index);});
document.addEventListener('keydown',e=>{
  if(e.altKey||e.ctrlKey||e.metaKey||e.shiftKey||['SELECT','INPUT','TEXTAREA'].includes(e.target.tagName))return;
  let to;
  if(['ArrowRight','PageDown'].includes(e.key))to=index+1;
  if(['ArrowLeft','PageUp'].includes(e.key))to=index-1;
  if(e.key==='Home')to=0;
  if(e.key==='End')to=slides.length-1;
  if(to!==undefined){e.preventDefault();show(to,true);}
});
full.hidden = !document.fullscreenEnabled;
full.addEventListener('click',async()=>{
  try{if(document.fullscreenElement)await document.exitFullscreen();else await document.documentElement.requestFullscreen();}
  catch{full.hidden=true;}
});
document.addEventListener('fullscreenchange',()=>{full.textContent=document.fullscreenElement?'Exit fullscreen':'Fullscreen';fit();});
window.addEventListener('resize',()=>{if(!reading)fit()});
window.addEventListener('hashchange',()=>show(fromHash()));
window.addEventListener('scroll',()=>{
  if(!reading)return;
  const i=slides.findIndex(s=>s.getBoundingClientRect().bottom>innerHeight*.27);
  if(i>=0 && i!==index){index=i;controls();history.replaceState(null,'','#'+slides[i].id);}
},{passive:true});
let priorReading=false;
window.addEventListener('beforeprint',()=>{priorReading=reading;reading=false;document.body.classList.remove('read');});
window.addEventListener('afterprint',()=>{reading=priorReading;show(index);});
show(fromHash());
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('render_directory', type=Path)
    parser.add_argument('output', type=Path)
    args = parser.parse_args()
    specs = [{}] + json.loads((HERE / 'content_research.json').read_text())
    lab = json.loads((HERE / 'household_proof_prompts.json').read_text())
    pages = []
    for n, spec in enumerate(specs, 1):
        title, markup = slide(args.render_directory, spec, n)
        pages.append((f'slide-{n}', f'{n}. {title}', markup))
        if n == 23:
            pages.extend(lab_pages(lab))
    options = ''.join(f'<option value="{key}">{escape(label)}</option>' for key, label, _ in pages)
    slides = '\n'.join(markup for _, _, markup in pages)
    html = f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Lean and the collective household · ECON 803</title><style>{CSS}{LAB_CSS}</style></head>
<body><main aria-label="Lecture slides">{slides}</main><nav aria-label="Lecture controls">
<button id="prev" aria-label="Previous slide">←</button><select id="picker" aria-label="Choose a slide">{options}</select>
<button id="next" aria-label="Next slide">→</button><span id="count" aria-live="polite"></span>
<button id="read" title="Switch between all slides in reading order and a single projected slide" aria-pressed="false">Read</button>
<button id="full">Fullscreen</button></nav><script>{JS}{LAB_JS}</script></body></html>"""
    args.output.write_text(html, encoding='utf-8')


if __name__ == '__main__':
    main()
