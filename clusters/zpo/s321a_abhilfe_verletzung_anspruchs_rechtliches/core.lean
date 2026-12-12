import NormVM.DeonticCore

-- ZPO § 321a Abs. 1 Satz 1 (Abhilfe bei Verletzung des rechtlichen Gehörs): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS321a

open NormVM.DeonticCore

/-- Conditions of ZPO § 321a Abs. 1 Satz 1 as Boolean facts about one decision. -/
structure Section321aFacts where
  /-- Trigger: die durch die Entscheidung beschwerte Partei erhebt die Rüge. -/
  ruleRaisedByAggrievedParty : Bool
  /-- Nr. 1: ein Rechtsmittel oder ein anderer Rechtsbehelf ist nicht gegeben. -/
  noOtherRemedy : Bool
  /-- Nr. 2: das Gericht hat das rechtliche Gehör in entscheidungserheblicher Weise verletzt. -/
  hearingViolatedRelevantly : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Rüge is raised by the aggrieved party;
    Holds only when the Rüge is raised, no other remedy exists and the hearing violation
    is relevant to the decision; otherwise Negated. -/
def section321aVerdict (f : Section321aFacts) : StatutoryVerdict :=
  if f.ruleRaisedByAggrievedParty then
    (if f.noOtherRemedy && f.hearingViolatedRelevantly
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Rüge raised: § 321a Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section321aFacts :=
  { ruleRaisedByAggrievedParty := false, noOtherRemedy := false,
    hearingViolatedRelevantly := false }

/-- Rüge raised, no other remedy, relevant violation of the right to be heard. -/
def factsHolds : Section321aFacts :=
  { ruleRaisedByAggrievedParty := true, noOtherRemedy := true,
    hearingViolatedRelevantly := true }

/-- Same as factsHolds, but another remedy is available. -/
def factsRemedyAvailable : Section321aFacts :=
  { ruleRaisedByAggrievedParty := true, noOtherRemedy := false,
    hearingViolatedRelevantly := true }

/-- Rüge raised, no other remedy, but no relevant violation found. -/
def factsNoViolation : Section321aFacts :=
  { ruleRaisedByAggrievedParty := true, noOtherRemedy := true,
    hearingViolatedRelevantly := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section321aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section321aVerdict factsRemedyAvailable = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section321aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Nr. 1 (no other remedy) from present to absent turns Holds into
    Negated, and flipping only Nr. 2 turns Holds into Negated as well. -/
theorem boundary_witness :
    section321aVerdict factsHolds = StatutoryVerdict.holds ∧
    section321aVerdict factsRemedyAvailable = StatutoryVerdict.negated ∧
    section321aVerdict factsNoViolation = StatutoryVerdict.negated := by
  decide

/-- Holds forces the Rüge trigger, the absence of another remedy and the relevant violation. -/
theorem holds_requires_all_elements (f : Section321aFacts)
    (h : section321aVerdict f = StatutoryVerdict.holds) :
    f.ruleRaisedByAggrievedParty = true ∧ f.noOtherRemedy = true ∧
    f.hearingViolatedRelevantly = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no Rüge is raised by the aggrieved party. -/
theorem silent_requires_no_rule (f : Section321aFacts)
    (h : section321aVerdict f = StatutoryVerdict.silent) :
    f.ruleRaisedByAggrievedParty = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS321a
