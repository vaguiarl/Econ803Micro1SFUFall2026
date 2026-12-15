"""Regression checks for the student textbook and the stable handout bank."""
import re
import unittest
from book_edition import load, BANK, MOVED
from inject_problem_sets import parse_problem_bank
from inject_reserve_bank import BOOK
from inject_weekly_problem_plan import read_plan

class BookEditionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.text = BOOK.read_text()
        cls.edition = load(cls.text)
        cls.headings = re.findall(r'^Problem (\S+) \[(\w+)\]\. (.+)$', cls.text, re.M)

    def test_every_heading_in_order(self):
        runs = [(1, 6), (2, 6), (3, 6), (4, 3), (5, 4), (6, 3), (7, 3), (8, 3),
                (9, 9), (10, 8), (11, 20), (13, 3), (14, 3), (15, 6)]
        ids = [f'{ch}.{i}' for ch, count in runs for i in range(1, count + 1)]
        ids += [f'R{i:03d}' for i in range(1, 16)] + [f'A.{i}' for i in range(1,5)]
        self.assertEqual([key for key, _, _ in self.headings], ids)
        self.assertEqual(set(ids), set(self.edition.numbers.values()))
        self.assertNotRegex(self.text, r'\b\d+\.A\d+\b|\?\.')

    def test_titles_survive_the_move(self):
        index = {i: (level, title.rstrip('.')) for i, level, title in self.headings}
        for topic in parse_problem_bank(BANK / 'PROBLEM_BANK.md'):
            for p in topic.problems:
                self.assertEqual(index[self.edition.numbers[p.identifier]],
                                 (p.level, p.title.replace('--', '–').rstrip('.')))
        self.assertEqual([self.edition.numbers[n] for n in MOVED],
                         [f'R{i:03}' for i in range(11, 16)])
        self.assertIn('Problem 11.13 [Core]. Which growers can block?', self.text)
        self.assertNotIn('Question 1 of the Fall 2026 final', self.text)
        self.assertNotIn('Afriat preview', self.text)

    def test_handout_numbers_are_not_reinterpreted_as_decimals(self):
        self.assertEqual(self.edition.prose('Problem 2.5 costs 2.5. See 16.A1(d).'),
                         'Problem 2.2 costs 2.5. See 15.3(d).')
        self.assertEqual(self.edition.ids('1.4, 1.3, 9.A5, 10.A7, 12.R'),
                         '1.3, 1.4, R011, R014, 11.13')
        self.assertIn('problem R012', self.text)
        self.assertIn('15.3(d)', self.text)
        self.assertIn(r'z_t=\rho_z z_{t-1}+\nu_t', self.text)
        self.assertNotIn(r'z_t=\rho_z z_{t-1}+\omega_t', self.text)

    def test_weekly_sets_are_the_same_assignments(self):
        rows, _ = read_plan()
        inverse = {v:k for k,v in self.edition.numbers.items()}
        for label, field in [('Required','required_ids'), ('Extension','extension_ids')]:
            printed = re.findall('^' + label + r' (.+)$', self.text, re.M)
            self.assertEqual(len(printed), len(rows))
            for row, line in zip(rows, printed):
                restored = [] if line == 'None' else [inverse[v] for v in line.split(', ')]
                self.assertEqual(restored, [n.strip() for n in row[field].split(',') if n.strip()])

if __name__ == '__main__':
    unittest.main()
