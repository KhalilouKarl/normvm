import NormVM.DeonticCore

-- StVG § 18 Abs. 1 (Ersatzpflicht des Fahrzeugführers): formal element test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StvgS18

open NormVM.DeonticCore

/-- The three elements of StVG § 18 Abs. 1 as Boolean facts about one case. -/
structure Section18Facts where
  /-- E1: Fall des § 7 Abs. 1 (trigger). -/
  casePar7Abs1 : Bool
  /-- E2: die Person ist der Führer des Kraftfahrzeugs. -/
  fuehrerDesKraftfahrzeugs : Bool
  /-- E3: der Schaden ist durch ein Verschulden des Führers verursacht. -/
  verschuldenDesFuehrers : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 18 Abs. 1 verdict. Silent when E1 fails; Holds only when
    E1, E2 and E3 all hold; otherwise Negated. -/
def section18Verdict (f : Section18Facts) : StatutoryVerdict :=
  if f.casePar7Abs1 then
    (if f.fuehrerDesKraftfahrzeugs && f.verschuldenDesFuehrers
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- E1 absent: § 18 Abs. 1 is not engaged. -/
def factsSilent : Section18Facts :=
  { casePar7Abs1 := false, fuehrerDesKraftfahrzeugs := false, verschuldenDesFuehrers := false }

/-- Driver and E1 present, but no fault of the driver causes the damage. -/
def factsNoFault : Section18Facts :=
  { casePar7Abs1 := true, fuehrerDesKraftfahrzeugs := true, verschuldenDesFuehrers := false }

/-- All three elements present. -/
def factsHolds : Section18Facts :=
  { casePar7Abs1 := true, fuehrerDesKraftfahrzeugs := true, verschuldenDesFuehrers := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section18Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the damage is not caused by fault of the driver. -/
theorem negated_witness : section18Verdict factsNoFault = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section18Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two inputs differ only in E3 (fault of the driver),
    and the verdict flips from Holds to Negated. -/
theorem boundary_witness :
    factsHolds.verschuldenDesFuehrers = true ∧ factsNoFault.verschuldenDesFuehrers = false ∧
    factsHolds.casePar7Abs1 = factsNoFault.casePar7Abs1 ∧
    factsHolds.fuehrerDesKraftfahrzeugs = factsNoFault.fuehrerDesKraftfahrzeugs ∧
    section18Verdict factsHolds = StatutoryVerdict.holds ∧
    section18Verdict factsNoFault = StatutoryVerdict.negated := by
  decide

/-- Holds forces every § 18 Abs. 1 element. -/
theorem holds_requires_all_elements (f : Section18Facts)
    (h : section18Verdict f = StatutoryVerdict.holds) :
    f.casePar7Abs1 = true ∧ f.fuehrerDesKraftfahrzeugs = true ∧
    f.verschuldenDesFuehrers = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when E1 is absent. -/
theorem silent_requires_no_trigger (f : Section18Facts)
    (h : section18Verdict f = StatutoryVerdict.silent) :
    f.casePar7Abs1 = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StvgS18
