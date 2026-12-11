import NormVM.DeonticCore

-- EStG § 48b Abs. 1 Satz 1 (Freistellungsbescheinigung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS48b

open NormVM.DeonticCore

/-- Conditions of EStG § 48b Abs. 1 Satz 1 as Boolean facts about one request. -/
structure Section48bFacts where
  /-- Trigger: auf Antrag des Leistenden. -/
  applicationFiled : Bool
  /-- Der zu sichernde Steueranspruch erscheint nicht gefährdet. -/
  claimNotEndangered : Bool
  /-- Ein inländischer Empfangsbevollmächtigter ist bestellt. -/
  domesticAgentAppointed : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no application was filed;
    Holds only when the claim is not endangered and a domestic agent is appointed;
    otherwise Negated. -/
def section48bVerdict (f : Section48bFacts) : StatutoryVerdict :=
  if f.applicationFiled then
    (if f.claimNotEndangered && f.domesticAgentAppointed
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application filed: § 48b Abs. 1 is not engaged. -/
def factsSilent : Section48bFacts :=
  { applicationFiled := false, claimNotEndangered := false, domesticAgentAppointed := false }

/-- Application filed, claim not endangered, domestic agent appointed (all conditions met). -/
def factsHolds : Section48bFacts :=
  { applicationFiled := true, claimNotEndangered := true, domesticAgentAppointed := true }

/-- Same as factsHolds, but no domestic agent is appointed. -/
def factsNoAgent : Section48bFacts :=
  { applicationFiled := true, claimNotEndangered := true, domesticAgentAppointed := false }

/-- Application filed, but the claim is endangered and no domestic agent is appointed. -/
def factsMultiFail : Section48bFacts :=
  { applicationFiled := true, claimNotEndangered := false, domesticAgentAppointed := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section48bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section48bVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section48bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the domestic agent condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section48bVerdict factsHolds = StatutoryVerdict.holds ∧
    section48bVerdict factsNoAgent = StatutoryVerdict.negated := by
  decide

/-- Holds forces the application, the non-endangered claim and the domestic agent. -/
theorem holds_requires_all_elements (f : Section48bFacts)
    (h : section48bVerdict f = StatutoryVerdict.holds) :
    f.applicationFiled = true ∧ f.claimNotEndangered = true ∧
    f.domesticAgentAppointed = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no application was filed. -/
theorem silent_requires_no_application (f : Section48bFacts)
    (h : section48bVerdict f = StatutoryVerdict.silent) :
    f.applicationFiled = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS48b
