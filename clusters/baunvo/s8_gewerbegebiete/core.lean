import NormVM.DeonticCore

-- BauNVO § 8 Abs. 3 Satz 1 Nr. 1 (Wohnungen im Gewerbegebiet als Ausnahme).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BaunvoS8

open NormVM.DeonticCore

/-- The four conditions of BauNVO § 8 Abs. 3 Satz 1 Nr. 1 as Boolean facts about one dwelling. -/
structure Section8Abs3Facts where
  /-- Vorhaben liegt in einem Gewerbegebiet (Abs. 1 Satz 1). -/
  inGewerbegebiet : Bool
  /-- Wohnung für Aufsichts- oder Bereitschaftsperson, Betriebsinhaber oder Betriebsleiter. -/
  wohnungFuerPersonal : Bool
  /-- Dem Gewerbebetrieb zugeordnet. -/
  zugeordnet : Bool
  /-- Gegenüber dem Gewerbebetrieb in Grundfläche und Baumasse untergeordnet. -/
  untergeordnet : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the Gewerbegebiet condition is absent;
    Holds only when all four conditions hold; otherwise Negated. -/
def section8Abs3Verdict (f : Section8Abs3Facts) : StatutoryVerdict :=
  if f.inGewerbegebiet then
    (if f.wohnungFuerPersonal && f.zugeordnet && f.untergeordnet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Outside a Gewerbegebiet: the rule is not engaged. -/
def factsOutside : Section8Abs3Facts :=
  { inGewerbegebiet := false, wohnungFuerPersonal := true, zugeordnet := true,
    untergeordnet := true }

/-- Inside a Gewerbegebiet, but the dwelling is not for a listed person. -/
def factsNoDwelling : Section8Abs3Facts :=
  { inGewerbegebiet := true, wohnungFuerPersonal := false, zugeordnet := true,
    untergeordnet := true }

/-- All four conditions hold. -/
def factsHolds : Section8Abs3Facts :=
  { inGewerbegebiet := true, wohnungFuerPersonal := true, zugeordnet := true,
    untergeordnet := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section8Abs3Verdict factsOutside = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a dwelling for a person outside the listed group. -/
theorem negated_witness : section8Abs3Verdict factsNoDwelling = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions hold. -/
theorem holds_witness : section8Abs3Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the personal-group condition flips Holds to Negated. -/
theorem boundary_witness :
    section8Abs3Verdict factsHolds = StatutoryVerdict.holds ∧
    section8Abs3Verdict factsNoDwelling = StatutoryVerdict.negated ∧
    factsNoDwelling.inGewerbegebiet = factsHolds.inGewerbegebiet ∧
    factsNoDwelling.zugeordnet = factsHolds.zugeordnet ∧
    factsNoDwelling.untergeordnet = factsHolds.untergeordnet ∧
    factsNoDwelling.wohnungFuerPersonal = false ∧ factsHolds.wohnungFuerPersonal = true := by
  decide

/-- Holds forces every condition, including the Gewerbegebiet condition. -/
theorem holds_requires_all_elements (f : Section8Abs3Facts)
    (h : section8Abs3Verdict f = StatutoryVerdict.holds) :
    f.inGewerbegebiet = true ∧ f.wohnungFuerPersonal = true ∧
    f.zugeordnet = true ∧ f.untergeordnet = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the Gewerbegebiet condition is absent. -/
theorem silent_requires_no_gewerbegebiet (f : Section8Abs3Facts)
    (h : section8Abs3Verdict f = StatutoryVerdict.silent) :
    f.inGewerbegebiet = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.BaunvoS8
