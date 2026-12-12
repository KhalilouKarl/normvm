import NormVM.DeonticCore

-- FamFG § 89 Abs. 1 (Ordnungshaft bei Zuwiderhandlung gegen Herausgabe- oder Umgangstitel): conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS89

open NormVM.DeonticCore

/-- Conditions of FamFG § 89 Abs. 1 as Boolean facts about one contravention. -/
structure Section89Facts where
  /-- Trigger: Zuwiderhandlung gegen einen Vollstreckungstitel zur Herausgabe von Personen oder zur Regelung des Umgangs. -/
  zuwiderhandlungTitel : Bool
  /-- Satz 1: das Ordnungsgeld kann nicht beigetrieben werden. -/
  ordnungsgeldNichtBeitreibbar : Bool
  /-- Satz 2: die Anordnung eines Ordnungsgelds verspricht keinen Erfolg. -/
  ordnungsgeldOhneErfolg : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger fails; Holds when the trigger holds and at
    least one of the two alternative conditions for Ordnungshaft holds; otherwise Negated. -/
def section89Verdict (f : Section89Facts) : StatutoryVerdict :=
  if f.zuwiderhandlungTitel then
    (if f.ordnungsgeldNichtBeitreibbar || f.ordnungsgeldOhneErfolg
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No contravention of the enforcement title: § 89 Abs. 1 is not engaged. -/
def factsSilent : Section89Facts :=
  { zuwiderhandlungTitel := false, ordnungsgeldNichtBeitreibbar := false,
    ordnungsgeldOhneErfolg := false }

/-- Contravention; the Ordnungsgeld cannot be collected (Satz 1 alternative). -/
def factsHoldsSatz1 : Section89Facts :=
  { zuwiderhandlungTitel := true, ordnungsgeldNichtBeitreibbar := true,
    ordnungsgeldOhneErfolg := false }

/-- Contravention; ordering a Ordnungsgeld promises no success (Satz 2 alternative). -/
def factsHoldsSatz2 : Section89Facts :=
  { zuwiderhandlungTitel := true, ordnungsgeldNichtBeitreibbar := false,
    ordnungsgeldOhneErfolg := true }

/-- Contravention with both alternatives present. -/
def factsHoldsBoth : Section89Facts :=
  { zuwiderhandlungTitel := true, ordnungsgeldNichtBeitreibbar := true,
    ordnungsgeldOhneErfolg := true }

/-- Contravention, but neither alternative holds. -/
def factsNoAlternative : Section89Facts :=
  { zuwiderhandlungTitel := true, ordnungsgeldNichtBeitreibbar := false,
    ordnungsgeldOhneErfolg := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section89Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section89Verdict factsNoAlternative = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section89Verdict factsHoldsSatz1 = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 1 condition from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section89Verdict factsHoldsSatz1 = StatutoryVerdict.holds ∧
    section89Verdict factsNoAlternative = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one alternative condition. -/
theorem holds_requires_trigger_and_alternative (f : Section89Facts)
    (h : section89Verdict f = StatutoryVerdict.holds) :
    f.zuwiderhandlungTitel = true ∧
    (f.ordnungsgeldNichtBeitreibbar = true ∨ f.ordnungsgeldOhneErfolg = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_contravention (f : Section89Facts)
    (h : section89Verdict f = StatutoryVerdict.silent) :
    f.zuwiderhandlungTitel = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS89
