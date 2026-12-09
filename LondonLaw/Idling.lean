/-!
# Idling Control By-law PH-15

Office consolidation of December 21, 2021, ss. 3.1 to 3.4. Temperatures are whole tenths of
a degree Celsius. Times are whole seconds. See `notes/idling.md`.

The two-minute limit in s. 3.1 is lifted by s. 3.2(j) when the outside temperature is
"more than 27" or "less than 5" degrees. Both boundaries are strict, so the limit applies
at exactly 5°C and at exactly 27°C. A "Transit Vehicle" is a London Transit Commission
vehicle, a paratransit vehicle, a tour bus or a motor coach. Transit vehicles are exempted
from s. 3.1 by s. 3.2(p) and given five minutes by s. 3.3. Section 3.4 sets out two
exceptions to that limit: (1) while passengers are embarking or disembarking, with no time
limit stated, and (2) at a layover or stopover location, "except where the idling is for
more than 15 minutes". The model ignores the other exemptions in s. 3.2 and the meaning of
"consecutive".
-/
namespace LondonLaw.Idling

/-- Seconds of continuous idling allowed for an ordinary motor vehicle, or `none` for no
limit, at outside temperature `t` (tenths of °C). -/
def carLimit (t : Int) : Option Nat :=
  if t > 270 ∨ t < 50 then none else some 120

/-- Where a transit vehicle is idling, for s. 3.4. -/
inductive TransitSituation
  | boarding   -- passengers embarking or disembarking, s. 3.4(1)
  | layover    -- at a layover or stopover location, s. 3.4(2)
  | other
  deriving DecidableEq

open TransitSituation

/-- Seconds of continuous idling allowed for a transit vehicle, or `none` for no limit. -/
def transitLimit : TransitSituation → Option Nat
  | boarding => none
  | layover => some 900
  | other => some 300

/-- While passengers board or leave, s. 3.4(1) states no limit. -/
theorem no_limit_while_boarding : transitLimit boarding = none := by decide

theorem limit_at_exact_boundaries : carLimit 50 = some 120 ∧ carLimit 270 = some 120 := by
  decide

theorem no_limit_just_outside : carLimit 49 = none ∧ carLimit 271 = none := by decide

/-- The limit applies exactly on the closed interval [5.0°C, 27.0°C]. -/
theorem limit_iff (t : Int) : carLimit t = some 120 ↔ 50 ≤ t ∧ t ≤ 270 := by
  unfold carLimit
  by_cases h : t > 270 ∨ t < 50
  · simp only [h, if_true]; constructor
    · intro h'; cases h'
    · intro ⟨a, b⟩; omega
  · simp only [h, if_false]; constructor
    · intro _; omega
    · intro _; trivial

/-- At a layover, a transit vehicle may idle seven and a half times as long as a car may at
20°C... -/
theorem layover_vs_car : transitLimit layover = some (120 * 15 / 2) ∧ carLimit 200 = some 120 := by
  decide

/-- ...and elsewhere, unless passengers are boarding, two and a half times as long. -/
theorem other_vs_car : transitLimit other = some (120 * 5 / 2) := by decide

end LondonLaw.Idling
