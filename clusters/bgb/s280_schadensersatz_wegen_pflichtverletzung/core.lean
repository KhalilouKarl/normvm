import NormVM.DeonticCore

-- BGB § 280 Abs. 1 (Schadensersatz wegen Pflichtverletzung): formal conditions of the claim.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BgbS280

open NormVM.DeonticCore

/-- The three § 280 Abs. 1 conditions as Boolean facts about one obligation. -/
structure Bgb280Facts where
  /-- Schuldner verletzt eine Pflicht aus dem Schuldverhältnis. -/
  pflichtVerletzt : Bool
  /-- Ein Schaden entsteht hierdurch. -/
  schadenEntstanden : Bool
  /-- Schuldner hat die Pflichtverletzung nicht zu vertreten (Ausnahme in Satz 2). -/
  nichtZuVertreten : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 280 Abs. 1 verdict. Silent when no Pflichtverletzung is present;
    Holds when breach and damage are present and the debtor is responsible;
    otherwise Negated. -/
def bgb280Verdict (f : Bgb280Facts) : StatutoryVerdict :=
  if f.pflichtVerletzt then
    (if f.schadenEntstanden && !f.nichtZuVertreten
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Pflichtverletzung: § 280 Abs. 1 is not engaged. -/
def factsSilent : Bgb280Facts :=
  { pflichtVerletzt := false, schadenEntstanden := false, nichtZuVertreten := false }

/-- Breach with damage, but the debtor is not responsible: the exception of Satz 2 applies. -/
def factsExempt : Bgb280Facts :=
  { pflichtVerletzt := true, schadenEntstanden := true, nichtZuVertreten := true }

/-- Breach with damage, debtor responsible: the claim arises. -/
def factsClaim : Bgb280Facts :=
  { pflichtVerletzt := true, schadenEntstanden := true, nichtZuVertreten := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : bgb280Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the debtor is not responsible for the breach. -/
theorem negated_witness : bgb280Verdict factsExempt = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: breach, damage, and responsibility of the debtor. -/
theorem holds_witness : bgb280Verdict factsClaim = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two inputs differ only in nichtZuVertreten,
    and the verdict flips from Holds to Negated. -/
theorem boundary_witness :
    bgb280Verdict factsClaim = StatutoryVerdict.holds ∧
    bgb280Verdict factsExempt = StatutoryVerdict.negated ∧
    factsClaim.pflichtVerletzt = factsExempt.pflichtVerletzt ∧
    factsClaim.schadenEntstanden = factsExempt.schadenEntstanden := by
  decide

/-- Holds forces every required condition: breach, damage, and no exemption. -/
theorem holds_requires_each_element (f : Bgb280Facts)
    (h : bgb280Verdict f = StatutoryVerdict.holds) :
    f.pflichtVerletzt = true ∧ f.schadenEntstanden = true ∧
    f.nichtZuVertreten = false := by
  cases f with
  | mk p s n =>
    cases p <;> cases s <;> cases n <;> revert h <;> decide

/-- Silent is reached only when no Pflichtverletzung is present. -/
theorem silent_requires_no_breach (f : Bgb280Facts)
    (h : bgb280Verdict f = StatutoryVerdict.silent) :
    f.pflichtVerletzt = false := by
  cases f with
  | mk p s n =>
    cases p <;> cases s <;> cases n <;> revert h <;> decide

end NormVM.Clusters.BgbS280
