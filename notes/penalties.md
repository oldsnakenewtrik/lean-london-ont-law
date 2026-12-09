# Checking every AMPS penalty citation

London's [Administrative Monetary Penalty System By-law A-54](https://london.ca/by-laws/administrative-monetary-penalty-system-amps-law-54) lets the City issue penalty notices for designated provisions of other by-laws. The office consolidation used here is dated June 23, 2026 and was read on December 9, 2026. Schedule A-1 lists the 31 designated by-laws. Schedules A-2 to A-30 each give a table with an item number, short form wording, the designated provision and the penalty amount. Schedule A-2 covers three by-laws: Traffic and Parking, Idling Control and Unauthorized Area Parking.

## What was counted

| Observation | Count |
| --- | ---: |
| Schedules read | 29 |
| Penalty rows | 1,031 |
| Rows with an empty provision cell (A-5 items 135 and 136) | 2 |
| Provision citations (a cell citing several provisions, or a range such as 8(a)-(i), counts each) | 1,050 |
| Resolve to a printed section and paragraph | 1,020 |
| of which only after reading X.Y.Z as X.Y(Z) | 15 |
| of which cite a section number printed twice in the same by-law or schedule | 8 |
| Do not resolve | 30 |

The 30 break down as follows. **3** cite a section number that isn't printed (PW-15 3.14, Sign By-law 6.6, Vehicle for Hire Schedule 3 s. 3.2). **24** cite a paragraph letter or number that isn't printed in a printed section. **3** cite text that is printed but not under that number: Vehicle for Hire Part 16 is one unnumbered paragraph, and Streets By-law 2.13 prints its two paragraphs without (1) and (2). The [exception list](../results/amps-exceptions.csv) gives each one, with the labels that are printed.

The 15 normalized citations are in the Vacant Buildings By-law (Schedule A-7 cites 3.1.1(a) where the by-law prints 3.1(1)(a)) and the Property Standards heritage provisions (A-6 cites 2.8.2(a) where the by-law prints 2.8(2)(a)). The meaning is clear, but the numbers differ from the printed ones.

Of the 8 citations to a number printed twice, two are a numbering error in the by-law: PH-4 prints two different sections 3.14 (A-10 items 14 and 15). In the other six, the second copy of the number belongs to standards or lists printed inside the same schedule (Business Licensing Schedules 5, 12, 14 and 16) or to a numbered list earlier in the by-law (PW-15 3.1). The intended section is clear from context.

## Some resolving citations are still wrong

The check asks whether a cited number is printed. It can't tell whether the printed paragraph describes the offence in the short form wording. Reading the wording against the text found **32 clear cases** and 2 weaker ones, listed in [data/amps-wording-review.csv](../data/amps-wording-review.csv). The first release found 9 of them. An independent audit found the other 25 by scoring each penalty wording against its cited paragraph and the neighbouring paragraphs, then reading every flag beside the page text. The 32 clear cases are about 3% of the 1,020 citations that resolve. Not every citation was read in full, so more may exist.

Several of these follow a pattern: a run of consecutive citations is shifted by one or two places, or rotated. That pattern *appears* to come from schedules that weren't updated when a by-law was renumbered, but no amending by-law was consulted, so the history isn't verified.

## How the data was made

1. [tools/extract.js](../tools/extract.js) runs in a browser on london.ca. It reads the by-law index and fetches each by-law page. It takes the visible text of the page's body field, one line per block. When the body field is empty, it reads the rest of the page content instead. That is how the PW-2 page shows its text.
2. It reads each AMPS schedule table, row by row, and splits the "Designated Provision" column into section numbers and paragraph labels. "Schedule 2, 8.2(a)", "Part 3, Section 3.14" and "Part 7, 2(i)" (read as 7.2(i)) are understood. Ranges such as "8 (a)-(i)" are expanded. A prefix "By-law PH-15," in Schedule A-2 sends the citation to the Idling By-law. One cell, A-6 item 41 "3.5.6 9 (c)", is read as 3.5.6(c) by a listed correction. If any cell isn't fully consumed, the run stops.
3. For a citation to the main body of a by-law, it searches only the text before the first schedule heading. For a citation to a schedule, it searches only that schedule. A section starts at a line beginning with its number. A line such as "2(1)" continues section 2. The paragraph labels of a section are those that start a line before the next numbered line. The extractor counts how many sections carry each cited number. When X.Y.Z isn't printed but X.Y is, and X.Y prints the label Z, the citation is read as X.Y(Z) and flagged as normalized.
4. [tools/amps_check.py](../tools/amps_check.py) reads the data, computes the verdicts, and checks that the hand-written notes match: [exceptions](../data/amps-exception-notes.csv) cover exactly the rows that miss, are ambiguous or cite nothing, and the [wording review](../data/amps-wording-review.csv) names only resolving citations. It writes [the Lean data](../LondonLaw/Penalties/Data.lean) and [results](../results/). Rows are keyed by schedule and row number, because Schedule A-17 repeats item numbers 13, 81 and 82.
5. [LondonLaw/Penalties/Basic.lean](../LondonLaw/Penalties/Basic.lean) recomputes every verdict in the kernel. Each by-law is a shard with its own theorem. `summary_checked` totals them and depends on no axioms. Lean also checks that no section appears twice in the inventory and that the printed status agrees with the heading count.

Each of the 30 misses and 8 ambiguous citations was opened on the City's page and read by hand. The notes column records what is printed instead.

## Limits

- The pages are unofficial office consolidations. An official copy may differ.
- Extraction is heuristic. A label printed mid-line or a heading printed inside a table can be missed. Every miss was confirmed by hand. A false "resolves" would not be caught by this check, which is why resolving citations were also read against their wording.
- A letter label and a roman numeral can share a spelling, such as (i). The check treats them as the same label.
- A miss doesn't mean a penalty notice is invalid. See "How to read these findings" in the [README](../README.md).
