#!/usr/bin/env python3
"""Check every provision designated in London's AMPS By-law A-54 against the
section inventory extracted from the posted by-laws, check the repeal-reference
review, then generate the Lean data module and the result files.
Standard library only.

Inputs (all in data/):
  extraction.json               when and where tools/extract.js read the pages
  bylaw-index.csv               every by-law on the City's index, with a digest of its text
  amps-targets.csv              the 31 designated by-laws and their AMPS schedules
  amps-sections.csv             each cited section: how many headings print its number,
                                and the paragraph labels printed under it
  amps-provisions.csv           every provision cited in Schedules A-2 to A-30, keyed by
                                schedule and row (item numbers repeat in Schedule A-17)
  amps-exception-notes.csv      a human note for every row that doesn't resolve
  amps-wording-review.csv       rows whose citations all resolve, read by hand and found
                                wrong: the provision (Column 3) lands on a paragraph about
                                something else, or the short form wording (Column 2)
                                misstates the rule
  repeal-references.csv         pages that name a by-law number another page repeals
  repeal-reference-review.csv   a human classification of each of those references

Run with --check to fail if any generated file differs from the committed one.
"""
import argparse
import csv
import io
import json
import re
from collections import Counter, OrderedDict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / 'data'
STATUS = {'absent': 0, 'printed': 1, 'no_text': 2}
FINDINGS = {'section_absent', 'paragraph_absent', 'section_unheaded', 'section_unnumbered',
            'paragraph_unnumbered', 'number_printed_twice', 'no_provision'}
# What a hand reading found wrong with a resolving citation, and which schedule column is wrong.
WORDING_KINDS = {
    'wrong_paragraph': 'provision',  # Column 3 cites a printed paragraph about another subject
    'reversed_duty': 'wording',      # Column 2 states the opposite of the rule
    'wrong_condition': 'wording',    # Column 2 states a different condition from the rule
    'wrong_measure': 'wording',      # Column 2 gives the rule's measure as a different dimension
}
REPEAL_CLASSES = {'repeal_clause', 'transition', 'history', 'stale_with_successor_clause', 'stale', 'label_error'}


def read_csv(name):
    with open(DATA / name, newline='', encoding='utf-8') as f:
        return list(csv.DictReader(f))


def label_code(s):
    """Injective code for a paragraph label: numerals keep their value (< 1000),
    letter labels become 1000 + their bijective base-27 value.
    Numerals with a leading zero ("01") are rejected, so two different
    printed labels can never share a code."""
    if re.fullmatch(r'[0-9]+', s):
        if s != str(int(s)):
            raise ValueError(f'numeric label with a leading zero: {s!r}')
        n = int(s)
        if n >= 1000:
            raise ValueError(f'numeric label too large: {s}')
        return n
    if not re.fullmatch(r'[a-z]+', s):
        raise ValueError(f'unexpected label: {s!r}')
    v = 0
    for ch in s:
        v = v * 27 + (ord(ch) - 96)
    return 1000 + v


def section_key(s):
    parts = s.split('.')
    if not all(p.isdigit() for p in parts):
        raise ValueError(f'bad section number: {s!r}')
    return [int(p) for p in parts]


def amps_no(s):
    if not s.startswith('A-'):
        raise ValueError(s)
    return int(s[2:])


def load():
    targets = read_csv('amps-targets.csv')
    tindex = {t['target']: i for i, t in enumerate(targets)}
    groups = OrderedDict()
    for row in read_csv('amps-sections.csv'):
        key = (tindex[row['target']], int(row['target_schedule'] or 0), tuple(section_key(row['section'])))
        if key in groups:
            raise ValueError(f'duplicate section {row}')
        groups[key] = {'row': row, 'status': STATUS[row['status']], 'headings': int(row['headings']),
                       'labels': row['printed_labels'].split(), 'refs': []}
    provisions = read_csv('amps-provisions.csv')
    blank = []
    for p in provisions:
        if p['section'] == '':
            blank.append(p)
            continue
        key = (tindex[p['target']], int(p['target_schedule'] or 0), tuple(section_key(p['section'])))
        if key not in groups:
            raise ValueError(f'provision cites a section missing from the inventory: {p}')
        paras = [x for x in p['paragraphs'].split('.') if x]
        groups[key]['refs'].append({'p': p, 'paras': paras, 'normalized': p['notation_normalized'] == '1'})
    unused = [k for k, g in groups.items() if not g['refs']]
    if unused:
        raise ValueError(f'sections with no citing provision: {unused}')
    return targets, groups, provisions, blank


