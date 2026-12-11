import NormVM.DeonticCore

-- FamFG § 58 Abs. 1 (Statthaftigkeit der Beschwerde): formal definition of the conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS58

open NormVM.DeonticCore

/-- The Boolean conditions of FamFG § 58 Abs. 1 for one decision. -/
structure FamfgS58Facts where
  /-- Trigger: Angelegenheit nach diesem Gesetz. -/
  angelegenheitNachFamfg : Bool
  /-- Die angefochtene Entscheidung ist eine Endentscheidung. -/
  endentscheidung : Bool
  /-- Die Entscheidung ist im ersten Rechtszug ergangen. -/
  ersterRechtszug : Bool
  /-- Die Entscheidung stammt von einem Amtsgericht oder einem Landgericht. -/
  agOderLg : Bool
  /-- Durch Gesetz ist nichts anderes bestimmt. -/
  keineAndereBestimmung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is false; Holds only when all
    conditions hold; otherwise Negated. -/
def famfgS58Verdict (f : FamfgS58Facts) : StatutoryVerdict :=
  if f.angelegenheitNachFamfg then
    (if f.endentscheidung && f.ersterRechtszug && f.agOderLg && f.keineAndereBestimmung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- All conditions met. -/
def factsAll : FamfgS58Facts :=
  { angelegenheitNachFamfg := true, endentscheidung := true, ersterRechtszug := true,
    agOderLg := true, keineAndereBestimmung := true }

/-- Same as factsAll, but the decision is not a Endentscheidung (interim decision). -/
def factsNoEndentscheidung : FamfgS58Facts :=
  { angelegenheitNachFamfg := true, endentscheidung := false, ersterRechtszug := true,
    agOderLg := true, keineAndereBestimmung := true }

/-- Same as factsAll, but the matter is not one under this Act. -/
def factsNotFamfg : FamfgS58Facts :=
  { angelegenheitNachFamfg := false, endentscheidung := true, ersterRechtszug := true,
    agOderLg := true, keineAndereBestimmung := true }

/-- Non-empty Holds witness. -/
theorem holds_witness : famfgS58Verdict factsAll = StatutoryVerdict.holds := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : famfgS58Verdict factsNoEndentscheidung = StatutoryVerdict.negated := by
  decide

/-- Non-empty Silent witness. -/
theorem silent_witness : famfgS58Verdict factsNotFamfg = StatutoryVerdict.silent := by
  decide

/-- Boundary: flipping only the Endentscheidung element turns Holds into Negated. -/
theorem boundary_witness :
    famfgS58Verdict factsAll = StatutoryVerdict.holds ∧
    famfgS58Verdict factsNoEndentscheidung = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1. -/
theorem holds_requires_all_elements (f : FamfgS58Facts)
    (h : famfgS58Verdict f = StatutoryVerdict.holds) :
    f.angelegenheitNachFamfg = true ∧ f.endentscheidung = true ∧
    f.ersterRechtszug = true ∧ f.agOderLg = true ∧ f.keineAndereBestimmung = true := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_angelegenheit_false (f : FamfgS58Facts)
    (h : famfgS58Verdict f = StatutoryVerdict.silent) :
    f.angelegenheitNachFamfg = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.FamfgS58
