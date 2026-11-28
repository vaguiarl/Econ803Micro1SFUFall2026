"""Exact finite oracle for two members, one private numeraire and one public good.

The target is existence of 0 < pi_A[t] < P[t], pi_B[t]=P[t]-pi_A[t],
such that each member's personalized data satisfy GARP.  This module does
not identify that target with unrestricted Pareto efficiency.

Finite-cell theorem (ordinary mathematical proof, not a Lean certificate):
For each row t, partition (0,P[t]) at every interior zero of
  c_A[s]-c_A[t] + x*(Q[s]-Q[t]), and
  c_B[s]-c_B[t] + (P[t]-x)*(Q[s]-Q[t]).
Retain singleton cells at the zeros and all intervening open intervals.
Every displayed affine function has constant sign on each cell: a nonconstant
one can change sign only at its unique zero, and a constant one never does.
Consequently replacing each component of any feasible split by its cell's
representative preserves every weak and strict direct affordability edge.
Conversely representatives are themselves admissible splits.  GARP fails
exactly when a strict affordability edge t->s has a weak path s->t, i.e.
when a weak cycle has a strict edge.  This proves necessity and sufficiency
of enumeration plus the graph test, including all ties and open endpoints.

At most 2(n-1) distinct interior zeros per row give at most 4n-3 cells.
The implementation uses O(n^3) transitive closure per assignment, so the
worst-case bound is O(n^3*(4n-3)^n) arithmetic/Boolean operations, plus
polynomial preprocessing.  The n rational representatives have polynomial
bit length in the rational input.  No floating tolerances or discretization
error are used.  This is an independent full-cycle oracle, not a claim of
novelty or a polynomial-time collective-rationality algorithm.
"""

from dataclasses import dataclass
from fractions import Fraction
from itertools import product
from typing import Optional, Sequence


def rational(value):
    """Accept exact numbers/decimal strings; refuse silent float rounding."""
    if isinstance(value, float):
        raise TypeError("Use Fraction, integer, or decimal string, not float")
    return Fraction(value)


@dataclass(frozen=True)
class Observation:
    c_a: Fraction
    c_b: Fraction
    q: Fraction
    p: Fraction

    def __post_init__(self):
        for name in ("c_a", "c_b", "q", "p"):
            object.__setattr__(self, name, rational(getattr(self, name)))
        if self.p <= 0 or min(self.c_a, self.c_b, self.q) < 0:
            raise ValueError("Require P>0 and nonnegative observed quantities")


@dataclass(frozen=True)
class Cell:
    lower: Fraction
    upper: Fraction
    representative: Fraction

    @property
    def singleton(self):
        return self.lower == self.upper


def row_cells(data: Sequence[Observation], t: int):
    """Cells are singleton points or open intervals, ordered left to right."""
    current = data[t]
    roots = set()
    for other in data:
        dq = other.q - current.q
        if dq:
            for root in ((current.c_a - other.c_a) / dq,
                         current.p + (other.c_b - current.c_b) / dq):
                if 0 < root < current.p:
                    roots.add(root)
    cuts = [Fraction(0), *sorted(roots), current.p]
    cells = []
    for lo, hi in zip(cuts, cuts[1:]):
        cells.append(Cell(lo, hi, (lo + hi) / 2))
        if hi < current.p:
            cells.append(Cell(hi, hi, hi))
    return tuple(cells)


def row_signs(data: Sequence[Observation], t: int, split: Fraction, member: int):
    """Sign of alternative-minus-chosen expenditure at source row t."""
    if member not in (0, 1):
        raise ValueError("member must be 0 or 1")
    current = data[t]
    price = split if member == 0 else current.p - split
    private = "c_a" if member == 0 else "c_b"
    result = []
    for other in data:
        d = getattr(other, private) - getattr(current, private)
        d += price * (other.q - current.q)
        result.append((d > 0) - (d < 0))
    return tuple(result)


def garp_from_signs(signs):
    """Full GARP, including weak cycles with one strict edge."""
    n = len(signs)
    reachable = [[signs[t][s] <= 0 for s in range(n)] for t in range(n)]
    for k in range(n):
        for t in range(n):
            if reachable[t][k]:
                for s in range(n):
                    reachable[t][s] |= reachable[k][s]
    return not any(signs[t][s] < 0 and reachable[s][t]
                   for t in range(n) for s in range(n))


def split_satisfies_garp(data: Sequence[Observation], splits):
    splits = tuple(map(rational, splits))
    if len(splits) != len(data):
        raise ValueError("One split is required per observation")
    if any(not 0 < x < row.p for x, row in zip(splits, data)):
        return False
    return all(garp_from_signs([row_signs(data, t, splits[t], member)
                               for t in range(len(data))])
               for member in (0, 1))


def solve(data: Sequence[Observation]) -> Optional[tuple[Fraction, ...]]:
    """Return exact rational Lindahl witness, or None after exhaustive rejection."""
    data = tuple(data)
    if not data:
        return ()
    rows = [row_cells(data, t) for t in range(len(data))]
    signatures = [[tuple(row_signs(data, t, cell.representative, m)
                         for m in (0, 1)) for cell in cells]
                  for t, cells in enumerate(rows)]
    for indices in product(*(range(len(cells)) for cells in rows)):
        if all(garp_from_signs([signatures[t][index][m]
                               for t, index in enumerate(indices)])
               for m in (0, 1)):
            return tuple(rows[t][index].representative
                         for t, index in enumerate(indices))
    return None
