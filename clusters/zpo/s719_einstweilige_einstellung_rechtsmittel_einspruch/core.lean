import NormVM.DeonticCore

-- ZPO § 719 Abs. 2 (einstweilige Einstellung der Zwangsvollstreckung bei Revision): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS719

open NormVM.DeonticCore

/-- Conditions of ZPO § 719 Abs. 2 as Boolean facts about one revision. -/
structure Section719Facts where
  /-- Trigger: Revision gegen ein für vorläufig vollstreckbar erklärtes Urteil ist eingelegt. -/
  revisionFiled : Bool
  /-- Die Einstellung wird auf Antrag angeordnet. -/
  applicationMade : Bool
  /-- Die Vollstreckung würde dem Schuldner einen nicht zu ersetzenden Nachteil bringen. -/
  irreparableDisadvantage : Bool
  /-- Ein überwiegendes Interesse des Gläubigers steht entgegen. -/
  overridingCreditorInterest : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no revision is filed; Holds only when the application,
    the irreparable disadvantage are present and no overriding creditor interest opposes;
    otherwise Negated. -/
def section719Verdict (f : Section719Facts) : StatutoryVerdict :=
  if f.revisionFiled then
    (if f.applicationMade && f.irreparableDisadvantage && !f.overridingCreditorInterest
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No revision filed: § 719 Abs. 2 is not engaged. -/
def factsSilent : Section719Facts :=
  { revisionFiled := false, applicationMade := false, irreparableDisadvantage := false,
    overridingCreditorInterest := false }

/-- Revision filed, application made, irreparable disadvantage, no overriding creditor interest. -/
def factsHolds : Section719Facts :=
  { revisionFiled := true, applicationMade := true, irreparableDisadvantage := true,
    overridingCreditorInterest := false }

/-- Same as factsHolds, but an overriding creditor interest opposes the stay. -/
def factsOverriding : Section719Facts :=
  { revisionFiled := true, applicationMade := true, irreparableDisadvantage := true,
    overridingCreditorInterest := true }

/-- Revision filed, but no application and no irreparable disadvantage, and an overriding
    creditor interest. -/
def factsMultiFail : Section719Facts :=
  { revisionFiled := true, applicationMade := false, irreparableDisadvantage := false,
    overridingCreditorInterest := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section719Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section719Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section719Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the overriding creditor interest from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section719Verdict factsHolds = StatutoryVerdict.holds ∧
    section719Verdict factsOverriding = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2 and the absence of an overriding creditor interest. -/
theorem holds_requires_all_elements (f : Section719Facts)
    (h : section719Verdict f = StatutoryVerdict.holds) :
    f.revisionFiled = true ∧ f.applicationMade = true ∧
    f.irreparableDisadvantage = true ∧ f.overridingCreditorInterest = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no revision is filed. -/
theorem silent_requires_no_revision (f : Section719Facts)
    (h : section719Verdict f = StatutoryVerdict.silent) :
    f.revisionFiled = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.ZpoS719
