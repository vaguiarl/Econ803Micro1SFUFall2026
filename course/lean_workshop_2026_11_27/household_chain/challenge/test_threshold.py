"""Reproduce the cross-check of the implication algorithm against full GARP."""
from fractions import Fraction
from itertools import combinations, product
from random import Random
import unittest

from PriceCells import Observation, solve as exhaustive, split_satisfies_garp
from threshold_test import solve


class ImplicationTests(unittest.TestCase):
    def compare(self, rows):
        data = [Observation(*r) for r in rows]
        result = solve(rows)
        candidate = result["prices_A"]
        self.assertEqual(candidate is not None, exhaustive(data) is not None, rows)
        if candidate is not None:
            self.assertTrue(split_satisfies_garp(data, candidate), (rows, candidate))
        else:
            path = result["contradiction"]
            self.assertIs(path[0][0], True)
            self.assertIs(path[-1][1], False)
            self.assertTrue(all(edge[1] == nxt[0] for edge, nxt in zip(path, path[1:])))

    def test_bounded_exhaustive_and_seeded(self):
        choices = list(product(range(3), range(3), range(2), (1, 2)))
        for rows in product(choices, repeat=2):
            self.compare(rows)
        rng = Random(803342)
        for n in (3, 4):
            for _ in range(300):
                self.compare([(rng.randrange(9), rng.randrange(9), rng.randrange(6),
                               rng.randrange(1, 8)) for _ in range(n)])

    def test_joint_obstruction(self):
        rows = [(3, 5, 1, 2), (2, 4, 2, 1), (1, 1, 3, 3)]
        for pair in combinations(rows, 2):
            self.assertIsNotNone(solve(pair)["prices_A"])
        self.assertIsNone(solve(rows)["prices_A"])
        self.assertEqual(len(solve(rows)["contradiction"]), 2)

    def test_fractional_and_tied_data(self):
        self.compare([("0.7", "1.1", 0, "3/2"), ("1/3", "2/3", 1, "1.25"),
                      ("1/3", "2/3", 1, "25/17")])
        for q in range(3):
            self.compare([(1,2,q,2),(2,3,q,3),(3,1,q,4)])
        with self.assertRaises(TypeError):
            solve([(0.125,1,1,2)])


if __name__ == "__main__":
    unittest.main()
