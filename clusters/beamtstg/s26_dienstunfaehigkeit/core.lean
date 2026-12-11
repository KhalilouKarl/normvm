import NormVM.DeonticCore

-- BeamtStG § 26 Abs. 1 (Dienstunfähigkeit): formal definition of the retirement condition.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BeamtstgS26

open NormVM.DeonticCore

/-- The four modelled elements of BeamtStG § 26 Abs. 1 as Boolean facts about one civil servant. -/
structure Section26Facts where
  /-- E1: Beamtin oder Beamter auf Lebenszeit (trigger). -/
  aufLebenszeit : Bool
  /-- E2: wegen körperlichen Zustands oder aus gesundheitlichen Gründen. -/
  gesundheitlichBedingt : Bool
  /-- E3: zur Erfüllung der Dienstpflichten dauernd unfähig (dienstunfähig). -/
  dauerndDienstunfaehig : Bool
  /-- E4: anderweitig verwendbar (negative condition: exclusion from retirement). -/
  anderweitigVerwendbar : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 26 Abs. 1 verdict. Silent when no lifetime tenure; Holds when
    E2 and E3 hold and E4 does not; otherwise Negated. -/
def section26Verdict (f : Section26Facts) : StatutoryVerdict :=
  if f.aufLebenszeit then
    (if f.gesundheitlichBedingt && f.dauerndDienstunfaehig && !f.anderweitigVerwendbar
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a lifetime civil servant: § 26 Abs. 1 is not engaged. -/
def factsSilent : Section26Facts :=
  { aufLebenszeit := false, gesundheitlichBedingt := false,
    dauerndDienstunfaehig := false, anderweitigVerwendbar := false }

/-- Lifetime civil servant, health-related permanent incapacity, not deployable elsewhere (4 of 4 conditions). -/
def factsRetire : Section26Facts :=
  { aufLebenszeit := true, gesundheitlichBedingt := true,
    dauerndDienstunfaehig := true, anderweitigVerwendbar := false }

/-- Same as factsRetire, but the civil servant can be deployed elsewhere. -/
def factsDeployable : Section26Facts :=
  { aufLebenszeit := true, gesundheitlichBedingt := true,
    dauerndDienstunfaehig := true, anderweitigVerwendbar := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section26Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a civil servant who can still be deployed elsewhere is not retired. -/
theorem negated_witness : section26Verdict factsDeployable = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: permanent health-related incapacity without other deployability. -/
theorem holds_witness : section26Verdict factsRetire = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only E4 (anderweitig verwendbar) from false to true
    turns Holds into Negated. -/
theorem boundary_witness :
    section26Verdict factsRetire = StatutoryVerdict.holds ∧
    section26Verdict factsDeployable = StatutoryVerdict.negated ∧
    factsRetire.aufLebenszeit = factsDeployable.aufLebenszeit ∧
    factsRetire.gesundheitlichBedingt = factsDeployable.gesundheitlichBedingt ∧
    factsRetire.dauerndDienstunfaehig = factsDeployable.dauerndDienstunfaehig ∧
    factsRetire.anderweitigVerwendbar = false ∧
    factsDeployable.anderweitigVerwendbar = true := by
  decide

/-- Holds forces E1 to E3 and the absence of E4. -/
theorem holds_requires_all_elements (f : Section26Facts)
    (h : section26Verdict f = StatutoryVerdict.holds) :
    f.aufLebenszeit = true ∧ f.gesundheitlichBedingt = true ∧
    f.dauerndDienstunfaehig = true ∧ f.anderweitigVerwendbar = false := by
  cases f with
  | mk a g d w =>
    cases a <;> cases g <;> cases d <;> cases w <;> revert h <;> decide

/-- Silent is reached only when the trigger E1 is absent. -/
theorem silent_requires_no_lifetime_tenure (f : Section26Facts)
    (h : section26Verdict f = StatutoryVerdict.silent) :
    f.aufLebenszeit = false := by
  cases f with
  | mk a g d w =>
    cases a <;> cases g <;> cases d <;> cases w <;> revert h <;> decide

end NormVM.Clusters.BeamtstgS26
