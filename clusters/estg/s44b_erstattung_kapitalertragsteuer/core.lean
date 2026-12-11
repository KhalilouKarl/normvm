import NormVM.DeonticCore

-- EStG § 44b Abs. 6 Satz 1 (Erstattung durch inländisches Institut): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS44b

open NormVM.DeonticCore

/-- Conditions of EStG § 44b Abs. 6 Satz 1 as Boolean facts about one payment of capital income. -/
structure Section44bFacts where
  /-- Trigger: Kapitalerträge werden durch ein verwahrendes inländisches Institut als Schuldner oder für Rechnung des Schuldners gezahlt. -/
  kapitalertragVonInlandsinstitutGezahlt : Bool
  /-- Nr. 1 bis 4: einer der dort genannten Nachweise liegt vor (bei Nr. 3 und 4 mit nicht möglicher (teilweiser) Abstandnahme). -/
  nachweisNr1bis4 : Bool
  /-- Erstattung innerhalb der Frist: bis zur Steuerbescheinigung, längstens bis zum 31. März des Folgejahres. -/
  fristEingehalten : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger fails; Holds only when the trigger holds and
    both the Nachweis alternative and the time window are satisfied; otherwise Negated. -/
def section44bVerdict (f : Section44bFacts) : StatutoryVerdict :=
  if f.kapitalertragVonInlandsinstitutGezahlt then
    (if f.nachweisNr1bis4 && f.fristEingehalten then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No payment by a domestic custodian institution: § 44b Abs. 6 Satz 1 is not engaged. -/
def factsSilent : Section44bFacts :=
  { kapitalertragVonInlandsinstitutGezahlt := false, nachweisNr1bis4 := false,
    fristEingehalten := false }

/-- Trigger holds, a Nachweis under Nr. 1 to 4 is presented, and the refund is within the window. -/
def factsHolds : Section44bFacts :=
  { kapitalertragVonInlandsinstitutGezahlt := true, nachweisNr1bis4 := true,
    fristEingehalten := true }

/-- Same as factsHolds, but no Nachweis under Nr. 1 to 4 is presented. -/
def factsNoNachweis : Section44bFacts :=
  { kapitalertragVonInlandsinstitutGezahlt := true, nachweisNr1bis4 := false,
    fristEingehalten := true }

/-- Trigger holds, but neither the Nachweis nor the time window is satisfied. -/
def factsMultiFail : Section44bFacts :=
  { kapitalertragVonInlandsinstitutGezahlt := true, nachweisNr1bis4 := false,
    fristEingehalten := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section44bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section44bVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section44bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Nachweis element from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section44bVerdict factsHolds = StatutoryVerdict.holds ∧
    section44bVerdict factsNoNachweis = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the Nachweis alternative and the time window. -/
theorem holds_requires_all_elements (f : Section44bFacts)
    (h : section44bVerdict f = StatutoryVerdict.holds) :
    f.kapitalertragVonInlandsinstitutGezahlt = true ∧ f.nachweisNr1bis4 = true ∧
    f.fristEingehalten = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section44bFacts)
    (h : section44bVerdict f = StatutoryVerdict.silent) :
    f.kapitalertragVonInlandsinstitutGezahlt = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS44b