def verdict(g, paras):
    """resolves: the number is printed once and every cited label is printed under it.
    ambiguous: the same, but the number is printed as more than one section.
    unresolved: the number isn't printed, or a cited label isn't printed under it."""
    if g['status'] == 2:
        return 'no_text'
    if g['status'] == 1 and g['headings'] >= 1 and all(x in g['labels'] for x in paras):
        return 'resolves' if g['headings'] == 1 else 'ambiguous'
    return 'unresolved'


def evaluate(groups):
    return [(key, groups[key], r, verdict(groups[key], r['paras'])) for key in sorted(groups) for r in groups[key]['refs']]


def lean_list(xs):
    return '[' + ', '.join(xs) + ']'


def lean_files(targets, groups, results):
    out = ['-- Generated by tools/amps_check.py from data/amps-*.csv. See notes/penalties.md.\n',
           'import LondonLaw.Penalties.Basic\n',
           'set_option maxRecDepth 16384\nset_option maxHeartbeats 0\n',
           'namespace LondonLaw.Penalties.Data\n',
           'open LondonLaw.Penalties\n']
    shards = []
    for ti, t in enumerate(targets):
        keys = sorted(k for k in groups if k[0] == ti)
        if not keys:
            continue
        name = t['target']
        items = []
        for k in keys:
            g = groups[k]
            refs = [f"({amps_no(r['p']['amps_schedule'])}, {int(r['p']['row'])}, "
                    f"{lean_list(str(label_code(x)) for x in r['paras'])}, {'true' if r['normalized'] else 'false'})"
                    for r in g['refs']]
            items.append('  ⟨' + ', '.join([str(k[0]), str(k[1]), lean_list(map(str, k[2])), str(g['status']),
                                           str(g['headings']), lean_list(str(label_code(x)) for x in g['labels']),
                                           lean_list(refs)]) + '⟩')
        out.append(f"/-- {t['bylaw_number']} {t['title']}, cited in AMPS Schedule {t['amps_schedule']}. -/")
        out.append(f'def {name} : List Group := [\n' + ',\n'.join(items) + '\n]\n')
        mine = [x for x in results if x[0][0] == ti]
        notext = sum(1 for x in mine if x[3] == 'no_text')
        norm = sum(1 for x in mine if x[2]['normalized'])
        pair = lambda x: f"({amps_no(x[2]['p']['amps_schedule'])}, {int(x[2]['p']['row'])})"
        unres = [pair(x) for x in mine if x[3] == 'unresolved']
        amb = [pair(x) for x in mine if x[3] == 'ambiguous']
        shards.append((ti, name, len(mine), notext, norm, unres, amb))
        out.append(f'theorem {name}_checked : shard {ti} {name} = '
                   f'⟨true, {len(mine)}, {notext}, {norm}, {lean_list(unres)}, {lean_list(amb)}⟩ := by decide\n')
    total = sum(s[2] for s in shards)
    notext = sum(s[3] for s in shards)
    norm = sum(s[4] for s in shards)
    unres = [u for s in shards for u in s[5]]
    amb = [u for s in shards for u in s[6]]
    out.append('/-- Every designated provision in Schedules A-2 to A-30, by target by-law. -/')
    out.append('def summary : Audit := aggregate ' + lean_list(f'shard {ti} {n}' for ti, n, *_ in shards) + '\n')
    out.append('/-- Kernel-checked totals: provisions cited, provisions whose target text is not posted,\n'
               'provisions read after normalizing X.Y.Z to X.Y(Z), the (schedule, row) pairs that don\'t\n'
               'resolve to a printed section with the cited paragraphs, and those whose section number\n'
               'is printed more than once. -/')
    out.append(f'theorem summary_checked : summary = ⟨true, {total}, {notext}, {norm}, {lean_list(unres)}, {lean_list(amb)}⟩ := by\n'
               '  unfold summary\n  rw [' + ', '.join(f'{n}_checked' for _, n, *_ in shards) + ']\n  decide\n')
    out.append(f'theorem unresolved_count : summary.unresolved.length = {len(unres)} := by\n'
               '  rw [summary_checked]; rfl\n')
    out.append(f'theorem ambiguous_count : summary.ambiguous.length = {len(amb)} := by\n'
               '  rw [summary_checked]; rfl\n')
    out.append('end LondonLaw.Penalties.Data\n')
    return {'LondonLaw/Penalties/Data.lean': '\n'.join(out)}


