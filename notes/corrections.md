# Corrections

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
