#!/usr/bin/env python3
"""Inject the dated, question-only weekly plan into the LyX book.

The actual question text remains in the generated end-of-chapter problem
blocks and the reserve. This index translates the released bank identifiers
to their numbers in the book.
"""

from __future__ import annotations

import argparse
import csv
import datetime as dt
import re
from pathlib import Path

from inject_problem_sets import parse_advanced_plan, parse_problem_bank


ROOT = Path(__file__).resolve().parents[1]
PLAN = ROOT / "problemsets" / "WEEKLY_RELEASE_PLAN.tsv"
BOOK = ROOT / "notes" / "Microeconomics_1_notes_by_Victor_Aguiar.lyx"
BANK = ROOT / "problems" / "PROBLEM_BANK.md"
PATHWAYS = ROOT / "problems" / "CHAPTER_PATHWAYS.tsv"
RESERVE_BANK = ROOT / "problems" / "RESERVE_BANK.md"
RESERVE_MAP = ROOT / "problemsets" / "RESERVE_WEEKLY_MAP.tsv"
START = "ECON803_WEEKLY_PLAN_START"
END = "ECON803_WEEKLY_PLAN_END"


def marker(name: str) -> str:
    return (
        "\\begin_layout Standard\n"
        "\\begin_inset Note Note\n"
        "status collapsed\n\n"
        "\\begin_layout Plain Layout\n"
        f"{name}\n"
        "\\end_layout\n\n"
        "\\end_inset\n\n\n"
        "\\end_layout\n"
    )


def marker_span(source: str, name: str) -> tuple[int, int]:
    """Locate a note marker even after LyX has reflowed its whitespace."""

    if source.count(name) != 1:
        raise ValueError(f"weekly-plan marker is missing or duplicated: {name}")
    token = source.index(name)
    start = source.rfind("\\begin_layout Standard", 0, token)
    note = source.rfind("\\begin_inset Note Note", start, token)
    inset_end = source.find("\\end_inset", token)
    layout_end = source.find("\\end_layout", inset_end)
    if min(start, note, inset_end, layout_end) < 0 or note < start:
        raise ValueError(f"malformed weekly-plan marker: {name}")
    return start, layout_end + len("\\end_layout")


def layout(kind: str, value: str) -> str:
    return f"\\begin_layout {kind}\n{value}\n\\end_layout\n"


def schedule_pdf_metadata() -> str:
    return (
        "\\begin_layout Standard\n"
        "\\begin_inset ERT\n"
        "status collapsed\n\n"
        "\\begin_layout Plain Layout\n\n"
        "\\backslash\n"
        "markboth{WEEKLY PROBLEM SETS: FALL 2026}{WEEKLY PROBLEM SETS: FALL 2026}\n"
        "\\backslash\n"
        "addcontentsline{toc}{chapter}{Weekly Problem Sets: Fall 2026}\n"
        "\\end_layout\n\n"
        "\\end_inset\n\n\n"
        "\\end_layout\n"
    )


def read_reserve_map() -> dict[str, tuple[str, str]]:
    reserve_ids = set(
        re.findall(
            r"^##\s+(R[0-9]{3})\s+\|",
            RESERVE_BANK.read_text(encoding="utf-8"),
            flags=re.MULTILINE,
        )
    )
    with RESERVE_MAP.open(encoding="utf-8", newline="") as handle:
        reader = csv.DictReader(handle, delimiter="\t")
        expected = ["set", "required_reserve_ids", "optional_reserve_ids"]
        if reader.fieldnames != expected:
            raise ValueError("unexpected reserve-map columns")
        rows = list(reader)
    if [row["set"] for row in rows] != [f"PS{i:02d}" for i in range(1, 14)]:
        raise ValueError("reserve map must contain consecutive PS01-PS13 rows")
    assigned: list[str] = []
    result: dict[str, tuple[str, str]] = {}
    for row in rows:
        required = row["required_reserve_ids"].strip()
        optional = row["optional_reserve_ids"].strip()
        result[row["set"]] = (required, optional)
        for value in (required, optional):
            assigned.extend(item.strip() for item in value.split(",") if item.strip())
    if len(assigned) != len(set(assigned)):
        raise ValueError("a reserve problem is assigned more than once")
    if set(assigned) != reserve_ids:
        missing = sorted(reserve_ids - set(assigned))
        extra = sorted(set(assigned) - reserve_ids)
        detail = []
        if missing:
            detail.append("missing " + ", ".join(missing))
        if extra:
            detail.append("unknown " + ", ".join(extra))
        raise ValueError("reserve-map mismatch: " + "; ".join(detail))
    return result


