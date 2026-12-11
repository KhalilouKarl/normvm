import NormVM.DeonticCore

-- GKG 2004 § 52 Abs. 5 (interim fee basis while the value is open in finance-court proceedings).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.Gkg2004S52

open NormVM.DeonticCore

/-- The three conditions of § 52 Abs. 5 as Boolean facts about one proceeding. -/
structure Section52Facts where
  /-- E1: Solange der Wert nicht festgesetzt ist (trigger). -/
  wertNichtFestgesetzt : Bool
  /-- E2: Verfahren vor den Gerichten der Finanzgerichtsbarkeit. -/
  fgVerfahren : Bool
  /-- E3: der maßgebende Wert ergibt sich nicht unmittelbar aus den Verfahrensakten. -/
  wertNichtAusAkten : Bool
  deriving DecidableEq, Repr

/-- Number of the three § 52 Abs. 5 conditions that hold (0 to 3). -/
def Section52Facts.satisfiedCount (f : Section52Facts) : Nat :=
  cond f.wertNichtFestgesetzt 1 0 + cond f.fgVerfahren 1 0 + cond f.wertNichtAusAkten 1 0

/-- Three-valued verdict. Silent when the value is already fixed (norm not engaged);
    Holds only when all three conditions hold; otherwise Negated. -/
def section52Verdict (f : Section52Facts) : StatutoryVerdict :=
  if f.wertNichtFestgesetzt then
    (if f.fgVerfahren && f.wertNichtAusAkten
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Value already fixed: § 52 Abs. 5 is not engaged. -/
def factsFixed : Section52Facts :=
  { wertNichtFestgesetzt := false, fgVerfahren := true, wertNichtAusAkten := true }

/-- Finance-court condition missing (for example a proceeding outside the finance courts). -/
def factsNotFinance : Section52Facts :=
  { wertNichtFestgesetzt := true, fgVerfahren := false, wertNichtAusAkten := true }

/-- All three conditions hold. -/
def factsOpen : Section52Facts :=
  { wertNichtFestgesetzt := true, fgVerfahren := true, wertNichtAusAkten := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section52Verdict factsFixed = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section52Verdict factsNotFinance = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section52Verdict factsOpen = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: removing the finance-court condition from the Holds vector
    flips Holds to Negated and lowers the count of satisfied conditions from 3 to 2. -/
theorem boundary_witness :
    factsOpen.satisfiedCount = 3 ∧ factsNotFinance.satisfiedCount = 2 ∧
    section52Verdict factsOpen = StatutoryVerdict.holds ∧
    section52Verdict factsNotFinance = StatutoryVerdict.negated ∧
    factsOpen.satisfiedCount = factsNotFinance.satisfiedCount + 1 := by
  decide

/-- Holds forces every § 52 Abs. 5 condition. -/
theorem holds_requires_all_elements (f : Section52Facts)
    (h : section52Verdict f = StatutoryVerdict.holds) :
    f.wertNichtFestgesetzt = true ∧ f.fgVerfahren = true ∧
    f.wertNichtAusAkten = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the value is already fixed. -/
theorem silent_requires_value_fixed (f : Section52Facts)
    (h : section52Verdict f = StatutoryVerdict.silent) :
    f.wertNichtFestgesetzt = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.Gkg2004S52
