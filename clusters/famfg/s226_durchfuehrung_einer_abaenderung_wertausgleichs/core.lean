import NormVM.DeonticCore

-- FamFG § 226 Abs. 5 (Verfahren nach dem Tod des antragstellenden Ehegatten): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS226

open NormVM.DeonticCore

/-- Conditions of FamFG § 226 Abs. 5 Satz 1 and Satz 2 as Boolean facts about one amendment proceeding. -/
structure Section226Facts where
  /-- Trigger: der Ehegatte, der den Abänderungsantrag gestellt hat, stirbt vor Rechtskraft der Endentscheidung. -/
  applicantSpouseDiedBeforeFinal : Bool
  /-- Satz 2: ein antragsberechtigter Beteiligter verlangt durch Erklärung gegenüber dem Gericht die Fortsetzung. -/
  continuationDemanded : Bool
  /-- Satz 2: die Fortsetzung wird innerhalb der Frist von einem Monat verlangt. -/
  demandWithinOneMonth : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the applicant spouse did not die before the final decision;
    Holds (proceeding deemed settled) when no entitled party demands continuation within the
    one-month period; otherwise Negated (proceeding continues). -/
def section226Verdict (f : Section226Facts) : StatutoryVerdict :=
  if f.applicantSpouseDiedBeforeFinal then
    (if f.continuationDemanded && f.demandWithinOneMonth
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

/-- The applicant spouse did not die before the final decision: Abs. 5 is not engaged. -/
def factsSilent : Section226Facts :=
  { applicantSpouseDiedBeforeFinal := false, continuationDemanded := false,
    demandWithinOneMonth := false }

/-- Death before the final decision and no continuation demand at all: proceeding deemed settled. -/
def factsHolds : Section226Facts :=
  { applicantSpouseDiedBeforeFinal := true, continuationDemanded := false,
    demandWithinOneMonth := false }

/-- Death before the final decision and a timely continuation demand: proceeding continues. -/
def factsNegated : Section226Facts :=
  { applicantSpouseDiedBeforeFinal := true, continuationDemanded := true,
    demandWithinOneMonth := true }

/-- Same as factsNegated, but the demand was not made within the one-month period. -/
def factsLateDemand : Section226Facts :=
  { applicantSpouseDiedBeforeFinal := true, continuationDemanded := true,
    demandWithinOneMonth := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section226Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section226Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section226Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the timeliness of the continuation demand (within the one-month period)
    turns Negated into Holds. -/
theorem boundary_witness :
    section226Verdict factsNegated = StatutoryVerdict.negated ∧
    section226Verdict factsLateDemand = StatutoryVerdict.holds := by
  decide

/-- Holds requires the trigger and the absence of a continuation demand made within the one-month period. -/
theorem holds_requires_no_timely_demand (f : Section226Facts)
    (h : section226Verdict f = StatutoryVerdict.holds) :
    f.applicantSpouseDiedBeforeFinal = true ∧
    (f.continuationDemanded && f.demandWithinOneMonth) = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the applicant spouse did not die before the final decision. -/
theorem silent_requires_no_death (f : Section226Facts)
    (h : section226Verdict f = StatutoryVerdict.silent) :
    f.applicantSpouseDiedBeforeFinal = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS226
