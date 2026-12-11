import NormVM.DeonticCore

-- BVerfGG § 32 Abs. 1 (einstweilige Anordnung): formal test of the three conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BverfggS32

open NormVM.DeonticCore

/-- The three modelled conditions of BVerfGG § 32 Abs. 1 as Boolean facts. -/
structure Section32Facts where
  /-- E1: Streitfall (trigger). -/
  streitfall : Bool
  /-- E2: schwere Nachteile, drohende Gewalt oder anderer wichtiger Grund zum gemeinen Wohl. -/
  gefahrenlage : Bool
  /-- E3: vorläufige Regelung dringend geboten. -/
  dringendGeboten : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 32 Abs. 1 verdict. Silent when no Streitfall is present;
    Holds only when the Gefahrenlage and the urgency both hold; otherwise Negated. -/
def section32Verdict (f : Section32Facts) : StatutoryVerdict :=
  if f.streitfall then
    (if f.gefahrenlage && f.dringendGeboten then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Full set of conditions: the § 32 Abs. 1 consequence applies. -/
def factsHolds : Section32Facts :=
  { streitfall := true, gefahrenlage := true, dringendGeboten := true }

/-- Dispute present, but no qualifying Gefahrenlage. -/
def factsNoGefahr : Section32Facts :=
  { streitfall := true, gefahrenlage := false, dringendGeboten := true }

/-- No Streitfall at all: § 32 Abs. 1 is not engaged. -/
def factsSilent : Section32Facts :=
  { streitfall := false, gefahrenlage := true, dringendGeboten := true }

/-- Non-empty Holds witness. -/
theorem holds_witness : section32Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Non-empty Negated witness: no qualifying Gefahrenlage. -/
theorem negated_witness : section32Verdict factsNoGefahr = StatutoryVerdict.negated := by
  decide

/-- Non-empty Silent witness: no Streitfall. -/
theorem silent_witness : section32Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Boundary transition: flipping only the Gefahrenlage from true to false
    changes Holds to Negated, and flipping only the Streitfall changes Holds to Silent. -/
theorem boundary_witness :
    section32Verdict factsHolds = StatutoryVerdict.holds ∧
    section32Verdict factsNoGefahr = StatutoryVerdict.negated ∧
    section32Verdict factsSilent = StatutoryVerdict.silent ∧
    factsHolds.gefahrenlage = true ∧ factsNoGefahr.gefahrenlage = false := by
  decide

/-- Holds forces every modelled condition. -/
theorem holds_requires_all_elements (f : Section32Facts)
    (h : section32Verdict f = StatutoryVerdict.holds) :
    f.streitfall = true ∧ f.gefahrenlage = true ∧ f.dringendGeboten = true := by
  cases f with
  | mk s g d =>
    cases s <;> cases g <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no Streitfall is present. -/
theorem silent_requires_no_streitfall (f : Section32Facts)
    (h : section32Verdict f = StatutoryVerdict.silent) :
    f.streitfall = false := by
  cases f with
  | mk s g d =>
    cases s <;> cases g <;> cases d <;> revert h <;> decide

end NormVM.Clusters.BverfggS32
