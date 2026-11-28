# Lean, MathEconLib, and household bargaining

ECON 803, November 27, 2026. Victor Aguiar.

Two people consume the same hours of heat. The worked example explains how individual Afriat inequalities support household efficiency when personalized prices are supplied. In the main lab, only market prices and quantities are given. Use Codex to find a price split and use Lean to prove that both personalized datasets satisfy GARP. The exercise assumes positive personal prices and observed private consumption for each member.

## Take today’s class inside Codex

For the research follow up on unknown personal prices, [open the note, diagrams and proof](household_chain/README.md) or [download the complete Codex project](https://raw.githubusercontent.com/vaguiarl/Econ803Micro1SFUFall2026/main/course/lean_workshop_2026_11_27/ECON803_Household_Theorem.zip). The November 27 starter below is the original classroom exercise.

1. [Download the student project](https://raw.githubusercontent.com/vaguiarl/Econ803Micro1SFUFall2026/main/course/lean_workshop_2026_11_27/ECON803_Household_Lean_Starter.zip) and extract it.
2. Open the extracted `lean_lab` folder as a local project in Codex. If you cloned the course repository, open `course/lean_workshop_2026_11_27/lean_lab`.
3. In a new chat, send `$econ803-household`. Start with the model, write your own conjecture and decide which statement to prove. Codex can then help you inspect Afriat’s theorem and check your proof with Lean.

Already working in an earlier starter? Copy the new `.agents` folder into your existing `lean_lab` folder and open a new chat there. Your proof files stay in that project. [Student instructions](lean_lab/README.md#take-the-workshop-in-codex)

## Class materials

- [Open the HTML lecture](https://vaguiarl.github.io/Econ803Micro1SFUFall2026/) or [download it for offline use](https://raw.githubusercontent.com/vaguiarl/Econ803Micro1SFUFall2026/main/course/lean_workshop_2026_11_27/ECON803_Lean_Household_Bargaining_Slides.html). Use the arrow keys to present or choose **Read** to scroll. Figures, equations and Lean screenshots are embedded in the file.
- [Lecture slides](ECON803_Lean_Household_Bargaining_Slides.pdf). Slides 2 to 7 introduce Lean with a budget proof. Slides 18 to 23 cover personalized budgets. Slides 24 to 26 introduce the unknown price exercise.
- [Try your first Lean proof](lean_lab/FIRST_PROOF.md) with the [runnable example](lean_lab/FirstProof.lean). Slides 4 to 7 show the same proof in the editor, including one deliberate mistake.
- [Main GARP worksheet](GARP_Lindahl_Lab.pdf), [candidate checker](lean_lab/check_split.py), and [student Lean file](lean_lab/LindahlSearchExercise.lean).
- [Worked example with supplied prices](Lindahl_Household_Lab.pdf), [student exercise](lean_lab/LindahlExercise.lean), and [verified demonstration](lean_lab/LindahlDemo.lean).
- [Three by three matching demonstration](lean_lab/MatchingDemo.lean) for slides 27 to 31.
- [Download the student Lean project](ECON803_Household_Lean_Starter.zip) or [read the project setup](lean_lab/README.md).
- [Optional research worksheet on bargaining weights](Household_Bargaining_Lab.pdf) for the appendix beginning on slide 32. This extension uses private goods and studies whether a bound on bargaining weight variation is attained.

The four editor screenshots use a short copy of the theorem in `FirstProof.lean`. Follow the cursor through the [initial goal](slides/lean_screens/01-goal.png), the [remaining inequality](slides/lean_screens/02-apply.png), a [type mismatch](slides/lean_screens/03-error.png), and the [completed proof](slides/lean_screens/04-done.png).

Slide 8 introduces a library’s application programming interface, or API. In Lean, a theorem’s public name and statement tell you how to use it. On slide 15, supplying the Afriat theorem with a finite, nonempty dataset and a proof of GARP lets you conclude that a regular utility rationalizes the observations.

Slide 16 follows my contribution from the WGARP project into MathEconLib. I proposed the design, submitted the finite theorem, and revised it so someone with Afriat levels and multipliers could construct the utility directly. A second merged pull request reused Mathlib’s definitions of order and monotonicity. [Design issue #201](https://github.com/matheconlib/matheconlib/issues/201) · [Review request on #296](https://github.com/matheconlib/matheconlib/pull/296#issuecomment-6727588856) · [My revision](https://github.com/matheconlib/matheconlib/pull/296#issuecomment-6728247366) · [API changes in #305](https://github.com/matheconlib/matheconlib/pull/305).

For board work, slide 10 prices both purchases on the same [budget diagram](slides/classroom_figures/afriat-budgets.svg). Slide 22 plots [both members’ utility from heat](slides/classroom_figures/heat-envelope.svg). Slide 25 locates the equal price split on the [GARP diagram](slides/classroom_figures/two-date-garp.svg). Slides 28 and 30 let students trace individual offers and compare what happens when an earlier application is erased.

## Before class

Install Lean through the [official installation guide](https://lean-lang.org/install/). Use VS Code and the Lean extension, or let Codex work in the supplied project. Open the lean_lab folder as the project root. Git, Lean/elan, and Python 3 are needed for the supplied checks.

    lake exe cache get
    lake build
    ./check.sh

These commands check setup and supplied modules. They deliberately do not certify completion of the commented student exercises. First setup downloads dependencies and prebuilt mathematical libraries, so allow time and use an internet connection. Preserve the pinned toolchain and manifest.

## During class

After slide 23, open the [guided household proof](https://vaguiarl.github.io/Econ803Micro1SFUFall2026/#lab-start). Read the [household model](https://vaguiarl.github.io/Econ803Micro1SFUFall2026/#lab-model) and the [definitions of rationalization and efficiency](https://vaguiarl.github.io/Econ803Micro1SFUFall2026/#lab-efficiency). Use **Copy economic model** to take both pages into Codex. Write your own one sentence conjecture before opening the first prompt. Open the starter’s `lean_lab` directory in Codex. On each lab slide, **Show prompt** opens a selectable text box. **Copy prompt** copies the full text even when the box is closed. Paste it into the same Codex chat or copy from the [prompt sheet](lean_lab/HOUSEHOLD_PROOF_PROMPTS.md). Propose the theorem, inspect both Afriat results, extract one certificate per member, and prove efficiency under the shared household budget. The sixth prompt checks the submission. The optional seventh asks you to propose and prove a converse. The following price search exercise begins at [slide 24](https://vaguiarl.github.io/Econ803Micro1SFUFall2026/#slide-24).

1. Compute each member’s two expenditure gaps by hand for an equal split. Compare with `python3 check_split.py 5/2 7/2` in lean_lab.
2. Ask Codex to write a search over rational candidates. Use the same split for both people, with B receiving the residual at each date. Save the search script and all four gaps for a candidate that passes.
3. Enter those prices and complete the theorem in LindahlSearchExercise.lean. Run `./check.sh --lindahl-garp-submission` and save the output.
4. Push the script, proof and economic explanation to your own repository.

## Starting your own repository from the ZIP

Extract the ZIP and open its lean_lab directory. Create an empty repository in your own GitHub account. Then, in that directory, run the commands below, replacing YOUR_REPOSITORY_URL with its actual URL:

    git init -b main
    git remote add origin YOUR_REPOSITORY_URL
    git add .
    git commit -m "Start the household bargaining Lean project"
    git push -u origin main

The included .gitignore excludes .lake and Lean build artifacts. After completing the exercise, make a new commit with your proof, explanation, and check output. Use your own repository or an authorized fork.

## What is known and what is being investigated

Collective Afriat and CARP are established theory. Restricted bargaining weight tests also predate this lecture. The research candidate here concerns exact boundary attainment and cycle certificates. The classroom dataset is synthetic. Compatible supporting weights do not identify unique bargaining power, and the finite proof does not establish an empirical household finding.

In the matching demonstration, students trace ordinary deferred acceptance and a limited attention update with changing eligibility. In my paper with Dian Hong, we study how an application rejected today can matter when a pair becomes eligible again. [The Attention Cost of Stable Matching](https://arxiv.org/abs/2609.09693).

The full general circulation alternative, the value function necessity bridge, and the two observation minimality argument have conventional mathematical proofs. Do not describe those entire arguments as Lean checked merely because the explicit construction compiles.

Primary references:

- [MathEconLib source](https://github.com/matheconlib/matheconlib)
- [Browning and Chiappori (1998), Efficient Intra-Household Allocations](https://doi.org/10.2307/2999616)
- [Cherchye, De Rock, and Vermeulen (2011), Testing and Sharing Rule Recovery](https://doi.org/10.1093/restud/rdq018)
- [Afriat (1967)](https://doi.org/10.2307/2525382)
- [Cherchye, De Rock, and Vermeulen (2007)](https://doi.org/10.1111/j.1468-0262.2006.00757.x)
- [Cherchye, De Rock, and Vermeulen (2010)](https://doi.org/10.1016/j.jet.2009.11.001)
- [Bruyneel, Cherchye, and De Rock (2012)](https://doi.org/10.1007/s11150-011-9125-6)

## Source files

The worksheets have editable LaTeX sources. Lecture statements and speaker notes are in `slides/content_research.json`. The three `slides/classroom_*.json` files supply the worked examples. The four teaching diagrams are in `slides/classroom_figures/`. Typeset mathematical assets retain their .tex sources. `slides/classroom_layout.mjs` draws each slide in the editable presentation, and `slides/add_slides.mjs` uses the same layout when adding slides.

The content pipeline is:

    python3 slides/build_content.py
    python3 slides/extend_household_garp.py
    python3 slides/research_focus.py
    latexmk -pdf -interaction=nonstopmode -halt-on-error GARP_Lindahl_Lab.tex Lindahl_Household_Lab.tex Household_Bargaining_Lab.tex

The mathematical source pipeline requires a TeX installation and Poppler. Students can use the ready PDF and starter ZIP without regenerating the slides.

The PDF includes searchable text, Lean code blocks and table entries. The base lecture uses reviewed renders at 2560 by 1440 pixels. The ten lab pages are typeset from `slides/household_proof_prompts.json`. To update only those pages, run `python3 slides/update_prompt_pdf.py`. To rebuild the whole PDF, pass the render directory and the output PDF path to `slides/archive_pdf.py`. Both use ReportLab and pypdf. Run `python3 slides/build_lab_starter.py` to refresh the prompt sheet and starter ZIP from the same prompt source.

The HTML lecture uses the original SVG diagrams and equations, four PNG screenshots, and a crop of the reviewed utility chart. Build it with `python3 slides/archive_html.py RENDER_DIRECTORY ECON803_Lean_Household_Bargaining_Slides.html` using Pillow. GitHub Pages serves a copy of the file as `index.html` on the `gh-pages` branch. For the editable deck, run `python3 slides/build_display_images.py` after changing a diagram or equation to regenerate its PNG. This authoring step uses Playwright and Chrome or Chromium.
