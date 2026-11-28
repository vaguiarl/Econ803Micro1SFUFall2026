# Collective Afriat Lean lab

For the research theorem on **unknown personal prices**, [open the note and diagrams in the full workshop](https://github.com/vaguiarl/Econ803Micro1SFUFall2026/tree/main/course/lean_workshop_2026_11_27/household_chain). The research project includes a runnable counterexample and a prompt for challenging the theorem.

## Take the workshop in Codex

Open this `lean_lab` folder as a local project in Codex. In a new chat, send the following message.

```text
$econ803-household
```

Start with the heating example and write your conjecture in the chat. You can ask for a hint, try a Lean example, or resume your proof in the same project. When you agree on a theorem statement, Codex can help you compile one step at a time. First time with Lean? Ask for the budget example.

If the skill does not appear, check that the open folder contains `lakefile.toml`. You can also paste this message into that project chat.

```text
Read .agents/skills/econ803-household/SKILL.md and use it to teach me the workshop. Begin with the economic model and wait for my conjecture.
```

## Your first Lean proof

Start with [Your first Lean proof](FIRST_PROOF.md). Open [FirstProof.lean](FirstProof.lean) in VS Code and follow how a budget inequality becomes a proof. From this folder, run `lean FirstProof.lean` to check it. This example uses the standard library included with Lean.

## Set up the economics examples

For the household proof, begin with the [economic model](HOUSEHOLD_PROOF_PROMPTS.md#economic-model) and write your conjecture. Then open the [copyable Codex prompts](HOUSEHOLD_PROOF_PROMPTS.md) or the [interactive lab](https://vaguiarl.github.io/Econ803Micro1SFUFall2026/#lab-start). Use `HouseholdProofLab.lean` for the supplied definitions. Write your proof in a new `HouseholdSubmission.lean` that imports it. After the project builds, run `lake env lean HouseholdSubmission.lean` as you work and `./check.sh --household-proof-submission` to verify the final theorem.

This lab uses Victor H. Aguiar's Afriat implementation in MathEconLib, pinned to
`e32922f1c700f7a0f2571e6cf13a1be5fd5adbe5`, with Lean `v4.35.0`.
The committed manifest pins transitive dependencies. The course's older `formal/`
project uses a different Lean version; run these commands from this folder.

With Lean/elan and Git installed, initialize the project once from this folder. The `check.sh`
commands also require Python 3 for dependency and source checks:

```bash
lake exe cache get
lake build
./check.sh
```

The first command fetches the pinned dependencies and their Mathlib cache; allow
setup time before class. Do not run `lake update` as part of the exercise: keep the
committed lockfile. A network connection is needed for this first setup.

To reuse an existing local Lake environment with the **same toolchain and pinned
MathEconLib**, without copying caches:

```bash
WORKSHOP_LAKE_ENV=/absolute/path/to/compatible/project ./check.sh
```

The script also detects a compatible course `formal/` environment. It does not reuse
an incompatible toolchain. It checks the supplied modules and both student
starters; `lake build` checks the standalone package targets. No instructor
solution is included here.

## Main exercise: find personalized prices

The household buys heat at market prices 5 and 7. Each member consumes the same observed heating quantity and their own observed private quantity. Find positive personal prices that sum to the market price at each date and make both member datasets satisfy GARP. Use the [student worksheet](https://github.com/vaguiarl/Econ803Micro1SFUFall2026/blob/main/course/lean_workshop_2026_11_27/GARP_Lindahl_Lab.pdf).

1. Audit equal division with `python3 check_split.py 5/2 7/2`. Negative gaps mean the alternative bundle is strictly cheaper.
2. Ask Codex to enumerate rational candidates and retain a passing pair and all four gaps. The supplied Python helper tests one pair. Its two date rule treats a double tie as consistent with GARP.
3. In [LindahlSearchExercise.lean](LindahlSearchExercise.lean), uncomment the two price definitions and the theorem. Enter your prices and finish the proof. [LindahlGarp.lean](LindahlGarp.lean) proves that the arithmetic conditions imply MathEconLib’s GARP for both members.
4. From this folder run `./check.sh --lindahl-garp-submission`. This command checks the types of your concrete certificate and the existential claim. The untouched starter fails this check. Push your search, proof, check output, and economic explanation to your own repository.

## Worked example with supplied Lindahl prices

Both people use the same hours of heating. Give each person a private consumption budget and a personalized price per hour. Once the two prices add to the market price, their individual Afriat support inequalities can be added to prove household efficiency.

1. Work through the [heating worksheet](https://github.com/vaguiarl/Econ803Micro1SFUFall2026/blob/main/course/lean_workshop_2026_11_27/Lindahl_Household_Lab.pdf).
2. After the initial build, run `lake env lean LindahlDemo.lean`. The statement `LindahlDemo.Example.both_dates_efficient` covers all feasible alternatives at either date.
3. Open [LindahlExercise.lean](LindahlExercise.lean). Move the three example declarations out of their comments, give each a proof, and run `lake env lean LindahlExercise.lean`. A fresh starter compiles because its exercises are commented. Submit the three active proofs and explain where the market price enters your argument.
4. Push the proof and explanation to your own repository.

## A three by three matching demonstration

Open [MatchingDemo.lean](MatchingDemo.lean) in this folder or run:

    lean MatchingDemo.lean

This file uses only Lean's standard library. The three printed lists give the partners of A, B, and C in that order. Jobs X, Y, and Z print as 0, 1, and 2. An inner `none` means an applicant goes unmatched. Predict each list before running the file.

| Run | A | B | C |
| --- | --- | --- | --- |
| Ordinary deferred acceptance, all pairs available | Y | X | Z |
| Final screens, with A’s old application to X on file | X | Y | Z |
| Same screens, after erasing that application | Y | Unmatched | Z |

In the second run, the interview assignment is stable on the final screens. B and X would both switch if X were available to B. The theorem `primitive_block` checks that pair directly. The example takes the sequence of screens as given and illustrates how LA-DA updates tentative assignments in [my paper with Dian Hong, *The Attention Cost of Stable Matching*](https://arxiv.org/abs/2609.09693).

## Optional research exercise on bargaining weights

Start with `BargainingBoundaryStarter.lean`. `BoundarySupplied.lean` provides
strictly positive three-date data, the exact expenditure-gap identities, and a
candidate family indexed by a positive number epsilon. Each member spends 8 at
every date. The exercise is to prove that positive Afriat certificates with
`a t <= b t <= R * a t` exist **exactly when `R > 1`**, for `R >= 1`.

Verify the candidate inequalities, establish their exact ratio spread, and find
cycles that rule out every constant positive proportional ratio. Then combine
the results into `bounded_certificate_iff`. The theorem distinguishes an
infimum equal to 1 from an attainable constant-weight certificate. Do not replace
strictly positive multipliers by nonnegative ones.

Move the target declarations out of their comments, preserving their names and
types. Keep the supplied modules and checker unchanged, then run:

```bash
lake build
./check.sh --boundary-submission
```

The boundary checker verifies typed uses of all required results, including
feasibility for every `R > 1`, exclusion of `R = 1`, and the stronger contradiction
for arbitrary constant positive proportional ratios. It prints theorem
dependencies. **The untouched starter compiles for setup and fails the boundary
submission check.** Submit the completed starter, a short economic explanation,
the checker output, and the URL of your pushed commit; exclude `.lake/`.

Codex prompt: “Read `BargainingBoundaryStarter.lean` and `BoundarySupplied.lean`.
Explain the distinction between an infimum and an attained minimum. Help me
prove one target at a time while preserving its statement and positive-multiplier
premises. Use the pinned library and run Lean after changes. Finish with
`./check.sh --boundary-submission`, explain the printed dependencies, and help me
commit and push my completed work.”

The optional extension constructs, for any specified real `c >= 1`, a dataset
whose feasible bound set is exactly `R > c`, while preserving three dates,
strictly positive prices and consumption, and constant equal spending shares.
This extension is outside the submission gate. The classical lab below remains
available separately.

These are compatible supporting weights, not identified bargaining parameters.
The supplied scalarization theorem uses reciprocal member multipliers as welfare
weights. Bounded-weight linear tests are established in Bruyneel, Cherchye and
De Rock (2012), [Definition 3 and Proposition 3](https://link.springer.com/article/10.1007/s11150-011-9125-6).
The exercise makes no historical novelty claim and uses no empirical household
data. Formal certificate results alone do not establish the converse for every
possible household utility representation.

## Optional private goods collective Afriat exercise

`AfriatDemo.lean` demonstrates the author's ordinary finite Afriat theorem.
`HouseholdSupplied.lean` supplies the envelope construction, positive scalarization,
and `household_of_member_GARP` (the sufficient direction).
`CollectiveStarter.lean` is the main student file. Its exercise statements are
comments, so **the untouched starter compiling establishes setup only**.

1. Prove `member_rationalization_of_pareto`: holding the other member's observed
   bundle fixed turns an individual budget improvement into a household Pareto
   improvement. No concavity or monotonicity is needed for this step.
2. Use the library's ordinary Afriat necessity theorem to prove
   `member_GARP_of_household`. Combine it with the supplied sufficient direction
   to prove `household_iff_member_GARP`.
3. Verify the two member certificates in `AggregateCounterexample`, instantiate
   the household result, and prove that aggregate purchases violate GARP.
4. Run `lake build`, then `./check.sh --submission`. Submit your completed
   `CollectiveStarter.lean`, a short economic explanation, the checker output and
   the URL of your pushed commit. Do not commit `.lake/`.

Move each target declaration out of its comment, preserve its name and statement,
and provide a proof. `SubmissionCheck.lean` compiles typed uses of the required
results and prints their dependencies. **The untouched starter is expected to fail
`--submission`.** Default `./check.sh` checks setup and supplied code only. Keep
`SubmissionCheck.lean`, `HouseholdSupplied.lean` and the checker unchanged for submission.

`ScalarizationOptional.lean` preserves the earlier envelope-to-Pareto exercises and
the smaller zero-utility-level warmup under a separate namespace. It is an optional
extension, not part of the core submission checker.

Codex prompt: “Read `CollectiveStarter.lean` and `HouseholdSupplied.lean`. Explain the
economic statement before editing. Help me prove one exercise at a time, preserving
its proposition and assumptions. Use the pinned library; do not introduce proof
holes or custom axioms. Run Lean after changes, show the error if it fails, and
explain why the final proof works. Finish with `./check.sh --submission`.”

## The characterization and its scope

For finite nonempty observations, both `Dataset` arguments include positive prices
and nonnegative consumption. The explicit premise `DA.price = DB.price` says that
both members face the same market prices. Then

```
HouseholdRegularRationalization DA.price DA.choice DB.choice
  ↔ GARP DA ∧ GARP DB
```

The household model has two members, observed private consumption splits, stable
separable own-consumption utilities, and a shared budget. Rationalization requires
continuous, concave, strictly increasing utilities and Pareto-efficient observed
allocations. The supplied proof selects positive observation-specific welfare
weights using the reciprocals of the member Afriat multipliers. It does not identify
bargaining power. This is a restricted classical characterization, not a claim of
new economics, the general latent-split CARP theorem, or coalitional multi-utility.

The core synthetic counterexample is:

| | Date 0 | Date 1 |
|---|---|---|
| Prices | (2,1) | (1,2) |
| A consumption | (1,0) | (0,9) |
| B consumption | (9,0) | (0,1) |
| A utility level / multiplier | 0 / 3 | 20 / 1 |
| B utility level / multiplier | 20 / 1 | 0 / 3 |
| Aggregate consumption | (10,0) | (0,10) |

Both individual datasets satisfy GARP. Aggregate observed expenditure is 20 at each
date, while the other date's aggregate bundle costs 10. Hence aggregate choices
violate even WARP, and therefore GARP, despite the verified collective rationalization.
These are synthetic data; no empirical household conclusion follows.

For the established collective revealed-preference literature, see Cherchye,
De Rock and Vermeulen (2007), Proposition 1 in the
[author draft](https://www.zew.de/fileadmin/FTP/veranstaltungen/Papers/Vermeulen.pdf),
which uses member-specific GARP with latent personalized quantities and prices.
The general CARP equivalence appears in their 2010 Journal of Economic Theory paper,
[An Afriat Theorem for the Collective Model of Household Consumption](https://www.iza.org/publications/dp/3794/an-afriat-theorem-for-the-collective-model-of-household-consumption).
