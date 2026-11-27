# Lean, MathEconLib, and household bargaining

ECON 803, November 27, 2026. Victor Aguiar.

The class develops an explicit household bargaining boundary theorem, using our Afriat implementation in MathEconLib. The mathematical statement has an independently audited proof and a compiled Lean reference. Its historical originality remains under review.

## Class materials

- [Lecture slides](ECON803_Lean_Household_Bargaining_Slides.pdf)
- [Three by three market in Lean](lean_lab/MatchingDemo.lean) for slides 35 to 39. Run `lean MatchingDemo.lean` in the lean_lab folder.
- [Research lab worksheet](Household_Bargaining_Lab.pdf)
- [Download the student Lean project](ECON803_Household_Lean_Starter.zip)
- [Read the project setup and proof targets](lean_lab/README.md)

The complete instructor proof and working research note are separate from these student materials. No student records or private instructor files belong here.

## The theorem we investigate

For any real threshold c >= 1, three observations of a household can have compatible supporting weight dispersion at most R exactly when R > c. The example uses three private goods, strictly positive prices and quantities, and constant equal member expenditure.

The core exercise uses c = 1. Every strictly positive variation tolerance is feasible, yet exact constant supporting weights are impossible. Students first derive two cycle inequalities, then verify a family of Afriat certificates and combine the arguments in Lean. The extension realizes an arbitrary open threshold. We do not claim that three goods are minimal.

The minimum is attained with at most two observations. That observation minimality argument has a conventional proof, separate from the kernel checked construction.

## Before class

Install Lean through the [official installation guide](https://lean-lang.org/install/). Use VS Code and the Lean extension, or let Codex work in the supplied project. Open the lean_lab folder as the project root. Git, Lean/elan, and Python 3 are needed for the supplied checks.

    lake exe cache get
    lake build
    ./check.sh

These commands check setup and supplied modules. They deliberately do not certify completion of the commented student exercises. First setup downloads dependencies and prebuilt mathematical libraries, so allow time and use an internet connection. Preserve the pinned toolchain and manifest.

## During class

1. Work through Part I of the worksheet on paper.
2. Complete BargainingBoundaryStarter.lean one lemma at a time.
3. Run the completed proof check and save its output:

       ./check.sh --boundary-submission > check_output.txt

4. Explain both directions and the exact quantifiers in proof_explanation.md.
5. Push the completed project to your own repository and retain its commit URL.

The untouched starter passes setup and fails the completed proof check. Keep the supplied modules, checker, theorem names, and propositions unchanged.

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
- [Afriat (1967)](https://doi.org/10.2307/2525382)
- [Cherchye, De Rock, and Vermeulen (2007)](https://doi.org/10.1111/j.1468-0262.2006.00757.x)
- [Cherchye, De Rock, and Vermeulen (2010)](https://doi.org/10.1016/j.jet.2009.11.001)
- [Bruyneel, Cherchye, and De Rock (2012)](https://doi.org/10.1007/s11150-011-9125-6)

## Source files

The worksheet has editable LaTeX source. Lecture content and notes are in slides/content_research.json. Typeset mathematical assets retain their .tex sources. The slides/add_slides.mjs callback authors the editable live presentation through Artifact Sessions.

The content pipeline is:

    python3 slides/build_content.py
    python3 slides/extend_household_garp.py
    python3 slides/research_focus.py
    latexmk -pdf -interaction=nonstopmode -halt-on-error Household_Bargaining_Lab.tex

The mathematical source pipeline requires a TeX installation and Poppler. Students can use the ready PDF and starter ZIP without regenerating the slides.

The PDF archive preserves the reviewed live slide renders at 2560 by 1440 pixels. The presentation retains editable text, tables, charts, speaker notes, and mathematical source assets. To rebuild the archive from a fresh set of reviewed renders, use slides/archive_pdf.py with the render directory and output PDF path; this step requires ReportLab.
