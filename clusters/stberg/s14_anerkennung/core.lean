import NormVM.DeonticCore

-- StBerG § 14 Abs. 2 (Anerkennung eines Lohnsteuerhilfevereins): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS14

open NormVM.DeonticCore

/-- Trigger and the four conditions of StBerG § 14 Abs. 2 Satz 1 as Boolean facts. -/
structure Section14Facts where
  /-- Trigger (Abs. 1): die Anerkennung eines Lohnsteuerhilfevereins ist zu beurteilen. -/
  recognitionSought : Bool
  /-- Abs. 2 Nr. 1: der Verein ist im Vereinsregister eingetragen. -/
  registeredInRegister : Bool
  /-- Abs. 2 Nr. 2: die Satzung erfüllt die Voraussetzungen des § 18. -/
  statuteMeets18 : Bool
  /-- Abs. 2 Nr. 3: mindestens eine Beratungsstelle nach § 19 ist eingerichtet. -/
  adviceOfficeEstablished : Bool
  /-- Abs. 2 Nr. 4: Haftpflichtversicherung nach § 25 nachgewiesen oder vorläufige Deckungszusage. -/
  liabilityInsuranceProven : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when recognition is not to be assessed;
    Holds only when all four conditions of Abs. 2 Satz 1 hold; otherwise Negated. -/
def section14Verdict (f : Section14Facts) : StatutoryVerdict :=
  if f.recognitionSought then
    (if f.registeredInRegister && f.statuteMeets18 && f.adviceOfficeEstablished
        && f.liabilityInsuranceProven
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No recognition to be assessed: Abs. 2 is not engaged. -/
def factsSilent : Section14Facts :=
  { recognitionSought := false, registeredInRegister := false, statuteMeets18 := false,
    adviceOfficeEstablished := false, liabilityInsuranceProven := false }

/-- Recognition to be assessed and all four conditions met. -/
def factsHolds : Section14Facts :=
  { recognitionSought := true, registeredInRegister := true, statuteMeets18 := true,
    adviceOfficeEstablished := true, liabilityInsuranceProven := true }

/-- Same as factsHolds, but no proof of liability insurance and no provisional cover. -/
def factsInsuranceMissing : Section14Facts :=
  { recognitionSought := true, registeredInRegister := true, statuteMeets18 := true,
    adviceOfficeEstablished := true, liabilityInsuranceProven := false }

/-- Recognition to be assessed with several conditions failing. -/
def factsMultiFail : Section14Facts :=
  { recognitionSought := true, registeredInRegister := false, statuteMeets18 := false,
    adviceOfficeEstablished := false, liabilityInsuranceProven := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section14Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section14Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section14Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the liability-insurance condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section14Verdict factsHolds = StatutoryVerdict.holds ∧
    section14Verdict factsInsuranceMissing = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and every condition of Abs. 2 Satz 1. -/
theorem holds_requires_all_elements (f : Section14Facts)
    (h : section14Verdict f = StatutoryVerdict.holds) :
    f.recognitionSought = true ∧ f.registeredInRegister = true ∧
    f.statuteMeets18 = true ∧ f.adviceOfficeEstablished = true ∧
    f.liabilityInsuranceProven = true := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when recognition is not to be assessed. -/
theorem silent_requires_no_trigger (f : Section14Facts)
    (h : section14Verdict f = StatutoryVerdict.silent) :
    f.recognitionSought = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.StbergS14
