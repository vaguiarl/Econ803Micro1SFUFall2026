"""HTML pages for the guided Afriat proof lab."""

from html import escape
import re

STARTER_URL = ('https://raw.githubusercontent.com/vaguiarl/Econ803Micro1SFUFall2026/'
               'main/course/lean_workshop_2026_11_27/ECON803_Household_Lean_Starter.zip')


def lab_pages(lab):
    """Return the public anchor, picker label, and markup for each lab page."""
    course_title = escape(lab['title'])
    intro = lab['intro']
    pages = []

    def page(key, title, lead, body):
        if not re.fullmatch('lab-[a-z0-9]+(?:-[a-z0-9]+)*', key) or any(p[0] == key for p in pages):
            raise ValueError(f'Invalid or repeated lab slide ID: {key}')
        letter = chr(ord('A') + len(pages))
        name = f'Lab {letter}'
        content = f"""
<section class="slide lab-page" id="{key}" aria-label="{escape(name + '. ' + title, quote=True)}">
<header class="lab-running"><span>{course_title}</span><span>{name}</span></header>
<h2>{escape(title)}</h2>
<p class="lab-lead">{escape(lead)}</p>
{body}
</section>"""
        pages.append((key, f'{name}. {title}', content))

    points = ''.join(f'<li>{escape(item)}</li>' for item in intro['points'])
    page('lab-start', intro['title'], intro['lead'], f"""
<ol class="lab-points">{points}</ol>
<div class="lab-evidence"><h3>Before you begin</h3><div><p>{escape(intro['setup'])}</p>
<a class="starter-link" href="{STARTER_URL}">Download the Lean starter (ZIP)</a></div></div>""")

    model_text = '\n\n'.join(
        '\n\n'.join([m['title'], m['lead'], *(b['heading'] + '\n' + b['text'] for b in m['blocks']),
                     m['question']]) for m in lab['model'])
    for model in lab['model']:
        terms = ''.join(f"<div><dt>{escape(b['heading'])}</dt><dd>{escape(b['text'])}</dd></div>"
                        for b in model['blocks'])
        copy = ''
        if model is lab['model'][-1]:
            copy = f"""
<div class="model-actions"><button type="button" class="copy-model" aria-controls="whole-model">Copy economic model</button></div>
<dialog class="model-copy-dialog" aria-labelledby="model-copy-title">
<h3 id="model-copy-title">Economic model for Codex</h3><p>Press Ctrl+C or ⌘C to copy the selected text.</p>
<pre id="whole-model" tabindex="0">{escape(model_text)}</pre>
<form method="dialog"><button>Close</button></form></dialog>"""
        page('lab-' + model['id'], model['title'], model['lead'], f"""
<dl class="model-facts">{terms}</dl>
<p class="model-question">{escape(model['question'])}</p>{copy}""")

    for step in lab['steps']:
        key = 'lab-' + step['id']
        page(key, step['title'], step['lead'], f"""
<div class="lab-prompt">
<div class="lab-prompt-head"><h3>Prompt for Codex</h3>
<button type="button" class="copy-prompt" aria-controls="{key}-text">Copy prompt</button></div>
<pre id="{key}-text" tabindex="0"><code>{escape(step['prompt'])}</code></pre>
</div>
<div class="lab-evidence"><h3>Check your result</h3><p>{escape(step['check'])}</p></div>""")
    return pages


