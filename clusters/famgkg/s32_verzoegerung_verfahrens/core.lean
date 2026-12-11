import NormVM.DeonticCore

-- FamGKG § 32 (Verzögerung des Verfahrens): formal condition test for the delay-fee rule.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamgkgS32

open NormVM.DeonticCore

/-- The three condition elements of FamGKG § 32 as Boolean facts about one case. -/
structure Famgkg32Facts where
  /-- Trigger: durch Verschulden eines Beteiligten oder seines Vertreters ist die Vertagung oder
      die Anberaumung eines neuen Termins nötig oder die Erledigung durch nachträgliches Vorbringen verzögert worden. -/
  verzoegerungDurchVerschulden : Bool
  /-- Das Verfahren ist eine selbständige Familienstreitsache. -/
  selbstaendigeFamilienstreitsache : Bool
  /-- Der Fall ist nicht der Fall des § 335 der Zivilprozessordnung. -/
  nichtFall335Zpo : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three conditions hold;
    otherwise Negated. -/
def famgkg32Verdict (f : Famgkg32Facts) : StatutoryVerdict :=
  if f.verzoegerungDurchVerschulden then
    (if f.selbstaendigeFamilienstreitsache && f.nichtFall335Zpo
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No delay caused by fault: the rule is not engaged. -/
def factsSilent : Famgkg32Facts :=
  { verzoegerungDurchVerschulden := false, selbstaendigeFamilienstreitsache := false,
    nichtFall335Zpo := false }

/-- Delay caused by fault, but not an independent family dispute. -/
def factsNoFamilienstreit : Famgkg32Facts :=
  { verzoegerungDurchVerschulden := true, selbstaendigeFamilienstreitsache := false,
    nichtFall335Zpo := false }

/-- Delay caused by fault in an independent family dispute, outside the § 335 ZPO case: all conditions met. -/
def factsHolds : Famgkg32Facts :=
  { verzoegerungDurchVerschulden := true, selbstaendigeFamilienstreitsache := true,
    nichtFall335Zpo := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : famgkg32Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: not an independent family dispute. -/
theorem negated_witness : famgkg32Verdict factsNoFamilienstreit = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : famgkg32Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the family-dispute element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    famgkg32Verdict factsHolds = StatutoryVerdict.holds ∧
    famgkg32Verdict { factsHolds with selbstaendigeFamilienstreitsache := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element, including the § 335 ZPO exception clause. -/
theorem holds_requires_all_elements (f : Famgkg32Facts)
    (h : famgkg32Verdict f = StatutoryVerdict.holds) :
    f.verzoegerungDurchVerschulden = true ∧ f.selbstaendigeFamilienstreitsache = true ∧
    f.nichtFall335Zpo = true := by
  cases f with
  | mk v s n =>
    cases v <;> cases s <;> cases n <;> revert h <;> decide

end NormVM.Clusters.FamgkgS32
