"""Number textbook exercises by reading order without changing released handouts.

This view is shared by the book, reserve, weekly plan and instructor guide.
The canonical banks and their original identifiers also feed standalone packets.
"""
from __future__ import annotations

from dataclasses import dataclass, replace
from pathlib import Path
import re

from inject_problem_sets import (
    ChapterPathway, ChapterProblems, Problem, chapter_spans, expected_problem_order,
    parse_book_chapter_groups, parse_chapter_pathways, parse_problem_bank, printed_chapter_groups,
)
from inject_reserve_bank import parse_bank as parse_reserve

BANK = Path(__file__).resolve().parents[1] / "problems"
MOVED = ("9.A5", "10.A5", "10.A6", "10.A7", "10.A8")


@dataclass(frozen=True)
class BookEdition:
    chapters: list[ChapterProblems]
    pathways: dict[str, ChapterPathway]
    numbers: dict[str, str]
    moved: tuple[Problem, ...]

    def ids(self, field: str) -> str:
        """Translate a list of bank IDs once, preserving the assignment order."""
        return ", ".join(self.numbers[x.strip()] for x in field.split(",") if x.strip())

    def prose(self, text: str) -> str:
        # Bare advanced references are unambiguous. A decimal such as 2.5 is not.
        return re.sub(r"(?P<label>\b[Pp]roblem )(?P<id>(?:\d+|A)\.A?\d+)\b|\b(?P<adv>\d+\.A\d+)\b",
                      lambda m: (m["label"] or "") + self.numbers[m["id"] or m["adv"]], text)


def project(source, chapters, pathways, groups) -> BookEdition:
    """Use the physical LyX chapter order, including chapters with no exercises."""
    titles = [title for title, _, _ in chapter_spans(source)]
    prefixes = {title: str(i) for i, title in enumerate(titles, 1)}
    prefixes["Order Theory"] = "A"
    extra, = parse_problem_bank(BANK / "BOOK_REPLICATION.md")
    canonical = {p.identifier: p for ch in chapters for p in ch.problems}
    reserve = parse_reserve()
    numbers = {p.identifier: p.identifier for p in reserve}
    for i, old in enumerate(MOVED, len(reserve) + 1):
        numbers[old] = f"R{i:03d}"
    retained = []
    for title, topics in printed_chapter_groups(chapters, groups):
        index = 0
        for topic in topics:
            problems = tuple(p for p in topic.problems if p.identifier not in MOVED)
            if topic.chapter == extra.chapter:
                problems += extra.problems
            block = replace(topic, problems=problems)
            for old in expected_problem_order(block, pathways[topic.chapter]):
                index += 1
                if old in numbers:
                    raise ValueError(f"duplicate exercise {old}")
                numbers[old] = f"{prefixes[title]}.{index}"
            retained.append(block)
    if (set(numbers) != set(canonical) | {p.identifier for p in extra.problems + tuple(reserve)}
            or len(set(numbers.values())) != len(numbers)):
        raise ValueError("book numbering must account for every problem exactly once")

    # Keep all references in bank units until the full crosswalk is known.
    book = BookEdition([], {}, numbers, ())

    def convert(p):
        paragraphs = [book.prose(x) for x in p.paragraphs]
        if p.identifier == "10.4" and paragraphs[0].startswith("Taylor S. is a stylized superstar"):
            paragraphs[0] = ("Taylor S. sells music and concert tickets to a unit mass of identical fans. "
                             "Both goods are divisible. All figures and contract terms are hypothetical.")
        if p.identifier == "10.A7":
            paragraphs = [x.replace(r"\omega_t", r"\nu_t").replace(
                "(e) New time series extension.", r"(e) Time series extension. Write $\nu_t$ for the innovation in the cost shifter.") for x in paragraphs]
        return replace(p, identifier=numbers[p.identifier], title=p.title.replace("--", "–"),
                       paragraphs=tuple(paragraphs))

    edited = [replace(ch, problems=tuple(convert(p) for p in ch.problems)) for ch in retained]
    def verification(key, path):
        if key == "Order Theory":
            return ("Check the quotient order and the pullback of a linear extension in OrderUtility. "
                    "Then test whether intersecting every extension recovers the preorder and "
                    "derive the finite multiple utility representation.")
        return book.prose(path.verification)

    paths = {key: replace(path, case_id=numbers[path.case_id],
                         seed_ids=tuple(numbers[x] for x in path.seed_ids),
                         verification=verification(key, path))
             for key, path in pathways.items()}
    return BookEdition(edited, paths, numbers, tuple(convert(canonical[key]) for key in MOVED))


def load(source: str) -> BookEdition:
    chapters = parse_problem_bank(BANK / "PROBLEM_BANK.md")
    paths = parse_chapter_pathways(BANK / "CHAPTER_PATHWAYS.tsv", chapters)
    groups = parse_book_chapter_groups(BANK / "BOOK_CHAPTER_GROUPS.tsv", chapters)
    return project(source, chapters, paths, groups)