LAB_CSS = """
.lab-page{background:var(--paper);padding:30px 52px 33px;display:flex;flex-direction:column;align-items:stretch;gap:0}
.lab-running{display:flex;align-items:baseline;justify-content:space-between;gap:24px;border-bottom:1px solid var(--rule);
  padding-bottom:12px;color:var(--teal);font-size:17px;font-weight:bold;line-height:1.15}
.lab-running span:last-child{font-weight:normal;color:#476468;white-space:nowrap;flex-shrink:0}
.lab-page h2{font:bold 43px/1.1 Georgia,serif;margin:17px 0 10px;letter-spacing:-.02em}
.lab-lead{font-size:25px;line-height:1.25;margin:0 0 18px;max-width:1130px}
.lab-prompt{background:#173438;color:#f6fbf8;padding:15px 22px 19px;border-left:5px solid #459b83}
.lab-prompt-head{display:flex;align-items:center;justify-content:space-between;gap:18px;margin-bottom:11px}
.lab-prompt-head h3,.lab-evidence h3{margin:0;font-size:19px;line-height:1.2}
.lab-prompt-head h3{color:#a6e0c8}
.copy-prompt,.copy-model{font:bold 17px/1.1 Arial,sans-serif;border:1px solid #abc9c2;border-radius:4px;
  padding:8px 15px;color:var(--ink);background:#e7f3ec;cursor:pointer}
.copy-prompt:focus-visible,.lab-prompt pre:focus-visible{outline:3px solid #e8b277;outline-offset:3px}
.lab-prompt pre{white-space:pre-wrap;overflow-wrap:anywhere;tab-size:2;font:23px/1.32 Menlo,Consolas,monospace;margin:0}
.lab-prompt pre code{font:inherit}
.lab-evidence{border-top:1px solid var(--rule);margin-top:19px;padding-top:14px;display:grid;grid-template-columns:185px 1fr;gap:16px}
.lab-evidence h3{color:var(--teal);margin-top:3px}
.lab-evidence p{font-size:24px;line-height:1.25;margin:0;white-space:pre-line}
.starter-link{display:inline-block;margin-top:8px;color:var(--teal);font-size:21px;font-weight:bold}
.lab-points{max-width:1110px;margin:10px 0 12px;padding-left:45px;}
.lab-points li{padding:8px 0 8px 8px;font-size:27px;line-height:1.28}
.lab-points li::marker{color:var(--teal);font-weight:bold}
.model-facts{margin:0}
.model-facts>div{display:grid;grid-template-columns:235px 1fr;gap:18px;padding:13px 0;border-top:1px solid var(--rule)}
.model-facts dt{font:bold 25px/1.2 Georgia,serif;color:var(--teal)}
.model-facts dd{margin:0;font:24px/1.27 Arial,sans-serif;white-space:pre-line}
.model-question{margin:14px 0 0;padding:14px 20px;background:#e5f0ea;border-left:4px solid var(--teal);font:24px/1.3 Georgia,serif}
.model-actions{margin-top:8px}
.model-copy-dialog{max-width:min(46rem,90vw);max-height:83vh;overflow:auto;color:var(--ink);background:var(--paper);border:1px solid var(--rule)}
.model-copy-dialog h3{font: bold 1.4rem Georgia,serif;margin:.3em 0}
.model-copy-dialog pre{white-space:pre-wrap;overflow-wrap:anywhere;font:1rem/1.4 Arial,sans-serif;max-height:47vh;overflow:auto;padding:.6rem;background:white}
body.read .lab-page{display:block;}
.read .lab-running{font-size:1rem}
.read .lab-page h2{font-size:2rem;margin:.7em 0 .35em}
.read .lab-lead,.read .lab-evidence p,.read .lab-points li{font-size:1.12rem;line-height:1.5}
.read .lab-prompt{padding:.8rem 1rem}
.read .lab-prompt pre{font-size:1rem;line-height:1.45}
.read .lab-evidence{display:block}
.read .lab-evidence h3{margin:0 0 .4em}
.read .starter-link{font-size:1.05rem}
.read .lab-points{padding-left:1.75rem}
.read .model-facts>div{display:block;padding:.8rem 0}
.read .model-facts dt{font-size:1.2rem;margin:0 0 .3rem}
.read .model-facts dd,.read .model-question{font-size:1.12rem;line-height:1.45}
.read .copy-prompt{font-size:.95rem;flex-shrink:0}
@media print{.slide.lab-page,.slide.lab-page[hidden]{display:flex}.copy-prompt,.model-actions,.model-copy-dialog{display:none}}
"""


LAB_JS = """
main.addEventListener('click', async event=>{
  const button = event.target.closest('.copy-prompt,.copy-model');
  if(!button)return;
  const text = document.getElementById(button.getAttribute('aria-controls'));
  const dialog=text.closest('dialog');
  let copied=false;
  if(window.isSecureContext && navigator.clipboard){
    try{await navigator.clipboard.writeText(text.textContent);copied=true;}catch{}
  }
  if(!copied){
    if(dialog)dialog.showModal();
    text.focus({preventScroll:true});
    const range=document.createRange();
    range.selectNodeContents(text);
    const selection=window.getSelection();
    selection.removeAllRanges();
    selection.addRange(range);
    try{copied=document.execCommand('copy');}catch{}
    if(copied){selection.removeAllRanges();if(dialog)dialog.close();}
  }
  button.textContent=copied?'Copied':'Selected · press Ctrl+C or ⌘C';
  clearTimeout(button.resetCopyTimer);
  button.resetCopyTimer=setTimeout(()=>{button.textContent=dialog?'Copy economic model':'Copy prompt';},3500);
});
main.addEventListener('keydown',e=>{if(e.target.closest('dialog[open]'))e.stopPropagation();});
"""
