import NormVM.DeonticCore

-- SGG § 178a Abs. 1 (Anhörungsrüge): formal condition test for the continuation rule.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS178a

open NormVM.DeonticCore

/-- The four condition elements of SGG § 178a Abs. 1 as Boolean facts about one case. -/
structure Sgg178aFacts where
  /-- Trigger: Rüge eines durch eine gerichtliche Entscheidung beschwerten Beteiligten. -/
  ruegeBeschwerterBeteiligter : Bool
  /-- Ein Rechtsmittel oder ein anderer Rechtsbehelf gegen die Entscheidung ist nicht gegeben (Nr. 1). -/
  keinRechtsbehelf : Bool
  /-- Das Gericht hat den Anspruch auf rechtliches Gehör in entscheidungserheblicher Weise verletzt (Nr. 2). -/
  gehoerEntscheidungserheblichVerletzt : Bool
  /-- Die angegriffene Entscheidung ist nicht eine der Endentscheidung vorausgehende Entscheidung (Satz 2). -/
  nichtVorausgehendeEntscheidung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all four conditions hold;
    otherwise Negated. -/
def sgg178aVerdict (f : Sgg178aFacts) : StatutoryVerdict :=
  if f.ruegeBeschwerterBeteiligter then
    (if f.keinRechtsbehelf && f.gehoerEntscheidungserheblichVerletzt && f.nichtVorausgehendeEntscheidung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Rüge raised: the rule is not engaged. -/
def factsSilent : Sgg178aFacts :=
  { ruegeBeschwerterBeteiligter := false, keinRechtsbehelf := false,
    gehoerEntscheidungserheblichVerletzt := false, nichtVorausgehendeEntscheidung := false }

/-- Rüge raised, but a Rechtsmittel or other Rechtsbehelf is available. -/
def factsRechtsbehelf : Sgg178aFacts :=
  { ruegeBeschwerterBeteiligter := true, keinRechtsbehelf := false,
    gehoerEntscheidungserheblichVerletzt := true, nichtVorausgehendeEntscheidung := true }

/-- Rüge raised, no Rechtsbehelf, Gehörsverletzung and no preceding decision: all conditions met. -/
def factsHolds : Sgg178aFacts :=
  { ruegeBeschwerterBeteiligter := true, keinRechtsbehelf := true,
    gehoerEntscheidungserheblichVerletzt := true, nichtVorausgehendeEntscheidung := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg178aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a Rechtsbehelf is available. -/
theorem negated_witness : sgg178aVerdict factsRechtsbehelf = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions met. -/
theorem holds_witness : sgg178aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the Rechtsbehelf element from false to true flips Holds to Negated. -/
theorem boundary_witness :
    sgg178aVerdict factsHolds = StatutoryVerdict.holds ∧
    sgg178aVerdict { factsHolds with keinRechtsbehelf := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element. -/
theorem holds_requires_all_elements (f : Sgg178aFacts)
    (h : sgg178aVerdict f = StatutoryVerdict.holds) :
    f.ruegeBeschwerterBeteiligter = true ∧ f.keinRechtsbehelf = true ∧
    f.gehoerEntscheidungserheblichVerletzt = true ∧
    f.nichtVorausgehendeEntscheidung = true := by
  cases f with
  | mk r k g n =>
    cases r <;> cases k <;> cases g <;> cases n <;> revert h <;> decide

end NormVM.Clusters.SggS178a
