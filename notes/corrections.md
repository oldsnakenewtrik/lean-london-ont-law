# Corrections

## After the third release, December 9, 2026

The README gave Lean more credit than it has earned. An outside critique of recent Lean "formalizations" of law made three points: they store the law as data rather than meaning, their theorems are structural checks, and the problems were found by language models, not by Lean. The first two are accurate for this project, and so is the core of the third: Lean found nothing. The missing citations came from the extraction script and the checker, and the wrong paragraphs and wording errors came from reading by people and AI agents. The README now says so in a section called "What Lean does and doesn't do", its title no longer says "in Lean 4", and the findings link to "Lean checks" rather than "Lean proofs". The notes describe each Lean file as checking facts typed in from the texts. No finding or count changed.

## Third release, December 9, 2026

Two more AI agents audited the earlier releases with the prompt in [AUDIT.md](../AUDIT.md). The second audit, dated December 8, read the first release. The third, dated December 9, read the second release and reproduced its data byte for byte. Both confirmed the main findings. Each new claim below was checked against the City's pages before it was accepted. One claim didn't hold up: the second audit said Part 2 of the Fence By-law PS-6 runs 2.1 to 2.4, but the page prints a 2.5, "Hinder or Obstruct".

**Numbers that changed**

| | Second release | This release | Why |
| --- | ---: | ---: | --- |
| Citations that miss | 30 | 28 | Streets By-law 2.13 numbers its paragraphs (1) and (2) with list markup. The extractor dropped list numbers and now writes them out. A-22 items 21 and 22 resolve. |
| Citations to a number printed twice | 8 | 3 | In Business Licensing Schedules 5, 12, 14 and 16, the second copy is in the "Regulations pertaining to Schedule N" that follow the schedule. Those are Licence Manager regulations, numbered from 1 again. Schedules now end where they begin. |
| Citations that resolve | 1,020 | 1,022 | The two Streets citations. The prose and the results file now give the same split: 1,019 to a number printed once, 3 to a number printed twice. |
| Rows that cite the wrong paragraph | 32 clear, 2 weaker | 34 clear, 4 weaker | A-6 item 114 cites the dining room rule for combined dining space, and A-28 item 4 cites 16 provisions that aren't about its offence. A-6 item 113 and A-28 item 1 are weaker cases. |
| Rows whose wording misstates the rule | not counted | 9 | Four reversed duties in A-6, four different conditions in A-17 and A-28, and the depth-for-height measure in A-4 item 6. |

**New findings:** the nine wording errors above, now a finding of their own. Housekeeping items in Property Standards ss. 4.2.2 and 4.8.11, the Sign By-law ss. 4.3.1, 4.7.1 and 6.6.3, Swimming Pool Fence s. 3.12(b), Business Licensing Schedule 8 s. 6.1(d), Open Air Burning s. 11.2, the mislabelled heading on the Fees and Charges page, and the "refuge" and "portable" misspellings in Schedule A-6.

**Repository fixes:**

- The extractor writes out list numbers as (1), (a) or (i), following each list's type, start and nesting and the City's style sheet. It checks the style sheet first and stops if it has changed.
- The repeal search also reads "shall be repealed". That adds PS-113 and A.-7753-259 to the repealed numbers. No other page names them.
- `label_code` rejects a numeral with a leading zero, so "01" and "1" can't share a code.
- The wording review has two new columns: `kind`, saying what is wrong, and `wrong_column`, saying whether the citation or the wording is wrong. A reviewed row must have every one of its citations resolve.
- The repeal review gives the Fees and Charges heading its own class, `label_error`, instead of calling it a title.
- `Idling.lean` models the exception for passengers boarding or leaving a transit vehicle, which has no time limit. The note gives the full definition of transit vehicle.
- `StaleReferences.lean` records each citation with the citing by-law and clause, and proves its facts about that record. It says which current numbers it knows, and that the PH-8 wording's first appearance isn't dated.
- `YardLot.lean` says that its matches are matches of subject, and proves that item 6 names the right measure as the wrong dimension. `Signs.lean` lists the exceptions it leaves out.
- The yard-and-lot note no longer guesses how the offset arose, and the README says the PH-8 repeal predates the Business Licensing By-law instead of saying when the clause was written.
- The README and notes describe the index as 75 entries plus one consolidated page, add AMPS ss. 3.3(e), 5.12, 6.13, 5.14 and 6.14 to "How to read these findings", and note that a section's labels are pooled without checking how they nest.

## Second release, December 9, 2026

An independent AI agent audited the first release with the prompt in [AUDIT.md](../AUDIT.md) on December 8, 2026. It confirmed findings 2 to 6 of that release and that the data reproduced from london.ca. It also found errors and gaps. Each one below was checked against the City's pages before it was accepted.

**Numbers that changed**

| | First release | This release | Why |
| --- | ---: | ---: | --- |
| Citations whose by-law text can't be checked | 8 | 0 | The PW-2 page does show its text, in a different page field. The extractor now reads it. |
| Provision citations | 1,040 | 1,050 | Ranges such as "8 (a)-(i)" are now expanded, adding 10. |
| Citations that miss | 28 | 30 | A-6 item 91 and A-5 item 110 were counted as resolving. A section was taking paragraph labels from its subsections, and main-body sections were searched across the schedules too. |
| Resolving citations that land on the wrong paragraph | 9 | 32 clear, 2 weaker | The audit read the wording of every flagged citation beside its paragraph. |

**New findings:** the Swimming Pool Fence By-law cites a section of a fence by-law repealed in 2008, and that citation carries a $350 penalty. Two penalty rows cite no provision. PH-4 prints two sections 3.14. There are lettering slips in Property Standards s. 4.8.9 and Business Licensing Schedule 8.

**Repository fixes:**

- The extractor searches main-body sections only before the first schedule heading. It stops collecting a section's labels at the next numbered line, and treats "2(1)" as part of section 2.
- The extractor stops on any provision cell it can't fully read. It understands "Part 7, 2(i)" and ranges, and reads one typing slip through a listed correction.
- Rows are keyed by schedule and row, not item number. Empty provision cells and numbers printed twice are reported separately.
- The repeal-reference search is now part of the extractor, with its output and a reviewed classification committed.
- `Ventilation.lean` now proves that paragraph g) cites a clause that isn't the attic clause, not just what the two clauses say. Two inaccurate Lean comments were fixed.
- Retrieval and consolidation dates in the results come from the data, not from the code.
- A sentence that stated a guess about the history of the schedules as fact now says it is unverified.
