"""Check the observable chain axiom against an independent full-GARP oracle."""

from collections import deque
from dataclasses import dataclass
from fractions import Fraction
from itertools import combinations, permutations, product
from random import Random
import unittest

from PriceCells import Observation, solve as full_garp


@dataclass(frozen=True)
class Step:
    source: int
    target: int
    departure: Fraction
    arrival: Fraction


def observable_steps(data):
    for u, v in permutations(range(len(data)), 2):
        left, right = data[u], data[v]
        dq = right.q - left.q
        if dq < 0:
            slope = (left.c_a - right.c_a) / dq
            yield Step(u, v, slope, slope)
        elif dq > 0:
            slope = (left.c_b - right.c_b) / dq
            yield Step(u, v, left.p - slope, right.p - slope)


def violating_chain(data):
    """Find a shortest violating chain, or return None if every chain passes."""
    outgoing = [[] for _ in data]
    parent = {}
    queue = deque()
    for step in observable_steps(data):
        outgoing[step.source].append(step)
        if step.departure <= 0:
            parent[step] = None
            queue.append(step)

    while queue:
        step = queue.popleft()
        if step.arrival >= data[step.target].p:
            chain = []
            while step is not None:
                chain.append(step)
                step = parent[step]
            return tuple(reversed(chain))
        for nxt in outgoing[step.target]:
            if nxt.departure <= step.arrival and nxt not in parent:
                parent[nxt] = step
                queue.append(nxt)
    return None


class UniversalChainTests(unittest.TestCase):
    def compare(self, data):
        chain = violating_chain(data)
        self.assertEqual(chain is None, full_garp(data) is not None, (data, chain))
        if chain is not None:
            self.assertLessEqual(chain[0].departure, 0)
            self.assertGreaterEqual(chain[-1].arrival, data[chain[-1].target].p)
            for left, right in zip(chain, chain[1:]):
                self.assertEqual(left.target, right.source)
                self.assertLessEqual(right.departure, left.arrival)
            self.assertEqual(len(chain), len(set(chain)))
            self.assertLessEqual(len(chain), len(data) * (len(data) - 1))

    def test_empty_singleton_and_equal_quantities(self):
        tied = [Observation(0, 2, 1, 1), Observation(2, 0, 1, 3)]
        for data in ([], tied[:1], tied, [*tied, tied[0]]):
            self.assertEqual(list(observable_steps(data)), [])
            self.assertIsNone(violating_chain(data))
            self.compare(data)

    def test_three_date_obstruction_on_all_three_boundaries(self):
        data = [Observation(3, 5, 1, 2), Observation(2, 4, 2, 1),
                Observation(1, 1, 3, 3)]
        for pair in combinations(data, 2):
            self.assertIsNone(violating_chain(pair))
            self.compare(pair)
        self.assertEqual(violating_chain(data),
                         (Step(0, 2, 0, 1), Step(2, 1, 1, 1)))
        self.compare(data)

    def test_shortest_violation_can_revisit_a_date(self):
        data = [Observation(2, 1, 0, 1), Observation(0, 0, 1, 3)]
        self.assertEqual(violating_chain(data),
                         (Step(0, 1, 0, 2), Step(1, 0, 2, 2)))
        self.compare(data)

    def test_bounded_exhaustive(self):
        choices = [Observation(*row) for row in
                   product(range(3), range(3), range(2), (1, 2))]
        for data in product(choices, repeat=2):
            self.compare(data)
        small_choices = [Observation(*row) for row in
                         product(range(2), range(2), range(2), (1, 2))]
        for data in product(small_choices, repeat=3):
            self.compare(data)

    def test_seeded_rational_samples(self):
        rng = Random(8031128)
        for n in (3, 4, 5):
            for _ in range(150):
                data = [Observation(Fraction(rng.randrange(11), rng.randrange(1, 4)),
                                    Fraction(rng.randrange(11), rng.randrange(1, 4)),
                                    rng.randrange(5),
                                    Fraction(rng.randrange(1, 9), rng.randrange(1, 4)))
                        for _ in range(n)]
                self.compare(data)


if __name__ == "__main__":
    unittest.main()
