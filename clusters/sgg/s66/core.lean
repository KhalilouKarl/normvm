import NormVM.DeonticCore

-- SGG § 66 Abs. 2 Satz 1 (Einlegung eines Rechtsbehelfs bei unterbliebener oder unrichtiger Belehrung):
-- formal condition test for the one-year filing limit.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS66

open NormVM.DeonticCore

/-- The four condition elements of SGG § 66 Abs. 2 Satz 1 as Boolean facts about one case. -/
structure Sgg66Facts where
  /-- Trigger: die Belehrung ist unterblieben oder unrichtig erteilt. -/
  belehrungFehlerhaft : Bool
  /-- Die Einlegung erfolgt innerhalb eines Jahres seit Zustellung, Eröffnung oder Verkündung. -/
  einlegungInnerhalbJahresfrist : Bool
  /-- Die Einlegung vor Ablauf der Jahresfrist war infolge höherer Gewalt unmöglich. -/
  hoehereGewaltUnmoeglich : Bool
  /-- Eine schriftliche oder elektronische Belehrung erfolgte dahin, dass ein Rechtsbehelf nicht gegeben sei. -/
  belehrungKeinRechtsbehelf : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds when at least one of the three
    alternatives holds; otherwise Negated. -/
def sgg66Verdict (f : Sgg66Facts) : StatutoryVerdict :=
  if f.belehrungFehlerhaft then
    (if f.einlegungInnerhalbJahresfrist || f.hoehereGewaltUnmoeglich || f.belehrungKeinRechtsbehelf
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No defective instruction: the rule is not engaged. -/
def factsSilent : Sgg66Facts :=
  { belehrungFehlerhaft := false, einlegungInnerhalbJahresfrist := false,
    hoehereGewaltUnmoeglich := false, belehrungKeinRechtsbehelf := false }

/-- Defective instruction, filing outside the year, no exception applies. -/
def factsNegated : Sgg66Facts :=
  { belehrungFehlerhaft := true, einlegungInnerhalbJahresfrist := false,
    hoehereGewaltUnmoeglich := false, belehrungKeinRechtsbehelf := false }

/-- Defective instruction, filing within the year. -/
def factsHolds : Sgg66Facts :=
  { belehrungFehlerhaft := true, einlegungInnerhalbJahresfrist := true,
    hoehereGewaltUnmoeglich := false, belehrungKeinRechtsbehelf := false }

/-- Defective instruction, filing outside the year, but force majeure prevented earlier filing. -/
def factsHoldsForce : Sgg66Facts :=
  { belehrungFehlerhaft := true, einlegungInnerhalbJahresfrist := false,
    hoehereGewaltUnmoeglich := true, belehrungKeinRechtsbehelf := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg66Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : sgg66Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: filing within the year after a defective instruction. -/
theorem holds_witness : sgg66Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the one-year element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgg66Verdict factsHolds = StatutoryVerdict.holds ∧
    sgg66Verdict { factsHolds with einlegungInnerhalbJahresfrist := false } = StatutoryVerdict.negated := by
  decide

/-- Holds requires the trigger and at least one of the three alternatives. -/
theorem holds_requires_trigger_and_alternative (f : Sgg66Facts)
    (h : sgg66Verdict f = StatutoryVerdict.holds) :
    f.belehrungFehlerhaft = true ∧
    (f.einlegungInnerhalbJahresfrist || f.hoehereGewaltUnmoeglich || f.belehrungKeinRechtsbehelf) = true := by
  cases f with
  | mk b e g r =>
    cases b <;> cases e <;> cases g <;> cases r <;> revert h <;> decide

end NormVM.Clusters.SggS66
