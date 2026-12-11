import NormVM.DeonticCore

-- FamFG § 81 Abs. 4 (Kostenauferlegung auf einen Dritten): formal three-element test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS81

open NormVM.DeonticCore

/-- The three § 81 Abs. 4 elements as Boolean facts. -/
structure Section81Facts where
  /-- Kosten sollen einem Dritten auferlegt werden (trigger). -/
  isDritter : Bool
  /-- Die Tätigkeit des Gerichts wurde durch ihn veranlasst. -/
  taetigkeitDurchIhnVeranlasst : Bool
  /-- Ihn trifft ein grobes Verschulden. -/
  grobesVerschulden : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 81 Abs. 4 verdict. Silent when the third-party trigger is absent;
    Holds only when both further conditions hold; otherwise Negated. -/
def section81Verdict (f : Section81Facts) : StatutoryVerdict :=
  if f.isDritter then
    (if f.taetigkeitDurchIhnVeranlasst && f.grobesVerschulden
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a third party: Abs. 4 is not engaged. -/
def factsSilent : Section81Facts :=
  { isDritter := false, taetigkeitDurchIhnVeranlasst := true, grobesVerschulden := true }

/-- Third party, causation present, but no gross fault. -/
def factsNoFault : Section81Facts :=
  { isDritter := true, taetigkeitDurchIhnVeranlasst := true, grobesVerschulden := false }

/-- Third party whose activity caused the court's work and who bears gross fault. -/
def factsAct : Section81Facts :=
  { isDritter := true, taetigkeitDurchIhnVeranlasst := true, grobesVerschulden := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section81Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: gross fault missing. -/
theorem negated_witness : section81Verdict factsNoFault = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : section81Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only gross fault changes Holds to Negated. -/
theorem boundary_witness :
    section81Verdict factsAct = StatutoryVerdict.holds ∧
    section81Verdict { factsAct with grobesVerschulden := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every § 81 Abs. 4 element. -/
theorem holds_requires_all_elements (f : Section81Facts)
    (h : section81Verdict f = StatutoryVerdict.holds) :
    f.isDritter = true ∧ f.taetigkeitDurchIhnVeranlasst = true ∧
    f.grobesVerschulden = true := by
  cases f with
  | mk d t g =>
    cases d <;> cases t <;> cases g <;> revert h <;> decide

/-- Silent is reached only when the third-party trigger is absent. -/
theorem silent_requires_trigger (f : Section81Facts)
    (h : section81Verdict f = StatutoryVerdict.silent) :
    f.isDritter = false := by
  cases f with
  | mk d t g =>
    cases d <;> cases t <;> cases g <;> revert h <;> decide

end NormVM.Clusters.FamfgS81
