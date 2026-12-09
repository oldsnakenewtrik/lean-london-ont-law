/-!
# Checking penalty designations against printed section numbers

London's Administrative Monetary Penalty System By-law A-54 designates provisions of
31 other by-laws in Schedules A-2 to A-30. Each schedule row names a section and, often,
a paragraph such as `3.1(g)`. `tools/extract.js` reads the posted consolidations and records,
for every cited section, how many sections print that number and which paragraph labels are
printed before the next numbered line. `tools/amps_check.py` groups the citations by section
and writes them here.

Labels are coded as natural numbers: a numeral keeps its value (below 1000) and a letter
label `s` becomes `1000 + v(s)`, where `v` is the bijective base-27 value with `a = 1`.
`amps_check.py` rejects any other spelling, including numerals with a leading zero, so the
code is injective on the labels it accepts and equality of codes is equality of labels.

A citation *resolves* when its section is printed once and every paragraph label it names
is printed in that section. The labels of a section are one pooled list: a label printed
under a lettered paragraph, such as the `ii` in `(c)(ii)`, counts as printed in the
section, and the order in which labels nest is not checked. It is *ambiguous* when the labels are printed but the number is
printed as more than one section. Resolution is a statement about the posted text. It does
not say that the paragraph describes the offence named in the schedule. `YardLot` and
`Ventilation`, and `data/amps-wording-review.csv`, show citations that resolve to the wrong
paragraph.
-/
namespace LondonLaw.Penalties

/-- One cited section, with every AMPS citation that names it.
`status` is 0 when the section number is not printed, 1 when it is, and 2 when the
by-law's text is not posted on its page. `headings` counts the sections that print the
number. Each citation is
`(AMPS schedule number, row, paragraph labels, read after X.Y.Z → X.Y(Z) normalization)`. -/
structure Group where
  target : Nat
  sched : Nat
  num : List Nat
  status : Nat
  headings : Nat
  labels : List Nat
  refs : List (Nat × Nat × List Nat × Bool)

/-- Lexicographic order on section numbers such as `[4, 8, 6]`. -/
def lexLt : List Nat → List Nat → Bool
  | [], [] => false
  | [], _ :: _ => true
  | _ :: _, [] => false
  | a :: as, b :: bs => decide (a < b) || (a == b && lexLt as bs)

def keyLt (g h : Group) : Bool :=
  decide (g.target < h.target) ||
    (g.target == h.target &&
      (decide (g.sched < h.sched) || (g.sched == h.sched && lexLt g.num h.num)))

/-- Strictly increasing keys, so no section appears twice and a citation is matched
against exactly one inventory entry. -/
def increasing : List Group → Bool
  | [] => true
  | [_] => true
  | g :: h :: rest => keyLt g h && increasing (h :: rest)

/-- The section is printed and every cited label is printed in it. -/
def labelsPrinted (g : Group) (paras : List Nat) : Bool :=
  g.status == 1 && decide (1 ≤ g.headings) && paras.all (fun p => g.labels.contains p)

/-- Printed exactly once, with every cited label. -/
def resolves (g : Group) (paras : List Nat) : Bool :=
  labelsPrinted g paras && g.headings == 1

structure Audit where
  valid : Bool
  refs : Nat
  noText : Nat
  normalized : Nat
  unresolved : List (Nat × Nat)
  ambiguous : List (Nat × Nat)
  deriving DecidableEq, Repr

/-- Audit the inventory of one designated by-law (`t` is its index). -/
def shard (t : Nat) (gs : List Group) : Audit :=
  { valid := increasing gs &&
      gs.all (fun g => g.target == t && !g.refs.isEmpty && decide (g.status ≤ 2) &&
        (g.status == 1) == decide (1 ≤ g.headings))
    refs := gs.foldl (fun n g => n + g.refs.length) 0
    noText := gs.foldl (fun n g => if g.status == 2 then n + g.refs.length else n) 0
    normalized := gs.foldl (fun n g => n + (g.refs.filter (fun r => r.2.2.2)).length) 0
    unresolved := gs.flatMap (fun g =>
      if g.status == 2 then []
      else (g.refs.filter (fun r => !labelsPrinted g r.2.2.1)).map (fun r => (r.1, r.2.1)))
    ambiguous := gs.flatMap (fun g =>
      if decide (2 ≤ g.headings) then
        (g.refs.filter (fun r => labelsPrinted g r.2.2.1)).map (fun r => (r.1, r.2.1))
      else []) }

def combine (a b : Audit) : Audit :=
  ⟨a.valid && b.valid, a.refs + b.refs, a.noText + b.noText, a.normalized + b.normalized,
   a.unresolved ++ b.unresolved, a.ambiguous ++ b.ambiguous⟩

def aggregate (xs : List Audit) : Audit :=
  xs.foldl combine ⟨true, 0, 0, 0, [], []⟩

end LondonLaw.Penalties
