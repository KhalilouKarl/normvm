import NormVM.DeonticCore

-- ZPO § 331 Abs. 1 Satz 1 and Satz 2 (Versäumnisurteil: tatsächliches Vorbringen als zugestanden).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS331

open NormVM.DeonticCore

/-- Conditions of ZPO § 331 Abs. 1 as Boolean facts about one request for a default judgment. -/
structure Section331Facts where
  /-- Trigger: der Kläger beantragt gegen den Beklagten das Versäumnisurteil. -/
  applicationForDefaultJudgment : Bool
  /-- Satz 1: der Beklagte ist im Termin zur mündlichen Verhandlung nicht erschienen. -/
  defendantAbsentFromHearing : Bool
  /-- Satz 2: Ausnahme, das Vorbringen betrifft Zuständigkeit (§ 29 Abs. 2, § 38) oder Sprache (§ 184a Abs. 3 GVG). -/
  excludedSubmissionTopic : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no default judgment is applied for;
    Holds only when the defendant is absent and the Satz 2 exception is absent;
    otherwise Negated. -/
def section331Verdict (f : Section331Facts) : StatutoryVerdict :=
  if f.applicationForDefaultJudgment then
    (if f.defendantAbsentFromHearing && !f.excludedSubmissionTopic
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application for a default judgment: § 331 Abs. 1 is not engaged. -/
def factsSilent : Section331Facts :=
  { applicationForDefaultJudgment := false, defendantAbsentFromHearing := false,
    excludedSubmissionTopic := false }

/-- Application for a default judgment, defendant absent, no exception (all conditions met). -/
def factsHolds : Section331Facts :=
  { applicationForDefaultJudgment := true, defendantAbsentFromHearing := true,
    excludedSubmissionTopic := false }

/-- Same as factsHolds, but the Satz 2 exception applies. -/
def factsExcluded : Section331Facts :=
  { applicationForDefaultJudgment := true, defendantAbsentFromHearing := true,
    excludedSubmissionTopic := true }

/-- Application for a default judgment, but the defendant appeared (condition fails). -/
def factsAbsentFails : Section331Facts :=
  { applicationForDefaultJudgment := true, defendantAbsentFromHearing := false,
    excludedSubmissionTopic := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section331Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section331Verdict factsAbsentFails = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section331Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 2 exception from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section331Verdict factsHolds = StatutoryVerdict.holds ∧
    section331Verdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces the application, the absence of the defendant and the absence of the exception. -/
theorem holds_requires_all_elements (f : Section331Facts)
    (h : section331Verdict f = StatutoryVerdict.holds) :
    f.applicationForDefaultJudgment = true ∧ f.defendantAbsentFromHearing = true ∧
    f.excludedSubmissionTopic = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no default judgment is applied for. -/
theorem silent_requires_no_application (f : Section331Facts)
    (h : section331Verdict f = StatutoryVerdict.silent) :
    f.applicationForDefaultJudgment = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS331
