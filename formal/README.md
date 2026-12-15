# Formal verification

Start with the [chapter index](STATEMENTS.md). It lists each formal result in
the LyX book, its assumptions, the available proofs and any remaining gap.
The [writing guide](../editorial/MATHEMATICAL_WRITING.md) shows how to read
a proof alongside the economic argument.

## Check the book

Run this from the course root.

```bash
bash formal/scripts/check.sh
```

The first build fetches the pinned libraries. The script builds both projects,
checks the expected dependencies, inspects kernel assumptions and compares
the statement index with the current LyX source. To build only the MathEconLib
project and audit its theorems, run `python3 formal/mel/check.py`.

## New work on MathEconLib

The [Textbook library](mel/Textbook.lean) uses Lean 4.35.0 with
[MathEconLib at e32922f](https://github.com/matheconlib/matheconlib/tree/e32922f1c700f7a0f2571e6cf13a1be5fd5adbe5).
Open `formal/mel` as the project folder in your editor. In a terminal there,
run `lake build` before opening a proof.

| Topic | Where to start |
|---|---|
| Choice and duality | [Utility maximization and expenditure](mel/Textbook/Duality.lean), [comparative statics](mel/Textbook/Comparisons.lean) |
| Revealed preference | [Afriat](mel/Textbook/Afriat.lean), [finite observations on general bundles](mel/Textbook/Diversion.lean) |
| Uncertainty | [Finite stochastic dominance](mel/Textbook/Risk.lean) |
| Markets | [Surplus](mel/Textbook/Surplus.lean), [price adjustment](mel/Textbook/Prices.lean) |
| Sequential trade and matching | [Asset spanning](mel/Textbook/Sequential.lean), [deferred acceptance](mel/Textbook/Matching.lean) |
| Replication | [The strong block, its induction and the coalition arithmetic](mel/Textbook/ReplicaCore.lean) |
| The bakery | [Household demand, profit maximization, market clearing and the Pareto argument](mel/Textbook/Bakery.lean) |
| Examples | [Cost efficiency, hiring and calibration](mel/Textbook/Applications.lean) |

## Existing proofs on WGARP

The second project lives in `formal`. Its toolchain differs from the one
used by MathEconLib. Each project compiles separately.

- Lean: `leanprover/lean4:v4.32.0-rc1`
- WGARP: `vaguiarl/wgarp-lean` commit
  `d874dab846e28928f2a75b2359a0c2a8766a7b93`
- Mathlib: the exact transitive revision recorded in `lake-manifest.json`

The WGARP source is fetched by Lake and remains a separate public project. It
is not copied into this repository. The local Afriat declarations are typed
consumers of exact upstream theorems, so an incompatible upstream interface
causes the build to fail.

### WGARP project modules

| Module | Checked content |
|---|---|
| `Econ803.Foundations.Relations` | relation parts, finite greatest elements, transitive closure, Szpilrajn extension |
| `Econ803.Choice.WARP` | greatest-element choice and set-valued WARP |
| `Econ803.Consumer.Existence` | existence, compactness, continuity, convexity and uniqueness of demand under the respective hypotheses |
| `Econ803.Consumer.Demand` | budget scaling, demand homogeneity, imported budget exhaustion |
| `Econ803.Consumer.RevealedPreference` | imported finite GARP/Afriat and compensated-demand certificates |
| `Econ803.Consumer.Duality` | expenditure homogeneity, concavity, and relative-supergradient Shephard core on an explicit nonempty admissible price domain |
| `Econ803.Uncertainty.FiniteDominance` | monotone-coupling implication for finite stochastic dominance |
| `Econ803.DiscreteChoice.Logit` | multinomial-logit odds/IIA identity with a strictly positive economic scale, plus its algebraic core |
| `Econ803.Firm.Profit` | profit homogeneity, convexity, relative subgradient, and efficiency core on an explicit nonempty admissible price domain |
| `Econ803.Equilibrium.Welfare` | finite price-support summation lemmas consumed by later welfare and core theorems |
| `Econ803.Equilibrium.FromChoice` | price support from choice, welfare with exchange and production, and the core |
| `Econ803.BookNarrative` | dependency-order metadata only, not economic proofs |
| `Econ803.TrustAudit` | kernel axiom reports for coverage-listed and selected supporting declarations |

`OrderTheory.lean`, `ChoiceTheory.lean`, and `BookNarrativeLogic.lean` are the
original small standalone checks retained for history. Start new reusable proofs in `mel/Textbook`. Use `Econ803/` when a proof
needs the older pinned WGARP interfaces.

## What “theorem star” means

A reader-level theorem star is an editorial compression device. It does not
mean “Lean verified.” Each reader theorem has a full mathematical target in
`theorem_pairs.tsv`; Lean status is reported separately.

- `verified-local`: the stated Lean declaration is proved here;
- `verified-imported`: it compiles against an exact pinned upstream proof;
- `verified-core`: a named, reusable core is proved, but a documented bridge to
  the book's full theorem remains;
- `future-target` or `cited-only`: no local proof is claimed.

See [proof design](ARCHITECTURE.md) for the proof strategy. The target list
in `coverage.json` covers the WGARP project alone. The [index](STATEMENTS.md)
reports coverage across both projects. In `theorem_pairs.tsv`, the prefix
`mel.` identifies the project directory. Lean imports begin with `Textbook.`.

## Trust boundary

The project permits only `propext`, `Classical.choice`, and `Quot.sound` in the
kernel reports, including classical choice where Mathlib's Zorn construction
is used. The checker fails if a verified ledger declaration is absent, omitted
from `TrustAudit.lean`, has no axiom report, or depends on any other axiom. It
does not permit unchecked proof placeholders or locally postulated economic facts.
Narrative dependency checks and statement inventories are metadata; they do
not upgrade a theorem's verification status.
