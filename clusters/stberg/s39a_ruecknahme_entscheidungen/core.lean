import NormVM.DeonticCore

-- StBerG § 39a Abs. 1 Satz 1 (Rücknahme der Zulassung zur Prüfung oder Befreiung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS39a

open NormVM.DeonticCore

/-- Conditions of StBerG § 39a Abs. 1 Satz 1 as Boolean facts about one decision. -/
structure Section39aFacts where
  /-- Trigger: eine Zulassung zur Prüfung oder eine Befreiung von der Prüfung liegt vor. -/
  admissionOrExemptionGranted : Bool
  /-- Nr. 1: durch unlautere Mittel erwirkt. -/
  obtainedByUnlautereMittel : Bool
  /-- Nr. 2: durch in wesentlicher Beziehung unrichtige oder unvollständige Angaben erwirkt. -/
  obtainedByUnrichtigeAngaben : Bool
  /-- Nr. 3: Rechtswidrigkeit bekannt oder infolge grober Fahrlässigkeit nicht bekannt. -/
  unlawfulnessKnownOrNegligent : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no admission or exemption is present;
    Holds only when at least one of the grounds Nr. 1 to Nr. 3 is present;
    otherwise Negated. -/
def section39aVerdict (f : Section39aFacts) : StatutoryVerdict :=
  if f.admissionOrExemptionGranted then
    (if f.obtainedByUnlautereMittel || f.obtainedByUnrichtigeAngaben || f.unlawfulnessKnownOrNegligent
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No admission or exemption: § 39a Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section39aFacts :=
  { admissionOrExemptionGranted := false, obtainedByUnlautereMittel := false,
    obtainedByUnrichtigeAngaben := false, unlawfulnessKnownOrNegligent := false }

/-- Admission obtained by unfair means (Nr. 1). -/
def factsHolds : Section39aFacts :=
  { admissionOrExemptionGranted := true, obtainedByUnlautereMittel := true,
    obtainedByUnrichtigeAngaben := false, unlawfulnessKnownOrNegligent := false }

/-- Admission present, no ground Nr. 1 to Nr. 3 holds. -/
def factsNoGround : Section39aFacts :=
  { admissionOrExemptionGranted := true, obtainedByUnlautereMittel := false,
    obtainedByUnrichtigeAngaben := false, unlawfulnessKnownOrNegligent := false }

/-- Admission present, all three grounds hold. -/
def factsAllGrounds : Section39aFacts :=
  { admissionOrExemptionGranted := true, obtainedByUnlautereMittel := true,
    obtainedByUnrichtigeAngaben := true, unlawfulnessKnownOrNegligent := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section39aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section39aVerdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section39aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: removing the only ground Nr. 1 turns Holds into Negated. -/
theorem boundary_witness :
    section39aVerdict factsHolds = StatutoryVerdict.holds ∧
    section39aVerdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the grounds Nr. 1 to Nr. 3. -/
theorem holds_requires_trigger_and_ground (f : Section39aFacts)
    (h : section39aVerdict f = StatutoryVerdict.holds) :
    f.admissionOrExemptionGranted = true ∧
    (f.obtainedByUnlautereMittel = true ∨ f.obtainedByUnrichtigeAngaben = true ∨
     f.unlawfulnessKnownOrNegligent = true) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no admission or exemption is present. -/
theorem silent_requires_no_trigger (f : Section39aFacts)
    (h : section39aVerdict f = StatutoryVerdict.silent) :
    f.admissionOrExemptionGranted = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.StbergS39a
