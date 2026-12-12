import NormVM.DeonticCore

-- ZPO § 511 Abs. 2 (Zulässigkeit der Berufung nach Wert oder Zulassung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS511

open NormVM.DeonticCore

/-- Conditions of ZPO § 511 Abs. 2 as facts about one appeal. The value is in cents. -/
structure Section511Facts where
  /-- Trigger: die Berufung richtet sich gegen ein im ersten Rechtszug erlassenes Endurteil. -/
  appealAgainstFirstInstanceJudgment : Bool
  /-- Nr. 1: der Wert des Beschwerdegegenstandes in Cent (Schwelle: 100000 Cent). -/
  appealValueCents : Int
  /-- Nr. 2: das Gericht des ersten Rechtszuges hat die Berufung im Urteil zugelassen. -/
  allowedByFirstInstance : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger fails; Holds when the trigger holds and
    either the value exceeds 100000 cents or the first-instance court admitted the appeal;
    otherwise Negated. -/
def section511Verdict (f : Section511Facts) : StatutoryVerdict :=
  if f.appealAgainstFirstInstanceJudgment then
    (if decide (100000 < f.appealValueCents) || f.allowedByFirstInstance
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No appeal against a first-instance Endurteil: § 511 Abs. 2 is not engaged. -/
def factsSilent : Section511Facts :=
  { appealAgainstFirstInstanceJudgment := false, appealValueCents := 0,
    allowedByFirstInstance := false }

/-- Trigger holds and the value exceeds 1 000 Euro (100001 Cent); no admission. -/
def factsHoldsByAmount : Section511Facts :=
  { appealAgainstFirstInstanceJudgment := true, appealValueCents := 100001,
    allowedByFirstInstance := false }

/-- Trigger holds, value 0 Cent, but the first-instance court admitted the appeal. -/
def factsHoldsByAdmission : Section511Facts :=
  { appealAgainstFirstInstanceJudgment := true, appealValueCents := 0,
    allowedByFirstInstance := true }

/-- Trigger holds, value 0 Cent, no admission. -/
def factsNegated : Section511Facts :=
  { appealAgainstFirstInstanceJudgment := true, appealValueCents := 0,
    allowedByFirstInstance := false }

/-- Trigger holds, value exactly 100000 Cent (1 000 Euro), no admission. -/
def factsAtThreshold : Section511Facts :=
  { appealAgainstFirstInstanceJudgment := true, appealValueCents := 100000,
    allowedByFirstInstance := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section511Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section511Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section511Verdict factsHoldsByAmount = StatutoryVerdict.holds := by
  decide

/-- Boundary: the value moves from 100001 Cent to 100000 Cent with everything else fixed;
    the verdict moves from Holds to Negated. -/
theorem boundary_witness :
    section511Verdict factsHoldsByAmount = StatutoryVerdict.holds ∧
    section511Verdict factsAtThreshold = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and the disjunction of Nr. 1 and Nr. 2. -/
theorem holds_requires_trigger_and_condition (f : Section511Facts)
    (h : section511Verdict f = StatutoryVerdict.holds) :
    f.appealAgainstFirstInstanceJudgment = true ∧
    (decide (100000 < f.appealValueCents) || f.allowedByFirstInstance) = true := by
  unfold section511Verdict at h
  split at h
  · rename_i ht
    split at h
    · rename_i hc
      exact ⟨ht, hc⟩
    · cases h
  · cases h

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section511Facts)
    (h : section511Verdict f = StatutoryVerdict.silent) :
    f.appealAgainstFirstInstanceJudgment = false := by
  unfold section511Verdict at h
  split at h
  · rename_i ht
    split at h <;> cases h
  · rename_i hf
    exact Bool.eq_false_iff.mpr hf

end NormVM.Clusters.ZpoS511
