import NormVM.DeonticCore

-- EStG § 10f Abs. 1 (Abzug von Aufwendungen an einem eigenen Gebäude wie Sonderausgaben): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS10f

open NormVM.DeonticCore

/-- Conditions of EStG § 10f Abs. 1 Satz 1 to 3 as Boolean facts about one building. -/
structure Section10fFacts where
  /-- Trigger: Aufwendungen an einem eigenen Gebäude sind entstanden. -/
  expensesOnOwnBuilding : Bool
  /-- Satz 1: die Voraussetzungen des § 7h oder des § 7i liegen vor. -/
  requirements7hOr7iMet : Bool
  /-- Satz 2: das Gebäude wird im jeweiligen Kalenderjahr zu eigenen Wohnzwecken genutzt (einschließlich Satz 4). -/
  usedForOwnResidence : Bool
  /-- Satz 2: die Aufwendungen sind in die Bemessungsgrundlage nach § 10e oder dem Eigenheimzulagengesetz einbezogen. -/
  includedInBase : Bool
  /-- Satz 3: für den Zeitraum wurden erhöhte Absetzungen nach § 7h oder § 7i abgezogen. -/
  erhoehteAbsetzungenTaken : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no expenditure on an own building exists;
    Holds only when every condition holds, the base inclusion is absent and no increased
    depreciation was taken for the period; otherwise Negated. -/
def section10fVerdict (f : Section10fFacts) : StatutoryVerdict :=
  if f.expensesOnOwnBuilding then
    (if f.requirements7hOr7iMet && f.usedForOwnResidence && !f.includedInBase
        && !f.erhoehteAbsetzungenTaken
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No expenditure on an own building: § 10f Abs. 1 is not engaged. -/
def factsSilent : Section10fFacts :=
  { expensesOnOwnBuilding := false, requirements7hOr7iMet := false, usedForOwnResidence := false,
    includedInBase := false, erhoehteAbsetzungenTaken := false }

/-- Expenditure on an own building with all conditions met, no base inclusion and no
    increased depreciation for the period. -/
def factsHolds : Section10fFacts :=
  { expensesOnOwnBuilding := true, requirements7hOr7iMet := true, usedForOwnResidence := true,
    includedInBase := false, erhoehteAbsetzungenTaken := false }

/-- Same as factsHolds, but increased depreciation under § 7h or § 7i was taken for the period. -/
def factsPriorTaken : Section10fFacts :=
  { expensesOnOwnBuilding := true, requirements7hOr7iMet := true, usedForOwnResidence := true,
    includedInBase := false, erhoehteAbsetzungenTaken := true }

/-- Expenditure on an own building with several conditions failing. -/
def factsMultiFail : Section10fFacts :=
  { expensesOnOwnBuilding := true, requirements7hOr7iMet := false, usedForOwnResidence := false,
    includedInBase := true, erhoehteAbsetzungenTaken := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section10fVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section10fVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section10fVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the prior increased depreciation from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section10fVerdict factsHolds = StatutoryVerdict.holds ∧
    section10fVerdict factsPriorTaken = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition, the absence of the base inclusion and the absence of
    increased depreciation for the period. -/
theorem holds_requires_all_elements (f : Section10fFacts)
    (h : section10fVerdict f = StatutoryVerdict.holds) :
    f.expensesOnOwnBuilding = true ∧ f.requirements7hOr7iMet = true ∧
    f.usedForOwnResidence = true ∧ f.includedInBase = false ∧
    f.erhoehteAbsetzungenTaken = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no expenditure on an own building exists. -/
theorem silent_requires_no_expenses (f : Section10fFacts)
    (h : section10fVerdict f = StatutoryVerdict.silent) :
    f.expensesOnOwnBuilding = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.EstgS10f
