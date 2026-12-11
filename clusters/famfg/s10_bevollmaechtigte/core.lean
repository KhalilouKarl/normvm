import NormVM.DeonticCore

-- FamFG § 10 Abs. 2 Satz 2 Nr. 2 (Bevollmächtigte, soweit keine Vertretung durch Rechtsanwälte geboten ist): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS10

open NormVM.DeonticCore

/-- Conditions of FamFG § 10 Abs. 2 Satz 2 Nr. 2 as Boolean facts about one representation. -/
structure Section10Facts where
  /-- Trigger: soweit eine Vertretung durch Rechtsanwälte nicht geboten ist. -/
  representationByLawyerNotRequired : Bool
  /-- Nr. 2: volljährige Familienangehörige, Personen mit Befähigung zum Richteramt oder die Beteiligten. -/
  representativeIsListedPerson : Bool
  /-- Nr. 2: die Vertretung steht nicht im Zusammenhang mit einer entgeltlichen Tätigkeit. -/
  representationNotPaidActivity : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when lawyer representation is required (rule not engaged);
    Holds only when the representative is a listed person and the representation is not paid;
    otherwise Negated. -/
def section10Verdict (f : Section10Facts) : StatutoryVerdict :=
  if f.representationByLawyerNotRequired then
    (if f.representativeIsListedPerson && f.representationNotPaidActivity
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Lawyer representation is required: Abs. 2 Satz 2 is not engaged. -/
def factsSilent : Section10Facts :=
  { representationByLawyerNotRequired := false, representativeIsListedPerson := false,
    representationNotPaidActivity := false }

/-- Lawyer representation not required, listed person, unpaid representation (all conditions met). -/
def factsHolds : Section10Facts :=
  { representationByLawyerNotRequired := true, representativeIsListedPerson := true,
    representationNotPaidActivity := true }

/-- Same as factsHolds, but the representative is not a listed person. -/
def factsNotListed : Section10Facts :=
  { representationByLawyerNotRequired := true, representativeIsListedPerson := false,
    representationNotPaidActivity := true }

/-- Several conditions failing: not a listed person and paid representation. -/
def factsMultiFail : Section10Facts :=
  { representationByLawyerNotRequired := true, representativeIsListedPerson := false,
    representationNotPaidActivity := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section10Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section10Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section10Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the listed-person condition from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section10Verdict factsHolds = StatutoryVerdict.holds ∧
    section10Verdict factsNotListed = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both Nr. 2 conditions. -/
theorem holds_requires_all_elements (f : Section10Facts)
    (h : section10Verdict f = StatutoryVerdict.holds) :
    f.representationByLawyerNotRequired = true ∧ f.representativeIsListedPerson = true ∧
    f.representationNotPaidActivity = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when lawyer representation is required (trigger fails). -/
theorem silent_requires_trigger_absent (f : Section10Facts)
    (h : section10Verdict f = StatutoryVerdict.silent) :
    f.representationByLawyerNotRequired = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS10
