# By-law numbers that point to repealed or misnumbered by-laws

**Method.** [tools/extract.js](../tools/extract.js) finds the sentences on each of the 76 index pages that repeal something ("is hereby repealed", "are repealed", "shall be repealed") and collects the by-law numbers in them. It then lists every line on every other page that names one of those numbers: [data/repeal-references.csv](../data/repeal-references.csv), 16 lines on the December 9, 2026 run. Each line is classified by hand in [data/repeal-reference-review.csv](../data/repeal-reference-review.csv): 6 are repeal clauses, 1 is a transition clause, 1 is a title, 1 is a mislabelled heading (the Fees and Charges page heads the text of A-63 "A-62 (Jan 1, 2027)"), 3 are stale but followed by "or any successor", and 4 are stale. `tools/amps_check.py` fails if the review and the list differ. [LondonLaw/StaleReferences.lean](../LondonLaw/StaleReferences.lean) records each citation below as the citing by-law, the clause, the number printed and whether the clause adds successor words, then checks it against the recorded repeals and current numbers. It doesn't decide whether "or any successor by-law" cures a stale number.

This search only finds numbers that some posted page repeals. The Hearings Officer and Fees and Charges items below were found by reading.

## "The Public Nuisance By-law PH-8"

- [Business Licensing By-law L.-131-16](https://london.ca/by-laws/business-licensing-law-l-131-16), consolidation of October 1, 2026. Schedule 16 (refreshment vehicles), s. 5.1(c), requires operators to make sure the laws on driving, parking and stopping are followed. It names four by-laws: Traffic and Parking PS-114, Streets S-1, Parks and Recreation Area PR-2, and "the Public Nuisance By-law PH-8, or any successor by-law". The by-law was passed in Open Council on December 12, 2017. When this wording first appeared in it wasn't checked.
- [Smoke Free Public Places By-law PH-10](https://london.ca/by-laws/smoke-free-public-places-law-ph-10), "A By-law to Regulate Smoking in Public Places", s. 18: "By-law number PH-8 of the City of London is repealed." Passed February 17, 2003, in effect July 1, 2003.
- [Public Nuisance By-law PH-18](https://london.ca/by-laws/public-nuisance-law-ph-18), s. 11 gives the short title "Public Nuisance By-law". Section 12 repeals PH-13. Passed May 22, 2012.
- [AMPS Schedule A-5](https://london.ca/by-laws/administrative-monetary-penalty-system-amps-law-54), item 107: "Fail to follow the Operator Requirements of this Schedule", citing Schedule 16, s. 5.0, $500.

The other three by-laws in that list carry their current numbers. PH-8 was repealed in 2003, before the Business Licensing By-law was passed, and by a smoking by-law, not a nuisance by-law. The current consolidation still prints the number. On the posted page the words "Public Nuisance By-law PH-8" are a link to the [PH-18 page](https://london.ca/by-laws/public-nuisance-law-ph-18), so the intent is PH-18 and only the printed number is wrong.

## Pool fences and Fence By-law PS-1

- [Swimming Pool Fence By-law PS-5](https://london.ca/by-laws/swimming-pool-fence-swimming-pool-regulation-law-ps-5), consolidation of September 14, 2021, s. 3.11: no person shall build or keep a pool fence that doesn't conform to "Section 2.16 of the Fence By-law PS-1".
- [Fence By-law PS-6](https://london.ca/by-laws/fence-law-ps-6), Part 19: "By-law PS-1 and any amendments thereto are hereby repealed." Passed in Open Council on June 9, 2008. Part 2 of PS-6 runs from 2.1 to 2.5, so it has no 2.16 to read across to.
- [AMPS Schedule A-13](https://london.ca/by-laws/administrative-monetary-penalty-system-amps-law-54), items 26 to 28, attach $350 penalties to s. 3.11.

## Property standards officers and CP-16

- [Property Standards Officer Appointment By-law A.-5895-232](https://london.ca/by-laws/property-standards-officer-appointment-law-5895-232), passed November 1, 2004, last amended by A.-5895(k)-28 on January 4, 2016. Section 1 delegates to the Chief Building Official the power to appoint property standards officers under s. 15 of the Building Code Act, 1992. The officers are appointed to enforce the Act's property standards provisions and "the City of London Property Standards By-law CP-16". Section 1(a) names CP-16 again.
- [Property Standards By-law CP-24](https://london.ca/by-laws/property-standards-law-cp-24), s. 9.1: "By-law CP-16, as amended ... is hereby repealed." Sections 9.3 and 9.4 continue orders and proceedings under CP-16. Section 10: in force May 25, 2021. No clause redirects references to CP-16 in other by-laws.

The Business Licensing By-law also cites "Property Standards By-law No. CP-16" twice, followed by "or any successor legislation or by-law".

## Hearings Officer By-law number in the Sound By-law

[Sound By-law PW-12](https://london.ca/by-laws/sound-law-pw-12), consolidation of September 14, 2021. The definition of "Hearings Officer" and s. 4.1(10) cite the Hearings Officer By-law A.-6653-121. Section 4.1(9), between them, cites "A.-6653-21". The [index](https://london.ca/by-laws) lists only [A.-6653-121](https://london.ca/by-laws/hearings-officer-law-6653-121).

## Fees and Charges By-law numbers

- [Property Standards By-law CP-24](https://london.ca/by-laws/property-standards-law-cp-24), s. 6.1: "Fees and Charges By-law, A-56 or any successor by-law".
- [Site Alteration By-law C.P.-1591-279](https://london.ca/by-laws/site-alteration-law-cp-1591-279), s. 4.1, permit application, item 2 of its list: "Fees and Charges By-Law No. A-59, as amended".
- [Municipal Accommodation Tax By-law A.-8290-227](https://london.ca/by-laws/municipal-accommodation-tax-law-8290-227-0), s. 8.5: "Fees & Charges By-law A-52".
- The [Fees and Charges By-law page](https://london.ca/by-laws/fees-charges-law) lists A-62, passed November 4, 2025 and in force January 1, 2026, with amendments in 2026, and A-63, passed October 14, 2026. A-62's Part 1 says A-62 is repealed and replaced with A-63 as of January 1, 2027. The page then prints the 2027 text under the heading "Fees and Charges By-law A-62 (Jan 1, 2027)", although that text repeals A-62. Only CP-24 s. 6.1 adds "or any successor by-law".

London appears to pass a new Fees and Charges By-law each year. A reference fixed to one year's number goes stale the next year unless it says "or any successor by-law".

## Development Charges By-law and CP-9

[Development Charges By-law C.P.-1551-227](https://london.ca/by-laws/development-charges-law-cp-1551-227), passed October 27, 2020. Schedule 4, s. 4.7 (stormwater management facility land) values land at the parkland values set "as amended from time to time, by By-law CP-9", the by-law on conveying land or cash in lieu for parks. [Parkland Dedication By-law CP-25](https://london.ca/by-laws/parkland-dedication-law-cp-25), s. 4.1, repealed CP-9 effective January 1, 2023.
