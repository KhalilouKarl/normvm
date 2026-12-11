import NormVM.DeonticCore

-- BGB § 622 Abs. 5 Satz 1 (kürzere einzelvertragliche Kündigungsfrist).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BgbS622

open NormVM.DeonticCore

/-- The elements of BGB § 622 Abs. 5 Satz 1 und 2 as facts about one case. -/
structure Facts where
  /-- Einzelvertraglich soll eine kürzere Frist als nach Abs. 1 vereinbart werden (Auslöser) -/
  kuerzereFristVereinbart : Bool
  /-- Arbeitnehmer zur vorübergehenden Aushilfe eingestellt -/
  aushilfe : Bool
  /-- Arbeitsverhältnis über die Zeit von drei Monaten hinaus fortgesetzt -/
  fortgesetztUeberDreiMonate : Bool
  /-- Zahl der in der Regel beschäftigten Arbeitnehmer ohne Auszubildende, gewichtet nach Satz 2, mal 100 -/
  arbeitnehmerGewichtetX100 : Int
  /-- Vereinbarte Kündigungsfrist in Tagen -/
  fristTage : Int
  deriving DecidableEq, Repr

/-- Trigger of the norm (if false the verdict is Silent). -/
def trig (f : Facts) : Bool := f.kuerzereFristVereinbart

/-- Conditions that must all hold once the norm is triggered. -/
def cond (f : Facts) : Bool := ((f.aushilfe && !(f.fortgesetztUeberDreiMonate)) || (decide (f.arbeitnehmerGewichtetX100 ≤ 2000) && decide (f.fristTage ≥ 28)))

/-- Three-valued verdict: Silent when not triggered; Holds when the conditions are met; otherwise Negated. -/
def verdict (f : Facts) : StatutoryVerdict :=
  if trig f then
    (if cond f then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

def factsHolds : Facts := { kuerzereFristVereinbart := true, aushilfe := true, fortgesetztUeberDreiMonate := true, arbeitnehmerGewichtetX100 := 28, fristTage := 28 }
def factsNegated : Facts := { kuerzereFristVereinbart := true, aushilfe := true, fortgesetztUeberDreiMonate := true, arbeitnehmerGewichtetX100 := 2001, fristTage := 28 }
def factsSilent : Facts := { kuerzereFristVereinbart := false, aushilfe := false, fortgesetztUeberDreiMonate := false, arbeitnehmerGewichtetX100 := 28, fristTage := 28 }

theorem holds_witness : verdict factsHolds = StatutoryVerdict.holds := by
  decide

theorem negated_witness : verdict factsNegated = StatutoryVerdict.negated := by
  decide

theorem silent_witness : verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Boundary on `frist_tage`: one unit away from the Holds witness, all other elements equal. -/
def factsBoundary : Facts := { kuerzereFristVereinbart := true, aushilfe := true, fortgesetztUeberDreiMonate := true, arbeitnehmerGewichtetX100 := 28, fristTage := 27 }

theorem boundary_witness :
    verdict factsHolds = StatutoryVerdict.holds ∧
    verdict factsBoundary = StatutoryVerdict.negated ∧
    factsBoundary.kuerzereFristVereinbart = factsHolds.kuerzereFristVereinbart ∧
    factsBoundary.aushilfe = factsHolds.aushilfe ∧
    factsBoundary.fortgesetztUeberDreiMonate = factsHolds.fortgesetztUeberDreiMonate ∧
    factsBoundary.arbeitnehmerGewichtetX100 = factsHolds.arbeitnehmerGewichtetX100 := by
  decide

/-- Holds forces the trigger and the conjunction of conditions. -/
theorem holds_requires_trigger_and_conditions (f : Facts) (h : verdict f = StatutoryVerdict.holds) :
    trig f = true ∧ cond f = true := by
  unfold verdict at h
  split at h
  · rename_i h1
    split at h
    · rename_i h2
      exact ⟨h1, h2⟩
    · cases h
  · cases h

/-- Negated means triggered with at least one condition failing. -/
theorem negated_means_condition_fails (f : Facts) (h : verdict f = StatutoryVerdict.negated) :
    trig f = true ∧ cond f = false := by
  unfold verdict at h
  split at h
  · rename_i h1
    split at h
    · cases h
    · rename_i h2
      exact ⟨h1, Bool.eq_false_iff.mpr h2⟩
  · cases h

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_trigger (f : Facts) (h : verdict f = StatutoryVerdict.silent) :
    trig f = false := by
  unfold verdict at h
  split at h
  · split at h
    · cases h
    · cases h
  · rename_i h1
    exact Bool.eq_false_iff.mpr h1

end NormVM.Clusters.BgbS622
