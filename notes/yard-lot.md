# Yard and Lot Maintenance: one section out of step

Open the [Yard and Lot Maintenance By-law PW-15](https://london.ca/by-laws/yard-lot-maintenance-law-pw-15) (office consolidation of June 23, 2026; passed March 5, 2024, amended by PW-15-26001 on June 23, 2026) and Part 3 of it. Then open [AMPS By-law A-54](https://london.ca/by-laws/administrative-monetary-penalty-system-amps-law-54), Schedule A-4 (consolidation of June 23, 2026).

| AMPS item | Cites | Short form wording (paraphrased) | What PW-15 prints at that number |
| --- | --- | --- | --- |
| 11 | 3.11 | Hinder or obstruct an officer | 3.11 Obstruction of Officer: obstruct or hinder, **or attempt to** |
| 12 | 3.12 | Attempt to hinder or obstruct an officer | 3.12 Contravention of Order |
| 13 | 3.13 | Contravene a Work Order or Order to Discontinue | 3.13 Failure to comply with Administrative Regulations |
| 14 | 3.14 | Fail to comply with administrative regulations | *(nothing; Part 3 ends at 3.13 and Part 4 begins)* |

Items 1 to 11 cite the section on their subject. From item 12 the schedule is one number ahead. All four items carry the same $300 penalty, so the amounts are unaffected. No penalty notice was examined, so whether any notice carried these numbers isn't known.

How the offset arose isn't established. The first release suggested that an earlier by-law printed "attempt to obstruct" as its own section. The second audit reported an earlier City schedule that already grouped obstruction and attempted obstruction under one section, which cuts against that guess. The suggestion has been withdrawn.

A matching subject isn't matching wording. Item 6 reads "Fail to enclose excavation with temporary barrier (122cm / 48 inches) deep". Section 3.6 requires a temporary barrier "at least 122 centimetres (48 inches) in height". The section is right and the wording gives the measure as the wrong dimension, so a reader could take it for a depth threshold for the excavation.

[LondonLaw/YardLot.lean](../LondonLaw/YardLot.lean) records the offences each printed section creates and the offence each item names, as typed in from the two texts. It checks that items 1 to 11 cite the section on their subject, that 3.14 is not printed, that items 12 and 13 cite sections creating different offences, and that lowering items 12 to 14 by one makes the subjects of all fourteen match. It also records item 6's measure and checks that it names the same 122 cm as a different dimension. It records nothing else about the wording, conditions or exceptions.

Item 12's wording also reads "Attempt to hinder of obstruct officer".
