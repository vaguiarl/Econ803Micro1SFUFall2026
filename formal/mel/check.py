"""Check each public theorem against the book's pinned MathEconLib."""
import json
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory

root = Path(__file__).resolve().parent
pin = 'e32922f1c700f7a0f2571e6cf13a1be5fd5adbe5'
manifest = json.loads((root/'lake-manifest.json').read_text())
dep = next(p for p in manifest['packages'] if p['name']=='matheconlib')
if dep['rev'] != pin or dep['url'] != 'https://github.com/matheconlib/matheconlib.git':
    raise SystemExit("MathEconLib revision mismatch")
sources = sorted((root/'Textbook').rglob('*.lean'))
names = []
imports = (root/'Textbook.lean').read_text()
for file in sources:
    module = '.'.join(file.relative_to(root).with_suffix('').parts)
    if f'import {module}' not in imports.splitlines():
        raise SystemExit(f"Missing root import for {file}")
    s = file.read_text()
    if re.search(r'\b(sorry|admit|native_decide|axiom|opaque|unsafe)\b',s):
        raise SystemExit(f"Untrusted declaration in {file}")
    stack, public = [], []
    for line in s.splitlines():
        if line.startswith('namespace '):
            stack.append(line.split()[1])
        elif line.startswith('end ') and stack and stack[-1] == line.split()[1]:
            stack.pop()
        elif match := re.match(r'^theorem ([\w.]+)', line):
            public.append('.'.join(stack + [match[1]]))
    if not public:
        raise SystemExit(f"No theorems found in {file}")
    names.extend(public)
if len(names) != len(set(names)):
    raise SystemExit('Duplicate public theorem')
subprocess.run(['lake','build'],cwd=root,check=True)
with TemporaryDirectory() as work:
    audit = Path(work)/'Trust.lean'
    audit.write_text('import Textbook\n' + ''.join('#print axioms '+n+'\n' for n in names))
    result = subprocess.run(['lake','env','lean',str(audit)],cwd=root,
                            capture_output=True,text=True)
    print(result.stdout, result.stderr)
    result.check_returncode()
allowed = {'propext','Classical.choice','Quot.sound'}
for name in names:
    found = re.search("'"+re.escape(name)+r"' (?:does not depend on any axioms|depends on axioms:\s*\[(.*?)\])", result.stdout, re.S)
    if not found:
        raise SystemExit(f'No axiom report for {name}')
    if found[1]:
        extra = {x.strip() for x in found[1].split(',')} - allowed
        if extra:
            raise SystemExit(f'{name} depends on {extra}')
print(f'PASS: {len(names)} public theorems in {len(sources)} modules with MathEconLib {pin}')
