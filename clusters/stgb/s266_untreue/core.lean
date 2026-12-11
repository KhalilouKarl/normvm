import NormVM.DeonticCore

-- StGB § 266 Abs. 1 (Untreue): formal conditions of the offence.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StgbS266

open NormVM.DeonticCore

/-- The three conditions of StGB § 266 Abs. 1 as Boolean facts about one conduct. -/
structure Section266Facts where
  /-- E1: Befugnis über fremdes Vermögen oder Pflicht zur Wahrnehmung fremder Vermögensinteressen. -/
  powerOrDuty : Bool
  /-- E2: Befugnis mißbraucht oder Pflicht verletzt. -/
  misuseOrBreach : Bool
  /-- E3: dadurch Nachteil für den, dessen Vermögensinteressen zu betreuen sind. -/
  damageToPrincipal : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 266 Abs. 1 verdict. Silent when no power or duty is present;
    Holds only when misuse or breach and the resulting disadvantage both hold; otherwise Negated. -/
def section266Verdict (f : Section266Facts) : StatutoryVerdict :=
  if f.powerOrDuty then
    (if f.misuseOrBreach && f.damageToPrincipal then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No power or duty over foreign assets: § 266 is not engaged. -/
def factsSilent : Section266Facts :=
  { powerOrDuty := false, misuseOrBreach := false, damageToPrincipal := false }

/-- Power or duty present, but no resulting disadvantage (2 of 3). -/
def factsNoDamage : Section266Facts :=
  { powerOrDuty := true, misuseOrBreach := true, damageToPrincipal := false }

/-- All three conditions present (3 of 3). -/
def factsAct : Section266Facts :=
  { powerOrDuty := true, misuseOrBreach := true, damageToPrincipal := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section266Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: disadvantage is absent. -/
theorem negated_witness : section266Verdict factsNoDamage = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions present. -/
theorem holds_witness : section266Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: adding the resulting disadvantage flips Negated to Holds. -/
theorem boundary_witness :
    section266Verdict factsNoDamage = StatutoryVerdict.negated ∧
    section266Verdict factsAct = StatutoryVerdict.holds ∧
    factsAct.damageToPrincipal = true ∧ factsNoDamage.damageToPrincipal = false := by
  decide

/-- Holds forces every § 266 Abs. 1 condition. -/
theorem holds_requires_all_elements (f : Section266Facts)
    (h : section266Verdict f = StatutoryVerdict.holds) :
    f.powerOrDuty = true ∧ f.misuseOrBreach = true ∧ f.damageToPrincipal = true := by
  cases f with
  | mk p m d =>
    cases p <;> cases m <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no power or duty is present. -/
theorem silent_requires_no_power_or_duty (f : Section266Facts)
    (h : section266Verdict f = StatutoryVerdict.silent) :
    f.powerOrDuty = false := by
  cases f with
  | mk p m d =>
    cases p <;> cases m <;> cases d <;> revert h <;> decide

end NormVM.Clusters.StgbS266
