import NormVM.DeonticCore

-- ArbGG § 97 Abs. 1 (Verfahren auf Antrag bei Tariffähigkeit oder Tarifzuständigkeit).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ArbggS97

open NormVM.DeonticCore

/-- The four modelled conditions of ArbGG § 97 Abs. 1 as Boolean facts. -/
structure Section97Facts where
  /-- E1: Fall des § 2a Abs. 1 Nr. 4 (Tariffähigkeit oder Tarifzuständigkeit einer Vereinigung). -/
  case2a1Nr4 : Bool
  /-- E2: Antragsteller ist Vereinigung von Arbeitnehmern/Arbeitgebern oder oberste Arbeitsbehörde. -/
  applicantEligible : Bool
  /-- E3: Antragsteller ist räumlich und sachlich zuständig (bzw. Tätigkeit erstreckt sich auf das Landesgebiet). -/
  applicantCompetent : Bool
  /-- E4: Einleitung auf Antrag. -/
  onApplication : Bool
  deriving DecidableEq, Repr

/-- Number of the four modelled conditions that hold (0 to 4). -/
def Section97Facts.satisfiedCount (f : Section97Facts) : Nat :=
  cond f.case2a1Nr4 1 0 + cond f.applicantEligible 1 0
    + cond f.applicantCompetent 1 0 + cond f.onApplication 1 0

/-- Three-valued verdict for ArbGG § 97 Abs. 1. Silent when the § 2a Abs. 1 Nr. 4 case is absent;
    Holds only when all four conditions hold; otherwise Negated. -/
def section97Verdict (f : Section97Facts) : StatutoryVerdict :=
  if f.case2a1Nr4 then
    (if f.applicantEligible && f.applicantCompetent && f.onApplication
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No § 2a Abs. 1 Nr. 4 case: § 97 Abs. 1 is not engaged. -/
def factsSilent : Section97Facts :=
  { case2a1Nr4 := false, applicantEligible := false, applicantCompetent := false,
    onApplication := false }

/-- Case engaged, but the applicant is not an eligible party (3 of 4 conditions hold). -/
def factsNotEligible : Section97Facts :=
  { case2a1Nr4 := true, applicantEligible := false, applicantCompetent := true,
    onApplication := true }

/-- Case engaged, all conditions met. -/
def factsAct : Section97Facts :=
  { case2a1Nr4 := true, applicantEligible := true, applicantCompetent := true,
    onApplication := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section97Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the case is engaged but the applicant is not an eligible party. -/
theorem negated_witness : section97Verdict factsNotEligible = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions hold. -/
theorem holds_witness : section97Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the eligibility element between Negated and Holds. -/
theorem boundary_witness :
    factsNotEligible.satisfiedCount = 3 ∧ factsAct.satisfiedCount = 4 ∧
    section97Verdict factsNotEligible = StatutoryVerdict.negated ∧
    section97Verdict factsAct = StatutoryVerdict.holds ∧
    factsAct.satisfiedCount = factsNotEligible.satisfiedCount + 1 := by
  decide

/-- Holds forces every modelled condition, including the application requirement. -/
theorem holds_requires_all_elements (f : Section97Facts)
    (h : section97Verdict f = StatutoryVerdict.holds) :
    f.case2a1Nr4 = true ∧ f.applicantEligible = true ∧
    f.applicantCompetent = true ∧ f.onApplication = true := by
  cases f with
  | mk c e k a =>
    cases c <;> cases e <;> cases k <;> cases a <;> revert h <;> decide

/-- Silent is reached only when the § 2a Abs. 1 Nr. 4 case is absent. -/
theorem silent_requires_no_case (f : Section97Facts)
    (h : section97Verdict f = StatutoryVerdict.silent) :
    f.case2a1Nr4 = false := by
  cases f with
  | mk c e k a =>
    cases c <;> cases e <;> cases k <;> cases a <;> revert h <;> decide

end NormVM.Clusters.ArbggS97
