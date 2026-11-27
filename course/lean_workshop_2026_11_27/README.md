# Lean, MathEconLib, and household bargaining

ECON 803, November 27, 2026. Victor Aguiar.

The main exercise starts with a couple choosing private consumption and hours of heating for their home. Use Afriat’s theorem at each member’s personalized prices, then prove that the observed choices are Pareto efficient. The example supplies a candidate split of the heating price at each date. The papers by Cherchye, De Rock, and Vermeulen also study how to test for admissible splits when they are unobserved.

## Class materials

- [Lecture slides](ECON803_Lean_Household_Bargaining_Slides.pdf). Slides 14 to 20 develop the collective household model.
- [In class worksheet on Lindahl prices](Lindahl_Household_Lab.pdf), [student exercise](lean_lab/LindahlExercise.lean), and [verified demonstration](lean_lab/LindahlDemo.lean).
- [Three by three matching demonstration](lean_lab/MatchingDemo.lean) for slides 21 to 25.
- [Download the student Lean project](ECON803_Household_Lean_Starter.zip) or [read the project setup](lean_lab/README.md).
- [Optional research worksheet on bargaining weights](Household_Bargaining_Lab.pdf) for the appendix beginning on slide 26. This extension uses private goods and studies whether a bound on bargaining weight variation is attained.

## Before class

Install Lean through the [official installation guide](https://lean-lang.org/install/). Use VS Code and the Lean extension, or let Codex work in the supplied project. Open the lean_lab folder as the project root. Git, Lean/elan, and Python 3 are needed for the supplied checks.

    lake exe cache get
    lake build
    ./check.sh

These commands check setup and supplied modules. They deliberately do not certify completion of the commented student exercises. First setup downloads dependencies and prebuilt mathematical libraries, so allow time and use an internet connection. Preserve the pinned toolchain and manifest.

## During class

1. Use the heating worksheet to check both members’ personalized budgets and Afriat inequalities by hand.
2. Read LindahlDemo.lean and complete the three commented proofs in LindahlExercise.lean.
3. Check the active proofs with `lake env lean LindahlExercise.lean`. Explain why adding the two support inequalities rules out every feasible Pareto improvement.
4. Push your proof and explanation to your own repository. The instructions below start from the student ZIP.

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

Both worksheets have editable LaTeX source. Lecture content and notes are in slides/content_research.json. Typeset mathematical assets retain their .tex sources. The slides/add_slides.mjs callback authors the editable live presentation through Artifact Sessions.

The content pipeline is:

    python3 slides/build_content.py
    python3 slides/extend_household_garp.py
    python3 slides/research_focus.py
    latexmk -pdf -interaction=nonstopmode -halt-on-error Lindahl_Household_Lab.tex Household_Bargaining_Lab.tex

The mathematical source pipeline requires a TeX installation and Poppler. Students can use the ready PDF and starter ZIP without regenerating the slides.

The PDF archive preserves the reviewed live slide renders at 2560 by 1440 pixels. The presentation retains editable text, tables, charts, speaker notes, and mathematical source assets. To rebuild the archive from a fresh set of reviewed renders, use slides/archive_pdf.py with the render directory and output PDF path; this step requires ReportLab.
