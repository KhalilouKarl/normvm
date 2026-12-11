import NormVM.DeonticCore

-- ZPO § 707 Abs. 1 Satz 2 (Einstellung der Zwangsvollstreckung ohne Sicherheitsleistung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS707

open NormVM.DeonticCore

/-- Conditions of ZPO § 707 Abs. 1 Satz 2 as Boolean facts about one request. -/
structure Section707Facts where
  /-- Trigger: die Einstellung der Zwangsvollstreckung erfolgt ohne Sicherheitsleistung. -/
  stayWithoutSecurity : Bool
  /-- Glaubhaft gemacht: der Schuldner ist zur Sicherheitsleistung nicht in der Lage. -/
  debtorUnableToProvideSecurity : Bool
  /-- Glaubhaft gemacht: die Vollstreckung würde einen nicht zu ersetzenden Nachteil bringen. -/
  enforcementIrreparableHarm : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the stay is not ordered without security;
    Holds only when both glaubhaft gemachten facts are present;
    otherwise Negated. -/
def section707Verdict (f : Section707Facts) : StatutoryVerdict :=
  if f.stayWithoutSecurity then
    (if f.debtorUnableToProvideSecurity && f.enforcementIrreparableHarm
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No stay without security: § 707 Abs. 1 Satz 2 is not engaged. -/
def factsSilent : Section707Facts :=
  { stayWithoutSecurity := false, debtorUnableToProvideSecurity := false,
    enforcementIrreparableHarm := false }

/-- Stay without security, both facts shown (all conditions met). -/
def factsHolds : Section707Facts :=
  { stayWithoutSecurity := true, debtorUnableToProvideSecurity := true,
    enforcementIrreparableHarm := true }

/-- Same as factsHolds, but the irreparable-harm fact is not shown. -/
def factsNoHarm : Section707Facts :=
  { stayWithoutSecurity := true, debtorUnableToProvideSecurity := true,
    enforcementIrreparableHarm := false }

/-- Stay without security, neither fact shown. -/
def factsNoneShown : Section707Facts :=
  { stayWithoutSecurity := true, debtorUnableToProvideSecurity := false,
    enforcementIrreparableHarm := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section707Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section707Verdict factsNoneShown = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section707Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the irreparable-harm fact from shown to not shown
    turns Holds into Negated. -/
theorem boundary_witness :
    section707Verdict factsHolds = StatutoryVerdict.holds ∧
    section707Verdict factsNoHarm = StatutoryVerdict.negated := by
  decide

/-- Holds forces the stay without security and both glaubhaft gemachten facts. -/
theorem holds_requires_all_elements (f : Section707Facts)
    (h : section707Verdict f = StatutoryVerdict.holds) :
    f.stayWithoutSecurity = true ∧ f.debtorUnableToProvideSecurity = true ∧
    f.enforcementIrreparableHarm = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the stay is not ordered without security. -/
theorem silent_requires_no_stay_without_security (f : Section707Facts)
    (h : section707Verdict f = StatutoryVerdict.silent) :
    f.stayWithoutSecurity = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS707
