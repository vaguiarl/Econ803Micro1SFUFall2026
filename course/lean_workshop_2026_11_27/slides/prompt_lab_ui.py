"""HTML pages for the guided Afriat proof lab."""

from html import escape
import re
from urllib.parse import quote

STARTER_URL = ('https://raw.githubusercontent.com/vaguiarl/Econ803Micro1SFUFall2026/'
               'main/course/lean_workshop_2026_11_27/ECON803_Household_Lean_Starter.zip')
LAUNCH_PROMPT = (
    "Start my ECON 803 household workshop. Use the existing lean_lab in this project if available. "
    "The student ZIP is at " + STARTER_URL + ". "
    "If my existing lab lacks the tutor, copy just its econ803-household skill folder from the ZIP into .agents/skills. "
    "In an empty project, extract the ZIP here once. In an unrelated project, ask me to open the lab "
    "or choose an empty folder and wait. In lean_lab, follow .agents/skills/econ803-household/SKILL.md. "
    "Introduce the household model, ask for my conjecture, and wait for my answer."
)
CODEX_URL = "codex://new?prompt=" + quote(LAUNCH_PROMPT, safe="")


def prompt_box(key, text, label, noun='prompt', placement='', print_text=False):
    """One disclosure and a separate copy action, usable even while collapsed."""
    field = escape(key, quote=True)
    title = escape(label, quote=True)
    print_body = f'<pre class="paper-prompt">{escape(text)}</pre>' if print_text else ''
    return f"""
<div class="prompt-box {placement}">
<details><summary><span class="when-closed">Show {noun}</span><span class="when-open">Hide {noun}</span></summary>
<div class="prompt-field"><textarea id="{field}" aria-label="{title}" readonly spellcheck="false" rows="8">{escape(text)}</textarea>
<p class="manual-copy" hidden>Text selected. Press ⌘C or Ctrl+C, or use your device’s Copy command.</p></div></details>
<button type="button" class="copy-text" aria-controls="{field}">Copy {noun}</button>
<span class="copy-status" role="status"></span>{print_body}</div>"""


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
<div class="lab-evidence lab-launch"><h3>Start in Codex</h3><div>
<p><a href="{CODEX_URL}">Open in Codex</a> to review and send the workshop prompt. Choose your lab folder or an empty project.</p>
<p>For manual setup, <a href="{STARTER_URL}">download the starter ZIP</a>, extract it, open <code>lean_lab</code> in Codex and send <code>$econ803-household</code>.</p>
{prompt_box('launch-command', '$econ803-household', 'Codex workshop command', noun='command', placement='launch-copy')}
</div></div>""")

    model_text = '\n\n'.join(
        '\n\n'.join([m['title'], m['lead'], *(b['heading'] + '\n' + b['text'] for b in m['blocks']),
                     m['question']]) for m in lab['model'])
    for model in lab['model']:
        terms = ''.join(f"<div><dt>{escape(b['heading'])}</dt><dd>{escape(b['text'])}</dd></div>"
                        for b in model['blocks'])
        copy = ''
        if model is lab['model'][-1]:
            copy = prompt_box('whole-model', model_text, 'Complete household model for Codex',
                              noun='economic model', placement='model-actions')
        page('lab-' + model['id'], model['title'], model['lead'], f"""
<dl class="model-facts">{terms}</dl>
<p class="model-question">{escape(model['question'])}</p>{copy}""")

    for step in lab['steps']:
        key = 'lab-' + step['id']
        page(key, step['title'], step['lead'], f"""
{prompt_box(key + '-text', step['prompt'], step['title'], print_text=True)}
<div class="lab-evidence"><h3>Check your result</h3><p>{escape(step['check'])}</p></div>""")
    return pages


LAB_CSS = """
.lab-page{background:var(--paper);padding:30px 52px 33px;display:flex;flex-direction:column;align-items:stretch;gap:0}
.lab-running{display:flex;align-items:baseline;justify-content:space-between;gap:24px;border-bottom:1px solid var(--rule);
  padding-bottom:12px;color:var(--teal);font-size:17px;font-weight:bold;line-height:1.15}
