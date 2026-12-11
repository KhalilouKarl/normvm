import NormVM.DeonticCore

-- VwGO § 152a Abs. 1 (Rüge wegen Verletzung des rechtlichen Gehörs): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS152a

open NormVM.DeonticCore

/-- Conditions of VwGO § 152a Abs. 1 as Boolean facts about one Rüge. -/
structure Section152aFacts where
  /-- Trigger: Rüge eines durch eine gerichtliche Entscheidung beschwerten Beteiligten. -/
  objectionRaised : Bool
  /-- Satz 2: die angegriffene Entscheidung ist die Endentscheidung (keine vorausgehende Entscheidung). -/
  decisionIsFinal : Bool
  /-- Satz 1 Nr. 1: ein Rechtsmittel oder anderer Rechtsbehelf ist nicht gegeben. -/
  noRemedyAvailable : Bool
  /-- Satz 1 Nr. 2: rechtliches Gehör in entscheidungserheblicher Weise verletzt. -/
  hearingViolatedRelevantly : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Rüge is raised; Holds only when every condition holds;
    otherwise Negated. -/
def section152aVerdict (f : Section152aFacts) : StatutoryVerdict :=
  if f.objectionRaised then
    (if f.decisionIsFinal && f.noRemedyAvailable && f.hearingViolatedRelevantly
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Rüge: § 152a Abs. 1 is not engaged. -/
def factsSilent : Section152aFacts :=
  { objectionRaised := false, decisionIsFinal := false, noRemedyAvailable := false,
    hearingViolatedRelevantly := false }

/-- Rüge against an Endentscheidung, no remedy available, relevant violation of the hearing right. -/
def factsHolds : Section152aFacts :=
  { objectionRaised := true, decisionIsFinal := true, noRemedyAvailable := true,
    hearingViolatedRelevantly := true }

/-- Same as factsHolds, but the challenged decision is a preceding (not final) decision. -/
def factsInterlocutory : Section152aFacts :=
  { objectionRaised := true, decisionIsFinal := false, noRemedyAvailable := true,
    hearingViolatedRelevantly := true }

/-- Rüge with several conditions failing (decision final, remedy available, no relevant violation). -/
def factsMultiFail : Section152aFacts :=
  { objectionRaised := true, decisionIsFinal := true, noRemedyAvailable := false,
    hearingViolatedRelevantly := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section152aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section152aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section152aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Endentscheidung condition from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section152aVerdict factsHolds = StatutoryVerdict.holds ∧
    section152aVerdict factsInterlocutory = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1. -/
theorem holds_requires_all_elements (f : Section152aFacts)
    (h : section152aVerdict f = StatutoryVerdict.holds) :
    f.objectionRaised = true ∧ f.decisionIsFinal = true ∧
    f.noRemedyAvailable = true ∧ f.hearingViolatedRelevantly = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no Rüge is raised. -/
theorem silent_requires_objection (f : Section152aFacts)
    (h : section152aVerdict f = StatutoryVerdict.silent) :
    f.objectionRaised = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwgoS152a
