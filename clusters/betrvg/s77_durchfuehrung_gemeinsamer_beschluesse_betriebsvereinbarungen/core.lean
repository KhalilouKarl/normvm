import NormVM.DeonticCore

-- BetrVG § 77 Abs. 2 Satz 1 (Betriebsvereinbarung: gemeinsamer Beschluss und Schriftform).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetrvgS77

open NormVM.DeonticCore

/-- The three elements of § 77 Abs. 2 Satz 1 as Boolean facts about one instrument. -/
structure Section77Facts where
  /-- E1: Gegenstand ist eine Betriebsvereinbarung (trigger). -/
  betriebsvereinbarung : Bool
  /-- E2: von Betriebsrat und Arbeitgeber gemeinsam beschlossen. -/
  gemeinsamBeschlossen : Bool
  /-- E3: schriftlich niedergelegt. -/
  schriftlichNiedergelegt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the instrument is not a Betriebsvereinbarung;
    Holds only when E2 and E3 also hold; otherwise Negated. -/
def section77Verdict (f : Section77Facts) : StatutoryVerdict :=
  if f.betriebsvereinbarung then
    (if f.gemeinsamBeschlossen && f.schriftlichNiedergelegt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Betriebsvereinbarung at all: § 77 Abs. 2 Satz 1 is not engaged. -/
def factsSilent : Section77Facts :=
  { betriebsvereinbarung := false, gemeinsamBeschlossen := false,
    schriftlichNiedergelegt := false }

/-- A Betriebsvereinbarung that was not decided jointly (E2 fails). -/
def factsNotJoint : Section77Facts :=
  { betriebsvereinbarung := true, gemeinsamBeschlossen := false,
    schriftlichNiedergelegt := true }

/-- A Betriebsvereinbarung decided jointly and in writing (all elements hold). -/
def factsHolds : Section77Facts :=
  { betriebsvereinbarung := true, gemeinsamBeschlossen := true,
    schriftlichNiedergelegt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section77Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a Betriebsvereinbarung not decided jointly. -/
theorem negated_witness : section77Verdict factsNotJoint = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: joint decision and written form. -/
theorem holds_witness : section77Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only E2 (joint decision) from Holds to not-joint
    flips the verdict from Holds to Negated. -/
theorem boundary_witness :
    section77Verdict factsHolds = StatutoryVerdict.holds ∧
    section77Verdict { factsHolds with gemeinsamBeschlossen := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element of § 77 Abs. 2 Satz 1. -/
theorem holds_requires_all_elements (f : Section77Facts)
    (h : section77Verdict f = StatutoryVerdict.holds) :
    f.betriebsvereinbarung = true ∧ f.gemeinsamBeschlossen = true ∧
    f.schriftlichNiedergelegt = true := by
  cases f with
  | mk b g s =>
    cases b <;> cases g <;> cases s <;> revert h <;> decide

/-- Silent is reached only when the instrument is not a Betriebsvereinbarung. -/
theorem silent_requires_no_instrument (f : Section77Facts)
    (h : section77Verdict f = StatutoryVerdict.silent) :
    f.betriebsvereinbarung = false := by
  cases f with
  | mk b g s =>
    cases b <;> cases g <;> cases s <;> revert h <;> decide

end NormVM.Clusters.BetrvgS77
