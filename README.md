# London, Ontario law in Lean 4

[Findings and source notes](notes/) · [Every penalty citation checked](data/amps-provisions.csv) · [The exceptions](results/amps-exceptions.csv) · [Reproduce the checks](#reproduce-the-checks) · [Audit it with an AI agent](AUDIT.md) · [Corrections](notes/corrections.md)

London's penalty by-law prices about a thousand by-law offences. In the Sign By-law it charges $185 for an inflatable sign in Old East Village under section 10.4(i), but section 10.4 only runs from a) to e). In the Property Standards By-law it charges $400 for missing attic vents under 4.8.6(h), and paragraph h) is about crawl spaces. For a second-hand dealer who buys from someone who looks under 18, it cites the paragraph on identity checks. Each mismatch can be traced from the posted texts, and the first two are backed by checked Lean proofs.

This project checks **every provision cited in Schedules A-2 to A-30** of London's Administrative Monetary Penalty System (AMPS) By-law A-54 against the posted text of the 31 by-laws it covers, and examines a few by-laws clause by clause. It adapts [Lean Montréal Law](https://github.com/hristovassilev/lean-montreal-law) to what London publishes. Montréal publishes a bulk catalogue of 30,000 instruments. London publishes an index of about 70 consolidated by-laws as web pages, so this audit starts from the texts.

This is the second release. An [independent audit](AUDIT.md) of the first found that it undercounted the problems. [notes/corrections.md](notes/corrections.md) lists what changed.

## What we found

### 1. Thirty penalty citations miss the text they cite

The 1,031 penalty rows in Schedules A-2 to A-30 make **1,050 provision citations**. **1,020** resolve to a printed section and paragraph. **30 do not.** 27 name a section or paragraph that the posted text doesn't print, and 3 name text that is printed without that number. The misses come from seven by-laws: Vehicle for Hire (10), Property Standards (9), Sign (6), Streets (2), Business Licensing (1), Pit Bull Dog Licensing (1) and Yard and Lot Maintenance (1).

Of the 1,020 that resolve, 8 cite a section number that is printed twice in the same by-law or schedule. The Dog Licensing By-law, for example, has two sections 3.14. And two rows of Schedule A-5 ($300 each) cite no provision at all. [The full list with notes](results/amps-exceptions.csv) · [Method and caveats](notes/penalties.md)

### 2. At least 32 more land on the wrong paragraph

A citation can resolve to a real paragraph that is about something else, and a check of numbers alone can't see that. Reading the penalty wording beside the cited text found **32 clear cases**, about 3% of the citations that resolve. Not every citation was read in full, so treat that as a floor. Some examples:

- **Second-hand goods and salvage yards** (Business Licensing Schedule 18, s. 6.3). Six penalties cite rotated letters. Buying from someone who appears under 18 cites the identity-check paragraph, buying from someone who appears intoxicated cites the under-18 paragraph, and buying without checking identity cites the intoxication paragraph.
- **Kitchens** (Property Standards s. 4.8.9). The penalties for outlets, splash back and appliances cite b) to d), which cover hot and cold water, the sink, and outlets. Those three subjects are printed at d) to f).
- **Stopping in an intersection or on a crosswalk** (Traffic and Parking s. 10(1)(c) and (d)). These cite the parking rules for driveways and fire hydrants. The stopping rules are 9(1)(c) and (d).
- **Parks at night** (PR-2 s. 3.1). Driving in a park between 10 pm and 6 am cites (6), driving off the roadway. Item 25 repeats the same wording and cites the right paragraph, (8).

All 32, with the paragraph each should cite: [data/amps-wording-review.csv](data/amps-wording-review.csv) · [notes/penalties.md](notes/penalties.md)

### 3. A Yard and Lot penalty table is one section out of step

