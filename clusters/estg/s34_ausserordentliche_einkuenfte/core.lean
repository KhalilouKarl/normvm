import NormVM.DeonticCore

-- EStG § 34 Abs. 3 Satz 1 und Satz 4 (ermäßigter Steuersatz für außerordentliche Einkünfte im Sinne des Abs. 2 Nr. 1): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS34

open NormVM.DeonticCore

/-- Conditions of EStG § 34 Abs. 3 Satz 1 and Satz 4 as Boolean facts about one taxpayer and one assessment period. -/
structure Section34Facts where
  /-- Trigger: in dem zu versteuernden Einkommen sind außerordentliche Einkünfte im Sinne des Absatzes 2 Nummer 1 enthalten. -/
  containsDisposalGain : Bool
  /-- Satz 1: auf Antrag. -/
  applicationFiled : Bool
  /-- Satz 1: der Steuerpflichtige hat das 55. Lebensjahr vollendet oder ist im sozialversicherungsrechtlichen Sinne dauernd berufsunfähig. -/
  age55OrDisability : Bool
  /-- Satz 4: die Ermäßigung ist vom Steuerpflichtigen im Leben noch nicht in Anspruch genommen worden. -/
  reliefNotUsedBefore : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no außerordentliche Einkünfte im Sinne des Absatzes 2 Nummer 1 are contained;
    Holds only when every condition holds; otherwise Negated. -/
def section34Verdict (f : Section34Facts) : StatutoryVerdict :=
  if f.containsDisposalGain then
    (if f.applicationFiled && f.age55OrDisability && f.reliefNotUsedBefore
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No disposal gain in the income: § 34 Abs. 3 is not engaged. -/
def factsSilent : Section34Facts :=
  { containsDisposalGain := false, applicationFiled := false, age55OrDisability := false,
    reliefNotUsedBefore := false }

/-- Disposal gain contained, application filed, age or disability condition met, relief not used before
    (all conditions met). -/
def factsHolds : Section34Facts :=
  { containsDisposalGain := true, applicationFiled := true, age55OrDisability := true,
    reliefNotUsedBefore := true }

/-- Same as factsHolds, but the relief has already been used once in the taxpayer's life. -/
def factsReliefUsed : Section34Facts :=
  { containsDisposalGain := true, applicationFiled := true, age55OrDisability := true,
    reliefNotUsedBefore := false }

/-- Disposal gain contained, but several conditions fail (no application, neither condition of age or disability,
    relief already used). -/
def factsMultiFail : Section34Facts :=
  { containsDisposalGain := true, applicationFiled := false, age55OrDisability := false,
    reliefNotUsedBefore := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section34Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section34Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section34Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the relief-used condition from unused to used turns Holds into Negated. -/
theorem boundary_witness :
    section34Verdict factsHolds = StatutoryVerdict.holds ∧
    section34Verdict factsReliefUsed = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1 and Satz 4. -/
theorem holds_requires_all_elements (f : Section34Facts)
    (h : section34Verdict f = StatutoryVerdict.holds) :
    f.containsDisposalGain = true ∧ f.applicationFiled = true ∧
    f.age55OrDisability = true ∧ f.reliefNotUsedBefore = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no außerordentliche Einkünfte im Sinne des Absatzes 2 Nummer 1 are contained. -/
theorem silent_requires_no_disposal_gain (f : Section34Facts)
    (h : section34Verdict f = StatutoryVerdict.silent) :
    f.containsDisposalGain = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.EstgS34
