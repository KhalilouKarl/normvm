import NormVM.DeonticCore

-- FamGKG § 61 Abs. 1 (Abhilfe bei Verletzung des Anspruchs auf rechtliches Gehör):
-- formal condition test for the objection-remedy rule of subsection 1 only.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamgkgS61

open NormVM.DeonticCore

/-- The three elements of FamGKG § 61 Abs. 1 as Boolean facts about one case. -/
structure Famgkg61Facts where
  /-- Trigger: die Rüge eines durch die Entscheidung beschwerten Beteiligten. -/
  ruegeBeschwerterBeteiligter : Bool
  /-- Gegen die Entscheidung ist kein Rechtsmittel und kein anderer Rechtsbehelf gegeben (Nr. 1). -/
  keinRechtsbehelfGegeben : Bool
  /-- Das Gericht hat den Anspruch dieses Beteiligten auf rechtliches Gehör in entscheidungserheblicher Weise verletzt (Nr. 2). -/
  gehoerEntscheidungserheblichVerletzt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the objection trigger is absent; Holds only when both
    numbered conditions hold; otherwise Negated. -/
def famgkg61Verdict (f : Famgkg61Facts) : StatutoryVerdict :=
  if f.ruegeBeschwerterBeteiligter then
    (if f.keinRechtsbehelfGegeben && f.gehoerEntscheidungserheblichVerletzt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No objection raised: the rule is not engaged. -/
def factsSilent : Famgkg61Facts :=
  { ruegeBeschwerterBeteiligter := false, keinRechtsbehelfGegeben := false,
    gehoerEntscheidungserheblichVerletzt := false }

/-- Objection raised, but a Rechtsmittel or other Rechtsbehelf is still available. -/
def factsRemedyAvailable : Famgkg61Facts :=
  { ruegeBeschwerterBeteiligter := true, keinRechtsbehelfGegeben := false,
    gehoerEntscheidungserheblichVerletzt := true }

/-- Objection raised, no remedy available, right to be heard violated in a decision-relevant way. -/
def factsHolds : Famgkg61Facts :=
  { ruegeBeschwerterBeteiligter := true, keinRechtsbehelfGegeben := true,
    gehoerEntscheidungserheblichVerletzt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : famgkg61Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a remedy is still available. -/
theorem negated_witness : famgkg61Verdict factsRemedyAvailable = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three elements met. -/
theorem holds_witness : famgkg61Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the Gehör element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    famgkg61Verdict factsHolds = StatutoryVerdict.holds ∧
    famgkg61Verdict { factsHolds with gehoerEntscheidungserheblichVerletzt := false }
      = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element, including the trigger and both numbered conditions. -/
theorem holds_requires_all_elements (f : Famgkg61Facts)
    (h : famgkg61Verdict f = StatutoryVerdict.holds) :
    f.ruegeBeschwerterBeteiligter = true ∧ f.keinRechtsbehelfGegeben = true ∧
    f.gehoerEntscheidungserheblichVerletzt = true := by
  cases f with
  | mk r k g =>
    cases r <;> cases k <;> cases g <;> revert h <;> decide

end NormVM.Clusters.FamgkgS61