def to_csv(rows):
    f = io.StringIO(newline='')
    csv.writer(f, lineterminator='\n').writerows(rows)
    return f.getvalue()


def check_repeals():
    refs = read_csv('repeal-references.csv')
    review = read_csv('repeal-reference-review.csv')
    key = lambda r: (r['citing_slug'], r['line'], r['cited_number'])
    got, noted = Counter(map(key, refs)), Counter(map(key, review))
    if got != noted:
        raise ValueError('repeal-reference review is out of sync: '
                         f'missing {sorted(got - noted)}, extra {sorted(noted - got)}')
    bad = [r for r in review if r['classification'] not in REPEAL_CLASSES]
    if bad:
        raise ValueError(f'unknown classification: {bad[0]}')
    return refs, review


def generate():
    targets, groups, provisions, blank = load()
    results = evaluate(groups)
    tname = {i: t for i, t in enumerate(targets)}
    by_row = {(r[2]['p']['amps_schedule'], r[2]['p']['row']): r for r in results}

    notes = {(r['amps_schedule'], r['row']): r for r in read_csv('amps-exception-notes.csv')}
    flagged = {(x[2]['p']['amps_schedule'], x[2]['p']['row']) for x in results if x[3] in ('unresolved', 'ambiguous')}
    flagged |= {(p['amps_schedule'], p['row']) for p in blank}
    if flagged != set(notes):
        raise ValueError('exception notes are out of sync: '
                         f'missing {sorted(flagged - set(notes))}, extra {sorted(set(notes) - flagged)}')
    for n in notes.values():
        if n['finding'] not in FINDINGS:
            raise ValueError(f"unknown finding {n['finding']!r}")

    wording = read_csv('amps-wording-review.csv')
    for w in wording:
        # A row can hold several citations (A-28 item 4 holds 18). Every one must resolve.
        cells = [x for x in results if (x[2]['p']['amps_schedule'], x[2]['p']['row']) == (w['amps_schedule'], w['row'])]
        if not cells or any(x[3] != 'resolves' for x in cells) or cells[0][2]['p']['item'] != w['item']:
            raise ValueError(f'wording review row does not name a row whose citations all resolve: {w}')
        if w['kind'] not in WORDING_KINDS or w['wrong_column'] != WORDING_KINDS[w['kind']]:
            raise ValueError(f'wording review row has an unknown kind or column: {w}')
        if w['strength'] not in ('clear', 'weak'):
            raise ValueError(f'wording review row has an unknown strength: {w}')
    if len({(w['amps_schedule'], w['row']) for w in wording}) != len(wording):
        raise ValueError('duplicate wording review row')

    refs, review = check_repeals()
    extraction = json.loads((DATA / 'extraction.json').read_text(encoding='utf-8'))
    index = {r['slug']: r for r in read_csv('bylaw-index.csv')}
    amps_page = index['administrative-monetary-penalty-system-amps-law-54']

    verdicts = Counter(x[3] for x in results)
    unresolved_rows = sorted({(x[2]['p']['amps_schedule'], x[2]['p']['row']) for x in results if x[3] == 'unresolved'},
                             key=lambda k: (amps_no(k[0]), int(k[1])))
    stats = OrderedDict([
        ('source', extraction['source']),
        ('retrieved', extraction['retrieved']),
        ('amps_consolidation', amps_page['consolidation']),
        ('designated_bylaws', len(targets)),
        ('schedules', len({p['amps_schedule'] for p in provisions})),
        ('penalty_rows', len({(p['amps_schedule'], p['row']) for p in provisions})),
        ('rows_with_no_provision', len(blank)),
        ('provision_citations', len(results)),
        ('target_text_not_posted', verdicts['no_text']),
        ('checked', len(results) - verdicts['no_text']),
        ('resolve', verdicts['resolves']),
        ('resolve_after_notation_normalization',
         sum(1 for x in results if x[2]['normalized'] and x[3] == 'resolves')),
        ('cells_read_with_a_correction', len({(p['amps_schedule'], p['row']) for p in provisions
                                              if p['cell_corrected'] == '1'})),
        ('unresolved', verdicts['unresolved']),
        ('section_number_printed_more_than_once', verdicts['ambiguous']),
        ('unresolved_rows', len(unresolved_rows)),
        ('unresolved_by_finding', dict(sorted(Counter(notes[k]['finding'] for k in unresolved_rows).items()))),
        ('unresolved_by_bylaw', dict(sorted(Counter(tname[x[0][0]]['bylaw_number'] for x in results
                                                    if x[3] == 'unresolved').items()))),
        ('resolving_but_found_wrong_by_reading', OrderedDict([
            ('rows', len(wording)),
            ('clear', sum(1 for w in wording if w['strength'] == 'clear')),
            ('weak', sum(1 for w in wording if w['strength'] == 'weak')),
            ('wrong_provision_column', sum(1 for w in wording if w['wrong_column'] == 'provision')),
            ('wrong_wording_column', sum(1 for w in wording if w['wrong_column'] == 'wording')),
            ('by_kind', dict(sorted(Counter(w['kind'] for w in wording).items()))),
        ])),
        ('sections_in_inventory', len(groups)),
        ('repeal_references', len(refs)),
        ('repeal_references_by_classification', dict(sorted(Counter(r['classification'] for r in review).items()))),
    ])
    files = lean_files(targets, groups, results)
    files['results/amps-check.json'] = json.dumps(stats, indent=2, ensure_ascii=False) + '\n'

    lines = [['amps_schedule', 'row', 'item', 'bylaw', 'cited', 'finding', 'printed_labels_in_section', 'note']]
    for k in sorted(flagged, key=lambda k: (amps_no(k[0]), int(k[1]))):
        n = notes[k]
        if k in by_row:
            key, g, r, _ = by_row[k]
            cells = [x for x in results if (x[2]['p']['amps_schedule'], x[2]['p']['row']) == k
                     and x[3] in ('unresolved', 'ambiguous')]
            p = cells[0][2]['p']
            cited = '; '.join((f"Schedule {c[2]['p']['target_schedule']}, " if c[2]['p']['target_schedule'] else '') +
                              c[2]['p']['section'] + ''.join(f'({x})' for x in c[2]['paras']) for c in cells)
            g = cells[0][1]
            labels = ((' '.join(g['labels']) if g['status'] == 1 and g['headings'] else '(section not printed)') +
                      (f" [number printed {g['headings']} times]" if g['headings'] > 1 else '')).strip()
            bylaw = tname[cells[0][0][0]]['bylaw_number']
        else:
            p = next(b for b in blank if (b['amps_schedule'], b['row']) == k)
            cited, labels = '(empty cell)', ''
            bylaw = next(t['bylaw_number'] for t in targets if t['target'] == p['target'])
        lines.append([k[0], k[1], p['item'], bylaw, cited, n['finding'], labels, n['note']])
    files['results/amps-exceptions.csv'] = to_csv(lines)
    return files


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--check', action='store_true', help='fail if a generated file differs from the tracked one')
    args = ap.parse_args()
    outputs = generate()
    for name, content in outputs.items():
        target = ROOT / name
        raw = content.encode('utf-8')
        if args.check:
            if not target.exists() or target.read_bytes() != raw:
                raise SystemExit(f'generated file differs: {name}')
        else:
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(raw)
    print(f"{len(outputs)} generated files {'match the data' if args.check else 'written'}.")


if __name__ == '__main__':
    main()