[Yard and Lot Maintenance By-law PW-15](https://london.ca/by-laws/yard-lot-maintenance-law-pw-15) prints prohibitions 3.1 to 3.13. Section 3.11 covers obstructing an officer *or attempting to*. [AMPS Schedule A-4](https://london.ca/by-laws/administrative-monetary-penalty-system-amps-law-54) gives "attempt to obstruct" its own item, numbered 3.12, and every later item is then one number too high. Item 12 cites the section on work orders, item 13 cites the section on administrative regulations, and item 14 cites a section 3.14 that doesn't exist. A [Lean proof](LondonLaw/YardLot.lean) shows that lowering items 12 to 14 by one makes all fourteen match. [Details](notes/yard-lot.md)

### 4. Ventilation penalties run two letters ahead of the by-law

[Property Standards By-law CP-24](https://london.ca/by-laws/property-standards-law-cp-24), s. 4.8.6, prints ventilation paragraphs a) to i). Schedule A-6 cites them as (c) to (k). Seven of the nine land on a printed paragraph about something else. The attic item (h) lands on crawl spaces, and the washroom item (f) lands on attics. The last two cite letters that aren't printed. Within the by-law itself, paragraph g) says the attic vents are "required by clause (c)". Clause (c) is mechanical ventilation of rooms. The attic rule is (f). [Lean proof](LondonLaw/Ventilation.lean) · [Details](notes/ventilation.md)

### 5. Old East Village sign penalties continue the Downtown lettering

[Sign By-law S.-5868-183](https://london.ca/by-laws/sign-law-s-5868-183) bans the same five sign types in two areas: Downtown in 10.3 a) to e), and Old East Village in 10.4 a) to e). Schedule A-18 cites 10.3(a) to (e) and then **10.4(f) to (j)**. Subtracting five from each letter gives the printed paragraph for the same sign type. [Lean proof](LondonLaw/Signs.lean) · [Details](notes/signs.md)

### 6. The food-truck rules cite a by-law repealed in 2003

Schedule 16 of the [Business Licensing By-law](https://london.ca/by-laws/business-licensing-law-l-131-16), s. 5.1(c), requires refreshment vehicle operators to follow the by-laws on driving, parking and stopping. Its list names "the Public Nuisance By-law PH-8, or any successor by-law". The by-law was passed on December 12, 2017. [PH-8 was repealed in 2003](https://london.ca/by-laws/smoke-free-public-places-law-ph-10) by the smoking by-law, PH-10, s. 18. London's [Public Nuisance By-law is PH-18](https://london.ca/by-laws/public-nuisance-law-ph-18), passed in 2012. On the City's page, the words "Public Nuisance By-law PH-8" link to the PH-18 page, so the intent looks clear. The printed number is still wrong. AMPS item A-5 #107 attaches a $500 penalty to breaking the schedule's operator requirements. [Lean proof](LondonLaw/StaleReferences.lean) · [Details](notes/stale-references.md)

### 7. Pool fences must meet a section of a by-law repealed in 2008

The [Swimming Pool Fence By-law PS-5](https://london.ca/by-laws/swimming-pool-fence-swimming-pool-regulation-law-ps-5), s. 3.11, bans pool fences that don't meet section 2.16 of Fence By-law PS-1. The [Fence By-law PS-6](https://london.ca/by-laws/fence-law-ps-6) repealed PS-1 when it passed on June 9, 2008, and PS-6 has no section 2.16, because its Part 2 runs 2.1 to 2.5. AMPS Schedule A-13 items 26 to 28 attach $350 penalties to s. 3.11. [Lean proof](LondonLaw/StaleReferences.lean) · [Details](notes/stale-references.md)

### 8. Property standards officers are appointed to enforce a repealed by-law

The [Property Standards Officer Appointment By-law A.-5895-232](https://london.ca/by-laws/property-standards-officer-appointment-law-5895-232), last amended in January 2016, delegates the power to appoint officers to enforce "the City of London Property Standards By-law CP-16". CP-24 repealed CP-16 on May 25, 2021, s. 9.1. Its transition clauses carry over orders and proceedings, not references in other by-laws. The appointment power also rests on the Building Code Act. This finding doesn't establish that any officer lacks authority. [Details](notes/stale-references.md)

### 9. Smaller housekeeping items

- The [Sound By-law](https://london.ca/by-laws/sound-law-pw-12) cites the Hearings Officer By-law as A.-6653-121 twice and as **A.-6653-21** once, in s. 4.1(9).
- Three by-laws cite three different Fees and Charges By-laws: A-56 (Property Standards), A-59 (Site Alteration) and A-52 (Municipal Accommodation Tax). The [current one](https://london.ca/by-laws/fees-charges-law) is A-62, which A-63 replaces on January 1, 2027.
- The [Development Charges By-law](https://london.ca/by-laws/development-charges-law-cp-1551-227) values land by reference to By-law CP-9, which the Parkland Dedication By-law repealed effective January 1, 2023.
- The [Dog Licensing By-law PH-4](https://london.ca/by-laws/dog-licensing-control-law-ph-4) prints the change-of-ownership rule as both 3.13 and 3.14, then prints a second 3.14 on retrieving a dog from the Poundkeeper.
- In Property Standards s. 4.8.9, the kitchen sink's two conditions are lettered b) and c), which pushes the next three requirements to d) to f). In Business Licensing Schedule 8, s. 6.1(b) refers to a registry "required under subsection 6.1(a)", but 6.1(a) is the criminal record check.
- In the AMPS schedules, A-17 numbers items 13, 81 and 82 twice, A-4 item 12 reads "hinder of obstruct", and A-6 item 41 cites "3.5.6 9 (c)". Idling By-law s. 4.7 makes a person "liable to pay the City an Administrative Monetary Penalty System".

## How to read these findings

Every finding is a mismatch between printed numbers or words. Whether any penalty notice is affected is a legal question that these sources don't settle.

- AMPS s. 2.1 designates the by-laws listed in Schedule A-1, and s. 3.1 makes a person who contravenes "a provision of a Designated By-law" liable for the scheduled amount. Each schedule's preface says Column 3 lists the provisions "as amended".
- AMPS s. 5.12(b)(i) lets a Screening Officer cancel or reduce a penalty for "defective form or substance on the Penalty Notice".
- AMPS s. 10.1 applies Part VI of Ontario's Legislation Act, 2006 to the AMPS By-law. Part VI includes the rule that a reference to a replaced provision is read as the replacement. That Part is written for Acts and regulations, and the Act's definition of regulation leaves out municipal by-laws. How far s. 10.1 carries the rule is a legal question.
- Several clauses add "or any successor by-law", and the food-truck clause is an open list.

## What is covered?

| Source | Coverage and result |
| --- | --- |
| [City by-law index](https://london.ca/by-laws), retrieved December 9, 2026 | All **76** top-level entries, with consolidation date, where the text was found on the page, its length and the SHA-256 of the extracted text. [data/bylaw-index.csv](data/bylaw-index.csv) |
| [AMPS By-law A-54](https://london.ca/by-laws/administrative-monetary-penalty-system-amps-law-54), consolidation of June 23, 2026 | **29** schedules, **31** designated by-laws, **1,031** rows and **1,050** provision citations, checked against **449** cited sections. Lean recomputes every verdict. The 34 resolving citations found to cite the wrong paragraph are listed with notes. [notes/penalties.md](notes/penalties.md) |
| Repeal clauses in all 76 pages | The extractor lists every page that names a by-law number that another page repeals. All **16** hits are classified by hand. 7 are stale. [data/repeal-reference-review.csv](data/repeal-reference-review.csv) |
| [Idling Control By-law PH-15](https://london.ca/by-laws/idling-control-law-ph-15) | The two-minute limit applies on the closed range 5°C to 27°C. Buses get five minutes on route and fifteen at a layover. [notes/idling.md](notes/idling.md) |

This release doesn't check whether every by-law is in force, every cross-reference inside every by-law, or the Zoning By-law and Official Plans. The posted pages are unofficial consolidations. The City Clerk issues official copies.

## Reproduce the checks

Extraction runs in a browser console, on the same pages a reader sees. The checks run anywhere. To refresh the data, open https://london.ca/by-laws, paste [tools/extract.js](tools/extract.js) into the developer console, and copy the five downloaded files into `data/`. The extractor stops if it meets a provision cell it can't fully read. Then install the Lean version in [`lean-toolchain`](lean-toolchain) with [elan](https://github.com/leanprover/elan) and run:

```sh
python3 -m unittest discover -s tools -p 'test_*.py'
python3 tools/amps_check.py --check
lake build
```

The Python step regenerates [the Lean data module](LondonLaw/Penalties/Data.lean) and [results](results/) from `data/` and fails if they differ from the committed files. It also fails if the hand-written notes ([exceptions](data/amps-exception-notes.csv), [wording review](data/amps-wording-review.csv), [repeal review](data/repeal-reference-review.csv)) don't match the data exactly. The Lean build re-checks every citation by kernel computation. The combined `summary_checked` theorem depends on no axioms.

**Audit it independently.** [AUDIT.md](AUDIT.md) is a prompt for an AI agent. It has the agent rebuild the checks, verify every headline claim against the City's pages, check the facts encoded in the proofs, and look for anything the audit missed or overstated. It returns a report with a verdict for each claim.

**What a proof establishes.** Lean can establish that a cited paragraph label isn't in the extracted list for a section, or that shifting a letter makes a list of citations match. A person still has to check the extraction against the page, read the words and decide what applies to a real penalty notice. This is an independent research repository, not legal advice or an official consolidation.

[Original code under MIT](LICENSE) · [Sources, credits and reuse](NOTICE.md)
