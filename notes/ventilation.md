# Property Standards ventilation: two letters ahead

Open the [Property Standards By-law CP-24](https://london.ca/by-laws/property-standards-law-cp-24) (office consolidation of June 23, 2026) at s. 4.8.6, "Ventilation – Provided – Maintained". Then open [AMPS By-law A-54](https://london.ca/by-laws/administrative-monetary-penalty-system-amps-law-54), Schedule A-6, items 94 to 103. Every item carries a $400 penalty.

Section 4.8.6 opens with an unlettered sentence requiring natural ventilation in habitable rooms other than living and dining rooms. It then prints paragraphs a) to i). The schedule cites (a) for the opening sentence (item 94), skips (b), and continues:

| AMPS item | Subject of the item | Letter cited | What the by-law prints at that letter | Where the subject is printed |
| --- | --- | --- | --- | --- |
| 95 | free-flow area of openings | (c) | mechanical ventilation | a) |
| 96 | opening in exterior wall or skylight | (d) | washroom natural ventilation | b) |
| 97 | mechanical ventilation | (e) | washroom mechanical alternative | c) |
| 98 | washroom natural ventilation | (f) | attic and roof vents | d) |
| 99 | washroom mechanical alternative | (g) | vent types | e) |
| 100 | attic and roof vents | (h) | crawl space | f) |
| 101 | vent types (roof, eave, gable-end) | (i) | multi-unit service rooms | g) |
| 102 | crawl space or non-habitable basement | (j) | *not printed* | h) |
| 103 | multi-unit laundry, garbage and boiler rooms | (k) | *not printed* | i) |

For every row, the cited letter minus two is the paragraph on the item's subject.

**A second problem inside the by-law.** Paragraph g) reads "the vents required by clause (c) may be roof, eave or gable-end type". Clause (c) is mechanical ventilation of rooms. The vents are required by clause (f). This audit hasn't traced how the cross-reference came about.

[LondonLaw/Ventilation.lean](../LondonLaw/Ventilation.lean) takes the paragraph subjects as typed in from the two texts and checks that items 95 to 101 land on a printed paragraph about another subject, that 102 and 103 cite letters that aren't printed, that subtracting two repairs all nine, and that clause (c) is not the attic clause.
