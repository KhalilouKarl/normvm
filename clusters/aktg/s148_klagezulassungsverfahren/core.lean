import NormVM.DeonticCore

-- AktG § 148 Abs. 1 (Klagezulassung für Aktionäre): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS148

open NormVM.DeonticCore

/-- Conditions of AktG § 148 Abs. 1 as Boolean facts about one admission application. -/
structure Section148Facts where
  /-- Trigger: Aktionäre mit dem Schwellenwert nach Satz 1 beantragen die Zulassung. -/
  applicationByQualifyingShareholders : Bool
  /-- Satz 2 Nr. 1: Erwerb der Aktien vor dem Kenntniszeitpunkt nachgewiesen. -/
  sharesAcquiredBeforeKnowledge : Bool
  /-- Satz 2 Nr. 2: vergebliche Aufforderung an die Gesellschaft nachgewiesen. -/
  priorDemandFailed : Bool
  /-- Satz 2 Nr. 3: Tatsachen rechtfertigen den Verdacht eines Schadens. -/
  suspicionOfDamage : Bool
  /-- Satz 2 Nr. 4: keine überwiegenden Gründe des Gesellschaftswohls entgegenstehen. -/
  noOverridingCompanyInterests : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no qualifying application is made (trigger fails);
    Holds only when every Satz 2 condition holds; otherwise Negated. -/
def section148Verdict (f : Section148Facts) : StatutoryVerdict :=
  if f.applicationByQualifyingShareholders then
    (if f.sharesAcquiredBeforeKnowledge && f.priorDemandFailed && f.suspicionOfDamage
        && f.noOverridingCompanyInterests
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No qualifying application: § 148 Abs. 1 is not engaged. -/
def factsSilent : Section148Facts :=
  { applicationByQualifyingShareholders := false, sharesAcquiredBeforeKnowledge := false,
    priorDemandFailed := false, suspicionOfDamage := false, noOverridingCompanyInterests := false }

/-- Qualifying application with all four Satz 2 conditions met. -/
def factsHolds : Section148Facts :=
  { applicationByQualifyingShareholders := true, sharesAcquiredBeforeKnowledge := true,
    priorDemandFailed := true, suspicionOfDamage := true, noOverridingCompanyInterests := true }

/-- Qualifying application where the Satz 2 conditions fail (only the trigger holds). -/
def factsMultiFail : Section148Facts :=
  { applicationByQualifyingShareholders := true, sharesAcquiredBeforeKnowledge := false,
    priorDemandFailed := false, suspicionOfDamage := false, noOverridingCompanyInterests := false }

/-- Same as factsHolds, but Nr. 1 (earlier acquisition of the shares) is not proven. -/
def factsNr1Missing : Section148Facts :=
  { applicationByQualifyingShareholders := true, sharesAcquiredBeforeKnowledge := false,
    priorDemandFailed := true, suspicionOfDamage := true, noOverridingCompanyInterests := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section148Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section148Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section148Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Satz 2 Nr. 1 from proven to not proven turns Holds into Negated. -/
theorem boundary_witness :
    section148Verdict factsHolds = StatutoryVerdict.holds ∧
    section148Verdict factsNr1Missing = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and every Satz 2 condition. -/
theorem holds_requires_all_elements (f : Section148Facts)
    (h : section148Verdict f = StatutoryVerdict.holds) :
    f.applicationByQualifyingShareholders = true ∧ f.sharesAcquiredBeforeKnowledge = true ∧
    f.priorDemandFailed = true ∧ f.suspicionOfDamage = true ∧
    f.noOverridingCompanyInterests = true := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no qualifying application is made. -/
theorem silent_requires_no_application (f : Section148Facts)
    (h : section148Verdict f = StatutoryVerdict.silent) :
    f.applicationByQualifyingShareholders = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.AktgS148
