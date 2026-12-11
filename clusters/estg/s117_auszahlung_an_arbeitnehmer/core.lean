import NormVM.DeonticCore

-- EStG § 117 Abs. 1 (Energiepreispauschale für Arbeitnehmer): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS117

open NormVM.DeonticCore

/-- Conditions of EStG § 117 Abs. 1 Satz 1 to 3 as Boolean facts about one employee. -/
structure Section117Facts where
  /-- Trigger: am 1. September 2022 in einem gegenwärtigen ersten Dienstverhältnis stehen. -/
  firstEmploymentOnReferenceDate : Bool
  /-- Satz 1 Nr. 2 und Satz 3: Steuerklasse 1 bis 5, oder pauschal besteuerter Arbeitslohn
      nach § 40a Abs. 2 mit schriftlicher Bestätigung. -/
  qualifyingWageTaxStatus : Bool
  /-- Satz 2: der Arbeitgeber gibt eine Lohnsteuer-Anmeldung ab. -/
  lohnsteuerAnmeldungFiled : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the first-employment trigger fails;
    Holds only when the wage-tax status qualifies and the employer files the Lohnsteuer-Anmeldung;
    otherwise Negated. -/
def section117Verdict (f : Section117Facts) : StatutoryVerdict :=
  if f.firstEmploymentOnReferenceDate then
    (if f.qualifyingWageTaxStatus && f.lohnsteuerAnmeldungFiled
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No first employment on the reference date: § 117 Abs. 1 is not engaged. -/
def factsSilent : Section117Facts :=
  { firstEmploymentOnReferenceDate := false, qualifyingWageTaxStatus := false,
    lohnsteuerAnmeldungFiled := false }

/-- First employment, qualifying wage-tax status, and a Lohnsteuer-Anmeldung filed (all conditions met). -/
def factsHolds : Section117Facts :=
  { firstEmploymentOnReferenceDate := true, qualifyingWageTaxStatus := true,
    lohnsteuerAnmeldungFiled := true }

/-- Same as factsHolds, but the wage-tax status does not qualify. -/
def factsQualifyingAbsent : Section117Facts :=
  { firstEmploymentOnReferenceDate := true, qualifyingWageTaxStatus := false,
    lohnsteuerAnmeldungFiled := true }

/-- First employment, but neither qualifying status nor a filed Lohnsteuer-Anmeldung. -/
def factsMultiFail : Section117Facts :=
  { firstEmploymentOnReferenceDate := true, qualifyingWageTaxStatus := false,
    lohnsteuerAnmeldungFiled := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section117Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section117Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section117Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the wage-tax status from qualifying to non-qualifying turns Holds into Negated. -/
theorem boundary_witness :
    section117Verdict factsHolds = StatutoryVerdict.holds ∧
    section117Verdict factsQualifyingAbsent = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1 to 3. -/
theorem holds_requires_all_elements (f : Section117Facts)
    (h : section117Verdict f = StatutoryVerdict.holds) :
    f.firstEmploymentOnReferenceDate = true ∧ f.qualifyingWageTaxStatus = true ∧
    f.lohnsteuerAnmeldungFiled = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the first-employment trigger fails. -/
theorem silent_requires_no_first_employment (f : Section117Facts)
    (h : section117Verdict f = StatutoryVerdict.silent) :
    f.firstEmploymentOnReferenceDate = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS117
