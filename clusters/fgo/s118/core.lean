import NormVM.DeonticCore

-- FGO § 118 Abs. 3 Satz 1: scope of review after a procedural-defect revision.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FgoS118

open NormVM.DeonticCore

/-- Three Boolean conditions of FGO § 118 Abs. 3 Satz 1 about one revision. -/
structure Section118Facts where
  /-- E1: Die Revision wird auf Verfahrensmängel gestützt (trigger). -/
  proceduralGroundInvoked : Bool
  /-- E2: Eine der Voraussetzungen des § 115 Abs. 2 Nr. 1 liegt vor. -/
  section115Nr1Met : Bool
  /-- E3: Eine der Voraussetzungen des § 115 Abs. 2 Nr. 2 liegt vor. -/
  section115Nr2Met : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no procedural ground is invoked;
    Holds when a procedural ground is invoked and neither § 115 Abs. 2 requirement is present;
    otherwise Negated. -/
def section118Verdict (f : Section118Facts) : StatutoryVerdict :=
  if f.proceduralGroundInvoked then
    (if f.section115Nr1Met || f.section115Nr2Met
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

/-- No procedural ground invoked: Satz 1 is not engaged. -/
def factsSilent : Section118Facts :=
  { proceduralGroundInvoked := false, section115Nr1Met := false, section115Nr2Met := false }

/-- Procedural ground invoked, no § 115 Abs. 2 requirement present. -/
def factsHolds : Section118Facts :=
  { proceduralGroundInvoked := true, section115Nr1Met := false, section115Nr2Met := false }

/-- Procedural ground invoked, with a § 115 Abs. 2 Nr. 1 requirement present. -/
def factsNr1 : Section118Facts :=
  { proceduralGroundInvoked := true, section115Nr1Met := true, section115Nr2Met := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section118Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section118Verdict factsNr1 = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section118Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only E2 on the Holds vector turns Holds into Negated. -/
theorem boundary_witness :
    section118Verdict factsHolds = StatutoryVerdict.holds ∧
    section118Verdict factsNr1 = StatutoryVerdict.negated := by
  decide

/-- Holds forces E1 true and both § 115 Abs. 2 requirements false. -/
theorem holds_requires_all_elements (f : Section118Facts)
    (h : section118Verdict f = StatutoryVerdict.holds) :
    f.proceduralGroundInvoked = true ∧ f.section115Nr1Met = false ∧
    f.section115Nr2Met = false := by
  cases f with
  | mk p a b =>
    cases p <;> cases a <;> cases b <;> revert h <;> decide

/-- Silent is reached only when no procedural ground is invoked. -/
theorem silent_requires_no_procedural_ground (f : Section118Facts)
    (h : section118Verdict f = StatutoryVerdict.silent) :
    f.proceduralGroundInvoked = false := by
  cases f with
  | mk p a b =>
    cases p <;> cases a <;> cases b <;> revert h <;> decide

end NormVM.Clusters.FgoS118
