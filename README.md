# London, Ontario by-law audit

[Findings and source notes](notes/) · [Every penalty citation checked](data/amps-provisions.csv) · [The exceptions](results/amps-exceptions.csv) · [What Lean does and doesn't do](#what-lean-does-and-doesnt-do) · [Reproduce the checks](#reproduce-the-checks) · [Audit it with an AI agent](AUDIT.md) · [Corrections](notes/corrections.md)

London's penalty by-law prices about a thousand by-law offences. In the Sign By-law it charges $185 for an inflatable sign in Old East Village under section 10.4(i), but section 10.4 only runs from a) to e). In the Property Standards By-law it charges $400 for missing attic vents under 4.8.6(h), and paragraph h) is about crawl spaces. It also charges $400 to "Fail to disconnect" a tenant's heat or water, when the rule it cites forbids disconnecting them. Each mismatch can be checked against the City's own pages.

This project checks **every provision cited in Schedules A-2 to A-30** of London's Administrative Monetary Penalty System (AMPS) By-law A-54 against the posted text of the 31 by-laws it covers, and examines a few by-laws clause by clause. The checking is done by a script that reads the City's pages, a checker that compares the citations with the text, and people and AI agents reading the two side by side. Lean 4 re-checks some of the counting, which is less than the name suggests: see [What Lean does and doesn't do](#what-lean-does-and-doesnt-do). The project started as an adaptation of [Lean Montréal Law](https://github.com/hristovassilev/lean-montreal-law) to what London publishes, an index of about 75 consolidated by-laws as web pages.

This is the third release. Three independent audits of the earlier releases, run with the prompt in [AUDIT.md](AUDIT.md), found errors in both directions. [notes/corrections.md](notes/corrections.md) lists what changed.

## What we found

### 1. Twenty-eight penalty citations miss the text they cite

The 1,031 penalty rows in Schedules A-2 to A-30 make **1,050 provision citations**. **1,022** resolve to a printed section and paragraph. **28 do not.** 27 name a section or paragraph that the posted text doesn't print, and 1 names a part that is printed as one unnumbered paragraph. The misses come from six by-laws: Vehicle for Hire (10), Property Standards (9), Sign (6), Business Licensing (1), Pit Bull Dog Licensing (1) and Yard and Lot Maintenance (1).

Of the 1,022 that resolve, 3 cite a section number that is printed twice in the same by-law. The Dog Licensing By-law, for example, has two sections 3.14. And two rows of Schedule A-5 ($300 each) cite no provision at all. [The full list with notes](results/amps-exceptions.csv) · [Method and caveats](notes/penalties.md)

### 2. At least 34 more rows cite the wrong paragraph

A citation can resolve to a real paragraph that is about something else, and a check of numbers alone can't see that. Reading the penalty wording beside the cited text found **34 clear cases** and 4 weaker ones, about 3% of the rows. Not every row was read in full, so treat that as a floor. Some examples:

- **Second-hand goods and salvage yards** (Business Licensing Schedule 18, s. 6.3). Six penalties cite rotated letters. Buying from someone who appears under 18 cites the identity-check paragraph, buying from someone who appears intoxicated cites the under-18 paragraph, and buying without checking identity cites the intoxication paragraph.
- **Kitchens** (Property Standards s. 4.8.9). The penalties for outlets, splash back and appliances cite b) to d), which cover hot and cold water, the sink, and outlets. Those three subjects are printed at d) to f).
- **Dining space** (Property Standards s. 4.8.11). The penalty for "combined dining space" cites d), dining rooms *not* combined with other space. The combined space is c).
- **Fireworks** (A-28 item 4, $500). Discharging on a day that isn't permitted or without a permit cites 18 provisions. Only two of them, 5(1) and 6(2), are about that. The rest include the contents of a permit application, insurance and the Fire Chief's power to issue permits.
- **Stopping in an intersection or on a crosswalk** (Traffic and Parking s. 10(1)(c) and (d)). These cite the parking rules for driveways and fire hydrants. The stopping rules are 9(1)(c) and (d).

All of them, with the paragraph each should cite: [data/amps-wording-review.csv](data/amps-wording-review.csv) · [notes/penalties.md](notes/penalties.md)

### 3. Nine penalty descriptions misstate the rule they cite

Each schedule row has a short form wording, which describes the offence, beside the cited provision. In nine rows the citation is right but the wording says something the rule doesn't.

