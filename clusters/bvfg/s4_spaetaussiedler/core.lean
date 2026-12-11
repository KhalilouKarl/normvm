import NormVM.DeonticCore

-- BVFG § 4 Abs. 1 (Spätaussiedler): formal condition test for one operative rule.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BvfgS4

open NormVM.DeonticCore

/-- The four conditions of § 4 Abs. 1 as Boolean facts about one person. -/
structure Section4Facts where
  /-- E1: Verlassen der Republiken der ehemaligen Sowjetunion nach dem 31. Dezember 1992 im Wege des Aufnahmeverfahrens. -/
  ussrExitAufnahme : Bool
  /-- E2: innerhalb von sechs Monaten im Geltungsbereich des Gesetzes ständigen Aufenthalt genommen. -/
  settledWithinSixMonths : Bool
  /-- E3: Stichtagsvoraussetzung nach Nr. 1, 2 oder 3. -/
  stichtagCriterion : Bool
  /-- E4: zuvor Wohnsitz in den Aussiedlungsgebieten. -/
  wohnsitzAussiedlungsgebiete : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 4 Abs. 1 verdict. Silent when E1 fails (rule not engaged);
    Holds only when E1 to E4 all hold; otherwise Negated. -/
def section4Verdict (f : Section4Facts) : StatutoryVerdict :=
  if f.ussrExitAufnahme then
    (if f.settledWithinSixMonths && f.stichtagCriterion && f.wohnsitzAussiedlungsgebiete
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No exit via the admission procedure: § 4 Abs. 1 is not engaged. -/
def factsSilent : Section4Facts :=
  { ussrExitAufnahme := false, settledWithinSixMonths := false, stichtagCriterion := false,
    wohnsitzAussiedlungsgebiete := false }

/-- Exit via the admission procedure, but no prior residence in the resettlement areas. -/
def factsNoWohnsitz : Section4Facts :=
  { ussrExitAufnahme := true, settledWithinSixMonths := true, stichtagCriterion := true,
    wohnsitzAussiedlungsgebiete := false }

/-- All four conditions of Abs. 1 hold. -/
def factsHolds : Section4Facts :=
  { ussrExitAufnahme := true, settledWithinSixMonths := true, stichtagCriterion := true,
    wohnsitzAussiedlungsgebiete := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section4Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: E1 holds, E4 fails. -/
theorem negated_witness : section4Verdict factsNoWohnsitz = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions hold. -/
theorem holds_witness : section4Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: two inputs differing only in E4 (wohnsitz) receive different verdicts. -/
theorem boundary_witness :
    section4Verdict factsNoWohnsitz = StatutoryVerdict.negated ∧
    section4Verdict factsHolds = StatutoryVerdict.holds ∧
    factsNoWohnsitz.wohnsitzAussiedlungsgebiete = false ∧
    factsHolds.wohnsitzAussiedlungsgebiete = true := by
  decide

/-- Holds forces every condition of Abs. 1, including E1 (the trigger). -/
theorem holds_requires_all_elements (f : Section4Facts)
    (h : section4Verdict f = StatutoryVerdict.holds) :
    f.ussrExitAufnahme = true ∧ f.settledWithinSixMonths = true ∧
    f.stichtagCriterion = true ∧ f.wohnsitzAussiedlungsgebiete = true := by
  cases f with
  | mk e s k w =>
    cases e <;> cases s <;> cases k <;> cases w <;> revert h <;> decide

/-- Silent is reached only when E1 (the trigger) is absent. -/
theorem silent_requires_no_trigger (f : Section4Facts)
    (h : section4Verdict f = StatutoryVerdict.silent) :
    f.ussrExitAufnahme = false := by
  cases f with
  | mk e s k w =>
    cases e <;> cases s <;> cases k <;> cases w <;> revert h <;> decide

end NormVM.Clusters.BvfgS4
