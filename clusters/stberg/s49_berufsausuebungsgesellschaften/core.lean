import NormVM.DeonticCore

-- StBerG § 49 Abs. 2 (Rechtsformen von Berufsausübungsgesellschaften): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS49

open NormVM.DeonticCore

/-- Conditions of StBerG § 49 Abs. 2 as Boolean facts about one company. -/
structure Section49Facts where
  /-- Trigger: Berufsausübungsgesellschaft zur gemeinschaftlichen Berufsausübung in der Bundesrepublik Deutschland. -/
  jointPracticeInGermany : Bool
  /-- Nr. 1: Gesellschaft nach deutschem Recht einschließlich der Handelsgesellschaften. -/
  formGermanLaw : Bool
  /-- Nr. 2: Europäische Gesellschaft. -/
  formEuropeanCompany : Bool
  /-- Nr. 3: Gesellschaft, die zulässig ist nach dem Recht eines Mitgliedstaats der EU oder eines EWR-Vertragsstaats. -/
  formEuEeaStateLaw : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the company is not a Berufsausübungsgesellschaft for joint
    practice in Germany; Holds when at least one listed legal form applies; otherwise Negated. -/
def section49Verdict (f : Section49Facts) : StatutoryVerdict :=
  if f.jointPracticeInGermany then
    (if f.formGermanLaw || f.formEuropeanCompany || f.formEuEeaStateLaw
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not engaged: no joint professional practice company in Germany. -/
def factsSilent : Section49Facts :=
  { jointPracticeInGermany := false, formGermanLaw := false, formEuropeanCompany := false,
    formEuEeaStateLaw := false }

/-- Joint practice company in Germany with a German-law legal form (Nr. 1). -/
def factsHolds : Section49Facts :=
  { jointPracticeInGermany := true, formGermanLaw := true, formEuropeanCompany := false,
    formEuEeaStateLaw := false }

/-- Same company as factsHolds, but without a listed legal form. -/
def factsNoForm : Section49Facts :=
  { jointPracticeInGermany := true, formGermanLaw := false, formEuropeanCompany := false,
    formEuEeaStateLaw := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section49Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section49Verdict factsNoForm = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section49Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Nr. 1 legal form from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section49Verdict factsHolds = StatutoryVerdict.holds ∧
    section49Verdict factsNoForm = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the three listed legal forms. -/
theorem holds_requires_trigger_and_form (f : Section49Facts)
    (h : section49Verdict f = StatutoryVerdict.holds) :
    f.jointPracticeInGermany = true ∧
    (f.formGermanLaw = true ∨ f.formEuropeanCompany = true ∨ f.formEuEeaStateLaw = true) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section49Facts)
    (h : section49Verdict f = StatutoryVerdict.silent) :
    f.jointPracticeInGermany = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.StbergS49
