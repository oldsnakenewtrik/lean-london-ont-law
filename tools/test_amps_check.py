import csv
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import amps_check  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]


class LabelCode(unittest.TestCase):
    def test_injective_on_observed_labels(self):
        labels = set()
        with open(ROOT / 'data/amps-sections.csv', newline='') as f:
            for row in csv.DictReader(f):
                labels.update(row['printed_labels'].split())
        with open(ROOT / 'data/amps-provisions.csv', newline='') as f:
            for row in csv.DictReader(f):
                labels.update(x for x in row['paragraphs'].split('.') if x)
        codes = {amps_check.label_code(x) for x in labels}
        self.assertEqual(len(codes), len(labels))

    def test_numerals_and_letters_do_not_collide(self):
        self.assertEqual(amps_check.label_code('1'), 1)
        self.assertEqual(amps_check.label_code('a'), 1001)
        self.assertNotEqual(amps_check.label_code('i'), amps_check.label_code('9'))
        self.assertNotEqual(amps_check.label_code('ii'), amps_check.label_code('b'))

    def test_rejects_unexpected_labels(self):
        for bad in ['A', '1a', '', '(a)', '1000', '01', '007', 'é', '²']:
            with self.assertRaises(ValueError):
                amps_check.label_code(bad)


class Results(unittest.TestCase):
    def setUp(self):
        _, groups, self.provisions, self.blank = amps_check.load()
        self.results = amps_check.evaluate(groups)
        self.verdict = {(r[2]['p']['amps_schedule'], r[2]['p']['row'], r[2]['p']['paragraphs']): r[3]
                        for r in self.results}
        self.verdict_by_row = {}
        for r in self.results:
            k = (r[2]['p']['amps_schedule'], r[2]['p']['row'])
            if self.verdict_by_row.get(k, 'resolves') == 'resolves':
                self.verdict_by_row[k] = r[3]

    def test_counts(self):
        self.assertEqual(len(self.results) + len(self.blank), len(self.provisions))
        verdicts = [r[3] for r in self.results]
        self.assertEqual(len(self.blank), 2)
        self.assertEqual(verdicts.count('no_text'), 0)
        self.assertEqual(verdicts.count('unresolved'), 28)
        self.assertEqual(verdicts.count('ambiguous'), 3)
        self.assertEqual(verdicts.count('resolves'), len(self.results) - 31)

    def test_rows_are_unique_keys(self):
        # Item numbers repeat in Schedule A-17, but rows don't. A row can hold several citations.
        rows = {(p['amps_schedule'], p['row']) for p in self.provisions}
        items = {(p['amps_schedule'], p['item']) for p in self.provisions}
        self.assertEqual(len(rows), 1031)
        self.assertLess(len(items), len(rows))

    def test_known_examples(self):
        v = self.verdict
        self.assertEqual(v[('A-18', '88', 'e')], 'resolves')       # Sign 10.3(e)
        self.assertEqual(v[('A-18', '89', 'f')], 'unresolved')     # Sign 10.4(f)
        self.assertEqual(v[('A-4', '13', '')], 'resolves')         # printed, but the wrong offence
        self.assertEqual(v[('A-4', '14', '')], 'unresolved')       # 3.14 not printed
        self.assertEqual(v[('A-8', '16', 'd')], 'unresolved')      # PH-12 5.2(d)
        self.assertEqual(v[('A-6', '91', 'c')], 'unresolved')      # c) belongs to 4.8.5.1
        self.assertEqual(v[('A-5', '110', 'i')], 'unresolved')     # main-body 7.1 prints (a) to (d)
        self.assertEqual(v[('A-5', '148', 'i')], 'resolves')       # "Part 7, 2(i)" is 7.2(i)
        self.assertEqual(v[('A-20', '1', '')], 'resolves')         # PW-2 text read from the page
        self.assertEqual(v[('A-10', '14', '')], 'ambiguous')       # PH-4 prints 3.14 twice
        self.assertEqual(v[('A-28', '4', 'i')], 'resolves')        # "8 (a)-(i)" expanded
        self.assertEqual(v[('A-22', '21', '1')], 'resolves')       # S-1 2.13(1), numbered by list markup
        self.assertEqual(v[('A-22', '22', '2')], 'resolves')       # S-1 2.13(2)
        self.assertEqual(v[('A-5', '65', '')], 'resolves')         # Schedule 5 s. 3.1; the second 3.1 is in a Regulation
        self.assertEqual(v[('A-5', '107', '')], 'resolves')        # Schedule 16 s. 5.0

    def test_wording_review(self):
        with open(ROOT / 'data/amps-wording-review.csv', newline='') as f:
            rows = {(r['amps_schedule'], r['row']): r for r in csv.DictReader(f)}
        for k, r in rows.items():
            self.assertEqual(self.verdict_by_row[k], 'resolves', k)   # only citations that pass the number check
            self.assertEqual(amps_check.WORDING_KINDS[r['kind']], r['wrong_column'], k)
        self.assertEqual(rows[('A-6', '87')]['kind'], 'reversed_duty')       # "Fail to disconnect service"
        self.assertEqual(rows[('A-4', '6')]['kind'], 'wrong_measure')        # 122 cm height read as depth
        self.assertEqual(rows[('A-5', '116')]['wrong_column'], 'provision')  # rotated letters in Sch. 18 s. 6.3
        self.assertEqual(sum(r['wrong_column'] == 'wording' for r in rows.values()), 9)

    def test_generated_files_match(self):
        outputs = amps_check.generate()
        for name, content in outputs.items():
            self.assertEqual((ROOT / name).read_text(encoding='utf-8'), content, name)


if __name__ == '__main__':
    unittest.main()
