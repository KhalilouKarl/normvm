import NormVM.DeonticCore

-- EStG § 34f Abs. 1 (Steuerermäßigung bei erhöhten Absetzungen, Berlin): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS34f

open NormVM.DeonticCore

/-- Conditions of EStG § 34f Abs. 1 Satz 1 and Satz 2 as Boolean facts about one taxpayer. -/
structure Section34fFacts where
  /-- Trigger: der Steuerpflichtige nimmt erhöhte Absetzungen nach § 7b oder § 15 BerlinFG in Anspruch. -/
  erhoehteAbsetzungenBerlinfg : Bool
  /-- Satz 2 Nr. 1: das Objekt wird zu eigenen Wohnzwecken genutzt oder kann wegen des Arbeitsortwechsels nicht so genutzt werden. -/
  objektEigeneWohnzwecke : Bool
  /-- Satz 2 Nr. 2: die Kinder gehören zum Haushalt oder gehörten im Begünstigungszeitraum dazu, dauerhaft angelegt. -/
  kinderHaushaltDauerhaft : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the taxpayer does not claim the accelerated depreciation;
    Holds only when both Satz 2 conditions hold; otherwise Negated. -/
def section34fVerdict (f : Section34fFacts) : StatutoryVerdict :=
  if f.erhoehteAbsetzungenBerlinfg then
    (if f.objektEigeneWohnzwecke && f.kinderHaushaltDauerhaft
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No accelerated depreciation claimed: § 34f Abs. 1 is not engaged. -/
def factsSilent : Section34fFacts :=
  { erhoehteAbsetzungenBerlinfg := false, objektEigeneWohnzwecke := false,
    kinderHaushaltDauerhaft := false }

/-- Accelerated depreciation claimed, property used for own residential purposes, children
    in the household with lasting attachment: all conditions met. -/
def factsHolds : Section34fFacts :=
  { erhoehteAbsetzungenBerlinfg := true, objektEigeneWohnzwecke := true,
    kinderHaushaltDauerhaft := true }

/-- Same as factsHolds, but the Nr. 1 condition fails. -/
def factsObjektFails : Section34fFacts :=
  { erhoehteAbsetzungenBerlinfg := true, objektEigeneWohnzwecke := false,
    kinderHaushaltDauerhaft := true }

/-- Accelerated depreciation claimed, both Satz 2 conditions fail. -/
def factsMultiFail : Section34fFacts :=
  { erhoehteAbsetzungenBerlinfg := true, objektEigeneWohnzwecke := false,
    kinderHaushaltDauerhaft := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section34fVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section34fVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section34fVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Nr. 1 condition from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section34fVerdict factsHolds = StatutoryVerdict.holds ∧
    section34fVerdict factsObjektFails = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both Satz 2 conditions. -/
theorem holds_requires_all_elements (f : Section34fFacts)
    (h : section34fVerdict f = StatutoryVerdict.holds) :
    f.erhoehteAbsetzungenBerlinfg = true ∧ f.objektEigeneWohnzwecke = true ∧
    f.kinderHaushaltDauerhaft = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section34fFacts)
    (h : section34fVerdict f = StatutoryVerdict.silent) :
    f.erhoehteAbsetzungenBerlinfg = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS34f
