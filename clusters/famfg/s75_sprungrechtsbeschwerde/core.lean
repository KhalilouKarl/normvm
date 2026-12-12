import NormVM.DeonticCore

-- FamFG § 75 Abs. 1 (Sprungrechtsbeschwerde): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS75

open NormVM.DeonticCore

/-- Conditions of FamFG § 75 Abs. 1 as Boolean facts about one first-instance decision. -/
structure Section75Facts where
  /-- Trigger: auf Antrag ist die Sprungrechtsbeschwerde beantragt. -/
  antragGestellt : Bool
  /-- Der im ersten Rechtszug erlassene Beschluss unterliegt ohne Zulassung der Beschwerde. -/
  decisionAppealableWithoutLeave : Bool
  /-- Nr. 1: die Beteiligten willigen in die Übergehung der Beschwerdeinstanz ein. -/
  partiesConsentBypass : Bool
  /-- Nr. 2: das Rechtsbeschwerdegericht lässt die Sprungrechtsbeschwerde zu. -/
  rechtsbeschwerdegerichtAdmits : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no application has been filed;
    Holds only when every condition of Abs. 1 holds; otherwise Negated. -/
def section75Verdict (f : Section75Facts) : StatutoryVerdict :=
  if f.antragGestellt then
    (if f.decisionAppealableWithoutLeave && f.partiesConsentBypass && f.rechtsbeschwerdegerichtAdmits
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application filed: § 75 Abs. 1 is not engaged. -/
def factsSilent : Section75Facts :=
  { antragGestellt := false, decisionAppealableWithoutLeave := false,
    partiesConsentBypass := false, rechtsbeschwerdegerichtAdmits := false }

/-- Application filed, decision appealable without leave, parties consent, court admits. -/
def factsHolds : Section75Facts :=
  { antragGestellt := true, decisionAppealableWithoutLeave := true,
    partiesConsentBypass := true, rechtsbeschwerdegerichtAdmits := true }

/-- Same as factsHolds, but the parties do not consent to the bypass. -/
def factsNoConsent : Section75Facts :=
  { antragGestellt := true, decisionAppealableWithoutLeave := true,
    partiesConsentBypass := false, rechtsbeschwerdegerichtAdmits := true }

/-- Application filed, but no consent and no admission by the court. -/
def factsMultiFail : Section75Facts :=
  { antragGestellt := true, decisionAppealableWithoutLeave := true,
    partiesConsentBypass := false, rechtsbeschwerdegerichtAdmits := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section75Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section75Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section75Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the consent of the parties from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section75Verdict factsHolds = StatutoryVerdict.holds ∧
    section75Verdict factsNoConsent = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1. -/
theorem holds_requires_all_elements (f : Section75Facts)
    (h : section75Verdict f = StatutoryVerdict.holds) :
    f.antragGestellt = true ∧ f.decisionAppealableWithoutLeave = true ∧
    f.partiesConsentBypass = true ∧ f.rechtsbeschwerdegerichtAdmits = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no application has been filed. -/
theorem silent_requires_no_application (f : Section75Facts)
    (h : section75Verdict f = StatutoryVerdict.silent) :
    f.antragGestellt = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.FamfgS75
