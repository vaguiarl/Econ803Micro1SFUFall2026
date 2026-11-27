"""Refresh the copyable prompt sheet and the student ZIP from the lecture sources."""
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile
import json

WORKSHOP = Path(__file__).resolve().parent.parent
LAB = WORKSHOP / "lean_lab"
# This allowlist excludes local submissions and instructor reference proofs.
STUDENT_FILES = (
    ".agents/skills/econ803-household/SKILL.md",
    ".agents/skills/econ803-household/agents/openai.yaml",
    ".gitignore", "README.md", "FIRST_PROOF.md", "HOUSEHOLD_PROOF_PROMPTS.md",
    "FirstProof.lean", "AfriatDemo.lean", "CollectiveStarter.lean",
    "HouseholdSupplied.lean", "HouseholdProofLab.lean", "ScalarizationOptional.lean",
    "LindahlDemo.lean", "LindahlExercise.lean", "LindahlGarp.lean",
    "LindahlSearchExercise.lean", "MatchingDemo.lean", "BoundarySupplied.lean",
    "BargainingBoundaryStarter.lean", "SubmissionCheck.lean", "check.sh",
    "check_split.py", "lakefile.toml", "lake-manifest.json", "lean-toolchain",
)


def main():
    source = json.loads((WORKSHOP / "slides/household_proof_prompts.json").read_text())
    intro = source["intro"]
    sections = [
        "# " + source["title"],
        "[Open the lab in the lecture](https://vaguiarl.github.io/Econ803Micro1SFUFall2026/#lab-start)",
        "To do the workshop inside Codex, download the [student project](https://raw.githubusercontent.com/vaguiarl/Econ803Micro1SFUFall2026/main/course/lean_workshop_2026_11_27/ECON803_Household_Lean_Starter.zip), extract it, and open the `lean_lab` folder as a project. In a new Codex chat, send `$econ803-household`. The tutor will present the model and wait for your conjecture.",
        intro["lead"], "\n".join("- " + point for point in intro["points"]), intro["setup"],
        "Use the first six prompts in the same Codex chat. Review the proposed theorem before approving its proof. The last prompt is an optional extension.",
        "## Economic model",
    ]
    for page in source["model"]:
        sections.extend(["### " + page["title"], page["lead"]])
        for block in page["blocks"]:
            sections.extend(["**" + block["heading"] + "**", block["text"]])
        sections.append("**On paper.** " + page["question"])
    sections.extend([
        "### Write your conjecture",
        "For the GARP test, write $x_i^t=(c^t(i),Q^t)$ and $p_i^t=(1,\\pi^t(i))$. At date $t$, the choice from $s$ was affordable exactly when $p_i^t\\cdot x_i^s\\leq p_i^t\\cdot x_i^t$. GARP rules out a chain of weak affordability comparisons with a strictly cheaper return. Apply this test separately to each member using the supplied split.",
        "For a feasible alternative $(a,b,q)$, the two comparisons use $u_A(a,q)$ and $u_B(b,q)$. Before opening Lean, write an if–then claim. What properties of the data would you check? Which objects would your claim say exist, and which allocations would those objects have to explain?",
        "## A two minute demonstration",
        "Open `AfriatDemo.lean`. Assume `D` is a finite, nonempty dataset and `h : GARP D`. Ask Codex to explain what this line of Lean returns:",
        "```lean\n(garp_iff_hasRegularUtilityRationalization D).1 h\n```",
        "The result has type `HasRegularUtilityRationalization D`. Try replacing `.1` with `.2` in a scratch example. Lean now expects a rationalization proof as its argument. Your proof `h` establishes GARP. Read the two types aloud and restore the forward direction.",
        "The household proof needs more information. The prompt below asks Codex to find the theorem that also returns the support inequalities and multipliers.",
    ])
    for step in source["steps"]:
        sections.extend(["## " + step["title"], step["lead"],
                         "```text\n" + step["prompt"] + "\n```",
                         "**Check your work.** " + step["check"]])
    sections.extend(["## If a proof gets stuck", "```text\nShow the first Lean error exactly. Print the current goal and the type of the term you supplied. Explain the economic difference, propose one small edit, and rerun the same command. Keep the theorem and its assumptions fixed.\n```"])
    (LAB / "HOUSEHOLD_PROOF_PROMPTS.md").write_text("\n\n".join(sections) + "\n")
    output = WORKSHOP / "ECON803_Household_Lean_Starter.zip"
    temp = output.with_suffix(".zip.tmp")
    with ZipFile(temp, "w", compression=ZIP_DEFLATED) as archive:
        for name in STUDENT_FILES:
            archive.write(LAB / name, "lean_lab/" + name)
    temp.replace(output)


if __name__ == "__main__":
    main()
