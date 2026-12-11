import NormVM.DeonticCore

-- VwGO § 123 Abs. 1 Satz 1 (einstweilige Anordnung, Sicherungsanordnung): formal Tatbestand and verdict.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS123

open NormVM.DeonticCore

/-- The four elements of VwGO § 123 Abs. 1 Satz 1 as Boolean facts about one application. -/
structure Section123Facts where
  /-- E1: Auf Antrag. -/
  applicationFiled : Bool
  /-- E2: die Verwirklichung eines Rechts des Antragstellers. -/
  rightOfApplicant : Bool
  /-- E3: Gefahr, dass die Verwirklichung des Rechts vereitelt oder wesentlich erschwert werden könnte. -/
  threatOfFrustration : Bool
  /-- E4: einstweilige Anordnung in bezug auf den Streitgegenstand. -/
  subjectMatterOfDispute : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no application is filed (E1 fails);
    Holds only when E1 to E4 all hold; otherwise Negated. -/
def section123Verdict (f : Section123Facts) : StatutoryVerdict :=
  if f.applicationFiled then
    (if f.rightOfApplicant && f.threatOfFrustration && f.subjectMatterOfDispute
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application filed: § 123 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section123Facts :=
  { applicationFiled := false, rightOfApplicant := true,
    threatOfFrustration := true, subjectMatterOfDispute := true }

/-- Application filed, but no danger to the right (E3 fails). -/
def factsNegated : Section123Facts :=
  { applicationFiled := true, rightOfApplicant := true,
    threatOfFrustration := false, subjectMatterOfDispute := true }

/-- Application filed and all four elements hold. -/
def factsHolds : Section123Facts :=
  { applicationFiled := true, rightOfApplicant := true,
    threatOfFrustration := true, subjectMatterOfDispute := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section123Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section123Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section123Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary at E3: the single element threatOfFrustration flips the verdict
    between Negated (false) and Holds (true), with all other elements equal. -/
theorem boundary_witness :
    factsNegated.threatOfFrustration = false ∧ factsHolds.threatOfFrustration = true ∧
    factsNegated.applicationFiled = factsHolds.applicationFiled ∧
    factsNegated.rightOfApplicant = factsHolds.rightOfApplicant ∧
    factsNegated.subjectMatterOfDispute = factsHolds.subjectMatterOfDispute ∧
    section123Verdict factsNegated = StatutoryVerdict.negated ∧
    section123Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary at E1 (trigger): the single element applicationFiled flips the verdict
    between Silent (false) and Negated (true), with all other elements equal. -/
theorem trigger_boundary :
    factsSilent.applicationFiled = false ∧ factsNegated.applicationFiled = true ∧
    factsSilent.rightOfApplicant = factsNegated.rightOfApplicant ∧
    factsSilent.threatOfFrustration = true ∧ factsNegated.threatOfFrustration = false ∧
    section123Verdict factsSilent = StatutoryVerdict.silent ∧
    section123Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element E1 to E4. -/
theorem holds_requires_all_elements (f : Section123Facts)
    (h : section123Verdict f = StatutoryVerdict.holds) :
    f.applicationFiled = true ∧ f.rightOfApplicant = true ∧
    f.threatOfFrustration = true ∧ f.subjectMatterOfDispute = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no application is filed. -/
theorem silent_requires_no_application (f : Section123Facts)
    (h : section123Verdict f = StatutoryVerdict.silent) :
    f.applicationFiled = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwgoS123
