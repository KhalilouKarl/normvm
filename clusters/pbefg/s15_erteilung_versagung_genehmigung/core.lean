import NormVM.DeonticCore

-- PBefG § 15 Abs. 1 Satz 2 bis 5 (Entscheidungsfrist und Genehmigungsfiktion): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.PbefgS15

open NormVM.DeonticCore

/-- The three condition elements of PBefG § 15 Abs. 1 as Boolean facts about one case. -/
structure Pbefg15Facts where
  /-- Trigger: Antrag ist bei der Genehmigungsbehörde eingegangen (Beginn der Entscheidungsfrist). -/
  antragEingegangen : Bool
  /-- Die Frist von 3 Monaten nach Eingang, gegebenenfalls verlängert durch Zwischenbescheid, ist abgelaufen. -/
  entscheidungsfristAbgelaufen : Bool
  /-- Die Genehmigung wurde nicht innerhalb der Frist versagt. -/
  nichtInnerhalbFristVersagt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three conditions hold;
    otherwise Negated. -/
def pbefg15Verdict (f : Pbefg15Facts) : StatutoryVerdict :=
  if f.antragEingegangen then
    (if f.entscheidungsfristAbgelaufen && f.nichtInnerhalbFristVersagt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application received: the rule is not engaged. -/
def factsSilent : Pbefg15Facts :=
  { antragEingegangen := false, entscheidungsfristAbgelaufen := false,
    nichtInnerhalbFristVersagt := false }

/-- Application received, but the decision period has not yet expired. -/
def factsFristOffen : Pbefg15Facts :=
  { antragEingegangen := true, entscheidungsfristAbgelaufen := false,
    nichtInnerhalbFristVersagt := true }

/-- Application received, period expired, no refusal within the period: all conditions met. -/
def factsHolds : Pbefg15Facts :=
  { antragEingegangen := true, entscheidungsfristAbgelaufen := true,
    nichtInnerhalbFristVersagt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : pbefg15Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: decision period not yet expired. -/
theorem negated_witness : pbefg15Verdict factsFristOffen = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : pbefg15Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the period element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    pbefg15Verdict factsHolds = StatutoryVerdict.holds ∧
    pbefg15Verdict { factsHolds with entscheidungsfristAbgelaufen := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element, including the refusal condition. -/
theorem holds_requires_all_elements (f : Pbefg15Facts)
    (h : pbefg15Verdict f = StatutoryVerdict.holds) :
    f.antragEingegangen = true ∧ f.entscheidungsfristAbgelaufen = true ∧
    f.nichtInnerhalbFristVersagt = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.PbefgS15
