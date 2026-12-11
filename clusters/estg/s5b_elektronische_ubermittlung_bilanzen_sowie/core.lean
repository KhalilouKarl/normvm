import NormVM.DeonticCore

-- EStG § 5b Abs. 2 (Verzicht auf die elektronische Übermittlung auf Antrag).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS5b

open NormVM.DeonticCore

/-- Conditions of EStG § 5b Abs. 2 Satz 1 as Boolean facts, with the Abs. 1 scope as trigger. -/
structure Section5bFacts where
  /-- Trigger: der Gewinn wird nach § 4 Abs. 1, § 5 oder § 5a ermittelt (Abs. 1 Satz 1). -/
  profitDetermined : Bool
  /-- Abs. 2 Satz 1: auf Antrag. -/
  requestFiled : Bool
  /-- Abs. 2 Satz 1: zur Vermeidung unbilliger Härten. -/
  hardshipAvoidance : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the Abs. 1 scope is not engaged;
    Holds only when the application and the hardship condition both hold;
    otherwise Negated. -/
def section5bVerdict (f : Section5bFacts) : StatutoryVerdict :=
  if f.profitDetermined then
    (if f.requestFiled && f.hardshipAvoidance then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Scope not engaged: no profit determined under § 4 Abs. 1, § 5 or § 5a. -/
def factsSilent : Section5bFacts :=
  { profitDetermined := false, requestFiled := false, hardshipAvoidance := false }

/-- Profit determined under the scope, application filed, hardship avoidance required. -/
def factsHolds : Section5bFacts :=
  { profitDetermined := true, requestFiled := true, hardshipAvoidance := true }

/-- Same as factsHolds, but no application has been filed. -/
def factsNoRequest : Section5bFacts :=
  { profitDetermined := true, requestFiled := false, hardshipAvoidance := true }

/-- Profit determined under the scope, but neither application nor hardship condition. -/
def factsMultiFail : Section5bFacts :=
  { profitDetermined := true, requestFiled := false, hardshipAvoidance := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section5bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section5bVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section5bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the application from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section5bVerdict factsHolds = StatutoryVerdict.holds ∧
    section5bVerdict factsNoRequest = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the application and the hardship condition. -/
theorem holds_requires_all_elements (f : Section5bFacts)
    (h : section5bVerdict f = StatutoryVerdict.holds) :
    f.profitDetermined = true ∧ f.requestFiled = true ∧ f.hardshipAvoidance = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the Abs. 1 scope is not engaged. -/
theorem silent_requires_no_scope (f : Section5bFacts)
    (h : section5bVerdict f = StatutoryVerdict.silent) :
    f.profitDetermined = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS5b
