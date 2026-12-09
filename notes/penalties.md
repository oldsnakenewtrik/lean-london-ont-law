# Checking every AMPS penalty citation

London's [Administrative Monetary Penalty System By-law A-54](https://london.ca/by-laws/administrative-monetary-penalty-system-amps-law-54) lets the City issue penalty notices for designated provisions of other by-laws. The office consolidation used here is dated June 23, 2026 and was read on December 9, 2026. Schedule A-1 lists the 31 designated by-laws. Schedules A-2 to A-30 each give a table with an item number, short form wording, the designated provision and the penalty amount. Schedule A-2 covers three by-laws: Traffic and Parking, Idling Control and Unauthorized Area Parking.

## What was counted

| Observation | Count |
| --- | ---: |
| Schedules read | 29 |
| Penalty rows | 1,031 |
| Rows with an empty provision cell (A-5 items 135 and 136) | 2 |
| Provision citations (a cell citing several provisions, or a range such as 8(a)-(i), counts each) | 1,050 |
| Resolve to a printed section and paragraph | 1,022 |
| of which only after reading X.Y.Z as X.Y(Z) | 15 |
| of which cite a section number printed twice in the same by-law or schedule | 3 |
| Do not resolve | 28 |

The 28 break down as follows. **3** cite a section number that isn't printed (PW-15 3.14, Sign By-law 6.6, Vehicle for Hire Schedule 3 s. 3.2). **24** cite a paragraph letter or number that isn't printed in a printed section. **1** cites text that is printed but not under that number: Vehicle for Hire Part 16 is one unnumbered paragraph. The [exception list](../results/amps-exceptions.csv) gives each one, with the labels that are printed.

The first two releases also counted Streets By-law 2.13(1) and (2) (A-22 items 21 and 22) as misses. The page does number those paragraphs, but with list markup rather than typed text, and the extractor dropped the numbers. It now reads them.

The 15 normalized citations are in the Vacant Buildings By-law (Schedule A-7 cites 3.1.1(a) where the by-law prints 3.1(1)(a)) and the Property Standards heritage provisions (A-6 cites 2.8.2(a) where the by-law prints 2.8(2)(a)). The meaning is clear, but the numbers differ from the printed ones.

Of the 3 citations to a number printed twice, two are a numbering error in the by-law: PH-4 prints two different sections 3.14 (A-10 items 14 and 15). In the third, the second copy of the number belongs to a numbered rule earlier in the by-law (PW-15 3.1). The intended section is clear from context.

The first two releases counted 8. The other five (A-5 items 65, 85, 91, 92 and 107) cite Business Licensing Schedules 5, 12, 14 and 16, where the second copy of the number is in the "Regulations pertaining to Schedule N" printed after the schedule. Those are regulations made by the Licence Manager and numbered from 1 again, not part of the schedule, so the extractor now ends each schedule where they begin.

## Some resolving citations are still wrong

The check asks whether a cited number is printed. It can't tell whether the row is right. Each schedule row has two parts that can be wrong separately: the short form wording (Column 2), which describes the offence, and the designated provision (Column 3), which cites the by-law. Reading the two side by side found 47 rows where one of them is wrong, listed in [data/amps-wording-review.csv](../data/amps-wording-review.csv). Its `kind` column says what is wrong and its `wrong_column` column says which part.

| Kind | Wrong column | Rows |
| --- | --- | ---: |
| `wrong_paragraph`: the citation lands on a printed paragraph about another subject | provision | 34 clear, 4 weaker |
| `reversed_duty`: the wording states the opposite of the rule | wording | 4 |
| `wrong_condition`: the wording states a different condition from the rule | wording | 4 |
| `wrong_measure`: the wording gives the rule's measure as a different dimension | wording | 1 |

A row can hold several citations, and every citation in a reviewed row resolves. One row, A-28 item 4, cites 18 provisions of the Fireworks By-law for discharging on a day that isn't permitted or without a permit. Only 5(1) and 6(2) are rules about that. The other 16 cite the firecracker rule, the contents of a permit application, when a permit must be issued, insurance, indemnity and the Fire Chief's power to issue permits. Misspellings are listed in the README's housekeeping items, not here.

