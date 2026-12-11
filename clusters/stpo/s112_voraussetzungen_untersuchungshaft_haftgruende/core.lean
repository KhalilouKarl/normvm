import NormVM.DeonticCore

-- StPO § 112 Abs. 1 (Voraussetzungen der Untersuchungshaft): formal conditions and verdict.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StpoS112

open NormVM.DeonticCore

/-- The four modelled conditions of StPO § 112 Abs. 1 as Boolean facts about one proceeding. -/
structure Section112Facts where
  /-- Trigger: detention may be ordered against the suspect (Satz 1). -/
  againstSuspect : Bool
  /-- The suspect is urgently suspected of the offence (Satz 1). -/
  urgentSuspicion : Bool
  /-- A ground for detention exists (Satz 1, referring to Abs. 2). -/
  detentionGround : Bool
  /-- Detention is disproportionate to the matter and expected penalty (Satz 2). -/
  disproportionate : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when detention is not sought against a suspect;
    Holds only when urgent suspicion and a ground hold and the proportionality bar is not hit;
    otherwise Negated. -/
def section112Verdict (f : Section112Facts) : StatutoryVerdict :=
  if f.againstSuspect then
    (if f.urgentSuspicion && f.detentionGround && !f.disproportionate
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger absent: § 112 is not engaged. -/
def factsSilent : Section112Facts :=
  { againstSuspect := false, urgentSuspicion := false, detentionGround := false,
    disproportionate := false }

/-- Suspect present, urgent suspicion present, but no ground for detention. -/
def factsNoGround : Section112Facts :=
  { againstSuspect := true, urgentSuspicion := true, detentionGround := false,
    disproportionate := false }

/-- All conditions met, no disproportionality. -/
def factsHolds : Section112Facts :=
  { againstSuspect := true, urgentSuspicion := true, detentionGround := true,
    disproportionate := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section112Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: suspect and urgent suspicion, but no ground for detention. -/
theorem negated_witness : section112Verdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section112Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the detention ground moves the verdict from Holds to Negated. -/
theorem boundary_witness :
    section112Verdict factsHolds = StatutoryVerdict.holds ∧
    section112Verdict factsNoGround = StatutoryVerdict.negated ∧
    factsHolds.urgentSuspicion = factsNoGround.urgentSuspicion ∧
    factsHolds.againstSuspect = factsNoGround.againstSuspect ∧
    factsHolds.disproportionate = factsNoGround.disproportionate := by
  decide

/-- Holds forces the trigger, urgent suspicion and a detention ground, and excludes disproportionality. -/
theorem holds_requires_all_elements (f : Section112Facts)
    (h : section112Verdict f = StatutoryVerdict.holds) :
    f.againstSuspect = true ∧ f.urgentSuspicion = true ∧
    f.detentionGround = true ∧ f.disproportionate = false := by
  cases f with
  | mk a u d p =>
    cases a <;> cases u <;> cases d <;> cases p <;> revert h <;> decide

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_suspect (f : Section112Facts)
    (h : section112Verdict f = StatutoryVerdict.silent) :
    f.againstSuspect = false := by
  cases f with
  | mk a u d p =>
    cases a <;> cases u <;> cases d <;> cases p <;> revert h <;> decide

end NormVM.Clusters.StpoS112
