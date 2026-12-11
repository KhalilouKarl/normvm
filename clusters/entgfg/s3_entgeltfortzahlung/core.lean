import NormVM.DeonticCore

-- EntgFG § 3 Abs. 1 and Satz 2 (Entgeltfortzahlung im Krankheitsfall): formal test for the six-week entitlement.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EntgfgS3Entgeltfortzahlung

open NormVM.DeonticCore

/-- Inputs for one incapacity period. Durations are whole weeks (Int). -/
structure EntgfgS3Facts where
  /-- Scope gate: the person is an Arbeitnehmer. -/
  isEmployee : Bool
  /-- Arbeitsunfähigkeit infolge Krankheit, ohne dass den Arbeitnehmer ein Verschulden trifft. -/
  illnessWithoutFault : Bool
  /-- Erneute Arbeitsunfähigkeit infolge derselben Krankheit (Satz 2). -/
  repeatIllness : Bool
  /-- Satz 2 Nr. 1: vor der erneuten Arbeitsunfähigkeit mindestens sechs Monate nicht infolge derselben Krankheit arbeitsunfähig. -/
  sixMonthsWithoutSameIllness : Bool
  /-- Satz 2 Nr. 2: seit Beginn der ersten Arbeitsunfähigkeit infolge derselben Krankheit ist eine Frist von zwölf Monaten abgelaufen. -/
  twelveMonthsSinceFirstIncapacity : Bool
  /-- Ordinal week of the current incapacity being assessed, counted from 1 (week 1 is the first week). -/
  assessedWeek : Int
  /-- Weeks already paid for an earlier incapacity from the same illness, in whole weeks. -/
  priorWeeksSameIllness : Int
  deriving DecidableEq, Repr

/-- Three-valued § 3 verdict. Silent when the person is not an Arbeitnehmer.
    Otherwise the remaining allowance is the six-week cap minus the weeks already counted
    against it: `priorWeeksSameIllness` is counted only when the repeat illness has no Satz 2
    reset (neither Nr. 1 nor Nr. 2). Holds iff the illness is without fault, the assessed week is
    at least 1, and the assessed week plus the counted prior weeks is at most six; otherwise Negated. -/
def entgfgS3Verdict (f : EntgfgS3Facts) : StatutoryVerdict :=
  if f.isEmployee then
    (let countedPrior : Int :=
       if f.repeatIllness && !(f.sixMonthsWithoutSameIllness || f.twelveMonthsSinceFirstIncapacity)
       then f.priorWeeksSameIllness else 0
     if f.illnessWithoutFault && (1 ≤ f.assessedWeek) && (f.assessedWeek + countedPrior ≤ 6)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not an Arbeitnehmer: § 3 is not engaged. -/
def factsSilent : EntgfgS3Facts :=
  { isEmployee := false, illnessWithoutFault := false, repeatIllness := false,
    sixMonthsWithoutSameIllness := false, twelveMonthsSinceFirstIncapacity := false,
    assessedWeek := 1, priorWeeksSameIllness := 0 }

/-- Negated by fault: an Arbeitnehmer whose incapacity is not from illness without fault. -/
def factsFaultNegated : EntgfgS3Facts :=
  { isEmployee := true, illnessWithoutFault := false, repeatIllness := false,
    sixMonthsWithoutSameIllness := false, twelveMonthsSinceFirstIncapacity := false,
    assessedWeek := 1, priorWeeksSameIllness := 0 }

/-- First incapacity from illness without fault, in week 3: within the six-week entitlement. -/
def factsHolds : EntgfgS3Facts :=
  { isEmployee := true, illnessWithoutFault := true, repeatIllness := false,
    sixMonthsWithoutSameIllness := false, twelveMonthsSinceFirstIncapacity := false,
    assessedWeek := 3, priorWeeksSameIllness := 0 }

/-- Boundary, Holds side: first incapacity, week 6 (the last week of the six-week entitlement). -/
def factsBoundaryAt6 : EntgfgS3Facts :=
  { isEmployee := true, illnessWithoutFault := true, repeatIllness := false,
    sixMonthsWithoutSameIllness := false, twelveMonthsSinceFirstIncapacity := false,
    assessedWeek := 6, priorWeeksSameIllness := 0 }

/-- Boundary, Negated side: first incapacity, week 7 (beyond the six-week entitlement). -/
def factsBoundaryAt7 : EntgfgS3Facts :=
  { isEmployee := true, illnessWithoutFault := true, repeatIllness := false,
    sixMonthsWithoutSameIllness := false, twelveMonthsSinceFirstIncapacity := false,
    assessedWeek := 7, priorWeeksSameIllness := 0 }

/-- Repeat incapacity, no Satz 2 reset, one week already paid: week 5 still fits (5 + 1 = 6). -/
def factsRepeatAt5 : EntgfgS3Facts :=
  { isEmployee := true, illnessWithoutFault := true, repeatIllness := true,
    sixMonthsWithoutSameIllness := false, twelveMonthsSinceFirstIncapacity := false,
    assessedWeek := 5, priorWeeksSameIllness := 1 }

/-- Same repeat case in week 6: the one prior week is still counted (6 + 1 = 7), so Negated. -/
def factsRepeatAt6 : EntgfgS3Facts :=
  { isEmployee := true, illnessWithoutFault := true, repeatIllness := true,
    sixMonthsWithoutSameIllness := false, twelveMonthsSinceFirstIncapacity := false,
    assessedWeek := 6, priorWeeksSameIllness := 1 }

/-- Repeat incapacity where Satz 2 Nr. 1 is met: a fresh six-week entitlement, so the six prior weeks are not counted. -/
def factsRepeatReset : EntgfgS3Facts :=
  { isEmployee := true, illnessWithoutFault := true, repeatIllness := true,
    sixMonthsWithoutSameIllness := true, twelveMonthsSinceFirstIncapacity := false,
    assessedWeek := 6, priorWeeksSameIllness := 6 }

/-- Non-empty Silent witness. -/
theorem silent_witness : entgfgS3Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: fault-based illness. -/
theorem negated_witness : entgfgS3Verdict factsFaultNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: first incapacity in week 3. -/
theorem holds_witness : entgfgS3Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Repeat witness, Holds side: no Satz 2 reset, one prior week, week 5 still within the allowance. -/
theorem repeat_holds_witness : entgfgS3Verdict factsRepeatAt5 = StatutoryVerdict.holds := by
  decide

/-- Repeat witness, Negated side: no Satz 2 reset, one prior week, week 6 exhausts the allowance. -/
theorem repeat_negated_witness : entgfgS3Verdict factsRepeatAt6 = StatutoryVerdict.negated := by
  decide

/-- Reset witness: Satz 2 Nr. 1 reopens the entitlement, so six prior weeks do not reduce week 6. -/
theorem reset_holds_witness : entgfgS3Verdict factsRepeatReset = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at six versus seven weeks (first incapacity): one further week flips Holds to Negated. -/
theorem boundary_witness :
    factsBoundaryAt6.assessedWeek = 6 ∧ factsBoundaryAt7.assessedWeek = 7 ∧
    entgfgS3Verdict factsBoundaryAt6 = StatutoryVerdict.holds ∧
    entgfgS3Verdict factsBoundaryAt7 = StatutoryVerdict.negated ∧
    factsBoundaryAt7.assessedWeek = factsBoundaryAt6.assessedWeek + 1 := by
  decide

end NormVM.Clusters.EntgfgS3Entgeltfortzahlung
