# Challenge the household chain axiom

Each row records `(c_A, c_B, Q, P)`. The two private consumptions are measured in the same numeraire. Both people consume the same quantity `Q` of the shared good. If A pays a personal price `x`, B pays `P − x`. The theorem requires both prices to be strictly positive at each date.

From this directory, run the tests with Python 3.9 or later. All calculations use exact rational arithmetic and the Python standard library.

```sh
python3 -m unittest -q test_threshold test_price_cells test_universal_chain
```

The chain search follows observable price bounds. An independent calculation enumerates price cells and checks each member’s full GARP graph. The chain tests compare their verdicts on 1,296 two date records, 4,096 three date records and 450 further records with a fixed random seed. These comparisons make implementation errors easier to find. The general result is proved in [Lean](../../lean_lab/HouseholdChains/UniversalChains.lean).

## Can every pair pass while the household fails?

Run this example. For each pair, the numbers printed are A’s personal prices at those two dates. The code numbers dates from zero internally and prints them starting at one.

```sh
python3 - <<'PY'
from itertools import combinations
from PriceCells import Observation, solve
from test_universal_chain import violating_chain

data = [Observation(3, 5, 1, 2),
        Observation(2, 4, 2, 1),
        Observation(1, 1, 3, 3)]

for i, j in combinations(range(3), 2):
    prices = solve([data[i], data[j]])
    print((i + 1, j + 1), tuple(map(str, prices)))
print("All three dates:", solve(data))
chain = violating_chain(data)
print("Violating chain:", "found" if chain else "none")
for step in chain or ():
    print(step.source + 1, step.target + 1, step.departure, step.arrival)
PY
```

| Dates | A’s personal prices |
| --- | --- |
| 1 and 2 | 1/2 and 1/2 |
| 1 and 3 | 3/2 and 2 |
| 2 and 3 | 1/2 and 1/2 |
| All three | No supporting division |

Different witnesses for the pairs alone would leave open whether another division could work for all three. The chain **1 → 3 → 2** rules that out. Starting with A’s positive share at date 1, the first comparison forces her share above 1 at date 3. The second forces it above 1 at date 2. The entire market price there is 1, so B could not have a positive share.

Change only the market price on the third date from `3` to `"5/2"`. The enumeration now finds A’s prices `(1/2, 1/2, 3/4)`. The chain search now reports no violation. Can you identify the largest range of third date prices that passes, including the status of its endpoints?

## What changes if a member may pay zero?

The note assumes an open interval of admissible personal prices. Explore the closed interval as a separate conjecture. Paste this prompt into Codex from the course checkout.

```text
Read PriceCells.py and test_universal_chain.py in the household_chain/challenge folder.
Create a separate exploration file. Let A's admissible price at date t include both 0
and the market price. In the exact price cell enumeration, add both endpoints as
singleton cells. Continue to check full GARP for both members, including every tie.
Find the smallest record you can where this changes the verdict. Print the observations,
the endpoint price division, and both members' expenditure comparisons. Explain which
step in the original proof uses strict positivity. Does the new GARP witness also
support utility maximization on a budget with a zero price? State what you need to
assume about the consumption domain and preferences to answer that question.
```

To share a result, give the exact data, the assumption you changed, and a command that reproduces your finding. Use fractions or decimal strings such as `"5/2"` or `"0.1"` when entering prices.
