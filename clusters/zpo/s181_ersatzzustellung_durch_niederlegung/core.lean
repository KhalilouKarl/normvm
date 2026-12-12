import NormVM.DeonticCore

-- ZPO § 181 Abs. 1 (Niederlegung bei nicht ausführbarer Zustellung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS181

open NormVM.DeonticCore

/-- Conditions of ZPO § 181 Abs. 1 as Boolean facts about one delivery. -/
structure Section181Facts where
  /-- Trigger: Zustellung nach § 178 Abs. 1 Nr. 3 oder § 180 ist nicht ausführbar. -/
  deliveryNotFeasible : Bool
  /-- Satz 1 or Satz 2: Niederlegung an einem der genannten Orte. -/
  depositPlaceLawful : Bool
  /-- Satz 3: schriftliche Mitteilung abgegeben oder angeheftet. -/
  writtenNoticeGiven : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when delivery is feasible; Holds only when the deposit place
    and the written notice are both in order; otherwise Negated. -/
def section181Verdict (f : Section181Facts) : StatutoryVerdict :=
  if f.deliveryNotFeasible then
    (if f.depositPlaceLawful && f.writtenNoticeGiven
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Delivery is feasible: § 181 Abs. 1 is not engaged. -/
def factsSilent : Section181Facts :=
  { deliveryNotFeasible := false, depositPlaceLawful := false, writtenNoticeGiven := false }

/-- Delivery not feasible, deposit at a lawful place, written notice given (all conditions met). -/
def factsHolds : Section181Facts :=
  { deliveryNotFeasible := true, depositPlaceLawful := true, writtenNoticeGiven := true }

/-- Same as factsHolds, but no written notice was given. -/
def factsNoNotice : Section181Facts :=
  { deliveryNotFeasible := true, depositPlaceLawful := true, writtenNoticeGiven := false }

/-- Delivery not feasible, deposit place not lawful and no written notice. -/
def factsMultiFail : Section181Facts :=
  { deliveryNotFeasible := true, depositPlaceLawful := false, writtenNoticeGiven := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section181Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section181Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section181Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the written notice from given to absent turns Holds into Negated. -/
theorem boundary_witness :
    section181Verdict factsHolds = StatutoryVerdict.holds ∧
    section181Verdict factsNoNotice = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1. -/
theorem holds_requires_all_elements (f : Section181Facts)
    (h : section181Verdict f = StatutoryVerdict.holds) :
    f.deliveryNotFeasible = true ∧ f.depositPlaceLawful = true ∧
    f.writtenNoticeGiven = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when delivery is not infeasible, i.e. the trigger fails. -/
theorem silent_requires_trigger_absent (f : Section181Facts)
    (h : section181Verdict f = StatutoryVerdict.silent) :
    f.deliveryNotFeasible = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS181
