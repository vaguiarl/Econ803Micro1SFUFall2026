"""Validate reviewed scopes for LyX result blocks and link to audited Lean declarations.

A full statement hash catches edits beyond the short inventory excerpt.
Other changes to definitions or assumptions still need human review.
"""
from collections import Counter
import csv
from hashlib import sha256
from pathlib import Path
import re
import sys

root = Path(__file__).resolve().parents[1]
source = root.parent/'notes/Microeconomics_1_notes_by_Victor_Aguiar.lyx'
register = root/'statements.tsv'
report = root/'STATEMENTS.md'
kinds = {'Theorem', 'Lemma', 'Corollary', 'Proposition', 'Claim', 'Fact'}

def blocks():
    depth = 0
    found = []
    lines = source.read_text().splitlines(keepends=True)
    for i, line in enumerate(lines):
        if line.startswith('\\begin_layout '):
            if not depth:
                start, kind = i, line.split(' ',1)[1].strip()
            depth += 1
        elif line.startswith('\\end_layout'):
            depth -= 1
            if not depth:
                t = ''.join(lines[start:i+1])
                if kind in kinds and found and kind == found[-1][1]:
                    found[-1][2] += t
                else:
                    found.append([start+1, kind, t])
    if depth:
        raise SystemExit('Unclosed LyX block')
    current = ''
    for n,kind,body in found:
        if kind=='Chapter':
            current = ' '.join(' '.join(body.splitlines()[1:-1]).split())
        if kind in kinds:
            yield current,n,kind,sha256(' '.join(body.split()).encode()).hexdigest()

def proof_locations():
    audit = (root/'Econ803/TrustAudit.lean').read_text()
    items = {}
    for project in [root/'Econ803',root/'mel/Textbook']:
        for file in sorted(project.rglob('*.lean')):
            for line, text in enumerate(file.read_text().splitlines(),1):
                m = re.match(r'^theorem ([\w.]+)',text)
                if not m:
                    continue
                name = m[1]
                if project.name=='Econ803' and not re.search(
                    r'(?m)^#print axioms .+\.'+re.escape(name)+r'$',audit):
                    continue
                if name in items:
                    raise SystemExit(f'Ambiguous declaration {name}')
                items[name] = f'[{name}]({file.relative_to(root)}#L{line})'
    return items

def render():
    with register.open() as f:
        meta = list(csv.DictReader(f,delimiter='\t'))
    statements = list(blocks())
    if len(meta)!=len(statements):
        raise SystemExit(f'{len(statements)} results but {len(meta)} register rows')
    loc = proof_locations()
    counts = Counter(m['scope'] for m in meta)
    lines = ['# Which results can I check in Lean?', '',
        f'Of {len(meta)} result statements, **{counts["Checked"]}** have a matching proof, '
        f'**{counts["Partial"]}** have a related proof with a specific gap and '
        f'**{counts["Open"]}** still need a formal proof in this project.', '',
        'Click a topic for its LyX paragraph or a declaration for its Lean proof. '
        'Read the assumptions first. For example, a proof that a fixed point clears '
        'markets still needs a separate argument that a fixed point exists.', '',
        'The count includes theorems, propositions, lemmas, corollaries, facts and claims. '
        'The short and full versions of a result each have a row. Definitions, exercises, '
        'examples, empirical claims and unnumbered arguments are outside this count. '
        'A proof may use stronger conclusions or weaker assumptions than the text. '
        'Matching a formal statement to the economics requires editorial judgment.', '',
        'Run <code>bash formal/scripts/check.sh</code> from the course root to build both projects, '
        'audit the proofs and check this index. See the [project guide](README.md).',
        '', '### Examples checked separately', '',
        '* Follow Ana and Luis from Chapter 1 to Chapter 11. Read '
        +loc['household_unique']+', '+loc['firm_profit_bound']+', '
        +loc['bread_clearing_iff']+' and '+loc['pareto_certificate']+'. '
        'For a change in ownership, see '+loc['distribution_accounting']+' and '
        +loc['distribution_pareto_certificate']+'. Both cases assume no smoke damage.',
        '* Compare the next slice with a whole kilo. The exact changes in '
        +loc['household_utility_change']+' and '+loc['firm_profit_change']+' give the '
        'two private calculations. Holding the owner’s consumption fixed uses '
        +loc['compensated_resource_balance']+' and '+loc['compensated_utility_change']+
        '. See '+loc['third_kilo_improvement']+' for the numerical trade. '
        'The exact bounds and cutoff in the bargaining diagram are '
        +loc['slice_trade_interval']+' and '+loc['slice_trade_cutoff']+'. '
        'The interpretation of the first order terms requires feasible directions.',
        '* Chapter 11 revisits the exchange question on the Fall 2026 final. '
        'Start with '+loc['endpoint_two']+', add a pair with '+loc['add_pair']+
        ' and apply induction in '+loc['endpoint_all']+'. The interval calculation uses '
        +loc['capacity_gap']+' and '+loc['sharp_counts']+'. '
        'Equal treatment, the full interval characterization and general convergence '
        'are outside these Lean proofs.',
        '* The cost efficiency example has supremum one and fails the test at one. '
        'Read '+loc['example_matrix']+' and '+loc['ccei_endpoint']+' together.',
        '* Chapter 15 uses '+loc['calibrate']+' to recover expenditure shares at positive income. '
        'This check does not identify counterfactual elasticities.']
    previous = ''
    for m,(chapter,n,kind,digest) in zip(meta,statements):
        status=m['scope']
        decls=m['declarations'].split()
        if digest != m['sha256']:
            raise SystemExit(f'Review {m["topic"]} at line {n}. New SHA256 {digest}')
        if status not in {'Checked','Partial','Open'} or (status=='Open') != (not decls):
            raise SystemExit(f'Inconsistent status at {n}')
        if chapter != previous:
            lines += ['', '## '+chapter,'','| Statement | Scope | Lean proof | What to check |',
                      '|---|---|---|---|']
            previous = chapter
        links = ', '.join(loc[k] for k in decls) or 'Pending'
        lines += [f'| [{m["topic"]}](../notes/{source.name}#L{n}) | {status} | {links} | {m["boundary"]} |']
    return '\n'.join(lines)+'\n'

if __name__ == '__main__':
    out=render()
    if sys.argv[1:]==['--write']:
        report.write_text(out)
    elif not report.exists() or out!=report.read_text():
        raise SystemExit('Regenerate the statement index after reviewing changes with --write')
    print(out.splitlines()[2])
