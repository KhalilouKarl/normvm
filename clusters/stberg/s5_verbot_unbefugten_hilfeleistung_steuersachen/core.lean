import NormVM.DeonticCore

-- StBerG § 5 Abs. 1 Satz 1 (unbefugte geschäftsmäßige Hilfe in Steuersachen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS5

open NormVM.DeonticCore

/-- Conditions of StBerG § 5 Abs. 1 Satz 1 as Boolean facts about one activity. -/
structure Section5Facts where
  /-- Trigger: Hilfe in Steuersachen wird geleistet. -/
  providesTaxHelp : Bool
  /-- Die Person gehört zu den nach den genannten Vorschriften Befugten. -/
  authorizedPerson : Bool
  /-- Die Hilfe wird geschäftsmäßig geleistet. -/
  geschaeftsmaessig : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no tax help is provided;
    Holds when tax help is provided by a person who is not authorized, on a commercial basis;
    otherwise Negated. -/
def section5Verdict (f : Section5Facts) : StatutoryVerdict :=
  if f.providesTaxHelp then
    (if !f.authorizedPerson && f.geschaeftsmaessig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No tax help is provided: § 5 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section5Facts :=
  { providesTaxHelp := false, authorizedPerson := false, geschaeftsmaessig := false }

/-- Unauthorized person providing tax help on a commercial basis (all conditions met). -/
def factsHolds : Section5Facts :=
  { providesTaxHelp := true, authorizedPerson := false, geschaeftsmaessig := true }

/-- Same as factsHolds, but the person is one of the authorized persons. -/
def factsAuthorized : Section5Facts :=
  { providesTaxHelp := true, authorizedPerson := true, geschaeftsmaessig := true }

/-- Tax help by an unauthorized person, but not on a commercial basis. -/
def factsNotCommercial : Section5Facts :=
  { providesTaxHelp := true, authorizedPerson := false, geschaeftsmaessig := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section5Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section5Verdict factsNotCommercial = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section5Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the authorized-person element from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section5Verdict factsHolds = StatutoryVerdict.holds ∧
    section5Verdict factsAuthorized = StatutoryVerdict.negated := by
  decide

/-- Holds forces tax help, the absence of authorization, and commercial basis. -/
theorem holds_requires_all_elements (f : Section5Facts)
    (h : section5Verdict f = StatutoryVerdict.holds) :
    f.providesTaxHelp = true ∧ f.authorizedPerson = false ∧
    f.geschaeftsmaessig = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no tax help is provided. -/
theorem silent_requires_no_tax_help (f : Section5Facts)
    (h : section5Verdict f = StatutoryVerdict.silent) :
    f.providesTaxHelp = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StbergS5