- **Four reversed duties** (Property Standards, Schedule A-6, $400 each). Item 87 reads "Fail to disconnect service providing light, heat, refrigeration, water or cooking facilities". Section 4.8.3 forbids an owner to disconnect those services to a tenant. Item 88 penalizes failing to provide a toilet in a room for sleeping or food, where s. 4.8.4 forbids one there. Item 104 penalizes failing to "exceed maximum occupancy", where s. 4.8.7 sets a ceiling. Item 40 penalizes failing to store temporary refuse "in unsafe manner", where s. 3.5.6(b) requires that it not risk anyone's health or safety.
- **Four different conditions.** Three Parks penalties (A-17, $100 each) cover an "e-bike under motor power". PR-2 s. 3.1(41) bans motor assisted bicycles and power-assisted bicycles that weigh over 120 kg or assist at 32 km/h or more, not every e-bike using its motor. A Fireworks penalty (A-28 item 5, $500) speaks of supervising a person 18 or over, where s. 5(3) requires an adult to supervise anyone under 18.
- **One wrong measure.** Yard and Lot item 6 ($300) calls the 122 cm barrier around an excavation a depth. Section 3.6 makes it a minimum height.

A penalty notice must state "the contravention wording as listed in the attached Schedules, or other particulars reasonably sufficient to indicate the contravention" (AMPS s. 3.3(e)), so the wording column is what a recipient reads. [notes/penalties.md](notes/penalties.md)

### 4. A Yard and Lot penalty table is one section out of step

[Yard and Lot Maintenance By-law PW-15](https://london.ca/by-laws/yard-lot-maintenance-law-pw-15) prints prohibitions 3.1 to 3.13. Section 3.11 covers obstructing an officer *or attempting to*. [AMPS Schedule A-4](https://london.ca/by-laws/administrative-monetary-penalty-system-amps-law-54) gives "attempt to obstruct" its own item, numbered 3.12, and every later item is one number too high. Item 12 cites the section on work orders, item 13 cites the section on administrative regulations, and item 14 cites a section 3.14 that doesn't exist. With the subjects as typed in from the two texts, a [Lean check](LondonLaw/YardLot.lean) confirms that lowering items 12 to 14 by one makes all fourteen match. How the offset arose isn't established. [Details](notes/yard-lot.md)

### 5. Ventilation penalties run two letters ahead of the by-law

[Property Standards By-law CP-24](https://london.ca/by-laws/property-standards-law-cp-24), s. 4.8.6, prints ventilation paragraphs a) to i). Schedule A-6 cites them as (c) to (k). Seven of the nine land on a printed paragraph about something else. The attic item (h) lands on crawl spaces, and the washroom item (f) lands on attics. The last two cite letters that aren't printed. Within the by-law itself, paragraph g) says the attic vents are "required by clause (c)". Clause (c) is mechanical ventilation of rooms. The attic rule is (f). [Lean check](LondonLaw/Ventilation.lean) · [Details](notes/ventilation.md)

### 6. Old East Village sign penalties continue the Downtown lettering

[Sign By-law S.-5868-183](https://london.ca/by-laws/sign-law-s-5868-183) bans the same five sign types in two areas: Downtown in 10.3 a) to e), and Old East Village in 10.4 a) to e). Schedule A-18 cites 10.3(a) to (e) and then **10.4(f) to (j)**. Subtracting five from each letter gives the printed paragraph for the same sign type. [Lean check](LondonLaw/Signs.lean) · [Details](notes/signs.md)

### 7. The food-truck rules cite a by-law repealed in 2003

Schedule 16 of the [Business Licensing By-law](https://london.ca/by-laws/business-licensing-law-l-131-16), s. 5.1(c), requires refreshment vehicle operators to follow the by-laws on driving, parking and stopping. Its list names "the Public Nuisance By-law PH-8, or any successor by-law". [PH-8 was repealed in 2003](https://london.ca/by-laws/smoke-free-public-places-law-ph-10) by the smoking by-law, PH-10, s. 18, before the Business Licensing By-law was passed in December 2017, and the current consolidation still prints the number. London's [Public Nuisance By-law is PH-18](https://london.ca/by-laws/public-nuisance-law-ph-18), passed in 2012. On the City's page, the words "Public Nuisance By-law PH-8" link to the PH-18 page, so the intent looks clear. AMPS item A-5 #107 attaches a $500 penalty to breaking the schedule's operator requirements. [Lean check](LondonLaw/StaleReferences.lean) · [Details](notes/stale-references.md)

### 8. Pool fences must meet a section of a by-law repealed in 2008

The [Swimming Pool Fence By-law PS-5](https://london.ca/by-laws/swimming-pool-fence-swimming-pool-regulation-law-ps-5), s. 3.11, bans pool fences that don't meet section 2.16 of Fence By-law PS-1. The [Fence By-law PS-6](https://london.ca/by-laws/fence-law-ps-6) repealed PS-1 when it passed on June 9, 2008, and PS-6 has no section 2.16, because its Part 2 runs 2.1 to 2.5. AMPS Schedule A-13 items 26 to 28 attach $350 penalties to s. 3.11. [Lean check](LondonLaw/StaleReferences.lean) · [Details](notes/stale-references.md)

### 9. Property standards officers are appointed to enforce a repealed by-law

The [Property Standards Officer Appointment By-law A.-5895-232](https://london.ca/by-laws/property-standards-officer-appointment-law-5895-232), last amended in January 2016, delegates the power to appoint officers to enforce "the City of London Property Standards By-law CP-16". CP-24 repealed CP-16 on May 25, 2021, s. 9.1. Its transition clauses carry over orders and proceedings, not references in other by-laws. The appointment power also rests on the Building Code Act. This finding doesn't establish that any officer lacks authority. [Details](notes/stale-references.md)

### 10. Smaller housekeeping items

- The [Sound By-law](https://london.ca/by-laws/sound-law-pw-12) cites the Hearings Officer By-law as A.-6653-121 twice and as **A.-6653-21** once, in s. 4.1(9).
- Three by-laws cite three different Fees and Charges By-laws: A-56 (Property Standards), A-59 (Site Alteration) and A-52 (Municipal Accommodation Tax). The [current one](https://london.ca/by-laws/fees-charges-law) is A-62, which A-63 replaces on January 1, 2027. The same page heads the text of A-63 "Fees and Charges By-law A-62 (Jan 1, 2027)", although that text repeals A-62.
- The [Development Charges By-law](https://london.ca/by-laws/development-charges-law-cp-1551-227), Schedule 4, s. 4.7, values land by reference to By-law CP-9, which the Parkland Dedication By-law repealed effective January 1, 2023.
- The [Open Air Burning By-law F-9](https://london.ca/by-laws/open-air-burning-law-f-9), s. 11.2, repeals By-law F-5 and then continues proceedings under By-law F-7 "as if By-law F-7 ... had not been repealed".
- Numbering slips inside by-laws:
  - The [Dog Licensing By-law PH-4](https://london.ca/by-laws/dog-licensing-control-law-ph-4) prints the change-of-ownership rule as both 3.13 and 3.14, then prints a second 3.14 on retrieving a dog from the Poundkeeper.
  - In Property Standards s. 4.8.9, the kitchen sink's two conditions are lettered b) and c), which pushes the next three requirements to d) to f).
  - In s. 4.8.11, the kitchen rule breaks off mid-sentence at the end of e) and continues as f). The bedroom rules that follow then refer to themselves: g) begins "except as provided in clause (g) and (h)", and h) begins "except as provided in clause (h)".
  - Section 4.2.2 introduces a "(g)" at the end of f) and then prints g) again.
  - Business Licensing Schedule 8, s. 6.1(b) refers to a registry "required under subsection 6.1(a)", but 6.1(a) is the criminal record check. Section 6.1(d) refers to the Criminal Record and Judicial Matters Check "required under subsection 6.1(c)", but 6.1(c) is a police record check.
  - The Sign By-law prints 4.3.1 as a), b), c), e) and a second (e), with no d). It prints 4.7.1 twice, word for word. Section 6.6.3 refers to "Table 6.6", and no Table 6.6 is printed.
  - Swimming Pool Fence s. 3.12(b) numbers its conditions (i), (ii) and (ii).
