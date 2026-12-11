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
  /-- Length of the incapacity period under consideration, in whole weeks. -/
  incapacityWeeks : Int
  deriving DecidableEq, Repr

/-- Three-valued § 3 verdict. Silent when the person is not an Arbeitnehmer;
    Holds when the claim gate is open and the incapacity is at most six weeks;
    otherwise Negated. -/
def entgfgS3Verdict (f : EntgfgS3Facts) : StatutoryVerdict :=
  if f.isEmployee then
    (if (f.illnessWithoutFault && ((!f.repeatIllness) || (f.sixMonthsWithoutSameIllness || f.twelveMonthsSinceFirstIncapacity)))
        && (f.incapacityWeeks ≤ 6)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not an Arbeitnehmer: § 3 is not engaged. -/
def factsSilent : EntgfgS3Facts :=
  { isEmployee := false, illnessWithoutFault := false, repeatIllness := false,
    sixMonthsWithoutSameIllness := false, twelveMonthsSinceFirstIncapacity := false,
    incapacityWeeks := 0 }

/-- First incapacity from illness without fault, at six weeks: within the six-week entitlement. -/
def factsHolds : EntgfgS3Facts :=
  { isEmployee := true, illnessWithoutFault := true, repeatIllness := false,
    sixMonthsWithoutSameIllness := false, twelveMonthsSinceFirstIncapacity := false,
    incapacityWeeks := 6 }

/-- Same case at seven weeks: beyond the six-week entitlement. -/
def factsOverCap : EntgfgS3Facts :=
  { isEmployee := true, illnessWithoutFault := true, repeatIllness := false,
    sixMonthsWithoutSameIllness := false, twelveMonthsSinceFirstIncapacity := false,
    incapacityWeeks := 7 }

/-- Repeat incapacity from the same illness with neither Satz 2 condition met: the claim gate is closed. -/
def factsRepeatNoCondition : EntgfgS3Facts :=
  { isEmployee := true, illnessWithoutFault := true, repeatIllness := true,
    sixMonthsWithoutSameIllness := false, twelveMonthsSinceFirstIncapacity := false,
    incapacityWeeks := 3 }

/-- Repeat incapacity where Satz 2 Nr. 1 is met: the six-week entitlement is available again. -/
def factsRepeatWithCondition : EntgfgS3Facts :=
  { isEmployee := true, illnessWithoutFault := true, repeatIllness := true,
    sixMonthsWithoutSameIllness := true, twelveMonthsSinceFirstIncapacity := false,
    incapacityWeeks := 6 }

/-- Non-empty Silent witness. -/
theorem silent_witness : entgfgS3Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a repeat incapacity where neither Satz 2 condition is met. -/
theorem negated_witness : entgfgS3Verdict factsRepeatNoCondition = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: first incapacity at six weeks. -/
theorem holds_witness : entgfgS3Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Repeat witness: Satz 2 Nr. 1 reopens the entitlement. -/
theorem repeat_holds_witness : entgfgS3Verdict factsRepeatWithCondition = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at six versus seven weeks: one further week flips Holds to Negated. -/
theorem boundary_witness :
    factsHolds.incapacityWeeks = 6 ∧ factsOverCap.incapacityWeeks = 7 ∧
    entgfgS3Verdict factsHolds = StatutoryVerdict.holds ∧
    entgfgS3Verdict factsOverCap = StatutoryVerdict.negated ∧
    factsOverCap.incapacityWeeks = factsHolds.incapacityWeeks + 1 := by
  decide

end NormVM.Clusters.EntgfgS3Entgeltfortzahlung
