import NormVM.DeonticCore

-- EStG § 26a Abs. 2 Satz 2 und 3 (hälftiger Abzug auf Antrag bei Aufwendungen von Ehegatten).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS26a

open NormVM.DeonticCore

/-- Conditions of EStG § 26a Abs. 2 Satz 2 and 3 as Boolean facts about one expense item. -/
structure Section26aFacts where
  /-- Trigger: die Aufwendungen sind Sonderausgaben, außergewöhnliche Belastungen oder Steuerermäßigungen nach §§ 35a, 35c. -/
  halvingExpenseKind : Bool
  /-- Satz 2: übereinstimmender Antrag der Ehegatten. -/
  jointApplication : Bool
  /-- Satz 3: Antrag des Ehegatten, der die Aufwendungen wirtschaftlich getragen hat. -/
  bearerApplication : Bool
  /-- Satz 3: begründeter Einzelfall. -/
  justifiedIndividualCase : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the expense kind is not listed;
    Holds when the application route of Satz 2 or Satz 3 is satisfied;
    otherwise Negated. -/
def section26aVerdict (f : Section26aFacts) : StatutoryVerdict :=
  if f.halvingExpenseKind then
    (if f.jointApplication || (f.bearerApplication && f.justifiedIndividualCase)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Expense kind not listed: § 26a Abs. 2 Satz 2 is not engaged. -/
def factsSilent : Section26aFacts :=
  { halvingExpenseKind := false, jointApplication := false, bearerApplication := false,
    justifiedIndividualCase := false }

/-- Listed expense kind with a matching application of both spouses. -/
def factsHoldsJoint : Section26aFacts :=
  { halvingExpenseKind := true, jointApplication := true, bearerApplication := false,
    justifiedIndividualCase := false }

/-- Listed expense kind, no matching application, but the bearing spouse's application
    in a justified individual case. -/
def factsHoldsBearer : Section26aFacts :=
  { halvingExpenseKind := true, jointApplication := false, bearerApplication := true,
    justifiedIndividualCase := true }

/-- Listed expense kind and no application route satisfied. -/
def factsNegatedNone : Section26aFacts :=
  { halvingExpenseKind := true, jointApplication := false, bearerApplication := false,
    justifiedIndividualCase := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section26aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section26aVerdict factsNegatedNone = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness (joint application). -/
theorem holds_witness : section26aVerdict factsHoldsJoint = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the joint application from present to absent turns Holds into
    Negated, because the bearer route is not satisfied either. -/
theorem boundary_witness :
    section26aVerdict factsHoldsJoint = StatutoryVerdict.holds ∧
    section26aVerdict factsNegatedNone = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and one application route of Satz 2 or Satz 3. -/
theorem holds_requires_trigger_and_route (f : Section26aFacts)
    (h : section26aVerdict f = StatutoryVerdict.holds) :
    f.halvingExpenseKind = true ∧
    (f.jointApplication = true ∨ (f.bearerApplication = true ∧ f.justifiedIndividualCase = true)) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the expense kind is not listed. -/
theorem silent_requires_no_trigger (f : Section26aFacts)
    (h : section26aVerdict f = StatutoryVerdict.silent) :
    f.halvingExpenseKind = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.EstgS26a