def read_plan() -> tuple[list[dict[str, str]], dict[str, tuple[str, str]]]:
    with PLAN.open(encoding="utf-8", newline="") as handle:
        reader = csv.DictReader(handle, delimiter="\t")
        expected = [
            "set",
            "meeting_date",
            "due_date",
            "topic",
            "required_ids",
            "extension_ids",
            "archive_sources",
            "status",
        ]
        if reader.fieldnames != expected:
            raise ValueError("unexpected weekly-plan columns")
        rows = list(reader)
    if len(rows) != 13:
        raise ValueError("the Fall 2026 plan must contain 13 weekly sets")
    assigned: list[str] = []
    for number, row in enumerate(rows, start=1):
        if row["set"] != f"PS{number:02d}":
            raise ValueError("weekly sets must be consecutive PS01-PS13")
        meeting = dt.date.fromisoformat(row["meeting_date"])
        due = dt.date.fromisoformat(row["due_date"])
        if meeting.weekday() != 4 or due <= meeting:
            raise ValueError(f"invalid meeting/due dates for {row['set']}")
        for field in ("required_ids", "extension_ids"):
            assigned.extend(
                item.strip() for item in row[field].split(",") if item.strip()
            )

    chapters = parse_problem_bank(BANK)
    bank_ids = [problem.identifier for chapter in chapters for problem in chapter.problems]
    advanced_ids = {problem.identifier for chapter in chapters for problem in chapter.problems if problem.level == "Advanced"}
    with PATHWAYS.open(encoding="utf-8", newline="") as handle:
        cases = {row["case_id"] for row in csv.DictReader(handle, delimiter="\t")}
    if len(assigned) != len(set(assigned)):
        raise ValueError("a problem is assigned to more than one weekly set")
    unknown = sorted(set(assigned) - set(bank_ids))
    if unknown:
        raise ValueError("unknown weekly problem IDs: " + ", ".join(unknown))
    assigned_cases = sorted(set(assigned) & cases)
    if assigned_cases:
        raise ValueError("weekly plan includes case IDs: " + ", ".join(assigned_cases))
    expected = set(bank_ids) - cases - advanced_ids
    missing = sorted(expected - set(assigned))
    if missing:
        raise ValueError("unassigned non-case problem IDs: " + ", ".join(missing))
    return rows, read_reserve_map()


