/-!
# Yard and Lot Maintenance: a penalty table one section out of step

Yard and Lot Maintenance By-law PW-15, Part 3, office consolidation of June 23, 2026,
and Schedule A-4 of the AMPS By-law A-54, consolidation of June 23, 2026.
See `notes/yard-lot.md`.

The by-law prints thirteen prohibitions, 3.1 to 3.13. Section 3.11 covers obstructing
an officer *and* attempting to. The schedule gives "attempt to obstruct" its own item,
cited as 3.12, and items 12 to 14 each cite a number one higher than the section that
creates their offence. The model records which offences each printed section creates and
which offence and section each item names. A match here is a match of subject only: it
says nothing about the conditions, measures or exceptions in the wording, and item 6 gets
its measure wrong (see the end of this file). It does not decide what a penalty notice
citing the wrong section would mean in a hearing, and it says nothing about how the offset
arose.
-/
namespace LondonLaw.YardLot

inductive Offence where
  | depositRefuse | refuseNotCleared | vegetation | prohibitedPlants | refuseContainment
  | excavation | standingWater | outdoorFurniture | poolWater | graffiti
  | obstructOfficer | attemptObstructOfficer | contraveneOrder | adminRegulations
  deriving DecidableEq, Repr

open Offence

/-- Offences created by each printed section of Part 3 (3.n ↦ list). Unprinted numbers give []. -/
def printed : Nat → List Offence
  | 1 => [depositRefuse]
  | 2 => [refuseNotCleared]
  | 3 => [vegetation]
  | 4 => [prohibitedPlants]
  | 5 => [refuseContainment]
  | 6 => [excavation]
  | 7 => [standingWater]
  | 8 => [outdoorFurniture]
  | 9 => [poolWater]
  | 10 => [graffiti]
  | 11 => [obstructOfficer, attemptObstructOfficer]
  | 12 => [contraveneOrder]
  | 13 => [adminRegulations]
  | _ => []

/-- Schedule A-4: (item, cited section 3.n, offence named in the short form wording). -/
def schedule : List (Nat × Nat × Offence) :=
  [(1, 1, depositRefuse), (2, 2, refuseNotCleared), (3, 3, vegetation),
   (4, 4, prohibitedPlants), (5, 5, refuseContainment), (6, 6, excavation),
   (7, 7, standingWater), (8, 8, outdoorFurniture), (9, 9, poolWater),
   (10, 10, graffiti), (11, 11, obstructOfficer), (12, 12, attemptObstructOfficer),
   (13, 13, contraveneOrder), (14, 14, adminRegulations)]

/-- Items whose cited section creates the offence the item names. -/
def matching : List Nat :=
  (schedule.filter (fun r => (printed r.2.1).contains r.2.2)).map (·.1)

theorem items_one_to_eleven_match : matching = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11] := by decide

/-- Section 3.14 is cited by item 14 but is not printed. -/
theorem section_14_not_printed : printed 14 = [] := rfl

/-- Items 12 and 13 cite printed sections that create a different offence. -/
theorem items_12_13_point_elsewhere :
    ¬ (printed 12).contains attemptObstructOfficer ∧ ¬ (printed 13).contains contraveneOrder := by
  decide

/-- Lowering the cited section by one for items 12 to 14 makes the subjects of all fourteen
items match. -/
theorem shift_by_one_repairs_all :
    schedule.all (fun r =>
      (printed (if 12 ≤ r.1 then r.2.1 - 1 else r.2.1)).contains r.2.2) = true := by
  decide

/-! ## Item 6: the right section, the wrong dimension -/

inductive Dimension where
  | height | depth
  deriving DecidableEq, Repr

/-- s. 3.6: a temporary barrier "at least 122 centimetres (48 inches) in height". -/
def section36Measure : Nat × Dimension := (122, .height)

/-- Item 6: "Fail to enclose excavation with temporary barrier (122cm / 48 inches) deep". -/
def item6Measure : Nat × Dimension := (122, .depth)

/-- Item 6 cites the right section and the right number of centimetres, but calls it a depth. -/
theorem item_six_wrong_dimension :
    (schedule.find? (·.1 = 6)).map (·.2.1) = some 6 ∧
      section36Measure.1 = item6Measure.1 ∧ section36Measure.2 ≠ item6Measure.2 := by
  decide

end LondonLaw.YardLot
