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

/-- Short titles and current numbers of the by-laws used here. Numbers come from the City's
by-law index, except Fees and Charges, which the index lists without a number; A-62 is the
number on its page (A-63 replaces it on January 1, 2027). -/
def index : List (String × String) :=
  [("Public Nuisance By-law", "PH-18"), ("Smoke Free Public Places By-law", "PH-10"),
   ("Property Standards By-law", "CP-24"), ("Hearings Officer By-law", "A.-6653-121"),
   ("Parkland Dedication By-law", "CP-25"), ("Fees and Charges By-law", "A-62")]

def numberOf (title : String) : Option String :=
  (index.find? (fun e => e.1 == title)).map (·.2)

/-! ## Business Licensing By-law, Schedule 16, s. 5.1(c) -/

/-- The refreshment-vehicle schedule names "the Public Nuisance By-law PH-8". -/
def citedNuisance : String := "PH-8"
def businessLicensingPassed : Nat := 2017

theorem nuisance_number_is_repealed : repealed citedNuisance = true := by decide

theorem nuisance_bylaw_is_ph18 : numberOf "Public Nuisance By-law" = some "PH-18" := by decide

/-- PH-8 was repealed by the smoking by-law, not by a nuisance by-law. -/
theorem ph8_repealed_by_smoking_bylaw :
    repeals.find? (fun r => r.2.1 == citedNuisance) = some ("PH-10", "PH-8", 2003) := by decide

/-- The number was already repealed when the Business Licensing By-law was passed. -/
theorem stale_at_enactment : 2003 < businessLicensingPassed := by decide

/-! ## Property Standards Officer Appointment By-law A.-5895-232, s. 1 -/

def citedPropertyStandards : String := "CP-16"
def appointmentLastAmended : Nat := 2016

theorem appointment_cites_repealed_bylaw : repealed citedPropertyStandards = true := by decide

theorem repeal_postdates_last_amendment :
    (repeals.find? (fun r => r.2.1 == citedPropertyStandards)).map (·.2.2) = some 2021 ∧
      appointmentLastAmended < 2021 := by decide

/-! ## Sound By-law PW-12, s. 4.1(9) -/

/-- The definition and s. 4.1(10) print A.-6653-121; s. 4.1(9) prints A.-6653-21. -/
def soundCitations : List String := ["A.-6653-121", "A.-6653-21", "A.-6653-121"]

def indexed (n : String) : Bool := index.any (fun e => e.2 == n)

theorem one_of_three_not_indexed : soundCitations.map indexed = [true, false, true] := by decide

/-! ## Fees and Charges By-law numbers -/

/-- Numbers printed for the Fees and Charges By-law in CP-24 s. 6.1, the Site Alteration
By-law (permit fees) and the Municipal Accommodation Tax By-law s. 8.5. -/
def feesCited : List String := ["A-56", "A-59", "A-52"]

theorem no_cited_fees_number_is_current :
    feesCited.all (fun n => some n != numberOf "Fees and Charges By-law") = true := by decide

/-! ## Development Charges By-law C.P.-1551-227 -/

theorem dc_bylaw_cites_repealed_parkland_bylaw : repealed "CP-9" = true := by decide

/-! ## Swimming Pool Fence By-law PS-5, s. 3.11 -/

/-- s. 3.11 requires pool fences to meet section 2.16 of Fence By-law PS-1. -/
def poolFenceCites : String × String := ("PS-1", "2.16")

/-- Section numbers printed in Part 2 of the current Fence By-law PS-6, as (2, n). -/
def ps6Part2 : List Nat := [1, 2, 3, 4, 5]

theorem pool_fence_cites_repealed_bylaw : repealed poolFenceCites.1 = true := by decide

/-- The current Fence By-law has no section 2.16 either. -/
theorem no_section_2_16_in_ps6 : ¬ ps6Part2.contains 16 := by decide

end LondonLaw.StaleReferences
