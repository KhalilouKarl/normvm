import NormVM.DeonticCore

-- VwGO § 58 Abs. 1 (Beginn der Rechtsbehelfsfrist nach Belehrung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS58

open NormVM.DeonticCore

/-- Conditions of VwGO § 58 Abs. 1 as Boolean facts about one remedy time limit. -/
structure Section58Facts where
  /-- Trigger: die Frist für ein Rechtsmittel oder einen anderen Rechtsbehelf ist betroffen. -/
  remedyTimeLimitAtIssue : Bool
  /-- Die Belehrung ist schriftlich oder elektronisch erfolgt. -/
  instructedInWritingOrElectronically : Bool
  /-- Die Belehrung betrifft den Rechtsbehelf, die Behörde oder das Gericht, den Sitz und die Frist. -/
  instructionStatesRemedySeatAndDeadline : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no remedy time limit is at issue;
    Holds only when the written or electronic instruction covers every required item;
    otherwise Negated. -/
def section58Verdict (f : Section58Facts) : StatutoryVerdict :=
  if f.remedyTimeLimitAtIssue then
    (if f.instructedInWritingOrElectronically && f.instructionStatesRemedySeatAndDeadline
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No remedy time limit at issue: § 58 Abs. 1 is not engaged. -/
def factsSilent : Section58Facts :=
  { remedyTimeLimitAtIssue := false, instructedInWritingOrElectronically := false,
    instructionStatesRemedySeatAndDeadline := false }

/-- Remedy time limit at issue, instruction in writing or electronically, all required items
    covered (all conditions met). -/
def factsHolds : Section58Facts :=
  { remedyTimeLimitAtIssue := true, instructedInWritingOrElectronically := true,
    instructionStatesRemedySeatAndDeadline := true }

/-- Same as factsHolds, but no written or electronic instruction was given. -/
def factsNotInstructed : Section58Facts :=
  { remedyTimeLimitAtIssue := true, instructedInWritingOrElectronically := false,
    instructionStatesRemedySeatAndDeadline := true }

/-- Remedy time limit at issue, instruction in writing, but seat or deadline not stated. -/
def factsIncomplete : Section58Facts :=
  { remedyTimeLimitAtIssue := true, instructedInWritingOrElectronically := true,
    instructionStatesRemedySeatAndDeadline := false }

/-- Remedy time limit at issue, no instruction in the required form and incomplete content. -/
def factsMultiFail : Section58Facts :=
  { remedyTimeLimitAtIssue := true, instructedInWritingOrElectronically := false,
    instructionStatesRemedySeatAndDeadline := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section58Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section58Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section58Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the written or electronic instruction from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section58Verdict factsHolds = StatutoryVerdict.holds ∧
    section58Verdict factsNotInstructed = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1. -/
theorem holds_requires_all_elements (f : Section58Facts)
    (h : section58Verdict f = StatutoryVerdict.holds) :
    f.remedyTimeLimitAtIssue = true ∧ f.instructedInWritingOrElectronically = true ∧
    f.instructionStatesRemedySeatAndDeadline = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no remedy time limit is at issue. -/
theorem silent_requires_no_time_limit (f : Section58Facts)
    (h : section58Verdict f = StatutoryVerdict.silent) :
    f.remedyTimeLimitAtIssue = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwgoS58
