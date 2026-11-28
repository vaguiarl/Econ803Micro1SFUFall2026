"""Independent finite-rank oracle and exact tests for PriceCells.

Rank oracle: GARP holds iff there are ranks r in {0,...,n-1} with
  sign(d[t,s]) < 0 => r[t] > r[s], and
  sign(d[t,s]) <= 0 => r[t] >= r[s].
Necessity follows by topologically ordering weak-affordability SCCs; strict
edges cannot be internal. Sufficiency follows by following ranks on a cycle.
For fixed ranks, d[t,s]>=0 is required if r[s]=r[t], and d[t,s]>0 if
r[s]>r[t]. These are affine, rowwise interval constraints. This second
oracle eliminates each real price by exact endpoint comparisons, with no
price-cell construction and no graph-reachability code.
"""

from fractions import Fraction as F
from itertools import product
from random import Random
import unittest

from PriceCells import (Observation as O, garp_from_signs, row_cells,
                        row_signs, solve, split_satisfies_garp)


def rank_oracle(data):
    n = len(data)
    for ranks in product(range(n), repeat=2*n):
        works = True
        for t, row in enumerate(data):
            lo, hi, lo_strict, hi_strict = F(0), row.p, True, True
            for member in (0, 1):
                for s, other in enumerate(data):
                    rt, rs = ranks[member*n+t], ranks[member*n+s]
                    if rs < rt:
                        continue
                    strict = rs > rt
                    dq = other.q - row.q
                    alpha = dq if member == 0 else -dq
                    beta = (other.c_a-row.c_a if member == 0
                            else other.c_b-row.c_b+row.p*dq)
                    if alpha == 0:
                        if beta < 0 or (strict and beta == 0):
                            works = False
                            break
                    else:
                        bound = -beta / alpha
                        if alpha > 0:
                            if bound > lo:
                                lo, lo_strict = bound, strict
                            elif bound == lo:
                                lo_strict |= strict
                        else:
                            if bound < hi:
                                hi, hi_strict = bound, strict
                            elif bound == hi:
                                hi_strict |= strict
                if not works:
                    break
            if lo > hi or (lo == hi and (lo_strict or hi_strict)):
                works = False
            if not works:
                break
        if works:
            return True
    return n == 0


class PriceCellTests(unittest.TestCase):
    def test_exact_input(self):
        self.assertEqual(O("0.1", 0, 0, 1).c_a, F(1, 10))
        with self.assertRaises(TypeError):
            O(0.1, 0, 0, 1)

    def test_empty_and_singleton(self):
        self.assertEqual(solve([]), ())
        self.assertEqual(solve([O(1, 2, 3, 4)]), (F(2),))

    def test_interior_ties_and_endpoints(self):
        data = [O(2, 3, 0, 4), O(0, 0, 1, 5)]
        cells = row_cells(data, 0)
        self.assertEqual([c.representative for c in cells],
                         [F(1,2), F(1), F(3,2), F(2), F(3)])
        self.assertEqual(row_signs(data, 0, F(1), 1), (0, 0))
        self.assertEqual(row_signs(data, 0, F(2), 0), (0, 0))
        self.assertFalse(split_satisfies_garp(data, [0, 1]))
        self.assertFalse(split_satisfies_garp(data, [4, 1]))

    def test_full_cycle_not_just_pairs(self):
        # Abstract signs deliberately outside the two-good representability
        # restriction: catches an implementation that checks pairs only.
        signs = [(0, -1, 1), (1, 0, 0), (0, 1, 0)]
        self.assertFalse(garp_from_signs(signs))
        signs[0] = (0, 0, 1)
        self.assertTrue(garp_from_signs(signs))

    def test_signs_constant_within_cells(self):
        data = [O(2, 3, 0, 4), O(0, 0, 1, 5), O(1, 2, 2, 3)]
        for t in range(len(data)):
            cells = row_cells(data, t)
            self.assertLessEqual(len(cells), 4*len(data)-3)
            for cell in cells:
                for m in (0, 1):
                    expected = row_signs(data, t, cell.representative, m)
                    if not cell.singleton:
                        for x in ((2*cell.lower+cell.upper)/3,
                                  (cell.lower+2*cell.upper)/3):
                            self.assertEqual(expected, row_signs(data, t, x, m))

    def test_exhaustive_two_observations_against_rank_oracle(self):
        observations = [O(a, b, q, p) for a, b, q, p
                        in product(range(3), range(3), range(2), (1, 2))]
        for data in product(observations, repeat=2):
            witness = solve(data)
            self.assertEqual(witness is not None, rank_oracle(data), data)
            if witness is not None:
                self.assertTrue(split_satisfies_garp(data, witness))

    def test_seeded_three_observations_against_rank_oracle(self):
        rng = Random(20261127)
        for _ in range(80):
            data = [O(rng.randrange(7), rng.randrange(7), rng.randrange(5),
                      rng.randrange(1, 7)) for _ in range(3)]
            witness = solve(data)
            self.assertEqual(witness is not None, rank_oracle(data), data)
            if witness is not None:
                self.assertTrue(split_satisfies_garp(data, witness))


if __name__ == "__main__":
    unittest.main()