- In the AMPS schedules:
  - A-17 numbers items 13, 81 and 82 twice.
  - A-4 item 12 reads "hinder of obstruct".
  - A-6 item 41 cites "3.5.6 9 (c)".
  - A-6 spells refuse "refuge" in ten rows (items 27, 28, 33 to 37 and 39 to 41) and potable "portable" in two (106 and 133).
  - Idling By-law s. 4.7 makes a person "liable to pay the City an Administrative Monetary Penalty System".

## How to read these findings

Every finding is a mismatch between printed numbers or words. Whether any penalty notice is affected is a legal question that these sources don't settle. No penalty notice, screening decision or hearing outcome was examined.

- AMPS s. 2.1 designates the by-laws listed in Schedule A-1, and s. 3.1 makes a person who contravenes "a provision of a Designated By-law" liable for the scheduled amount. Each schedule's preface says Column 3 lists the provisions "as amended". A wrong Column 3 citation and a wrong Column 2 description are different problems.
- AMPS s. 3.3(e) requires a penalty notice to give the schedule's contravention wording "or other particulars reasonably sufficient to indicate the contravention". It doesn't expressly require the section number.
- AMPS s. 5.12(b)(i) lets a Screening Officer cancel or reduce a penalty for "defective form or substance on the Penalty Notice", in the Screening Officer's sole discretion. On a hearing, s. 6.13(b) gives a Hearing Officer narrower grounds: that the by-law wasn't contravened, or undue financial hardship. Under ss. 5.14 and 6.14, neither officer may consider the validity of a by-law.
- AMPS s. 10.1 applies Part VI of Ontario's Legislation Act, 2006 to the AMPS By-law. Part VI includes the rule that a reference to a replaced provision is read as the replacement. That Part is written for Acts and regulations, and the Act's definition of regulation leaves out municipal by-laws. How far s. 10.1 carries the rule is a legal question.
- Several clauses add "or any successor by-law", and the food-truck clause is an open list.

