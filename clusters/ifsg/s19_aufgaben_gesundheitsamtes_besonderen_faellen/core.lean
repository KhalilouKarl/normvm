import NormVM.DeonticCore

-- IfSG § 19 Abs. 1 Satz 4 (ambulante ärztliche Behandlung im Rahmen der Beratung und Untersuchung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.IfsgS19

open NormVM.DeonticCore

/-- Conditions of IfSG § 19 Abs. 1 Satz 4 as Boolean facts about one case. -/
structure Section19Facts where
  /-- Trigger: die Beratung und Untersuchung nach Satz 1 betrifft sexuell übertragbare Krankheiten oder Tuberkulose. -/
  diseaseStiOrTb : Bool
  /-- Satz 4: im Einzelfall. -/
  imEinzelfall : Bool
  /-- Satz 4: soweit dies zur Verhinderung der Weiterverbreitung der übertragbaren Krankheit erforderlich ist. -/
  erforderlichWeiterverbreitung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the counselling does not concern a sexually transmitted
    disease or tuberculosis; Holds only when both further conditions hold as well;
    otherwise Negated. -/
def section19Verdict (f : Section19Facts) : StatutoryVerdict :=
  if f.diseaseStiOrTb then
    (if f.imEinzelfall && f.erforderlichWeiterverbreitung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger absent: Satz 4 is not engaged. -/
def factsSilent : Section19Facts :=
  { diseaseStiOrTb := false, imEinzelfall := false, erforderlichWeiterverbreitung := false }

/-- Trigger present, Einzelfall absent and no required treatment: Negated. -/
def factsNegated : Section19Facts :=
  { diseaseStiOrTb := true, imEinzelfall := false, erforderlichWeiterverbreitung := false }

/-- All conditions of Satz 4 met. -/
def factsHolds : Section19Facts :=
  { diseaseStiOrTb := true, imEinzelfall := true, erforderlichWeiterverbreitung := true }

/-- Same as factsHolds, but the Einzelfall condition is absent. -/
def factsNoEinzelfall : Section19Facts :=
  { diseaseStiOrTb := true, imEinzelfall := false, erforderlichWeiterverbreitung := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section19Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section19Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section19Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Einzelfall condition turns Holds into Negated. -/
theorem boundary_witness :
    section19Verdict factsHolds = StatutoryVerdict.holds ∧
    section19Verdict factsNoEinzelfall = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both further conditions of Satz 4. -/
theorem holds_requires_all_elements (f : Section19Facts)
    (h : section19Verdict f = StatutoryVerdict.holds) :
    f.diseaseStiOrTb = true ∧ f.imEinzelfall = true ∧
    f.erforderlichWeiterverbreitung = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_trigger_absent (f : Section19Facts)
    (h : section19Verdict f = StatutoryVerdict.silent) :
    f.diseaseStiOrTb = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.IfsgS19
