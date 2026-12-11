import NormVM.DeonticCore

-- FamFG § 141 (Rücknahme des Scheidungsantrags): formal conditions of the withdrawal
-- extension to the Folgesachen and its two exception clauses.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS141

open NormVM.DeonticCore

/-- Conditions of FamFG § 141 as Boolean facts about one Folgesache. -/
structure Section141Facts where
  /-- Trigger: ein Scheidungsantrag wird zurückgenommen. -/
  scheidungsantragZurueckgenommen : Bool
  /-- Ausnahme: die Folgesache betrifft die Übertragung der elterlichen Sorge wegen Gefährdung des Kindeswohls. -/
  folgesacheKindeswohlSorgerecht : Bool
  /-- Ausnahme: ein Beteiligter hat vor Wirksamwerden der Rücknahme ausdrücklich erklärt, die Folgesache fortführen zu wollen. -/
  folgesacheFortfuehrungErklaert : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Scheidungsantrag is withdrawn;
    Holds only when the withdrawal is present and neither exception applies;
    otherwise Negated. -/
def section141Verdict (f : Section141Facts) : StatutoryVerdict :=
  if f.scheidungsantragZurueckgenommen then
    (if !f.folgesacheKindeswohlSorgerecht && !f.folgesacheFortfuehrungErklaert
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No withdrawal: § 141 is not engaged (both exception facts present, to show they are irrelevant). -/
def factsSilent : Section141Facts :=
  { scheidungsantragZurueckgenommen := false, folgesacheKindeswohlSorgerecht := true,
    folgesacheFortfuehrungErklaert := true }

/-- Withdrawal, no exception: the effects extend to the Folgesache. -/
def factsHolds : Section141Facts :=
  { scheidungsantragZurueckgenommen := true, folgesacheKindeswohlSorgerecht := false,
    folgesacheFortfuehrungErklaert := false }

/-- Withdrawal, both exceptions present. -/
def factsMultiFail : Section141Facts :=
  { scheidungsantragZurueckgenommen := true, folgesacheKindeswohlSorgerecht := true,
    folgesacheFortfuehrungErklaert := true }

/-- Withdrawal, only the Fortführung declaration is present. -/
def factsExcludedB : Section141Facts :=
  { scheidungsantragZurueckgenommen := true, folgesacheKindeswohlSorgerecht := false,
    folgesacheFortfuehrungErklaert := true }

/-- No withdrawal and no exception: the trigger flip of factsHolds. -/
def factsNoWithdrawal : Section141Facts :=
  { scheidungsantragZurueckgenommen := false, folgesacheKindeswohlSorgerecht := false,
    folgesacheFortfuehrungErklaert := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section141Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section141Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section141Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Fortführung declaration from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section141Verdict factsHolds = StatutoryVerdict.holds ∧
    section141Verdict factsExcludedB = StatutoryVerdict.negated := by
  decide

/-- Trigger boundary: flipping only the withdrawal from present to absent
    turns Holds into Silent. -/
theorem trigger_boundary_witness :
    section141Verdict factsHolds = StatutoryVerdict.holds ∧
    section141Verdict factsNoWithdrawal = StatutoryVerdict.silent := by
  decide

/-- Holds forces the withdrawal and the absence of both exception clauses. -/
theorem holds_requires_all_elements (f : Section141Facts)
    (h : section141Verdict f = StatutoryVerdict.holds) :
    f.scheidungsantragZurueckgenommen = true ∧
    f.folgesacheKindeswohlSorgerecht = false ∧
    f.folgesacheFortfuehrungErklaert = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no Scheidungsantrag is withdrawn. -/
theorem silent_requires_no_withdrawal (f : Section141Facts)
    (h : section141Verdict f = StatutoryVerdict.silent) :
    f.scheidungsantragZurueckgenommen = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS141
