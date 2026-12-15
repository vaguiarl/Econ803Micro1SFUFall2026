#!/usr/bin/env python3
"""Regression checks for the worked equilibrium illustrations, not a proof engine.

Analytical arguments remain in the LyX text. Exact finite identities guard the
figure coordinates and accounting; sampled inequalities are supplementary.
No private assessment solutions or student information belong in this file.
"""

from fractions import Fraction as F
from math import sqrt
import unittest


class BakeryIllustrations(unittest.TestCase):
    def test_rationing_and_access_fee(self):
        w, r, cap = F(12), F(2), F(2)
        self.assertEqual(w / (2*r), 3)
        x = min(cap, w / (2*r))
        y = w - r*x
        self.assertEqual((x, y, x*y), (2, 8, 16))
        # Utility gradients at the cap give the budget and access multipliers.
        lam, mu = x, y - r*x
        self.assertEqual((lam, mu, mu/lam), (2, 4, 2))
        self.assertEqual((w - mu/lam)**2 / (4*r), F(25, 2))
        fee = w - 2*sqrt(r*x*y)
        self.assertAlmostEqual((w - fee)**2 / (4*r), x*y)
        self.assertEqual(round(fee, 2), 0.69)
        self.assertLess(fee, mu/lam)
        # Unrationed demand for x*y^2 gives the same receipt.
        self.assertEqual((w / (3*r), 2*w / 3), (x, y))

    def test_payment_rates_for_extra_bread(self):
        def bounds(h):
            return 2 + h / 2, 8 / (2 + h)
        self.assertEqual(bounds(F(0)), (2, 4))  # limits at zero
        self.assertEqual(bounds(F(2, 3))[1], 3)
        low, high = bounds(F(1))
        self.assertEqual((low, high), (F(5, 2), F(8, 3)))
        payment = F(13, 5)
        self.assertLess(low, payment)
        self.assertLess(payment, high)
        self.assertEqual(3 * (8 - payment), F(81, 5))
        self.assertEqual(payment - low, F(1, 10))
        self.assertEqual(3 * (8 - low), F(33, 2))
        low, high = bounds(sqrt(17) - 3)
        self.assertAlmostEqual(low, high)

    def test_rent_with_a_different_marginal_plot(self):
        for yields, rents in (((100, 90, 80), (20, 10, 0)), ((100, 90), (10, 0))):
            self.assertEqual(tuple(y - yields[-1] for y in yields), rents)

    def test_compensation_and_revealed_preference(self):
        x, y = sqrt(6), 3*sqrt(6)
        self.assertAlmostEqual(x*y, 18)
        self.assertEqual(round(3*x + y - 12, 2), 2.70)
        old, new = (3, 6), (4, 3)
        for price, costs in ((2, (12, 11)), (3, (15, 15))):
            self.assertEqual(tuple(price*a + b for a, b in (old, new)), costs)

    def test_dependence_and_baking_before_demand(self):
        fixed = [(30, F(1))]
        together = [(0, F(7, 10)), (100, F(3, 10))]
        for states, best in ((fixed, 30), (together, 0)):
            self.assertEqual(sum(d*p for d, p in states), 30)
            profit = [sum(p*(2*min(q, d) - q) for d, p in states)
                      for q in range(101)]
            peak = max(profit)
            self.assertEqual([q for q, v in enumerate(profit) if v == peak], [best])
            self.assertEqual(peak, 30 if states == fixed else 0)

    def test_bread_clearing_and_ownership_income(self):
        self.assertEqual([F(6, r) - r for r in (2, 3)], [1, -1])
        for transfer, r, goods, luis, cost in ((0, sqrt(6), 6, 3, 3), (4, 2, 4, 6, 2)):
            wealth = 12 - transfer
            q = r
            self.assertAlmostEqual(wealth / (2*r), q)
            self.assertAlmostEqual(wealth - r*q, goods)
            self.assertAlmostEqual(q*q / 2, cost)
            self.assertAlmostEqual(transfer + r*q - cost, luis)
            self.assertEqual(goods + luis + cost, 12)


