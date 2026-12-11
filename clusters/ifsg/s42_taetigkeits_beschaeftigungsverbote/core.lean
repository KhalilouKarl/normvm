import NormVM.DeonticCore

-- IfSG § 42 Abs. 1 Satz 1 and Satz 3 (Tätigkeits- und Beschäftigungsverbote): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.IfsgS42

open NormVM.DeonticCore

/-- Conditions of IfSG § 42 Abs. 1 as Boolean facts about one person and one activity. -/
structure Section42Facts where
  /-- Trigger: die Person ist von einer in Abs. 1 Nr. 1 bis 3 genannten Erkrankung oder Ausscheidung betroffen. -/
  infectionCondition : Bool
  /-- Satz 1 Buchstabe a oder b: Tätigkeit beim Umgang mit Lebensmitteln oder in Gemeinschaftsküchen. -/
  foodOrKitchenActivity : Bool
  /-- Satz 3: Ausnahme, die Tätigkeit findet im privaten hauswirtschaftlichen Bereich statt. -/
  privateHouseholdArea : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the person is not affected by a listed condition;
    Holds only when the activity falls under Buchstabe a or b and the private household
    exception is absent; otherwise Negated. -/
def section42Verdict (f : Section42Facts) : StatutoryVerdict :=
  if f.infectionCondition then
    (if f.foodOrKitchenActivity && !f.privateHouseholdArea
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No listed condition: Abs. 1 is not engaged. -/
def factsSilent : Section42Facts :=
  { infectionCondition := false, foodOrKitchenActivity := false, privateHouseholdArea := false }

/-- Listed condition, activity under Buchstabe a or b, no private household exception. -/
def factsHolds : Section42Facts :=
  { infectionCondition := true, foodOrKitchenActivity := true, privateHouseholdArea := false }

/-- Same as factsHolds, but the private household exception applies. -/
def factsPrivate : Section42Facts :=
  { infectionCondition := true, foodOrKitchenActivity := true, privateHouseholdArea := true }

/-- Listed condition, but the activity is outside Buchstabe a and b and no exception applies. -/
def factsNoActivity : Section42Facts :=
  { infectionCondition := true, foodOrKitchenActivity := false, privateHouseholdArea := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section42Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section42Verdict factsNoActivity = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section42Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the activity element from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section42Verdict factsHolds = StatutoryVerdict.holds ∧
    section42Verdict factsNoActivity = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the activity under Buchstabe a or b, and the absence of the exception. -/
theorem holds_requires_all_elements (f : Section42Facts)
    (h : section42Verdict f = StatutoryVerdict.holds) :
    f.infectionCondition = true ∧ f.foodOrKitchenActivity = true ∧
    f.privateHouseholdArea = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the listed condition is absent. -/
theorem silent_requires_no_condition (f : Section42Facts)
    (h : section42Verdict f = StatutoryVerdict.silent) :
    f.infectionCondition = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.IfsgS42
