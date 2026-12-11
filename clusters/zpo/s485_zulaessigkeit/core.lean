import NormVM.DeonticCore

-- ZPO § 485 Abs. 1 (Beweissicherung: Augenschein, Zeugen, Begutachtung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS485

open NormVM.DeonticCore

/-- Conditions of ZPO § 485 Abs. 1 Satz 1 as Boolean facts about one evidence request. -/
structure Section485Facts where
  /-- Trigger: auf Antrag einer Partei. -/
  applicationByParty : Bool
  /-- Erste Alternative: der Gegner stimmt zu. -/
  opponentConsents : Bool
  /-- Zweite Alternative: es ist zu besorgen, dass das Beweismittel verloren geht
      oder seine Benutzung erschwert wird. -/
  evidenceAtRisk : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no party has applied; Holds when the application is
    made and at least one of the two alternatives holds; otherwise Negated. -/
def section485Verdict (f : Section485Facts) : StatutoryVerdict :=
  if f.applicationByParty then
    (if f.opponentConsents || f.evidenceAtRisk
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application by a party: § 485 Abs. 1 is not engaged. -/
def factsSilent : Section485Facts :=
  { applicationByParty := false, opponentConsents := false, evidenceAtRisk := false }

/-- Application made, opposing party consents, evidence not at risk. -/
def factsHolds : Section485Facts :=
  { applicationByParty := true, opponentConsents := true, evidenceAtRisk := false }

/-- Application made, no consent, and no risk to the evidence. -/
def factsNegated : Section485Facts :=
  { applicationByParty := true, opponentConsents := false, evidenceAtRisk := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section485Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section485Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section485Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the opposing party's consent from present to absent turns
    Holds into Negated, while the application and the risk alternative stay unchanged. -/
theorem boundary_witness :
    section485Verdict factsHolds = StatutoryVerdict.holds ∧
    section485Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces an application by a party and at least one of the two alternatives. -/
theorem holds_requires_all_elements (f : Section485Facts)
    (h : section485Verdict f = StatutoryVerdict.holds) :
    f.applicationByParty = true ∧
    (f.opponentConsents = true ∨ f.evidenceAtRisk = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no party has applied. -/
theorem silent_requires_no_application (f : Section485Facts)
    (h : section485Verdict f = StatutoryVerdict.silent) :
    f.applicationByParty = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS485