class EquilibriumIllustrations(unittest.TestCase):
    def test_edgeworth_opposite_origins_and_shared_budget(self):
        totals = (F(4), F(4))
        prices = (F(2), F(1))
        endowments = ((F(1), F(3)), (F(3), F(1)))
        wealth = tuple(sum(prices[j] * w[j] for j in range(2))
                       for w in endowments)
        self.assertEqual(wealth, (5, 7))
        for bundle1 in ((F(1, 2), F(4)), (F(1), F(3)),
                        (F(5, 2), F(0))):
            bundle2 = tuple(totals[j] - bundle1[j] for j in range(2))
            self.assertEqual(sum(prices[j] * bundle1[j] for j in range(2)), wealth[0])
            self.assertEqual(sum(prices[j] * bundle2[j] for j in range(2)), wealth[1])
        # Feasibility gives p*x2 = p*totals - p*x1. Thus the same
        # line bounds opposite affordable sides, not two identical budgets.
        for a, b in ((F(1), F(1)), (F(1), F(3)), (F(3), F(3))):
            cost1 = prices[0] * a + prices[1] * b
            cost2 = prices[0] * (4-a) + prices[1] * (4-b)
            self.assertEqual(cost1 + cost2, sum(wealth))
            self.assertEqual(cost2 <= wealth[1], cost1 >= wealth[0])
        self.assertEqual(-prices[0] / prices[1], -2)

    def test_edgeworth_redistribution_and_tangencies(self):
        original = ((F(1), F(3)), (F(3), F(1)))
        redistributed = ((F(1, 2), F(5, 2)), (F(7, 2), F(3, 2)))
        transfers = tuple(sum(redistributed[i]) - sum(original[i])
                          for i in range(2))
        self.assertEqual(transfers, (-1, 1))
        self.assertEqual(sum(transfers), 0)
        for endowments, expected in ((original, F(2)), (redistributed, F(3, 2))):
            self.assertEqual(tuple(sum(w[j] for w in endowments) for j in range(2)), (4, 4))
            wealth = tuple(sum(w) for w in endowments)
            bundles = tuple((m/2, m/2) for m in wealth)
            self.assertEqual(bundles[0], (expected, expected))
            self.assertEqual(tuple(sum(x[j] for x in bundles) for j in range(2)), (4, 4))
            a, b = bundles[0]
            product1, product2 = a*b, (4-a)*(4-b)
            self.assertEqual(product1/a, b)
            self.assertEqual(4-product2/(4-a), b)
            # Derivatives of the two plotted indifference curves agree with
            # the budget slope. Cobb Douglas demand supplies global optimality.
            self.assertEqual(-product1/a**2, -1)
            self.assertEqual(-product2/(4-a)**2, -1)
            # Exact plot domains keep both indifference curves in the box.
            blue_left = product1/4
            orange_right = 4-product2/4
            self.assertEqual(product1/blue_left, 4)
            self.assertEqual(4-product2/(4-orange_right), 0)
            self.assertTrue(0 <= blue_left <= a <= 4)
            self.assertTrue(0 <= a <= orange_right <= 4)
        self.assertEqual(F(9, 4)/4, F(9, 16))
        self.assertEqual(4-F(25, 4)/4, F(39, 16))

    def test_exchange_walras_and_price_iteration(self):
        for q in (F(1, 4), F(3, 4), F(1), F(3, 2), F(4)):
            z1, z2 = 2 / q - 2, 2 * q - 2
            self.assertEqual(q * z1 + z2, 0)
        step = lambda q: q + F(9, 8) * (2 / q - 2)
        self.assertEqual(step(F(3, 4)), F(3, 2))
        self.assertEqual(step(F(3, 2)), F(3, 4))

    def test_fixed_point_map(self):
        transform = lambda s: s + 1 / (16 * s) - F(1, 8)
        self.assertEqual(transform(F(1, 2)), F(1, 2))
        self.assertEqual(transform(F(1, 4)), F(3, 8))
        self.assertEqual(transform(F(9, 10)), F(38, 45))
        for n in range(10, 91):
            value = transform(F(n, 100))
            self.assertGreaterEqual(value, F(3, 8))
            self.assertLessEqual(value, F(38, 45))

    def test_multiple_root_slopes_and_resource_bounds(self):
        f = lambda q: -(q - 1) * (q - 2) * (q - 3) / (q * (1 + q*q))
        expected = ((F(1), F(-1)), (F(2), F(1, 10)), (F(3), F(-1, 15)))
        for q, slope in expected:
            self.assertEqual(f(q), 0)
            others = [r for r in (1, 2, 3) if r != q]
            self.assertEqual(-(q - others[0]) * (q - others[1]) / (q * (1 + q*q)), slope)
        # These samples check plotted data. The global bounds use the polynomial
        # inequalities proved in the text and are not inferred from this grid.
        for n in range(1, 1001):
            q = F(n, 100)
            self.assertGreater(f(q), -1)
            self.assertGreater(-q * f(q), -6)

    def test_continuum_masses_and_moments(self):
        cutoff = F(1, 2)
        original = F(2, 3)
        lost_mass = cutoff**2
        lost_moment = F(2, 3) * cutoff**3
        remaining = original - lost_moment
        replacement = remaining / (1 - lost_mass)
        self.assertEqual(lost_mass, F(1, 4))
        self.assertEqual(lost_moment, F(1, 12))
        self.assertEqual(remaining, F(7, 12))
        self.assertEqual(replacement, F(7, 9))
        self.assertLess(remaining, original)
        self.assertLess(original, replacement)

    def test_production_support_and_income(self):
        labor_endowment, firm_input, leisure, consumption = 3, 1, 2, 2
        output = 2 * sqrt(firm_input)
        profit = output - firm_input
        self.assertEqual(output, consumption)
        self.assertEqual(leisure + firm_input, labor_endowment)
        self.assertEqual(leisure + consumption, labor_endowment + profit)
        self.assertEqual(leisure * consumption, 4)

    def test_asset_span_and_price(self):
        bond, security = (-1, 2)
        self.assertEqual((bond + security, bond), (1, -1))
        for psi1, psi2 in ((F(1, 3), F(2, 3)), (F(3, 4), F(1, 5))):
            qb, qa = psi1 + psi2, psi1
            self.assertEqual(qb * bond + qa * security, psi1 - psi2)

    def test_replica_new_exclusions(self):
        # All coalition counts, including singletons and the grand coalition.
        def blockers(r, t):
            return {(m, n) for m in range(r + 1) for n in range(r + 1)
                    if (4*m+n)*(m+4*n) > (m*t+n*(5-t))**2}

        for t, first in ((F(3), 2), (F(13, 5), 3), (F(51, 20), 6)):
            self.assertFalse(blockers(first - 1, t))
            self.assertEqual(blockers(first, t), {(first - 1, first)})
            self.assertEqual(blockers(first, 5-t), {(first, first - 1)})
        self.assertEqual(2*F(13, 62) + 3*F(12, 62), 1)
        self.assertEqual(11*14 - F(62, 5)**2, F(6, 25))

    def test_replica_strong_block_by_induction(self):
        for r in range(2, 12):
            # A2 stays out. Keep the three original bundles when appending pairs.
            group_a = [(3, 3)]*(r-1)
            group_b = [(F(3, 2), 3)]*2 + [(2, 2)]*(r-2)
            self.assertEqual(tuple(map(sum, zip(*(group_a+group_b)))),
                             (4*(r-1)+r, (r-1)+4*r))
            gains = [x*y-9 for x, y in group_a]+[x*y-4 for x, y in group_b]
            self.assertTrue(all(g >= 0 for g in gains))
            self.assertEqual(sum(g > 0 for g in gains), 2)
        ax, ay, bx, by = F(27, 10), F(9, 5), F(18, 5), F(12, 5)
        self.assertEqual((2*ax+bx, 2*ay+by), (9, 6))
        self.assertEqual(ax*ay-F(11, 5)**2, F(1, 50))
        self.assertEqual(bx*by-F(14, 5)**2, F(4, 5))

    def test_replica_core_formula(self):
        for r in range(1, 12):
            s = 2 * r - 1
            radius = 9 / (2 * (5*s + sqrt(25*s*s - 9)))
            # Stable equivalent of (5s-sqrt(25s^2-9))/2.
            self.assertAlmostEqual(4*radius*radius - 20*s*radius + 9, 0)
            for sign in (-1, 1):
                t = 2.5 + sign * radius
                for m in range(r + 1):
                    for n in range(r + 1):
                        if m + n == 0:
                            continue
                        resources = (4*m + n) * (m + 4*n)
                        claim = m*t + n*(5-t)
                        self.assertLessEqual(resources - claim*claim, 1e-9)
        t = F(14, 5)
        # The explicit coalition is one A and two B, exactly exhausting (6,9).
        self.assertEqual(F(12, 5) + 2*F(9, 5), 6)
        self.assertEqual(F(18, 5) + 2*F(27, 10), 9)
        self.assertEqual(F(12, 5)*F(18, 5) - t*t, F(4, 5))
        self.assertEqual(F(9, 5)*F(27, 10) - (5-t)**2, F(1, 50))

    def test_closed_circular_flow(self):
        prices, outputs = (F(2), F(1)), (F(4), F(5))
        wage_bills, rental_bills = (F(4), F(2)), (F(2), F(3))
        profits = tuple(prices[j]*outputs[j] - wage_bills[j] - rental_bills[j] for j in range(2))
        demands = ((F(2), F(4)), (F(2), F(1)))
        household_incomes = (F(2)+F(4)+profits[0], F(4)+F(1)+profits[1])
        for h in range(2):
            self.assertEqual(sum(prices[j]*demands[h][j] for j in range(2)), household_incomes[h])
        for j in range(2):
            self.assertEqual(sum(demands[h][j] for h in range(2)), outputs[j])
        self.assertEqual(sum(prices[j]*outputs[j] for j in range(2)), sum(household_incomes))
        self.assertEqual(sum(wage_bills)+sum(rental_bills)+sum(profits), sum(household_incomes))
        self.assertNotEqual(sum(rental_bills), sum(profits))


if __name__ == "__main__":
    unittest.main(verbosity=2)
