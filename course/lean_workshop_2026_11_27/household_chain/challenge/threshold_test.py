"""Exact implication test for a two-person household with one shared good.

Input rows are (private A, private B, shared quantity, shared market price).
Use integers, Fractions, or decimal/fraction strings. solve() returns either
A's price schedule, or a path from True to False explaining rejection.
"""
from collections import defaultdict, deque
from fractions import Fraction
from itertools import combinations


def exact(value):
    if isinstance(value, float):
        raise TypeError("Use a decimal string or Fraction for exact comparisons.")
    return Fraction(value)


def solve(observations):
    rows = [tuple(map(exact, row)) for row in observations]
    if not rows or any(len(row) != 4 for row in rows):
        raise ValueError("Supply at least one row (c_A, c_B, Q, P).")
    if any(min(a, b, q) < 0 or p <= 0 for a, b, q, p in rows):
        raise ValueError("Quantities must be nonnegative and prices positive.")

    graph = defaultdict(list)
    interior = [set() for _ in rows]

    def node(t, k, strict):
        if k <= 0:
            return True
        if k >= rows[t][3]:
            return False
        interior[t].add(k)
        return (t, k, strict)

    def implies(antecedent, consequent, reason):
        if antecedent != consequent:
            graph[antecedent].append((consequent, reason))

    for t, s in combinations(range(len(rows)), 2):
        if rows[t][2] == rows[s][2]:
            continue
        if rows[t][2] > rows[s][2]:
            t, s = s, t
        dq = rows[s][2] - rows[t][2]
        ka = (rows[t][0] - rows[s][0]) / dq
        kb = (rows[t][1] - rows[s][1]) / dq
        for strict in (False, True):
            implies(node(s, ka, strict), node(t, ka, strict), ("A", t, s, strict))
            implies(node(t, rows[t][3] - kb, strict),
                    node(s, rows[s][3] - kb, strict), ("B", t, s, strict))

    for t, cuts in enumerate(interior):
        previous_strict = True
        for k in sorted(cuts):
            weak, strict = (t, k, False), (t, k, True)
            implies(strict, weak, ("order", t))
            implies(weak, previous_strict, ("order", t))
            previous_strict = strict

    reached = {True: None}
    queue = deque([True])
    while queue:
        source = queue.popleft()
        for target, reason in graph[source]:
            if target in reached:
                continue
            reached[target] = (source, reason)
            if target is False:
                path = []
                while target is not True:
                    parent, label = reached[target]
                    path.append((parent, target, label))
                    target = parent
                return {"prices_A": None, "contradiction": list(reversed(path))}
            queue.append(target)

    prices = []
    for t, cuts in enumerate(interior):
        lower, upper = Fraction(0), rows[t][3]
        for k in sorted(cuts):
            if (t, k, True) in reached:
                lower = k
            elif (t, k, False) in reached:
                lower = upper = k
                break
            else:
                upper = k
                break
        prices.append((lower + upper) / 2)
    return {"prices_A": prices, "contradiction": None}


if __name__ == "__main__":
    data = [(6, 5, 1, 5), (3, 2, 2, 7)]
    print("Lecture price witness for A:", solve(data)["prices_A"])
