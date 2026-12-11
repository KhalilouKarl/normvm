import NormVM.DeonticCore

-- VwVfG § 5 Abs. 3 (Ablehnung der Hilfe durch die ersuchte Behörde): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS5

open NormVM.DeonticCore

/-- Conditions of VwVfG § 5 Abs. 3 as Boolean facts about one request for assistance. -/
structure Section5Facts where
  /-- Trigger: die ersuchte Behörde wird um Hilfe ersucht. -/
  assistanceRequested : Bool
  /-- Nr. 1: eine andere Behörde kann die Hilfe wesentlich einfacher oder mit wesentlich geringerem Aufwand leisten. -/
  otherAuthorityEasier : Bool
  /-- Nr. 2: die ersuchte Behörde könnte die Hilfe nur mit unverhältnismäßig großem Aufwand leisten. -/
  disproportionateEffort : Bool
  /-- Nr. 3: die Hilfeleistung würde die Erfüllung der eigenen Aufgaben ernstlich gefährden. -/
  ownTasksSeriouslyEndangered : Bool
  deriving DecidableEq, Repr

/-- Silent when no assistance is requested; Holds when the request is present and at least one
    of the three alternatives of Abs. 3 holds; otherwise Negated. -/
def section5Verdict (f : Section5Facts) : StatutoryVerdict :=
  if f.assistanceRequested then
    (if f.otherAuthorityEasier || f.disproportionateEffort || f.ownTasksSeriouslyEndangered
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No assistance requested: Abs. 3 is not engaged. -/
def factsSilent : Section5Facts :=
  { assistanceRequested := false, otherAuthorityEasier := true,
    disproportionateEffort := true, ownTasksSeriouslyEndangered := true }

/-- Request present and the first alternative (Nr. 1) alone holds. -/
def factsHolds : Section5Facts :=
  { assistanceRequested := true, otherAuthorityEasier := true,
    disproportionateEffort := false, ownTasksSeriouslyEndangered := false }

/-- Request present and no alternative holds. -/
def factsNegated : Section5Facts :=
  { assistanceRequested := true, otherAuthorityEasier := false,
    disproportionateEffort := false, ownTasksSeriouslyEndangered := false }

/-- Same as factsHolds with the trigger removed. -/
def factsTriggerFlipped : Section5Facts :=
  { assistanceRequested := false, otherAuthorityEasier := true,
    disproportionateEffort := false, ownTasksSeriouslyEndangered := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section5Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section5Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section5Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Nr. 1 alternative from present to absent (with no other
    alternative holding) turns Holds into Negated. -/
theorem boundary_witness :
    section5Verdict factsHolds = StatutoryVerdict.holds ∧
    section5Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the request and at least one of the three alternatives of Abs. 3. -/
theorem holds_requires_request_and_alternative (f : Section5Facts)
    (h : section5Verdict f = StatutoryVerdict.holds) :
    f.assistanceRequested = true ∧
    (f.otherAuthorityEasier = true ∨ f.disproportionateEffort = true ∨
     f.ownTasksSeriouslyEndangered = true) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no assistance is requested. -/
theorem silent_requires_no_request (f : Section5Facts)
    (h : section5Verdict f = StatutoryVerdict.silent) :
    f.assistanceRequested = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwvfgS5
