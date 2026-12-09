/-!
# Property Standards ventilation: penalties two letters ahead of the text

Property Standards By-law CP-24, s. 4.8.6, office consolidation of June 23, 2026, and
Schedule A-6, items 94 to 103, of AMPS By-law A-54, consolidation of June 23, 2026.
See `notes/ventilation.md`. Letters are numbered a = 1.

Section 4.8.6 opens with an unlettered requirement for habitable rooms and then prints
paragraphs a) to i). The schedule cites (a) for the opening requirement, skips (b), and
cites (c) to (k) for the nine printed paragraphs. Seven of those citations land on a
printed paragraph about something else. Separately, paragraph g) of the by-law refers to
"the vents required by clause (c)", but clause (c) is mechanical ventilation of habitable
rooms. The attic vents are required by clause (f).
-/
namespace LondonLaw.Ventilation

inductive Topic where
  | habitableRoomVentilation | freeFlowArea | wallOrSkylightOpening | mechanicalAirChange
  | washroomNatural | washroomMechanicalAlternative | atticVents | ventTypes | crawlSpace
  | multiUnitServiceRooms
  deriving DecidableEq, Repr

open Topic

/-- Paragraph letters printed in 4.8.6 and the subject of each. -/
def printed : Nat → Option Topic
  | 1 => some freeFlowArea
  | 2 => some wallOrSkylightOpening
  | 3 => some mechanicalAirChange
  | 4 => some washroomNatural
  | 5 => some washroomMechanicalAlternative
  | 6 => some atticVents
  | 7 => some ventTypes
  | 8 => some crawlSpace
  | 9 => some multiUnitServiceRooms
  | _ => none

/-- Schedule A-6 items 95 to 103: (item, cited letter, subject of the short form wording).
Item 94 cites (a) for the unlettered opening requirement and is left out. -/
def items : List (Nat × Nat × Topic) :=
  [(95, 3, freeFlowArea), (96, 4, wallOrSkylightOpening), (97, 5, mechanicalAirChange),
   (98, 6, washroomNatural), (99, 7, washroomMechanicalAlternative), (100, 8, atticVents),
   (101, 9, ventTypes), (102, 10, crawlSpace), (103, 11, multiUnitServiceRooms)]

/-- Items whose cited letter is printed but concerns another subject. -/
def wrongParagraph : List Nat :=
  (items.filter (fun r => match printed r.2.1 with
    | some t => t != r.2.2
    | none => false)).map (·.1)

/-- Items whose cited letter is not printed at all. -/
def notPrinted : List Nat :=
  (items.filter (fun r => (printed r.2.1).isNone)).map (·.1)

theorem seven_land_on_another_subject :
    wrongParagraph = [95, 96, 97, 98, 99, 100, 101] := by decide

theorem two_are_not_printed : notPrinted = [102, 103] := by decide

/-- The attic item, (h), lands on the crawl-space paragraph. -/
theorem attic_item_lands_on_crawl_space : printed 8 = some crawlSpace := rfl

/-- Subtracting two from every cited letter gives the printed paragraph on that subject. -/
theorem minus_two_repairs :
    items.all (fun r => printed (r.2.1 - 2) == some r.2.2) = true := by decide

/-- The letter paragraph g) cites for "the vents required by clause (c)". -/
def clauseGCites : Nat := 3

/-- Paragraph g) is about vent types, and the clause it cites is not the attic-vent clause,
which is f). -/
theorem clause_g_cites_the_wrong_clause :
    printed 7 = some ventTypes ∧ printed clauseGCites ≠ some atticVents ∧
      printed 6 = some atticVents := by decide

end LondonLaw.Ventilation
