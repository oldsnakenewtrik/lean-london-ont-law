/-!
# By-law numbers that point to repealed or misnumbered by-laws

Each repeal and citation below is taken from the posted office consolidation named in
`notes/stale-references.md`. The model records by-law numbers as printed and years as
stated on the posted pages. It checks membership and dates. It does not decide whether a
phrase such as "or any successor by-law" cures a stale number.
-/
namespace LondonLaw.StaleReferences

/-- (repealing by-law, repealed by-law, year the repeal took effect), as printed. -/
def repeals : List (String × String × Nat) :=
  [("PH-10", "PH-8", 2003),        -- Smoke-Free Public Places By-law, s. 18
   ("PH-18", "PH-13", 2012),       -- Public Nuisance By-law, s. 12
   ("CP-24", "CP-16", 2021),       -- Property Standards By-law, s. 9.1
   ("CP-25", "CP-9", 2023),        -- Parkland Dedication By-law, s. 4.1
   ("PS-6", "PS-1", 2008)]         -- Fence By-law, Part 19

def repealed (n : String) : Bool := repeals.any (fun r => r.2.1 == n)

/-- A by-law number printed in another by-law: the citing by-law, the clause, the number
printed there, and whether the clause adds "or any successor by-law" or a similar phrase. -/
structure Citation where
  citing : String
  clause : String
  cited : String
  successorWords : Bool
  deriving DecidableEq, Repr

/-- The citations behind the findings, as printed on the citing page. -/
def citations : List Citation :=
  [⟨"L.-131-16", "Schedule 16, s. 5.1(c)", "PH-8", true⟩,
   ⟨"A.-5895-232", "s. 1", "CP-16", false⟩,
   ⟨"C.P.-1551-227", "Schedule 4, s. 4.7", "CP-9", false⟩,
   ⟨"PS-5", "s. 3.11", "PS-1", false⟩,
   ⟨"PW-12", "s. 4.1(9)", "A.-6653-21", false⟩,
   ⟨"CP-24", "s. 6.1", "A-56", true⟩,
   ⟨"C.P.-1591-279", "s. 4.1", "A-59", false⟩,
   ⟨"A.-8290-227", "s. 8.5", "A-52", false⟩]

/-- The citation printed at a clause of a citing by-law, if it is one of those recorded. -/
def citationAt (citing clause : String) : Option Citation :=
  citations.find? (fun c => c.citing == citing && c.clause == clause)

/-- Short titles and current numbers of the by-laws used here. Numbers come from the City's
by-law index, except Fees and Charges, which the index lists without a number. Its page
shows By-law A-62, in force from January 1, 2026, and the text of By-law A-63, which
replaces it on January 1, 2027. The model is as of the retrieval date, December 9, 2026. -/
def index : List (String × String) :=
  [("Public Nuisance By-law", "PH-18"), ("Smoke Free Public Places By-law", "PH-10"),
   ("Property Standards By-law", "CP-24"), ("Hearings Officer By-law", "A.-6653-121"),
   ("Parkland Dedication By-law", "CP-25"), ("Fees and Charges By-law", "A-62")]

def numberOf (title : String) : Option String :=
  (index.find? (fun e => e.1 == title)).map (·.2)

/-! ## Business Licensing By-law, Schedule 16, s. 5.1(c) -/

/-- The refreshment-vehicle clause names "the Public Nuisance By-law PH-8, or any successor
by-law". -/
theorem food_truck_clause_cites_ph8 :
    (citationAt "L.-131-16" "Schedule 16, s. 5.1(c)").map (·.cited) = some "PH-8" := by decide

theorem nuisance_number_is_repealed :
    ((citationAt "L.-131-16" "Schedule 16, s. 5.1(c)").map (repealed ·.cited)) = some true := by
  decide

theorem nuisance_bylaw_is_ph18 : numberOf "Public Nuisance By-law" = some "PH-18" := by decide

/-- PH-8 was repealed by the smoking by-law, not by a nuisance by-law. -/
theorem ph8_repealed_by_smoking_bylaw :
    repeals.find? (fun r => r.2.1 == "PH-8") = some ("PH-10", "PH-8", 2003) := by decide

