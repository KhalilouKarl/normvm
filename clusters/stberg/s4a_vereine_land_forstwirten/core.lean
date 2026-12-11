import NormVM.DeonticCore

-- StBerG § 4a Abs. 1 and Abs. 2 (Hilfeleistung in Steuersachen durch Vereine von Land- und Forstwirten): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS4a

open NormVM.DeonticCore

/-- Conditions of StBerG § 4a Abs. 1 and Abs. 2 as Boolean facts about one association. -/
structure Section4aFacts where
  /-- Trigger: die Hilfeleistung in Steuersachen gehört zur satzungsmäßigen Aufgabe des Vereins. -/
  taxHelpIsStatutoryTask : Bool
  /-- Satz 1 Nr. 1: die Hilfe wird für Mitglieder geleistet (Satz 2 gleichgestellte Personen eingeschlossen). -/
  helpForMembers : Bool
  /-- Satz 1 Nr. 2: die Hilfe wird im Rahmen des satzungsmäßigen Aufgabenbereichs geleistet. -/
  helpWithinStatutoryScope : Bool
  /-- Satz 1 Nr. 3: die Hilfe wird durch eine Person nach § 44 Abs. 1 oder 3 geleistet. -/
  providedByLicensedPerson : Bool
  /-- Abs. 2: Einkünfte aus Gewerbebetrieb oder selbständiger Arbeit sind zu ermitteln, keine übliche Nebeneinkünfte. -/
  excludedBusinessOrFreelanceIncome : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the association has no such statutory task;
    Holds only when every condition of Abs. 1 holds and the Abs. 2 exclusion is absent;
    otherwise Negated. -/
def section4aVerdict (f : Section4aFacts) : StatutoryVerdict :=
  if f.taxHelpIsStatutoryTask then
    (if f.helpForMembers && f.helpWithinStatutoryScope && f.providedByLicensedPerson
        && !f.excludedBusinessOrFreelanceIncome
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No statutory tax-help task: § 4a is not engaged. -/
def factsSilent : Section4aFacts :=
  { taxHelpIsStatutoryTask := false, helpForMembers := false, helpWithinStatutoryScope := false,
    providedByLicensedPerson := false, excludedBusinessOrFreelanceIncome := false }

/-- Statutory task present and all Abs. 1 conditions met, no Abs. 2 exclusion. -/
def factsHolds : Section4aFacts :=
  { taxHelpIsStatutoryTask := true, helpForMembers := true, helpWithinStatutoryScope := true,
    providedByLicensedPerson := true, excludedBusinessOrFreelanceIncome := false }

/-- Same as factsHolds, but the Abs. 2 exclusion applies. -/
def factsExcluded : Section4aFacts :=
  { taxHelpIsStatutoryTask := true, helpForMembers := true, helpWithinStatutoryScope := true,
    providedByLicensedPerson := true, excludedBusinessOrFreelanceIncome := true }

/-- Statutory task present, several Abs. 1 conditions failing, Abs. 2 exclusion present. -/
def factsMultiFail : Section4aFacts :=
  { taxHelpIsStatutoryTask := true, helpForMembers := false, helpWithinStatutoryScope := false,
    providedByLicensedPerson := false, excludedBusinessOrFreelanceIncome := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section4aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section4aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section4aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Abs. 2 exclusion from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section4aVerdict factsHolds = StatutoryVerdict.holds ∧
    section4aVerdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces every Abs. 1 condition and the absence of the Abs. 2 exclusion. -/
theorem holds_requires_all_elements (f : Section4aFacts)
    (h : section4aVerdict f = StatutoryVerdict.holds) :
    f.taxHelpIsStatutoryTask = true ∧ f.helpForMembers = true ∧
    f.helpWithinStatutoryScope = true ∧ f.providedByLicensedPerson = true ∧
    f.excludedBusinessOrFreelanceIncome = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when the statutory tax-help task is absent. -/
theorem silent_requires_no_task (f : Section4aFacts)
    (h : section4aVerdict f = StatutoryVerdict.silent) :
    f.taxHelpIsStatutoryTask = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.StbergS4a
