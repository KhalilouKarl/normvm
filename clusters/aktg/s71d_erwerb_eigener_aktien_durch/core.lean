import NormVM.DeonticCore

-- AktG § 71d Satz 1 (Erwerb und Besitz durch einen im eigenen Namen, jedoch für Rechnung
-- der Gesellschaft handelnden Dritten): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS71d

open NormVM.DeonticCore

/-- Conditions of AktG § 71d Satz 1 as Boolean facts about one acquisition or holding. -/
structure Section71dFacts where
  /-- Trigger: der Dritte erwirbt oder besitzt Aktien der Gesellschaft. -/
  acquiresOrPossesses : Bool
  /-- Der Dritte handelt im eigenen Namen, jedoch für Rechnung der Gesellschaft. -/
  actsForCompanyAccount : Bool
  /-- Der Erwerb oder Besitz wäre der Gesellschaft nach § 71 Abs. 1 Nr. 1 bis 5, 7 und 8
      und Abs. 2 gestattet. -/
  permittedUnder71 : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no acquisition or holding takes place;
    Holds only when the third party acts for the company's account and the acquisition
    or holding would be permitted to the company; otherwise Negated. -/
def section71dVerdict (f : Section71dFacts) : StatutoryVerdict :=
  if f.acquiresOrPossesses then
    (if f.actsForCompanyAccount && f.permittedUnder71
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No acquisition or holding: § 71d Satz 1 is not engaged. -/
def factsSilent : Section71dFacts :=
  { acquiresOrPossesses := false, actsForCompanyAccount := false, permittedUnder71 := false }

/-- Acquisition for the company's account within the permitted scope (all conditions met). -/
def factsHolds : Section71dFacts :=
  { acquiresOrPossesses := true, actsForCompanyAccount := true, permittedUnder71 := true }

/-- Same as factsHolds, but the acquisition would not be permitted to the company. -/
def factsNotPermitted : Section71dFacts :=
  { acquiresOrPossesses := true, actsForCompanyAccount := true, permittedUnder71 := false }

/-- Acquisition in own name without the company's account and without permission. -/
def factsMultiFail : Section71dFacts :=
  { acquiresOrPossesses := true, actsForCompanyAccount := false, permittedUnder71 := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section71dVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section71dVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section71dVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the permission element from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section71dVerdict factsHolds = StatutoryVerdict.holds ∧
    section71dVerdict factsNotPermitted = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1. -/
theorem holds_requires_all_elements (f : Section71dFacts)
    (h : section71dVerdict f = StatutoryVerdict.holds) :
    f.acquiresOrPossesses = true ∧ f.actsForCompanyAccount = true ∧
    f.permittedUnder71 = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no acquisition or holding takes place. -/
theorem silent_requires_no_acquisition (f : Section71dFacts)
    (h : section71dVerdict f = StatutoryVerdict.silent) :
    f.acquiresOrPossesses = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS71d