/-- The Business Licensing By-law was passed in 2017, after PH-8 was repealed in 2003, and
its current consolidation still prints the number. When the wording first appeared in the
by-law isn't established here. -/
def businessLicensingPassed : Nat := 2017

theorem repeal_predates_parent_bylaw :
    (repeals.find? (fun r => r.2.1 == "PH-8")).map (·.2.2) = some 2003 ∧
      2003 < businessLicensingPassed := by decide

/-! ## Property Standards Officer Appointment By-law A.-5895-232, s. 1 -/

def appointmentLastAmended : Nat := 2016

theorem appointment_cites_repealed_bylaw :
    ((citationAt "A.-5895-232" "s. 1").map (repealed ·.cited)) = some true := by decide

theorem repeal_postdates_last_amendment :
    (repeals.find? (fun r => r.2.1 == "CP-16")).map (·.2.2) = some 2021 ∧
      appointmentLastAmended < 2021 := by decide

/-! ## Sound By-law PW-12, s. 4.1(9) -/

/-- The definition and s. 4.1(10) print A.-6653-121; s. 4.1(9) prints A.-6653-21. -/
def soundCitations : List String := ["A.-6653-121", "A.-6653-21", "A.-6653-121"]

/-- Whether a number is one of the six current numbers recorded in `index`. This is a subset
of the City's index; `data/bylaw-index.csv` shows that the full index has no A.-6653-21 or
A-56, A-59 or A-52 either. -/
def indexed (n : String) : Bool := index.any (fun e => e.2 == n)

theorem one_of_three_not_indexed : soundCitations.map indexed = [true, false, true] := by decide

theorem sound_4_1_9_is_the_odd_one :
    (citationAt "PW-12" "s. 4.1(9)").map (fun c => indexed c.cited) = some false := by decide

/-! ## Fees and Charges By-law numbers -/

/-- Property Standards s. 6.1, Site Alteration s. 4.1 and Municipal Accommodation Tax s. 8.5. -/
def feesCitations : List Citation :=
  citations.filter (fun c => c.cited == "A-56" || c.cited == "A-59" || c.cited == "A-52")

theorem three_fees_citations : feesCitations.map (·.citing) = ["CP-24", "C.P.-1591-279", "A.-8290-227"] := by
  decide

theorem no_cited_fees_number_is_current :
    feesCitations.all (fun c => some c.cited != numberOf "Fees and Charges By-law") = true := by
  decide

/-- Only the Property Standards clause adds "or any successor by-law". -/
theorem only_cp24_names_a_successor :
    feesCitations.map (·.successorWords) = [true, false, false] := by decide

/-! ## Development Charges By-law C.P.-1551-227, Schedule 4, s. 4.7 -/

/-- The stormwater land policy values land "by By-law CP-9", which CP-25 repealed in 2023. -/
theorem dc_bylaw_cites_repealed_parkland_bylaw :
    (citationAt "C.P.-1551-227" "Schedule 4, s. 4.7").map (repealed ·.cited) = some true ∧
      (repeals.find? (fun r => r.2.1 == "CP-9")).map (·.1) = some "CP-25" := by decide

/-! ## Swimming Pool Fence By-law PS-5, s. 3.11 -/

/-- s. 3.11 requires pool fences to meet section 2.16 of Fence By-law PS-1. -/
def poolFenceCites : String × String := ("PS-1", "2.16")

/-- Section numbers printed in Part 2 of the current Fence By-law PS-6, as (2, n). -/
def ps6Part2 : List Nat := [1, 2, 3, 4, 5]

theorem pool_fence_cites_repealed_bylaw :
    (citationAt "PS-5" "s. 3.11").map (·.cited) = some poolFenceCites.1 ∧
      repealed poolFenceCites.1 = true := by decide

/-- The current Fence By-law has no section 2.16 either. -/
theorem no_section_2_16_in_ps6 : ¬ ps6Part2.contains 16 := by decide

/-- Every recorded citation names a repealed by-law or a number that isn't the current one. -/
theorem every_citation_is_stale :
    citations.all (fun c => repealed c.cited || !indexed c.cited) = true := by decide

end LondonLaw.StaleReferences