.lab-running span:last-child{font-weight:normal;color:#476468;white-space:nowrap;flex-shrink:0}
.lab-page h2{font:bold 43px/1.1 Georgia,serif;margin:17px 0 10px;letter-spacing:-.02em}
.lab-lead{font-size:25px;line-height:1.25;margin:0 0 18px;max-width:1130px}
.prompt-box{position:relative;background:#173438;color:#f6fbf8;border-left:5px solid #459b83}
.prompt-box details>summary{display:flex;align-items:center;gap:.55em;cursor:pointer;min-height:58px;
  padding:8px 175px 8px 18px;color:#e2f6ed;font:bold 20px/1.2 Arial,sans-serif;list-style:none}
.prompt-box summary::-webkit-details-marker{display:none}
.prompt-box summary::before{content:"";width:.46em;height:.46em;border:solid #a6e0c8;border-width:0 2px 2px 0;
  transform:rotate(-45deg);margin-right:.25em;flex-shrink:0}
.prompt-box details[open]>summary::before{transform:rotate(45deg)}
.prompt-box .when-open,.prompt-box details[open] .when-closed{display:none}
.prompt-box details[open] .when-open{display:inline}
.prompt-box summary:focus-visible,.copy-text:focus-visible,.prompt-field textarea:focus-visible{outline:3px solid #e8b277;outline-offset:-3px}
.copy-text{position:absolute;top:7px;right:10px;min-height:44px;padding:6px 14px;color:var(--ink);background:#e7f3ec;
  font:bold 18px/1.1 Arial,sans-serif;border:1px solid #abc9c2;border-radius:4px;cursor:pointer}
.prompt-field{padding:2px 15px 13px;background:#173438}
.prompt-field textarea{display:block;width:100%;field-sizing:content;min-height:5em;max-height:285px;overflow:auto;
  resize:none;padding:10px 14px;white-space:pre-wrap;overflow-wrap:anywhere;background:#fcfcf5;color:var(--ink);
  font:21px/1.38 Menlo,Consolas,monospace;border:1px solid #abc9c2;border-radius:3px}
.prompt-field .manual-copy{font:16px/1.25 Arial,sans-serif;margin:6px 0 0;color:white}
.copy-status{position:absolute;width:1px;height:1px;overflow:hidden;clip-path:inset(50%)}
.paper-prompt{display:none}
.lab-evidence h3{margin:0;font-size:19px;line-height:1.2}
.lab-evidence{border-top:1px solid var(--rule);margin-top:19px;padding-top:14px;display:grid;grid-template-columns:185px 1fr;gap:16px}
.lab-evidence h3{color:var(--teal);margin-top:3px}
.lab-evidence p{font-size:24px;line-height:1.25;margin:0;white-space:pre-line}
.lab-launch p+p{margin-top:.35em}
.lab-launch a{color:var(--teal);font-weight:bold}
.lab-launch code{font:.92em Menlo,Consolas,monospace}
.lab-launch .launch-copy{margin-top:8px}
.launch-copy .prompt-field textarea{height:2.4em;min-height:2.4em}
.lab-points{max-width:1110px;margin:10px 0 12px;padding-left:45px;}
.lab-points li{padding:8px 0 8px 8px;font-size:27px;line-height:1.28}
.lab-points li::marker{color:var(--teal);font-weight:bold}
.model-facts{margin:0}
.model-facts>div{display:grid;grid-template-columns:235px 1fr;gap:18px;padding:13px 0;border-top:1px solid var(--rule)}
.model-facts dt{font:bold 25px/1.2 Georgia,serif;color:var(--teal)}
.model-facts dd{margin:0;font:24px/1.27 Arial,sans-serif;white-space:pre-line}
.model-question{margin:14px 0 0;padding:14px 20px;background:#e5f0ea;border-left:4px solid var(--teal);font:24px/1.3 Georgia,serif}
.model-actions{margin-top:8px}
.model-actions details>summary{padding-right:240px}
body:not(.read) :is(.model-actions,.lecture-prompt) .prompt-field{position:absolute;z-index:1;bottom:100%;left:-5px;right:0;
  padding-top:12px;border-left:5px solid #459b83;box-shadow:0 -5px 14px #152f3324}
.lecture-prompt{position:absolute;width:508px;left:720px;top:430px}
.lecture-prompt.boundary-main{left:52px;top:600px;width:622px}
.lecture-prompt.boundary-followup{top:482px}
body.read .lab-page{display:block;}
.read .lab-running{font-size:1rem}
.read .lab-page h2{font-size:2rem;margin:.7em 0 .35em}
.read .lab-lead,.read .lab-evidence p,.read .lab-points li{font-size:1.12rem;line-height:1.5}
.read .prompt-box{width:auto;max-width:100%;position:relative;inset:auto;margin:12px 0}
.read .prompt-box details>summary{min-height:52px;font-size:1rem;padding:7px 125px 7px 10px}
.read .prompt-box .copy-text{top:4px;right:5px;padding:5px 8px;font-size:.95rem}
.read .model-actions details>summary{padding-right:173px}
.read .prompt-field textarea{font:1rem/1.45 ui-monospace,monospace;max-height:50dvh}
@media(max-width:360px){.read .model-actions details>summary{font-size:.92rem;padding-right:145px}
  .read .model-actions .copy-text{font-size:.83rem}}
.read .lab-evidence{display:block}
.read .lab-evidence h3{margin:0 0 .4em}
.read .lab-points{padding-left:1.75rem}
.read .model-facts>div{display:block;padding:.8rem 0}
.read .model-facts dt{font-size:1.2rem;margin:0 0 .3rem}
.read .model-facts dd,.read .model-question{font-size:1.12rem;line-height:1.45}
@media print{
  .slide.lab-page,.slide.lab-page[hidden]{display:flex}
  .prompt-box details,.copy-text,.copy-status,.model-actions,.lecture-prompt,.launch-copy{display:none}
  .paper-prompt{display:block;white-space:pre-wrap;overflow-wrap:anywhere;font:23px/1.32 Menlo,monospace;padding:18px;margin:0}
}
"""


LAB_JS = """
main.addEventListener('click', async event=>{
  const button = event.target.closest('.copy-text');
  if(!button)return;
  const box=button.closest('.prompt-box'), details=box.querySelector('details');
  const field=document.getElementById(button.getAttribute('aria-controls'));
  const manual=box.querySelector('.manual-copy'), status=box.querySelector('.copy-status');
  if(!button.dataset.label)button.dataset.label=button.textContent;
  clearTimeout(button.resetCopyTimer);
  manual.hidden=true;
  let copied=false;
  if(window.isSecureContext && navigator.clipboard){
    try{await navigator.clipboard.writeText(field.value);copied=true;}catch{}
  }
  if(!copied){
    const wasOpen=details.open;
    details.open=true;
    field.focus({preventScroll:true});
    field.select();
    try{copied=document.execCommand('copy');}catch{}
    if(copied){details.open=wasOpen;button.focus({preventScroll:true});}
    else{manual.hidden=false;}
  }
  button.textContent=copied?'Copied':button.dataset.label;
  status.textContent=copied?'Copied to clipboard.':manual.textContent;
  button.resetCopyTimer=setTimeout(()=>{button.textContent=button.dataset.label;status.textContent='';},2500);
});
"""