def render(
    rows: list[dict[str, str]], reserve: dict[str, tuple[str, str]], *, edition=None
) -> str:
    advanced_plan = parse_advanced_plan(
        ROOT / "problems" / "ADVANCED_PRACTICE_PLAN.tsv", parse_problem_bank(BANK)
    )
    if edition is not None:
        rows = [dict(row, required_ids=edition.ids(row["required_ids"]),
                     extension_ids=edition.ids(row["extension_ids"])) for row in rows]
        advanced_plan = {key: (edition.ids(first), edition.ids(rest))
                         for key, (first, rest) in advanced_plan.items()}
    parts = [
        layout("Chapter*", "Weekly Problem Sets: Fall 2026"),
        marker(START),
        schedule_pdf_metadata(),
        layout(
            "Standard",
            "Numbers in this schedule refer to the problems in this edition. Look for numbers beginning with R in the Additional Practice Reserve. Start with the required problems by hand. The extensions ask for a proof or a computation. Chapter case studies are assigned separately.",
        ),
    ]
    for row in rows:
        meeting = dt.date.fromisoformat(row["meeting_date"])
        due = dt.date.fromisoformat(row["due_date"])
        parts.append(layout("Section*", f"{row['set']}: {row['topic']}"))
        parts.append(
            layout(
                "Standard",
                f"Meeting {meeting.strftime('%B')} {meeting.day}, {meeting.year}; due {due.strftime('%B')} {due.day}, {due.year}.",
            )
        )
        parts.append(layout("Description", f"Required {row['required_ids']}"))
        parts.append(
            layout("Description", f"Extension {row['extension_ids'] or 'None'}")
        )
        reserve_required, reserve_optional = reserve[row["set"]]
        if reserve_required:
            parts.append(layout("Description", f"Reserve required {reserve_required}"))
        if reserve_optional:
            parts.append(layout("Description", f"Reserve optional {reserve_optional}"))
        if row["set"] in advanced_plan:
            recommended, further = advanced_plan[row["set"]]
            parts.append(layout(
                "Standard",
                f"Advanced exam preparation: {recommended}. Further practice: {further}. "
                "Attempt the recommended pair by hand after the foundations; the remaining "
                "problems form a revision bank. These are additional preparation, not extra "
                "weekly requirements unless assigned in class. Suggested times exclude tool extensions.",
            ))
    parts.extend(
        [
            layout(
                "Standard",
                "PS13 is formative because classes end on December 7. Order-theory exercises are referenced where useful but remain in the mathematical appendix.",
            ),
            marker(END),
        ]
    )
    return "\n".join(parts)


def replace_or_insert(source: str, block: str) -> str:
    if START in source or END in source:
        if source.count(START) != 1 or source.count(END) != 1:
            raise ValueError("weekly-plan markers are incomplete or duplicated")
        token = source.index(START)
        start = source.rfind("\\begin_layout Chapter*", 0, token)
        heading_end = source.find("\\end_layout", start, token)
        if start < 0 or heading_end < 0:
            raise ValueError("weekly-plan start marker has no chapter heading")
        heading = source[
            start + len("\\begin_layout Chapter*") : heading_end
        ]
        if " ".join(heading.split()) != "Weekly Problem Sets: Fall 2026":
            raise ValueError("weekly-plan start marker has the wrong chapter heading")
        _, end = marker_span(source, END)
        # Migrate files written by the original replacement routine, which
        # stopped at the inner Plain Layout and could leave one or more outer
        # Note/Layout tails behind.
        duplicate_tail = "\n\\end_inset\n\n\n\\end_layout\n"
        while source.startswith(duplicate_tail, end):
            end += len(duplicate_tail)
        left = source[:start].rstrip("\n")
        right = source[end:].lstrip("\n")
        return left + "\n\n" + block.rstrip("\n") + "\n\n" + right

    anchor = (
        "\\begin_layout Standard\n"
        "\\begin_inset ERT\n"
        "status open\n\n"
        "\\begin_layout Plain Layout\n\n"
        "\\backslash\n"
        "appendix"
    )
    if source.count(anchor) != 1:
        raise ValueError("could not find the unique appendix anchor")
    return source.replace(anchor, block + "\n" + anchor, 1)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    rows, reserve = read_plan()
    source = BOOK.read_text(encoding="utf-8")
    from book_edition import load
    revised = replace_or_insert(source, render(rows, reserve, edition=load(source)))
    if args.check:
        if source != revised:
            raise SystemExit("weekly problem-set plan is not synchronized")
        print(f"Weekly plan matches {len(rows)} validated sets")
        return
    BOOK.write_text(revised, encoding="utf-8")
    print(f"Injected {len(rows)} weekly sets into {BOOK}")


if __name__ == "__main__":
    main()
