import NormVM.DeonticCore

-- GWB § 20 Abs. 3 Satz 1 (unbillige Behinderung durch Unternehmen mit überlegener Marktmacht).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.GwbS20

open NormVM.DeonticCore

/-- The four conditions of § 20 Abs. 3 Satz 1 as Boolean facts about one undertaking. -/
structure Section20Facts where
  /-- E1: gegenüber kleinen und mittleren Wettbewerbern überlegene Marktmacht. -/
  superiorMarketPower : Bool
  /-- E2: die Marktmacht wird ausgenutzt. -/
  marketPowerExploited : Bool
  /-- E3: solche Wettbewerber werden unmittelbar oder mittelbar behindert. -/
  competitorHindered : Bool
  /-- E4: die Behinderung ist unbillig. -/
  hindranceUnbillig : Bool
  deriving DecidableEq, Repr

/-- Number of the four § 20 Abs. 3 Satz 1 conditions that hold (0 to 4). -/
def Section20Facts.satisfiedCount (f : Section20Facts) : Nat :=
  cond f.superiorMarketPower 1 0 + cond f.marketPowerExploited 1 0
    + cond f.competitorHindered 1 0 + cond f.hindranceUnbillig 1 0

/-- Three-valued verdict. Silent when no superior market power is present;
    Holds only when all four conditions hold; otherwise Negated. -/
def section20Verdict (f : Section20Facts) : StatutoryVerdict :=
  if f.superiorMarketPower then
    (if f.marketPowerExploited && f.competitorHindered && f.hindranceUnbillig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No superior market power: § 20 Abs. 3 Satz 1 is not engaged. -/
def factsSilent : Section20Facts :=
  { superiorMarketPower := false, marketPowerExploited := false,
    competitorHindered := false, hindranceUnbillig := false }

/-- Superior market power is present, but the hindrance is not unbillig (3 of 4). -/
def factsJustified : Section20Facts :=
  { superiorMarketPower := true, marketPowerExploited := true,
    competitorHindered := true, hindranceUnbillig := false }

/-- All four conditions hold (4 of 4). -/
def factsAct : Section20Facts :=
  { superiorMarketPower := true, marketPowerExploited := true,
    competitorHindered := true, hindranceUnbillig := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section20Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a hindrance that is not unbillig. -/
theorem negated_witness : section20Verdict factsJustified = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions hold. -/
theorem holds_witness : section20Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 3 versus 4 satisfied conditions:
    the single condition hindrance_unbillig flips Negated to Holds. -/
theorem boundary_witness :
    factsJustified.satisfiedCount = 3 ∧ factsAct.satisfiedCount = 4 ∧
    section20Verdict factsJustified = StatutoryVerdict.negated ∧
    section20Verdict factsAct = StatutoryVerdict.holds ∧
    factsAct.satisfiedCount = factsJustified.satisfiedCount + 1 := by
  decide

/-- Holds forces every § 20 Abs. 3 Satz 1 condition. -/
theorem holds_requires_all_elements (f : Section20Facts)
    (h : section20Verdict f = StatutoryVerdict.holds) :
    f.superiorMarketPower = true ∧ f.marketPowerExploited = true ∧
    f.competitorHindered = true ∧ f.hindranceUnbillig = true := by
  cases f with
  | mk s e c u =>
    cases s <;> cases e <;> cases c <;> cases u <;> revert h <;> decide

/-- Silent is reached only when no superior market power is present. -/
theorem silent_requires_no_superior_power (f : Section20Facts)
    (h : section20Verdict f = StatutoryVerdict.silent) :
    f.superiorMarketPower = false := by
  cases f with
  | mk s e c u =>
    cases s <;> cases e <;> cases c <;> cases u <;> revert h <;> decide

end NormVM.Clusters.GwbS20
