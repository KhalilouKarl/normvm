import NormVM.DeonticCore

-- VwGO § 44a (Rechtsbehelfe gegen behördliche Verfahrenshandlungen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS44a

open NormVM.DeonticCore

/-- Conditions of VwGO § 44a as Boolean facts about one remedy. -/
structure ProcActFacts where
  /-- Trigger: ein Rechtsbehelf richtet sich gegen eine behördliche Verfahrenshandlung. -/
  proceduralActRemedy : Bool
  /-- Ausnahme 1: die behördliche Verfahrenshandlung kann vollstreckt werden. -/
  actEnforceable : Bool
  /-- Ausnahme 2: die Verfahrenshandlung ergeht gegen einen Nichtbeteiligten. -/
  addressedToNonparticipant : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no remedy is directed against a procedural act;
    Holds only when neither exception alternative applies; otherwise Negated. -/
def procActVerdict (f : ProcActFacts) : StatutoryVerdict :=
  if f.proceduralActRemedy then
    (if !f.actEnforceable && !f.addressedToNonparticipant
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No remedy against a procedural act: § 44a is not engaged. -/
def factsSilent : ProcActFacts :=
  { proceduralActRemedy := false, actEnforceable := false, addressedToNonparticipant := false }

/-- Remedy against a procedural act, no exception applies (all conditions met). -/
def factsHolds : ProcActFacts :=
  { proceduralActRemedy := true, actEnforceable := false, addressedToNonparticipant := false }

/-- Same as factsHolds, but the enforceability alternative applies. -/
def factsEnforceable : ProcActFacts :=
  { proceduralActRemedy := true, actEnforceable := true, addressedToNonparticipant := false }

/-- Remedy against a procedural act with both exception alternatives present. -/
def factsMultiFail : ProcActFacts :=
  { proceduralActRemedy := true, actEnforceable := true, addressedToNonparticipant := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : procActVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : procActVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : procActVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the enforceability alternative from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    procActVerdict factsHolds = StatutoryVerdict.holds ∧
    procActVerdict factsEnforceable = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and the absence of both exception alternatives. -/
theorem holds_requires_all_elements (f : ProcActFacts)
    (h : procActVerdict f = StatutoryVerdict.holds) :
    f.proceduralActRemedy = true ∧ f.actEnforceable = false ∧
    f.addressedToNonparticipant = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no remedy is directed against a procedural act. -/
theorem silent_requires_no_remedy (f : ProcActFacts)
    (h : procActVerdict f = StatutoryVerdict.silent) :
    f.proceduralActRemedy = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwgoS44a
