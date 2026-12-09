# Idling Control By-law PH-15

[Idling Control By-law PH-15](https://london.ca/by-laws/idling-control-law-ph-15), office consolidation of December 21, 2021. Passed June 29, 2009, in force September 1, 2009, amended by PH-15-09001 and PH-15-22002.

- **s. 3.1** No person shall idle a motor vehicle for more than two consecutive minutes.
- **s. 3.2(j)** Section 3.1 doesn't apply when "the ambient outside temperature is more than 27 degrees Celsius ... or less than 5 degrees Celsius". Both words are strict, so the two-minute limit applies at exactly 5°C and at exactly 27°C, and nowhere outside that range.
- **Transit vehicles.** The definition covers London Transit Commission vehicles, paratransit vehicles, tour buses and motor coaches. **s. 3.2(p)** Section 3.1 doesn't apply to a transit vehicle. **s. 3.3** gives transit vehicles five consecutive minutes. **s. 3.4** has two separate exceptions to that: (1) while passengers are embarking or disembarking, with no time limit stated, and (2) at a layover or stopover location, "except where the idling is for more than 15 minutes". The 15-minute cap belongs to the layover exception only.
- **Penalties.** On conviction, $50 to $5,000 for a person and $50 to $10,000 for a corporation (ss. 4.3, 4.4). [AMPS Schedule A-2](https://london.ca/by-laws/administrative-monetary-penalty-system-amps-law-54), items 68 and 69, sets a $65 administrative penalty for s. 3.1 and s. 3.3.
- **s. 4.7** ends "be liable to pay the City an Administrative Monetary Penalty System". The word "Penalty" was probably meant.

The temperature exemption has no time limit, so on a cold winter day the by-law sets no idling limit at all for an ordinary car. [LondonLaw/Idling.lean](../LondonLaw/Idling.lean) encodes the limits as read from the text and checks the closed 5°C to 27°C range and the three transit cases. It models only the temperature and transit rules.
