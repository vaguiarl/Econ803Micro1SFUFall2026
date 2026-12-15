"""Check each public theorem against the book's pinned MathEconLib."""
import argparse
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
fixed = next(p for p in manifest['packages'] if p['name'].strip('«»') == 'fixed-point-theorems')
if (fixed['rev'] != '93a3eed3364281a9dbf9652bb52356a8db65057c'
        or fixed['url'] != 'https://github.com/harfe/fixed-point-theorems-lean4.git'):
    raise SystemExit("Fixed point library revision mismatch")
sources = sorted((root/'Textbook').rglob('*.lean'))
cli = argparse.ArgumentParser(description=__doc__)
cli.add_argument('modules', nargs='*', help='Short module names, e.g. Slutsky Markets. Default: all.')
cli.add_argument('--list', action='store_true', help='List available modules without invoking Lean.')
cli.add_argument('--compact', action='store_true',
                 help='Load the full library once for both the import check and the axiom audit.')
args = cli.parse_args()
if args.compact and args.modules:
    cli.error('Use --compact for the full library or pass individual module names.')
available = {'.'.join(p.relative_to(root/'Textbook').with_suffix('').parts): p for p in sources}
if args.list:
    print(*available, sep='\n')
    raise SystemExit()
if missing := set(args.modules) - available.keys():
    cli.error('Unknown module(s): ' + ', '.join(sorted(missing)))
if args.modules:
    sources = [available[k] for k in dict.fromkeys(args.modules)]
targets = ['Textbook.'+k for k in dict.fromkeys(args.modules)] or ['Textbook']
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
        elif match := re.match(r"^(?:@\[[^\]]+\]\s+)*(?:theorem|lemma)\s+([\w.']+)", line):
            public.append('.'.join(stack + [match[1]]))
    if not public:
        raise SystemExit(f"No theorems found in {file}")
    names.extend(public)
if len(names) != len(set(names)):
    raise SystemExit('Duplicate public theorem')
# In compact mode the root library consists entirely of imports. Build the
# modules, then elaborate the original root and the audit in the same process.
header = ''.join('import '+t+'\n' for t in targets)
if args.compact:
    targets = ['Textbook.'+k for k in available]
    if sorted(imports.splitlines()) != sorted('import '+k for k in targets):
        raise SystemExit('Compact mode needs an import-only root listing every module exactly once.')
    header = imports.rstrip()+'\n'
subprocess.run(['lake','build',*targets], cwd=root, check=True)
with TemporaryDirectory() as work:
    audit = Path(work)/'Trust.lean'
    audit.write_text(header +
                     ''.join('#print axioms '+n+'\n' for n in names))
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
