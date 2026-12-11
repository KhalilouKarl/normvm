import NormVM.DeonticCore

-- AktG § 186 Abs. 3 (Ausschluss des Bezugsrechts durch Beschluss): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS186

open NormVM.DeonticCore

/-- Conditions of AktG § 186 Abs. 3 Satz 1 and Satz 2 as facts about one resolution. -/
structure Section186Facts where
  /-- Trigger: ein Beschluss schließt das Bezugsrecht ganz oder zum Teil aus. -/
  exclusionResolved : Bool
  /-- Satz 1: der Ausschluss erfolgt im Beschluss über die Erhöhung des Grundkapitals. -/
  inCapitalIncreaseResolution : Bool
  /-- Satz 2: Anteil des vertretenen Grundkapitals, den die Mehrheit umfasst, in Basispunkten. -/
  majorityShareBps : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no resolution excludes the right;
    Holds only when the exclusion is made in the capital-increase resolution and the
    majority covers at least 7500 bps (three quarters) of the represented share capital;
    otherwise Negated. -/
def section186Verdict (f : Section186Facts) : StatutoryVerdict :=
  if f.exclusionResolved then
    (if f.inCapitalIncreaseResolution && decide (7500 ≤ f.majorityShareBps)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No resolution excludes the right: § 186 Abs. 3 is not engaged. -/
def factsSilent : Section186Facts :=
  { exclusionResolved := false, inCapitalIncreaseResolution := false, majorityShareBps := 0 }

/-- Exclusion in the capital-increase resolution with a three-quarters majority (all conditions met). -/
def factsHolds : Section186Facts :=
  { exclusionResolved := true, inCapitalIncreaseResolution := true, majorityShareBps := 7500 }

/-- Same as factsHolds, but the majority covers only 7499 bps (one basis point below three quarters). -/
def factsBelowThreshold : Section186Facts :=
  { exclusionResolved := true, inCapitalIncreaseResolution := true, majorityShareBps := 7499 }

/-- Exclusion with both the location and the majority condition failing. -/
def factsMultiFail : Section186Facts :=
  { exclusionResolved := true, inCapitalIncreaseResolution := false, majorityShareBps := 5000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section186Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section186Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section186Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: lowering the majority from 7500 to 7499 bps turns Holds into Negated. -/
theorem boundary_witness :
    section186Verdict factsHolds = StatutoryVerdict.holds ∧
    section186Verdict factsBelowThreshold = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the capital-increase condition and the three-quarters majority. -/
theorem holds_requires_all_elements (f : Section186Facts)
    (h : section186Verdict f = StatutoryVerdict.holds) :
    f.exclusionResolved = true ∧ f.inCapitalIncreaseResolution = true ∧
    7500 ≤ f.majorityShareBps := by
  unfold section186Verdict at h
  split at h
  · rename_i hTrig
    split at h
    · rename_i hCond
      refine ⟨hTrig, ?_, ?_⟩
      · exact (Bool.and_eq_true _ _ |>.mp hCond).1
      · exact of_decide_eq_true (Bool.and_eq_true _ _ |>.mp hCond).2
    · exact absurd h (by decide)
  · exact absurd h (by decide)

/-- Silent is reached only when no resolution excludes the right. -/
theorem silent_requires_no_exclusion (f : Section186Facts)
    (h : section186Verdict f = StatutoryVerdict.silent) :
    f.exclusionResolved = false := by
  unfold section186Verdict at h
  split at h
  · exact absurd h (by split <;> decide)
  · rename_i hTrig
    cases hb : f.exclusionResolved
    · rfl
    · exact absurd hb hTrig

end NormVM.Clusters.AktgS186