## What Lean does and doesn't do

Lean is a proof checker. Here it is used for much less than formalizing London's law, and the name of the repository oversells it.

- **The by-laws are stored as data, not meaning.** The Lean files hold section numbers, paragraph letters coded as numbers, by-law numbers as strings, and short labels for what each offence is about. They were generated from the extracted text or typed in by hand. Nothing in Lean represents what a rule requires or forbids.
- **The theorems are checks on that data.** They say that a cited letter isn't in a section's list, that subtracting two makes a run of letters line up, or that a number is on the list of repealed by-laws. For the penalty citations, the Python checker computes the same verdicts. Lean is a second, independent computation, nothing more.
- **Lean found none of the problems.** The missing citations came from comparing the extracted text with the schedules. The wrong paragraphs and the wording errors came from people and AI agents reading both texts. Each finding was then checked against the City's pages.
- **The risk is in the extraction and the hand-typed facts.** The first two releases had checked proofs that 30 citations miss. Two of those came from the extractor dropping list numbers, and Lean couldn't see that, because it checks the extracted data, not the page. The audits that read the pages caught it.

Read this as a reproducible audit of the citations, with Lean as a recheck of the counting. Encoding what the by-laws mean would be a different and much larger project, and it would still rest on someone reading the text correctly.

## What is covered?

| Source | Coverage and result |
| --- | --- |
| [City by-law index](https://london.ca/by-laws), retrieved December 9, 2026 | All **76** pages the index links: its 75 by-law entries, plus the Consolidated Tree Protection By-law listed under the Tree Protection entry. Each has its consolidation date, where the text was found on the page, its length and the SHA-256 of the extracted text. [data/bylaw-index.csv](data/bylaw-index.csv) |
| [AMPS By-law A-54](https://london.ca/by-laws/administrative-monetary-penalty-system-amps-law-54), consolidation of June 23, 2026 | **29** schedules, **31** designated by-laws, **1,031** rows and **1,050** provision citations, checked against **449** cited sections. Lean recomputes every verdict from the extracted data. The 47 rows found wrong by reading are listed with notes. [notes/penalties.md](notes/penalties.md) |
| Repeal clauses in all 76 pages | The extractor lists every page that names a by-law number that another page repeals. All **16** hits are classified by hand. 7 are stale, and 1 is a mislabelled heading. [data/repeal-reference-review.csv](data/repeal-reference-review.csv) |
| [Idling Control By-law PH-15](https://london.ca/by-laws/idling-control-law-ph-15) | The two-minute limit applies on the closed range 5°C to 27°C. Transit vehicles get five minutes, with no limit stated while passengers board or leave, and fifteen at a layover or stopover. [notes/idling.md](notes/idling.md) |

This release doesn't check whether every by-law is in force, every cross-reference inside every by-law, or the Zoning By-law and Official Plans. The posted pages are unofficial consolidations. The City Clerk issues official copies.

## Reproduce the checks

Extraction runs in a browser console, on the same pages a reader sees. The checks run anywhere. To refresh the data, open https://london.ca/by-laws, paste [tools/extract.js](tools/extract.js) into the developer console, and copy the five downloaded files into `data/`. The extractor stops if it meets a provision cell it can't fully read, or if the City's style sheet for numbered lists has changed. Then install the Lean version in [`lean-toolchain`](lean-toolchain) with [elan](https://github.com/leanprover/elan) and run:

```sh
python3 -m unittest discover -s tools -p 'test_*.py'
python3 tools/amps_check.py --check
lake build
```

The Python step regenerates [the Lean data module](LondonLaw/Penalties/Data.lean) and [results](results/) from `data/` and fails if they differ from the committed files. It also fails if the hand-written notes ([exceptions](data/amps-exception-notes.csv), [wording review](data/amps-wording-review.csv), [repeal review](data/repeal-reference-review.csv)) don't match the data exactly. The Lean build recomputes every verdict from the extracted data, and the combined `summary_checked` theorem depends on no axioms. Neither step looks at the City's pages.

**Audit it independently.** [AUDIT.md](AUDIT.md) is a prompt for an AI agent. It has the agent rebuild the checks, verify every headline claim against the City's pages, check the facts encoded in the proofs, and look for anything the audit missed or overstated. It returns a report with a verdict for each claim.

This is an independent research repository, not legal advice or an official consolidation.

[Original code under MIT](LICENSE) · [Sources, credits and reuse](NOTICE.md)
