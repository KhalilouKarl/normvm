import NormVM.DeonticCore

-- GewO § 35 Abs. 1 Satz 1 (Gewerbeuntersagung wegen Unzuverlässigkeit): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.GewoS35

open NormVM.DeonticCore

/-- The three conditions of GewO § 35 Abs. 1 Satz 1 as Boolean facts about one case. -/
structure Section35Facts where
  /-- E1: Tatsachen liegen vor. -/
  tatsachenVorliegen : Bool
  /-- E2: die Tatsachen tun die Unzuverlässigkeit dar (Gewerbetreibender oder Leitungsperson, in Bezug auf dieses Gewerbe). -/
  unzuverlaessigkeitDartun : Bool
  /-- E3: die Untersagung ist zum Schutze der Allgemeinheit oder der im Betrieb Beschäftigten erforderlich. -/
  erforderlichSchutz : Bool
  deriving DecidableEq, Repr

/-- Number of the three conditions that hold (0 to 3). -/
def Section35Facts.satisfiedCount (f : Section35Facts) : Nat :=
  cond f.tatsachenVorliegen 1 0 + cond f.unzuverlaessigkeitDartun 1 0
    + cond f.erforderlichSchutz 1 0

/-- Three-valued verdict. Silent when no facts are present; Holds only when all
    three conditions hold; otherwise Negated. -/
def section35Verdict (f : Section35Facts) : StatutoryVerdict :=
  if f.tatsachenVorliegen then
    (if f.unzuverlaessigkeitDartun && f.erforderlichSchutz
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No facts present: the norm is not engaged. -/
def factsSilent : Section35Facts :=
  { tatsachenVorliegen := false, unzuverlaessigkeitDartun := true, erforderlichSchutz := true }

/-- Facts present, unreliability shown, but no protection need (2 of 3). -/
def factsNoProtectionNeed : Section35Facts :=
  { tatsachenVorliegen := true, unzuverlaessigkeitDartun := true, erforderlichSchutz := false }

/-- All three conditions hold (3 of 3). -/
def factsAll : Section35Facts :=
  { tatsachenVorliegen := true, unzuverlaessigkeitDartun := true, erforderlichSchutz := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section35Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: facts without a protection need. -/
theorem negated_witness : section35Verdict factsNoProtectionNeed = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions hold. -/
theorem holds_witness : section35Verdict factsAll = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 2 versus 3 satisfied conditions:
    adding the protection need flips Negated to Holds. -/
theorem boundary_witness :
    factsNoProtectionNeed.satisfiedCount = 2 ∧ factsAll.satisfiedCount = 3 ∧
    section35Verdict factsNoProtectionNeed = StatutoryVerdict.negated ∧
    section35Verdict factsAll = StatutoryVerdict.holds ∧
    factsAll.satisfiedCount = factsNoProtectionNeed.satisfiedCount + 1 := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section35Facts)
    (h : section35Verdict f = StatutoryVerdict.holds) :
    f.tatsachenVorliegen = true ∧ f.unzuverlaessigkeitDartun = true ∧
    f.erforderlichSchutz = true := by
  cases f with
  | mk t u e =>
    cases t <;> cases u <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no facts are present. -/
theorem silent_requires_no_facts (f : Section35Facts)
    (h : section35Verdict f = StatutoryVerdict.silent) :
    f.tatsachenVorliegen = false := by
  cases f with
  | mk t u e =>
    cases t <;> cases u <;> cases e <;> revert h <;> decide

end NormVM.Clusters.GewoS35
