import NormVM.DeonticCore

-- SGG § 151 Abs. 1 (Berufungsfrist und Form der Berufung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS151

open NormVM.DeonticCore

/-- The four conditions of SGG § 151 Abs. 1 as Boolean facts about one appeal. -/
structure Sgg151Facts where
  /-- E1: eine Berufung wird eingelegt (trigger). -/
  appealLodged : Bool
  /-- E2: bei dem Landessozialgericht eingelegt. -/
  atLandessozialgericht : Bool
  /-- E3: innerhalb eines Monats nach Zustellung des Urteils. -/
  withinOneMonth : Bool
  /-- E4: schriftlich oder zu Protokoll des Urkundsbeamten der Geschäftsstelle. -/
  writtenOrRecord : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no appeal is lodged; Holds only when
    all four conditions hold; otherwise Negated. -/
def sgg151Verdict (f : Sgg151Facts) : StatutoryVerdict :=
  if f.appealLodged then
    (if f.atLandessozialgericht && f.withinOneMonth && f.writtenOrRecord
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No appeal lodged: § 151 Abs. 1 is not engaged. -/
def factsSilent : Sgg151Facts :=
  { appealLodged := false, atLandessozialgericht := false, withinOneMonth := false,
    writtenOrRecord := false }

/-- Appeal lodged at the Landessozialgericht in writing, but outside the one-month period. -/
def factsLate : Sgg151Facts :=
  { appealLodged := true, atLandessozialgericht := true, withinOneMonth := false,
    writtenOrRecord := true }

/-- Appeal lodged at the Landessozialgericht in writing within one month (all conditions). -/
def factsTimely : Sgg151Facts :=
  { appealLodged := true, atLandessozialgericht := true, withinOneMonth := true,
    writtenOrRecord := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg151Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: an appeal filed after the one-month period. -/
theorem negated_witness : sgg151Verdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: an appeal meeting all four conditions. -/
theorem holds_witness : sgg151Verdict factsTimely = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two facts differ only in the one-month condition, and the verdict
    flips from Negated to Holds. -/
theorem boundary_witness :
    factsLate.appealLodged = factsTimely.appealLodged ∧
    factsLate.atLandessozialgericht = factsTimely.atLandessozialgericht ∧
    factsLate.writtenOrRecord = factsTimely.writtenOrRecord ∧
    factsLate.withinOneMonth = false ∧ factsTimely.withinOneMonth = true ∧
    sgg151Verdict factsLate = StatutoryVerdict.negated ∧
    sgg151Verdict factsTimely = StatutoryVerdict.holds := by
  decide

/-- Holds forces every § 151 Abs. 1 condition, including the one-month period. -/
theorem holds_requires_all_elements (f : Sgg151Facts)
    (h : sgg151Verdict f = StatutoryVerdict.holds) :
    f.appealLodged = true ∧ f.atLandessozialgericht = true ∧
    f.withinOneMonth = true ∧ f.writtenOrRecord = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no appeal is lodged. -/
theorem silent_requires_no_appeal (f : Sgg151Facts)
    (h : sgg151Verdict f = StatutoryVerdict.silent) :
    f.appealLodged = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.SggS151
