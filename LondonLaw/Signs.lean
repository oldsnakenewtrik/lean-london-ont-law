/-!
# Sign By-law: one penalty letter run carried into the next section

Sign By-law S.-5868-183, ss. 10.3 and 10.4, office consolidation of July 25, 2023,
and Schedule A-18, items 84 to 93, of AMPS By-law A-54, consolidation of June 23, 2026.
See `notes/signs.md`.

Section 10.3 (Downtown Business Improvement Area) and section 10.4 (Old East Village
Community Improvement Area) each prohibit the same five sign types, lettered a) to e).
The schedule cites 10.3(a) to (e) and then 10.4(f) to (j). Letters are numbered a = 1.

The model records only the five prohibited sign types and their letters. It leaves out the
size limit on sidewalk signs in b) and the exceptions in 10.3.1 to 10.3.3 and 10.4.1 to
10.4.3, which allow mobile, inflatable and read-o-graph signs for special events held by a
charity or non-profit organization. Those matter to whether a given sign breaks the rule,
not to which letter the schedule should cite.
-/
namespace LondonLaw.Signs

inductive SignType where
  | billboard | largeSidewalk | mobile | inflatable | readOGraph
  deriving DecidableEq, Repr

open SignType

/-- Printed lettering of both sections: the same five types in the same order. -/
def printed : List (Nat × SignType) :=
  [(1, billboard), (2, largeSidewalk), (3, mobile), (4, inflatable), (5, readOGraph)]

def lettersPrinted : List Nat := printed.map (·.1)

/-- Schedule A-18 items for Old East Village: (item, cited letter of 10.4, sign type). -/
def oldEastItems : List (Nat × Nat × SignType) :=
  [(89, 6, billboard), (90, 7, largeSidewalk), (91, 8, mobile), (92, 9, inflatable),
   (93, 10, readOGraph)]

/-- Schedule A-18 items for Downtown: (item, cited letter of 10.3, sign type). -/
def downtownItems : List (Nat × Nat × SignType) :=
  [(84, 1, billboard), (85, 2, largeSidewalk), (86, 3, mobile), (87, 4, inflatable),
   (88, 5, readOGraph)]

/-- Every Downtown citation names a printed letter for the right sign type. -/
theorem downtown_resolves :
    downtownItems.all (fun r => printed.contains (r.2.1, r.2.2)) = true := by decide

/-- None of the five Old East Village letters is printed in 10.4. -/
theorem old_east_letters_not_printed :
    oldEastItems.all (fun r => !lettersPrinted.contains r.2.1) = true := by decide

/-- Subtracting five from each Old East Village letter gives the printed paragraph
for the same sign type. -/
theorem minus_five_repairs :
    oldEastItems.all (fun r => printed.contains (r.2.1 - 5, r.2.2)) = true := by decide

end LondonLaw.Signs
