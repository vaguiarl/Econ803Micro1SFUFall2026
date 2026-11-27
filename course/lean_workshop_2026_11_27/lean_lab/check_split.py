"""Check one proposed Lindahl price split for the two observed heating budgets."""
from argparse import ArgumentParser
from fractions import Fraction

# Date 1, date 2. The private good is the numeraire for both people.
MARKET_PRICE = (5, 7)
HEAT = (1, 2)
PRIVATE = {"A": (6, 3), "B": (5, 2)}


def cross_gaps(private, shares):
    """Cost of the alternative minus cost of the chosen bundle at each date."""
    dc = private[1] - private[0]
    dq = HEAT[1] - HEAT[0]
    return dc + shares[0] * dq, -dc - shares[1] * dq


def two_date_garp(gaps):
    """Two weak affordability edges violate GARP exactly if one is strict."""
    forward, reverse = gaps
    return not (forward <= 0 and reverse <= 0 and (forward < 0 or reverse < 0))


def check_split(a1, a2):
    a = (Fraction(a1), Fraction(a2))
    b = tuple(p - share for p, share in zip(MARKET_PRICE, a))
    if min(*a, *b) <= 0:
        raise ValueError("Both members need a strictly positive price at each date.")
    return {name: cross_gaps(PRIVATE[name], shares) for name, shares in (("A", a), ("B", b))}


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("a1", type=Fraction, help="Member A's date 1 price, e.g. 5/2")
    parser.add_argument("a2", type=Fraction, help="Member A's date 2 price, e.g. 7/2")
    args = parser.parse_args()
    try:
        checks = check_split(args.a1, args.a2)
    except ValueError as error:
        parser.error(str(error))
    for member, gaps in checks.items():
        print(f"{member}: gaps ({gaps[0]}, {gaps[1]})   GARP {'passes' if two_date_garp(gaps) else 'fails'}")