The four reversed duties are all $400 Property Standards penalties in Schedule A-6. Item 87 reads "Fail to disconnect service providing light, heat, refrigeration, water or cooking facilities", but s. 4.8.3 forbids an owner to disconnect those services to a tenant. Item 88 penalizes failing to provide a toilet in a room for sleeping or food, where s. 4.8.4 forbids one there. Item 104 penalizes failing to "exceed maximum occupancy", where s. 4.8.7 sets a ceiling. Item 40 penalizes failing to store temporary refuse "in unsafe manner", where s. 3.5.6(b) requires that it not risk anyone's health or safety. The wrong conditions are three Parks penalties (A-17) for an "e-bike under motor power", where PR-2 s. 3.1(41) bans motor assisted bicycles and heavy or fast power-assisted bicycles, and a Fireworks penalty (A-28 item 5) that speaks of supervising a person 18 or over, where s. 5(3) requires an adult to supervise anyone under 18. The wrong measure is A-4 item 6, which calls the 122 cm excavation barrier a depth when s. 3.6 makes it a minimum height.

The first release found 9 of the wrong paragraphs, the first independent audit 25 more, the second audit the wording errors and the third audit the rest. The 34 clear wrong-paragraph rows are about 3% of the 1,031 rows. Not every row was read in full, so more of each kind may exist.

Several wrong paragraphs follow a pattern: a run of consecutive citations is shifted by one or two places, or rotated. The data shows the offsets. It doesn't show how they arose, and no amending or earlier by-law was checked for that.

## How the data was made

1. [tools/extract.js](../tools/extract.js) runs in a browser on london.ca. It reads the by-law index and fetches each by-law page. It takes the visible text of the page's body field, one line per block. When the body field is empty, it reads the rest of the page content instead. That is how the PW-2 page shows its text. Some pages number paragraphs with list markup, so the number a reader sees isn't in the text. The extractor writes those numbers out as (1), (a) or (i), following the list's type and starting number and the City's style sheet, which shows a list inside a list as a, b, c. It stops if the style sheet has changed.
2. It reads each AMPS schedule table, row by row, and splits the "Designated Provision" column into section numbers and paragraph labels. "Schedule 2, 8.2(a)", "Part 3, Section 3.14" and "Part 7, 2(i)" (read as 7.2(i)) are understood. Ranges such as "8 (a)-(i)" are expanded. A prefix "By-law PH-15," in Schedule A-2 sends the citation to the Idling By-law. One cell, A-6 item 41 "3.5.6 9 (c)", is read as 3.5.6(c) by a listed correction. If any cell isn't fully consumed, the run stops.
3. For a citation to the main body of a by-law, it searches only the text before the first schedule heading. For a citation to a schedule, it searches only that schedule, up to the next schedule heading or a "Regulations pertaining to Schedule" heading. A section starts at a line beginning with its number. A line such as "2(1)" continues section 2. The paragraph labels of a section are those that start a line before the next numbered line. The extractor counts how many sections carry each cited number. When X.Y.Z isn't printed but X.Y is, and X.Y prints the label Z, the citation is read as X.Y(Z) and flagged as normalized.
4. [tools/amps_check.py](../tools/amps_check.py) reads the data, computes the verdicts, and checks that the hand-written notes match: [exceptions](../data/amps-exception-notes.csv) cover exactly the rows that miss, are ambiguous or cite nothing, and the [wording review](../data/amps-wording-review.csv) names only resolving citations. It writes [the Lean data](../LondonLaw/Penalties/Data.lean) and [results](../results/). Rows are keyed by schedule and row number, because Schedule A-17 repeats item numbers 13, 81 and 82.
5. [LondonLaw/Penalties/Basic.lean](../LondonLaw/Penalties/Basic.lean) recomputes every verdict from the same extracted data, as an independent check on step 4. It doesn't look at the City's pages, so it can't catch an extraction error. Each by-law is a shard with its own theorem. `summary_checked` totals them and depends on no axioms. Lean also checks that no section appears twice in the inventory and that the printed status agrees with the heading count.

Each of the 28 misses and 3 ambiguous citations was opened on the City's page and read by hand. The notes column records what is printed instead.

## Limits

- The pages are unofficial office consolidations. An official copy may differ.
- Extraction is heuristic. A label printed mid-line or a heading printed inside a table can be missed. Every miss was confirmed by hand. A false "resolves" would not be caught by this check, which is why resolving citations were also read against their wording.
- A letter label and a roman numeral can share a spelling, such as (i). The check treats them as the same label.
- The labels of a section are pooled. A label printed under a lettered paragraph, such as the (ii) in 3.5.3(c)(ii), counts as printed in 3.5.3, so a citation of 3.5.3(ii) would resolve. The check asks whether each cited label is in the pool, not whether the labels nest in the cited order.
- A list numbered with markup is read as the City's page shows it. Where the City uses list numbers for whole sections, as on the Fees and Charges page, they are read as paragraph labels, not section headings. None of the AMPS citations depends on such a list.
- A miss doesn't mean a penalty notice is invalid. See "How to read these findings" in the [README](../README.md).
