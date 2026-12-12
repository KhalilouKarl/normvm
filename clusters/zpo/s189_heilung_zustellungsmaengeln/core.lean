import NormVM.DeonticCore

-- ZPO § 189 (Heilung von Zustellungsmängeln): Zustellungsfiktion im Satz 1.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS189

open NormVM.DeonticCore

/-- Conditions of ZPO § 189 Satz 1 as Boolean facts about one document. -/
structure Section189Facts where
  /-- Satz 1, erste Alternative: die formgerechte Zustellung lässt sich nicht nachweisen. -/
  formalServiceUnprovable : Bool
  /-- Satz 1, zweite Alternative: das Dokument ist unter Verletzung zwingender Zustellungsvorschriften zugegangen. -/
  deliveredDespiteMandatoryRules : Bool
  /-- Satz 1, Zeitpunkt: das Dokument ist der Person tatsächlich zugegangen. -/
  actuallyReceived : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when neither defect alternative is present;
    Holds when a defect is present and the document actually reached the addressee;
    otherwise Negated. -/
def section189Verdict (f : Section189Facts) : StatutoryVerdict :=
  if f.formalServiceUnprovable || f.deliveredDespiteMandatoryRules then
    (if f.actuallyReceived then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No service defect: § 189 is not engaged. -/
def factsSilent : Section189Facts :=
  { formalServiceUnprovable := false, deliveredDespiteMandatoryRules := false,
    actuallyReceived := false }

/-- Service cannot be proven in form, and the document actually reached the addressee. -/
def factsHolds : Section189Facts :=
  { formalServiceUnprovable := true, deliveredDespiteMandatoryRules := false,
    actuallyReceived := true }

/-- Same defect, but the document did not actually reach the addressee. -/
def factsNegated : Section189Facts :=
  { formalServiceUnprovable := true, deliveredDespiteMandatoryRules := false,
    actuallyReceived := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section189Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section189Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section189Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the actual receipt from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section189Verdict factsHolds = StatutoryVerdict.holds ∧
    section189Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds requires a service defect and the actual receipt of the document. -/
theorem holds_requires_all_elements (f : Section189Facts)
    (h : section189Verdict f = StatutoryVerdict.holds) :
    (f.formalServiceUnprovable = true ∨ f.deliveredDespiteMandatoryRules = true) ∧
    f.actuallyReceived = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when neither defect alternative is present. -/
theorem silent_requires_no_defect (f : Section189Facts)
    (h : section189Verdict f = StatutoryVerdict.silent) :
    f.formalServiceUnprovable = false ∧ f.deliveredDespiteMandatoryRules = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS189
