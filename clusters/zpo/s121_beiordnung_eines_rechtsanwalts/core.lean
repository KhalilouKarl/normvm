import NormVM.DeonticCore

-- ZPO § 121 Abs. 2 (Beiordnung eines Rechtsanwalts, wenn Vertretung nicht vorgeschrieben ist): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS121

open NormVM.DeonticCore

/-- Conditions of ZPO § 121 Abs. 2 as Boolean facts about one party's request. -/
structure Section121Facts where
  /-- Trigger: Vertretung durch Anwälte ist nicht vorgeschrieben. -/
  representationNotMandatory : Bool
  /-- Die Partei beantragt die Beiordnung (auf ihren Antrag). -/
  partyApplied : Bool
  /-- Vertretung durch einen Rechtsanwalt erscheint erforderlich, oder der Gegner ist durch einen Rechtsanwalt vertreten. -/
  lawyerNecessaryOrOpposingRepresented : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when representation by lawyers is mandatory (Abs. 1 governs);
    Holds only when the party applied and the lawyer condition holds;
    otherwise Negated. -/
def section121Verdict (f : Section121Facts) : StatutoryVerdict :=
  if f.representationNotMandatory then
    (if f.partyApplied && f.lawyerNecessaryOrOpposingRepresented
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Representation is mandatory: Abs. 2 is not engaged. -/
def factsSilent : Section121Facts :=
  { representationNotMandatory := false, partyApplied := false,
    lawyerNecessaryOrOpposingRepresented := false }

/-- Non-mandatory representation, application filed, lawyer condition met. -/
def factsHolds : Section121Facts :=
  { representationNotMandatory := true, partyApplied := true,
    lawyerNecessaryOrOpposingRepresented := true }

/-- Non-mandatory representation, but no application and no lawyer condition. -/
def factsMultiFail : Section121Facts :=
  { representationNotMandatory := true, partyApplied := false,
    lawyerNecessaryOrOpposingRepresented := false }

/-- Same as factsHolds, but the lawyer condition is absent. -/
def factsNoLawyer : Section121Facts :=
  { representationNotMandatory := true, partyApplied := true,
    lawyerNecessaryOrOpposingRepresented := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section121Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section121Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section121Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the lawyer condition from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section121Verdict factsHolds = StatutoryVerdict.holds ∧
    section121Verdict factsNoLawyer = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2. -/
theorem holds_requires_all_elements (f : Section121Facts)
    (h : section121Verdict f = StatutoryVerdict.holds) :
    f.representationNotMandatory = true ∧ f.partyApplied = true ∧
    f.lawyerNecessaryOrOpposingRepresented = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger (non-mandatory representation) is absent. -/
theorem silent_requires_mandatory_representation (f : Section121Facts)
    (h : section121Verdict f = StatutoryVerdict.silent) :
    f.representationNotMandatory = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS121
