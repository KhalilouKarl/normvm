import NormVM.DeonticCore

-- StBerG § 28a Abs. 2 (Auskunfts- und Vorlagepflicht bei Prüfung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS28a

open NormVM.DeonticCore

/-- Conditions of StBerG § 28a Abs. 2 as Boolean facts about one inspection contact. -/
structure Section28aFacts where
  /-- Trigger: die Person ist von der Prüfung nach Abs. 1 betroffen. -/
  pruefungBetroffen : Bool
  /-- Die mit der Prüfung betrauten Amtsträger verlangen es (auf Verlangen). -/
  aufVerlangen : Bool
  /-- Die Maßnahmen nach Abs. 1 erfordern es (soweit erforderlich). -/
  erforderlichZurDurchfuehrung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the person is not affected by an inspection under Abs. 1;
    Holds only when the request was made and the information is required;
    otherwise Negated. -/
def section28aVerdict (f : Section28aFacts) : StatutoryVerdict :=
  if f.pruefungBetroffen then
    (if f.aufVerlangen && f.erforderlichZurDurchfuehrung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No inspection under Abs. 1 affects the person: § 28a Abs. 2 is not engaged. -/
def factsSilent : Section28aFacts :=
  { pruefungBetroffen := false, aufVerlangen := false, erforderlichZurDurchfuehrung := false }

/-- Affected person, request made, information required (all conditions met). -/
def factsHolds : Section28aFacts :=
  { pruefungBetroffen := true, aufVerlangen := true, erforderlichZurDurchfuehrung := true }

/-- Same as factsHolds, but no request was made. -/
def factsNoRequest : Section28aFacts :=
  { pruefungBetroffen := true, aufVerlangen := false, erforderlichZurDurchfuehrung := true }

/-- Affected person with several conditions failing (no request, not required). -/
def factsMultiFail : Section28aFacts :=
  { pruefungBetroffen := true, aufVerlangen := false, erforderlichZurDurchfuehrung := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section28aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section28aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section28aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the request (auf Verlangen) from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section28aVerdict factsHolds = StatutoryVerdict.holds ∧
    section28aVerdict factsNoRequest = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2. -/
theorem holds_requires_all_elements (f : Section28aFacts)
    (h : section28aVerdict f = StatutoryVerdict.holds) :
    f.pruefungBetroffen = true ∧ f.aufVerlangen = true ∧
    f.erforderlichZurDurchfuehrung = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the person is not affected by an inspection under Abs. 1. -/
theorem silent_requires_no_inspection (f : Section28aFacts)
    (h : section28aVerdict f = StatutoryVerdict.silent) :
    f.pruefungBetroffen = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StbergS28a
