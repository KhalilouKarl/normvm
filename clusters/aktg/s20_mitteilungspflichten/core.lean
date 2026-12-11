import NormVM.DeonticCore

-- AktG § 20 Abs. 7 (Ruhen der Rechte aus mitteilungspflichtigen Aktien): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS20

open NormVM.DeonticCore

/-- Conditions of AktG § 20 Abs. 7 Satz 1 and Satz 2 as Boolean facts about one share holding. -/
structure Section20Facts where
  /-- Trigger: die Aktien gehören einem nach Abs. 1 oder 4 mitteilungspflichtigen Unternehmen. -/
  heldByDisclosureSubject : Bool
  /-- Satz 1: das Unternehmen erfüllt die Mitteilungspflicht nicht. -/
  disclosureDutyUnfulfilled : Bool
  /-- Satz 2: die Mitteilung wurde nicht vorsätzlich unterlassen und nachgeholt. -/
  exceptionLateDisclosure : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the shares do not belong to a disclosure subject;
    Holds when the duty is unfulfilled and the Satz 2 exception is absent;
    otherwise Negated. -/
def section20Verdict (f : Section20Facts) : StatutoryVerdict :=
  if f.heldByDisclosureSubject then
    (if f.disclosureDutyUnfulfilled && !f.exceptionLateDisclosure
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No disclosure-subject holding: Abs. 7 is not engaged. -/
def factsSilent : Section20Facts :=
  { heldByDisclosureSubject := false, disclosureDutyUnfulfilled := false,
    exceptionLateDisclosure := false }

/-- Disclosure subject, duty unfulfilled, no Satz 2 exception (all conditions met). -/
def factsHolds : Section20Facts :=
  { heldByDisclosureSubject := true, disclosureDutyUnfulfilled := true,
    exceptionLateDisclosure := false }

/-- Same as factsHolds, but the Satz 2 exception applies. -/
def factsExcluded : Section20Facts :=
  { heldByDisclosureSubject := true, disclosureDutyUnfulfilled := true,
    exceptionLateDisclosure := true }

/-- Disclosure subject, duty already fulfilled, Satz 2 exception present. -/
def factsMultiFail : Section20Facts :=
  { heldByDisclosureSubject := true, disclosureDutyUnfulfilled := false,
    exceptionLateDisclosure := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section20Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section20Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section20Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 2 exception from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section20Verdict factsHolds = StatutoryVerdict.holds ∧
    section20Verdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the unfulfilled duty and the absence of the Satz 2 exception. -/
theorem holds_requires_all_elements (f : Section20Facts)
    (h : section20Verdict f = StatutoryVerdict.holds) :
    f.heldByDisclosureSubject = true ∧ f.disclosureDutyUnfulfilled = true ∧
    f.exceptionLateDisclosure = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the shares do not belong to a disclosure subject. -/
theorem silent_requires_no_subject (f : Section20Facts)
    (h : section20Verdict f = StatutoryVerdict.silent) :
    f.heldByDisclosureSubject = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS20
