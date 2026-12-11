import NormVM.DeonticCore

-- VwVfG § 15 (Empfangsbevollmächtigter, Zugangsfiktion bei Unterlassen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS15

open NormVM.DeonticCore

/-- Conditions of VwVfG § 15 as Boolean facts about one party and one document. -/
structure Section15Facts where
  /-- Trigger: ein Beteiligter ohne Wohnsitz, gewöhnlichen Aufenthalt, Sitz oder Geschäftsleitung im Inland. -/
  foreignParty : Bool
  /-- Die Behörde hat auf Verlangen die Benennung verlangt. -/
  namedOnRequest : Bool
  /-- Unterlassen: innerhalb einer angemessenen Frist kein Empfangsbevollmächtigter im Inland benannt. -/
  agentNotNamed : Bool
  /-- Ausnahme: feststeht, dass das Dokument den Empfänger nicht oder später erreicht hat. -/
  receiptDisproved : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the party has domestic presence (norm not engaged);
    Holds when the request was made, the party did not name an agent, and the exception
    does not apply; otherwise Negated. -/
def section15Verdict (f : Section15Facts) : StatutoryVerdict :=
  if f.foreignParty then
    (if f.namedOnRequest && f.agentNotNamed && !f.receiptDisproved
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No foreign party: § 15 is not engaged. -/
def factsSilent : Section15Facts :=
  { foreignParty := false, namedOnRequest := false, agentNotNamed := false,
    receiptDisproved := false }

/-- Foreign party, request made, no agent named, no proof of non-receipt (all conditions met). -/
def factsHolds : Section15Facts :=
  { foreignParty := true, namedOnRequest := true, agentNotNamed := true,
    receiptDisproved := false }

/-- Same as factsHolds, but it is established that the document did not reach the recipient. -/
def factsDisproved : Section15Facts :=
  { foreignParty := true, namedOnRequest := true, agentNotNamed := true,
    receiptDisproved := true }

/-- Foreign party, no request made, agent not omitted, and non-receipt established (several conditions failing). -/
def factsMultiFail : Section15Facts :=
  { foreignParty := true, namedOnRequest := false, agentNotNamed := false,
    receiptDisproved := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section15Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section15Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section15Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the receipt exception from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section15Verdict factsHolds = StatutoryVerdict.holds ∧
    section15Verdict factsDisproved = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the request, the omission, and the absence of the exception. -/
theorem holds_requires_all_elements (f : Section15Facts)
    (h : section15Verdict f = StatutoryVerdict.holds) :
    f.foreignParty = true ∧ f.namedOnRequest = true ∧
    f.agentNotNamed = true ∧ f.receiptDisproved = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_foreign_party (f : Section15Facts)
    (h : section15Verdict f = StatutoryVerdict.silent) :
    f.foreignParty = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwvfgS15
