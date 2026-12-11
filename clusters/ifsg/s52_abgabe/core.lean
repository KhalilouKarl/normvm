import NormVM.DeonticCore

-- IfSG § 52 Satz 1 and Satz 2 (Abgabe von Krankheitserregern): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.IfsgS52

open NormVM.DeonticCore

/-- Conditions of IfSG § 52 Satz 1 and Satz 2 as Boolean facts about one handover. -/
structure Section52Facts where
  /-- Trigger: Krankheitserreger oder Material, das Krankheitserreger enthält, wird abgegeben. -/
  pathogenTransfer : Bool
  /-- Satz 2: der Empfänger ist eine staatliche human- oder veterinärmedizinische Untersuchungseinrichtung. -/
  recipientStateFacility : Bool
  /-- Satz 1: der Empfänger besitzt eine Erlaubnis, ist unter Aufsicht tätig oder bedarf keiner Erlaubnis nach § 45 Abs. 2 Nr. 1 oder Nr. 3. -/
  recipientAuthorized : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no pathogen handover is engaged, including the Satz 2
    exception for state examination facilities; Holds when the recipient is authorized;
    otherwise Negated. -/
def section52Verdict (f : Section52Facts) : StatutoryVerdict :=
  if f.pathogenTransfer && !f.recipientStateFacility then
    (if f.recipientAuthorized then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No handover of pathogens: § 52 is not engaged. -/
def factsSilent : Section52Facts :=
  { pathogenTransfer := false, recipientStateFacility := false, recipientAuthorized := false }

/-- Handover to an authorized recipient that is not a state examination facility. -/
def factsHolds : Section52Facts :=
  { pathogenTransfer := true, recipientStateFacility := false, recipientAuthorized := true }

/-- Handover to a recipient without authorization that is not a state examination facility. -/
def factsNegated : Section52Facts :=
  { pathogenTransfer := true, recipientStateFacility := false, recipientAuthorized := false }

/-- Same as factsHolds, but the recipient is a state examination facility (Satz 2 exception). -/
def factsExempt : Section52Facts :=
  { pathogenTransfer := true, recipientStateFacility := true, recipientAuthorized := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section52Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section52Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section52Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the authorization of the recipient turns Holds into Negated. -/
theorem boundary_witness :
    section52Verdict factsHolds = StatutoryVerdict.holds ∧
    section52Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces a handover, a recipient that is not a state examination facility, and authorization. -/
theorem holds_requires_all_elements (f : Section52Facts)
    (h : section52Verdict f = StatutoryVerdict.holds) :
    f.pathogenTransfer = true ∧ f.recipientStateFacility = false ∧
    f.recipientAuthorized = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no handover to a non-exempt recipient takes place. -/
theorem silent_requires_no_transfer_or_exemption (f : Section52Facts)
    (h : section52Verdict f = StatutoryVerdict.silent) :
    f.pathogenTransfer = false ∨ f.recipientStateFacility = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.IfsgS52
