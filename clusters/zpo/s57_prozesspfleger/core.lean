import NormVM.DeonticCore

-- ZPO § 57 Abs. 1 (besonderer Vertreter für eine nicht prozessfähige Partei): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS57

open NormVM.DeonticCore

/-- Conditions of ZPO § 57 Abs. 1 as Boolean facts about one action. -/
structure Section57Facts where
  /-- Trigger: eine nicht prozessfähige Partei, die ohne gesetzlichen Vertreter ist, soll verklagt werden. -/
  unrepresentedIncapablePartySued : Bool
  /-- Abs. 1: mit dem Verzug ist Gefahr verbunden. -/
  dangerInDelay : Bool
  /-- Abs. 1: auf Antrag. -/
  applicationFiled : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no incapable party without representative is to be sued;
    Holds only when delay is connected with danger and an application has been filed;
    otherwise Negated. -/
def section57Verdict (f : Section57Facts) : StatutoryVerdict :=
  if f.unrepresentedIncapablePartySued then
    (if f.dangerInDelay && f.applicationFiled
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger absent: § 57 Abs. 1 is not engaged. -/
def factsSilent : Section57Facts :=
  { unrepresentedIncapablePartySued := false, dangerInDelay := false, applicationFiled := false }

/-- Trigger present, danger in delay and application filed (all conditions met). -/
def factsHolds : Section57Facts :=
  { unrepresentedIncapablePartySued := true, dangerInDelay := true, applicationFiled := true }

/-- Same as factsHolds, but delay is not connected with danger. -/
def factsNoDanger : Section57Facts :=
  { unrepresentedIncapablePartySued := true, dangerInDelay := false, applicationFiled := true }

/-- Trigger present, neither danger in delay nor an application (two conditions failing). -/
def factsMultiFail : Section57Facts :=
  { unrepresentedIncapablePartySued := true, dangerInDelay := false, applicationFiled := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section57Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section57Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section57Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the danger-in-delay condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section57Verdict factsHolds = StatutoryVerdict.holds ∧
    section57Verdict factsNoDanger = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1. -/
theorem holds_requires_all_elements (f : Section57Facts)
    (h : section57Verdict f = StatutoryVerdict.holds) :
    f.unrepresentedIncapablePartySued = true ∧ f.dangerInDelay = true ∧
    f.applicationFiled = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section57Facts)
    (h : section57Verdict f = StatutoryVerdict.silent) :
    f.unrepresentedIncapablePartySued = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS57
