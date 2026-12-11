import NormVM.DeonticCore

-- ZPO § 241 Abs. 1 Satz 1 (Unterbrechung des Verfahrens): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS241

open NormVM.DeonticCore

/-- Conditions of ZPO § 241 Abs. 1 Satz 1 as Boolean facts about one proceeding. -/
structure Section241Facts where
  /-- Trigger, alternative 1: Verliert eine Partei die Prozessfähigkeit. -/
  partyLosesCapacity : Bool
  /-- Trigger, alternative 2: stirbt der gesetzliche Vertreter einer Partei oder hört seine
      Vertretungsbefugnis auf. -/
  representativeDiesOrAuthorityEnds : Bool
  /-- Satz 1: ohne dass die Partei prozessfähig geworden ist (exception when true). -/
  partyRegainedCapacity : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when neither trigger alternative holds;
    Holds when a trigger alternative holds and the party did not become prozessfähig;
    otherwise Negated. -/
def section241Verdict (f : Section241Facts) : StatutoryVerdict :=
  if f.partyLosesCapacity || f.representativeDiesOrAuthorityEnds then
    (if f.partyRegainedCapacity then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

/-- No loss of capacity and no representative event: § 241 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section241Facts :=
  { partyLosesCapacity := false, representativeDiesOrAuthorityEnds := false,
    partyRegainedCapacity := false }

/-- The party loses its capacity and does not regain it (all conditions met). -/
def factsHolds : Section241Facts :=
  { partyLosesCapacity := true, representativeDiesOrAuthorityEnds := false,
    partyRegainedCapacity := false }

/-- Same as factsHolds, but the party became prozessfähig again. -/
def factsRegained : Section241Facts :=
  { partyLosesCapacity := true, representativeDiesOrAuthorityEnds := false,
    partyRegainedCapacity := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section241Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section241Verdict factsRegained = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section241Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only `partyRegainedCapacity` from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section241Verdict factsHolds = StatutoryVerdict.holds ∧
    section241Verdict factsRegained = StatutoryVerdict.negated := by
  decide

/-- Holds forces a trigger alternative and the absence of `partyRegainedCapacity`. -/
theorem holds_requires_all_elements (f : Section241Facts)
    (h : section241Verdict f = StatutoryVerdict.holds) :
    (f.partyLosesCapacity = true ∨ f.representativeDiesOrAuthorityEnds = true) ∧
    f.partyRegainedCapacity = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when neither trigger alternative holds. -/
theorem silent_requires_no_trigger (f : Section241Facts)
    (h : section241Verdict f = StatutoryVerdict.silent) :
    f.partyLosesCapacity = false ∧ f.representativeDiesOrAuthorityEnds = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS241
