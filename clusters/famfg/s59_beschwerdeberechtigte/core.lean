import NormVM.DeonticCore

-- FamFG § 59 Abs. 2 (Beschwerdeberechtigung bei Antragsverfahren): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS59

open NormVM.DeonticCore

/-- Conditions of FamFG § 59 Abs. 2 as Boolean facts about one complaint. -/
structure Section59Facts where
  /-- Trigger: der Beschluss kann nur auf Antrag erlassen werden. -/
  decisionOnlyOnApplication : Bool
  /-- Trigger: der Antrag ist zurückgewiesen worden. -/
  applicationRejected : Bool
  /-- Der Beschwerdeführer ist der Antragsteller. -/
  partyIsApplicant : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent unless the decision is issued only on application and the
    application has been rejected; Holds only when the complainant is the applicant;
    otherwise Negated. -/
def section59Verdict (f : Section59Facts) : StatutoryVerdict :=
  if f.decisionOnlyOnApplication && f.applicationRejected then
    (if f.partyIsApplicant then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Decision not issued only on application: Abs. 2 is not engaged. -/
def factsSilent : Section59Facts :=
  { decisionOnlyOnApplication := false, applicationRejected := false, partyIsApplicant := false }

/-- Decision only on application, application rejected, complainant is the applicant. -/
def factsHolds : Section59Facts :=
  { decisionOnlyOnApplication := true, applicationRejected := true, partyIsApplicant := true }

/-- Same as factsHolds, but the complainant is not the applicant. -/
def factsNotApplicant : Section59Facts :=
  { decisionOnlyOnApplication := true, applicationRejected := true, partyIsApplicant := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section59Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section59Verdict factsNotApplicant = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section59Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the party condition from applicant to non-applicant turns
    Holds into Negated. -/
theorem boundary_witness :
    section59Verdict factsHolds = StatutoryVerdict.holds ∧
    section59Verdict factsNotApplicant = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2. -/
theorem holds_requires_all_elements (f : Section59Facts)
    (h : section59Verdict f = StatutoryVerdict.holds) :
    f.decisionOnlyOnApplication = true ∧ f.applicationRejected = true ∧
    f.partyIsApplicant = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS59
