import NormVM.DeonticCore

-- VwGO § 102 Abs. 1 (Ladung zur mündlichen Verhandlung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS102

open NormVM.DeonticCore

/-- Conditions of VwGO § 102 Abs. 1 as Boolean facts about one summons. -/
structure Section102Facts where
  /-- Trigger: der Termin zur mündlichen Verhandlung ist bestimmt. -/
  hearingDateFixed : Bool
  /-- Satz 1: Ladung mit der Mindestfrist (zwei Wochen; beim Bundesverwaltungsgericht vier Wochen). -/
  noticePeriodMet : Bool
  /-- Satz 2: dringender Fall. -/
  urgentCase : Bool
  /-- Satz 2: der Vorsitzende hat die Frist abgekürzt. -/
  periodShortenedByChair : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no hearing date is fixed; Holds when the notice
    period is met, or the urgent-case shortening by the presiding judge applies;
    otherwise Negated. -/
def section102Verdict (f : Section102Facts) : StatutoryVerdict :=
  if f.hearingDateFixed then
    (if f.noticePeriodMet || (f.urgentCase && f.periodShortenedByChair)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No hearing date fixed: § 102 Abs. 1 is not engaged. -/
def factsSilent : Section102Facts :=
  { hearingDateFixed := false, noticePeriodMet := false, urgentCase := false,
    periodShortenedByChair := false }

/-- Hearing date fixed and the statutory notice period met (no urgent case). -/
def factsHolds : Section102Facts :=
  { hearingDateFixed := true, noticePeriodMet := true, urgentCase := false,
    periodShortenedByChair := false }

/-- Hearing date fixed, urgent case, and the presiding judge shortened the period. -/
def factsHoldsUrgent : Section102Facts :=
  { hearingDateFixed := true, noticePeriodMet := false, urgentCase := true,
    periodShortenedByChair := true }

/-- Hearing date fixed, notice period not met, no urgent case. -/
def factsNegated : Section102Facts :=
  { hearingDateFixed := true, noticePeriodMet := false, urgentCase := false,
    periodShortenedByChair := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section102Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section102Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section102Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the notice-period element from met to not met turns Holds
    into Negated. -/
theorem boundary_witness :
    section102Verdict factsHolds = StatutoryVerdict.holds ∧
    section102Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the hearing-date trigger and either the notice period or the urgent-case
    shortening by the presiding judge. -/
theorem holds_requires_trigger_and_period (f : Section102Facts)
    (h : section102Verdict f = StatutoryVerdict.holds) :
    f.hearingDateFixed = true ∧
    (f.noticePeriodMet = true ∨ (f.urgentCase = true ∧ f.periodShortenedByChair = true)) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no hearing date is fixed. -/
theorem silent_requires_no_trigger (f : Section102Facts)
    (h : section102Verdict f = StatutoryVerdict.silent) :
    f.hearingDateFixed = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwgoS102
