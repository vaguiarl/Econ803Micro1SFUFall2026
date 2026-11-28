# Revealed Bounds on Lindahl Prices

Victor H. Aguiar · ECON 803 · November 28, 2026

Two people heat the same home. We observe how much heat they buy, its market price and each person’s private consumption. Could both people have chosen their bundles if each paid a personal price for heat and the two prices added up to the market price? Even when every pair of dates has an explanation, all three dates together can rule out every possible division.

[Read the six page note](note/Revealed_Bounds_on_Lindahl_Prices.pdf) · [See both diagrams](figures/household_price_compatibility.pdf) · [Read the main Lean proof](../lean_lab/HouseholdChains/UniversalChains.lean)

[How I developed the theorem with Codex, Lean and MathEconLib](WORKFLOW.md)

## Read the diagrams

In the first diagram, try to divide the price of 3 at date 3. One comparison forces A to pay less than 1. Another forces B to pay less than 2. Where could the rest of the price go? On the second diagram, label the three price scales with dates 1, 3 and 2. Follow the arrows to see why the last bound exhausts the entire price at date 2. Open `figures/household_price_slider.html` in a browser after downloading the project. Move the third price from 3 to 2.5 and look for a division that works at every date. [Interactive figure source](figures/household_price_slider.html)

## Verify it in Codex

1. [Download the complete project](https://raw.githubusercontent.com/vaguiarl/Econ803Micro1SFUFall2026/main/course/lean_workshop_2026_11_27/ECON803_Household_Theorem.zip), extract it, and open the folder containing **both** `household_chain` and `lean_lab` in Codex. If you already have a current course clone, open `course/lean_workshop_2026_11_27`.
2. Use a machine with Git, Lean via `elan`, and Python 3.9 or newer. The first Lean build needs an internet connection for the pinned dependencies. [Lean installation](https://lean-lang.org/install/)
3. Paste this prompt into a new chat in that folder.

```text
Read household_chain/README.md. Work in lean_lab with its committed toolchain and manifest.
Follow the setup commands below, including the cache download. Build HouseholdChains,
run CheckHouseholdChains.lean, then run ChallengeHouseholdChains.lean.
Show me the actual results. Open the definition of AllDateSequences and the statement of
allDateSequences_iff_splitGARP. Which objects are observed, which are quantified over,
and why does the same price division have to work at all dates? Take me through one arrow
in the diagrams. Pause so I can explain the next one.
```

To run the checks yourself, start in the folder containing `lean_lab`.

```sh
cd lean_lab
lake exe cache get Mathlib.Tactic Mathlib.Data.Finset.Max Mathlib.Logic.Relation
lake build HouseholdChains
lake env lean CheckHouseholdChains.lean
lake env lean ChallengeHouseholdChains.lean
```

The audit checks 34 named declarations and fails if one depends on a proof placeholder or an additional axiom. The main result equates the observable condition on all finite date sequences with a single positive Lindahl price schedule under which both members satisfy GARP. The companion theorem gives personal utility maximization and household Pareto efficiency. Appendix A of the note supplies the analytic argument connecting personal budgets to the weighted household program. [Theorem and definitions](../lean_lab/HouseholdChains/UniversalChains.lean) · [Axiom audit](../lean_lab/CheckHouseholdChains.lean)

## Challenge it

Can we speed up the test by ruling out sequences that revisit a date? Try to break that shortcut. A useful counterexample gives a prediction you can check by hand and states exactly which claim it defeats.

```text
Read the definition of testFrom and the tests in household_chain/challenge.
Conjecture: testing only sequences of distinct dates gives the same verdict as testing
all sequences. Before showing me the answer, ask me to predict the result for two dates.
Use exact fractions to test my prediction. Show the observed bundles, each departure
and arrival bound, and the final comparison with the market price. Then help me state
what the example proves in a new Lean file that imports HouseholdChains. Compile it
and show the result. Keep the published theorem and its assumptions intact.
```

The [challenge guide](challenge/README.md) also lets you change the third price or allow zero personal prices. Its Python tests compare the observable chain rule with an independent search over personal prices on 5,842 finite datasets. Run them from `household_chain/challenge` with `python3 -m unittest -q test_threshold test_price_cells test_universal_chain`. When sharing a finding, include the assumption you changed, the observations, and the command that reproduces it.
