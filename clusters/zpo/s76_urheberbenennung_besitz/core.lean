import NormVM.DeonticCore

-- ZPO § 76 Abs. 1 (Benennung des mittelbaren Besitzers bei Besitz): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS76

open NormVM.DeonticCore

/-- Conditions of ZPO § 76 Abs. 1 Satz 1 as Boolean facts about one possessory action. -/
structure Section76Facts where
  /-- Trigger: der Beklagte ist als Besitzer einer Sache verklagt. -/
  suedAsPossessor : Bool
  /-- Der Beklagte behauptet, auf Grund eines Rechtsverhältnisses im Sinne des § 868 BGB zu besitzen. -/
  possessionClaimedUnder868 : Bool
  /-- Schriftsatz mit Benennung des mittelbaren Besitzers und Streitverkündungsschrift eingereicht. -/
  indirectPossessorNamedWithNotice : Bool
  /-- Der Antrag wird vor der Verhandlung zur Hauptsache gestellt. -/
  beforeMainHearing : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the defendant is not sued as possessor;
    Holds only when every condition of Abs. 1 holds; otherwise Negated. -/
def section76Verdict (f : Section76Facts) : StatutoryVerdict :=
  if f.suedAsPossessor then
    (if f.possessionClaimedUnder868 && f.indirectPossessorNamedWithNotice && f.beforeMainHearing
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not sued as possessor: § 76 Abs. 1 is not engaged. -/
def factsSilent : Section76Facts :=
  { suedAsPossessor := false, possessionClaimedUnder868 := false,
    indirectPossessorNamedWithNotice := false, beforeMainHearing := false }

/-- Sued as possessor with every condition met. -/
def factsHolds : Section76Facts :=
  { suedAsPossessor := true, possessionClaimedUnder868 := true,
    indirectPossessorNamedWithNotice := true, beforeMainHearing := true }

/-- Same as factsHolds, but the request is made only after the hearing on the merits. -/
def factsLate : Section76Facts :=
  { suedAsPossessor := true, possessionClaimedUnder868 := true,
    indirectPossessorNamedWithNotice := true, beforeMainHearing := false }

/-- Sued as possessor, but no condition beyond the trigger is met. -/
def factsMultiFail : Section76Facts :=
  { suedAsPossessor := true, possessionClaimedUnder868 := false,
    indirectPossessorNamedWithNotice := false, beforeMainHearing := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section76Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section76Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section76Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the timing condition from before to after the hearing on the merits
    turns Holds into Negated. -/
theorem boundary_witness :
    section76Verdict factsHolds = StatutoryVerdict.holds ∧
    section76Verdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and every condition of Abs. 1. -/
theorem holds_requires_all_elements (f : Section76Facts)
    (h : section76Verdict f = StatutoryVerdict.holds) :
    f.suedAsPossessor = true ∧ f.possessionClaimedUnder868 = true ∧
    f.indirectPossessorNamedWithNotice = true ∧ f.beforeMainHearing = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the defendant is not sued as possessor. -/
theorem silent_requires_not_sued (f : Section76Facts)
    (h : section76Verdict f = StatutoryVerdict.silent) :
    f.suedAsPossessor = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.ZpoS76
