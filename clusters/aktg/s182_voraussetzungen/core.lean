import NormVM.DeonticCore

-- AktG § 182 Abs. 1 Satz 1, 4 and 5 (Voraussetzungen der Kapitalerhöhung gegen Einlagen):
-- formal conditions. Scientific research artifact. Provides no legal or tax advice.
-- See literate.norm.md.

namespace NormVM.Clusters.AktgS182

open NormVM.DeonticCore

/-- Conditions of AktG § 182 Abs. 1 as Boolean facts about one resolved capital increase. -/
structure Section182Facts where
  /-- Trigger: eine Erhöhung des Grundkapitals gegen Einlagen wird beschlossen. -/
  capitalIncreaseAgainstContributions : Bool
  /-- Satz 1: Mehrheit von mindestens drei Viertel des vertretenen Grundkapitals. -/
  threeQuarterMajorityRepresented : Bool
  /-- Satz 4: die Kapitalerhöhung wird durch Ausgabe neuer Aktien ausgeführt. -/
  executedByNewShares : Bool
  /-- Satz 5 Voraussetzung: die Gesellschaft hat Stückaktien. -/
  noParValueShares : Bool
  /-- Satz 5: die Zahl der Aktien erhöht sich in demselben Verhältnis wie das Grundkapital. -/
  shareCountProportional : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no capital increase against contributions is resolved;
    Holds only when the three-quarter majority, the new-shares execution and, for Stückaktien,
    the proportional increase in the number of shares all hold; otherwise Negated. -/
def section182Verdict (f : Section182Facts) : StatutoryVerdict :=
  if f.capitalIncreaseAgainstContributions then
    (if f.threeQuarterMajorityRepresented && f.executedByNewShares
        && (!f.noParValueShares || f.shareCountProportional)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No capital increase against contributions: § 182 Abs. 1 is not engaged. -/
def factsSilent : Section182Facts :=
  { capitalIncreaseAgainstContributions := false, threeQuarterMajorityRepresented := false,
    executedByNewShares := false, noParValueShares := false, shareCountProportional := false }

/-- Capital increase against contributions with all conditions met (no-par-value shares absent). -/
def factsHolds : Section182Facts :=
  { capitalIncreaseAgainstContributions := true, threeQuarterMajorityRepresented := true,
    executedByNewShares := true, noParValueShares := false, shareCountProportional := false }

/-- Same as factsHolds, but the majority is below three quarters. -/
def factsNoMajority : Section182Facts :=
  { capitalIncreaseAgainstContributions := true, threeQuarterMajorityRepresented := false,
    executedByNewShares := true, noParValueShares := false, shareCountProportional := false }

/-- Capital increase with several conditions failing (no majority, not executed by new shares,
    Stückaktien without a proportional increase in the number of shares). -/
def factsMultiFail : Section182Facts :=
  { capitalIncreaseAgainstContributions := true, threeQuarterMajorityRepresented := false,
    executedByNewShares := false, noParValueShares := true, shareCountProportional := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section182Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section182Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section182Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the three-quarter majority from present to absent turns Holds
    into Negated. -/
theorem boundary_witness :
    section182Verdict factsHolds = StatutoryVerdict.holds ∧
    section182Verdict factsNoMajority = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the majority, the new-shares execution and, where Stückaktien
    are present, the proportional increase in the number of shares. -/
theorem holds_requires_all_elements (f : Section182Facts)
    (h : section182Verdict f = StatutoryVerdict.holds) :
    f.capitalIncreaseAgainstContributions = true ∧ f.threeQuarterMajorityRepresented = true ∧
    f.executedByNewShares = true ∧
    (f.noParValueShares = false ∨ f.shareCountProportional = true) := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no capital increase against contributions is resolved. -/
theorem silent_requires_no_trigger (f : Section182Facts)
    (h : section182Verdict f = StatutoryVerdict.silent) :
    f.capitalIncreaseAgainstContributions = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.AktgS182
