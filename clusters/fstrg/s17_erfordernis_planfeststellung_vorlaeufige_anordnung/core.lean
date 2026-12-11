import NormVM.DeonticCore

-- FStrG § 17 Abs. 2 (vorläufige Anordnung): formal conditions and three-valued verdict.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FstrgS17

open NormVM.DeonticCore

/-- The four conditions of FStrG § 17 Abs. 2 as Boolean facts about one case. -/
structure Section17Facts where
  /-- E1 (trigger): Planfeststellungs- oder Plangenehmigungsverfahren ist eingeleitet. -/
  verfahrenEingeleitet : Bool
  /-- E2: nach Anhörung der betroffenen Gemeinde. -/
  gemeindeAngehoert : Bool
  /-- E3 (Nr. 1): an dem vorzeitigen Beginn besteht ein öffentliches Interesse. -/
  oeffentlichesInteresse : Bool
  /-- E4 (Nr. 2): die nach § 74 Abs. 2 VwVfG zu berücksichtigenden Interessen sind gewahrt. -/
  interessenGewahrt : Bool
  deriving DecidableEq, Repr

/-- Number of the four conditions that hold (0 to 4). -/
def Section17Facts.satisfiedCount (f : Section17Facts) : Nat :=
  cond f.verfahrenEingeleitet 1 0 + cond f.gemeindeAngehoert 1 0
    + cond f.oeffentlichesInteresse 1 0 + cond f.interessenGewahrt 1 0

/-- Three-valued verdict. Silent when no procedure is initiated;
    Holds only when all four conditions hold; otherwise Negated. -/
def section17Verdict (f : Section17Facts) : StatutoryVerdict :=
  if f.verfahrenEingeleitet then
    (if f.gemeindeAngehoert && f.oeffentlichesInteresse && f.interessenGewahrt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No initiated procedure: § 17 Abs. 2 is not engaged. -/
def factsSilent : Section17Facts :=
  { verfahrenEingeleitet := false, gemeindeAngehoert := false,
    oeffentlichesInteresse := false, interessenGewahrt := false }

/-- Procedure initiated, but the municipality was not heard (3 of 4). -/
def factsNoHearing : Section17Facts :=
  { verfahrenEingeleitet := true, gemeindeAngehoert := false,
    oeffentlichesInteresse := true, interessenGewahrt := true }

/-- All four conditions hold (4 of 4). -/
def factsOrder : Section17Facts :=
  { verfahrenEingeleitet := true, gemeindeAngehoert := true,
    oeffentlichesInteresse := true, interessenGewahrt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section17Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: procedure initiated, no hearing of the municipality. -/
theorem negated_witness : section17Verdict factsNoHearing = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions of Abs. 2 are met. -/
theorem holds_witness : section17Verdict factsOrder = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 3 versus 4 satisfied conditions:
    the hearing of the municipality flips Negated to Holds. -/
theorem boundary_witness :
    factsNoHearing.satisfiedCount = 3 ∧ factsOrder.satisfiedCount = 4 ∧
    section17Verdict factsNoHearing = StatutoryVerdict.negated ∧
    section17Verdict factsOrder = StatutoryVerdict.holds ∧
    factsOrder.satisfiedCount = factsNoHearing.satisfiedCount + 1 := by
  decide

/-- Holds forces every § 17 Abs. 2 condition. -/
theorem holds_requires_all_elements (f : Section17Facts)
    (h : section17Verdict f = StatutoryVerdict.holds) :
    f.verfahrenEingeleitet = true ∧ f.gemeindeAngehoert = true ∧
    f.oeffentlichesInteresse = true ∧ f.interessenGewahrt = true := by
  cases f with
  | mk v g o i =>
    cases v <;> cases g <;> cases o <;> cases i <;> revert h <;> decide

/-- Silent is reached only when no procedure is initiated. -/
theorem silent_requires_no_procedure (f : Section17Facts)
    (h : section17Verdict f = StatutoryVerdict.silent) :
    f.verfahrenEingeleitet = false := by
  cases f with
  | mk v g o i =>
    cases v <;> cases g <;> cases o <;> cases i <;> revert h <;> decide

end NormVM.Clusters.FstrgS17
