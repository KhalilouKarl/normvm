import NormVM.DeonticCore

-- AktG § 77 Abs. 2 (Geschäftsordnung des Vorstands): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS77

open NormVM.DeonticCore

/-- Conditions of AktG § 77 Abs. 2 as Boolean facts about one resolution of the Vorstand. -/
structure Section77Facts where
  /-- Trigger: Beschluss des Vorstands über die Geschäftsordnung. -/
  resolutionOnRules : Bool
  /-- Satz 3: der Beschluss wird einstimmig gefaßt. -/
  resolutionUnanimous : Bool
  /-- Satz 1 (wenn nicht): die Satzung überträgt den Erlaß dem Aufsichtsrat oder der Aufsichtsrat erläßt eine Geschäftsordnung. -/
  rulesCompetenceWithdrawn : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no resolution on the rules of procedure exists;
    Holds only when the resolution is unanimous and the competence is not withdrawn;
    otherwise Negated. -/
def section77Verdict (f : Section77Facts) : StatutoryVerdict :=
  if f.resolutionOnRules then
    (if f.resolutionUnanimous && !f.rulesCompetenceWithdrawn
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No resolution on the rules of procedure: § 77 Abs. 2 is not engaged. -/
def factsSilent : Section77Facts :=
  { resolutionOnRules := false, resolutionUnanimous := false, rulesCompetenceWithdrawn := false }

/-- Unanimous resolution, competence not withdrawn (all conditions met). -/
def factsHolds : Section77Facts :=
  { resolutionOnRules := true, resolutionUnanimous := true, rulesCompetenceWithdrawn := false }

/-- Same as factsHolds, but the competence is withdrawn (Aufsichtsrat). -/
def factsWithdrawn : Section77Facts :=
  { resolutionOnRules := true, resolutionUnanimous := true, rulesCompetenceWithdrawn := true }

/-- Resolution not unanimous and competence withdrawn (several conditions failing). -/
def factsMultiFail : Section77Facts :=
  { resolutionOnRules := true, resolutionUnanimous := false, rulesCompetenceWithdrawn := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section77Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section77Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section77Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the unanimity element from true to false turns Holds into Negated. -/
theorem boundary_witness :
    section77Verdict factsHolds = StatutoryVerdict.holds ∧
    section77Verdict { factsHolds with resolutionUnanimous := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2 and the absence of the withdrawal of competence. -/
theorem holds_requires_all_elements (f : Section77Facts)
    (h : section77Verdict f = StatutoryVerdict.holds) :
    f.resolutionOnRules = true ∧ f.resolutionUnanimous = true ∧
    f.rulesCompetenceWithdrawn = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no resolution on the rules of procedure exists. -/
theorem silent_requires_no_resolution (f : Section77Facts)
    (h : section77Verdict f = StatutoryVerdict.silent) :
    f.resolutionOnRules = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS77
