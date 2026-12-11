import NormVM.DeonticCore

-- VwGO § 23 Abs. 1 (Ablehnung der Berufung zum Amt des ehrenamtlichen Richters): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS23

open NormVM.DeonticCore

/-- Conditions of VwGO § 23 Abs. 1 Nr. 1 to 6 as Boolean facts about one Berufung zum Amt. -/
structure Section23Facts where
  /-- Trigger: die Berufung zum Amt des ehrenamtlichen Richters liegt vor. -/
  berufungZumAmt : Bool
  /-- Nr. 1 oder Nr. 2: Geistliche und Religionsdiener, Schöffen und andere ehrenamtliche Richter. -/
  clergyOrHonoraryJudge : Bool
  /-- Nr. 3: zwei Amtsperioden als ehrenamtlicher Richter bei Gerichten der allgemeinen Verwaltungsgerichtsbarkeit. -/
  twoTermsServed : Bool
  /-- Nr. 4: Ärzte, Krankenpfleger, Hebammen. -/
  medicalProfession : Bool
  /-- Nr. 5: Apothekenleiter, die keinen weiteren Apotheker beschäftigen. -/
  pharmacyHeadAlone : Bool
  /-- Nr. 6: die Regelaltersgrenze nach dem Sechsten Buch Sozialgesetzbuch erreicht. -/
  retirementAgeReached : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Berufung zum Amt is at issue;
    Holds only when at least one alternative of Nr. 1 to 6 is present;
    otherwise Negated. -/
def section23Verdict (f : Section23Facts) : StatutoryVerdict :=
  if f.berufungZumAmt then
    (if f.clergyOrHonoraryJudge || f.twoTermsServed || f.medicalProfession || f.pharmacyHeadAlone
        || f.retirementAgeReached
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Berufung zum Amt: § 23 Abs. 1 is not engaged. -/
def factsSilent : Section23Facts :=
  { berufungZumAmt := false, clergyOrHonoraryJudge := false, twoTermsServed := false,
    medicalProfession := false, pharmacyHeadAlone := false, retirementAgeReached := false }

/-- Berufung zum Amt with the Nr. 3 alternative present (one alternative suffices). -/
def factsHolds : Section23Facts :=
  { berufungZumAmt := true, clergyOrHonoraryJudge := false, twoTermsServed := true,
    medicalProfession := false, pharmacyHeadAlone := false, retirementAgeReached := false }

/-- Berufung zum Amt with none of the Nr. 1 to 6 alternatives present. -/
def factsNegated : Section23Facts :=
  { berufungZumAmt := true, clergyOrHonoraryJudge := false, twoTermsServed := false,
    medicalProfession := false, pharmacyHeadAlone := false, retirementAgeReached := false }

/-- Same as factsHolds, but the Nr. 3 alternative is absent. -/
def factsHoldsNoTwoTerms : Section23Facts :=
  { berufungZumAmt := true, clergyOrHonoraryJudge := false, twoTermsServed := false,
    medicalProfession := false, pharmacyHeadAlone := false, retirementAgeReached := false }

/-- No Berufung zum Amt, but all Nr. 1 to 6 alternatives present: still Silent. -/
def factsSilentWithAlternatives : Section23Facts :=
  { berufungZumAmt := false, clergyOrHonoraryJudge := true, twoTermsServed := true,
    medicalProfession := true, pharmacyHeadAlone := true, retirementAgeReached := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section23Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section23Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section23Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Nr. 3 alternative from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section23Verdict factsHolds = StatutoryVerdict.holds ∧
    section23Verdict factsHoldsNoTwoTerms = StatutoryVerdict.negated := by
  decide

/-- Silent is also reached when every alternative is present but no Berufung zum Amt is at issue. -/
theorem silent_with_alternatives_witness :
    section23Verdict factsSilentWithAlternatives = StatutoryVerdict.silent := by
  decide

/-- Holds forces the trigger and at least one of the Nr. 1 to 6 alternatives. -/
theorem holds_requires_trigger_and_alternative (f : Section23Facts)
    (h : section23Verdict f = StatutoryVerdict.holds) :
    f.berufungZumAmt = true ∧
    ((f.clergyOrHonoraryJudge || f.twoTermsServed || f.medicalProfession || f.pharmacyHeadAlone
        || f.retirementAgeReached) = true) := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

/-- Silent is reached only when no Berufung zum Amt is at issue. -/
theorem silent_requires_no_trigger (f : Section23Facts)
    (h : section23Verdict f = StatutoryVerdict.silent) :
    f.berufungZumAmt = false := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

end NormVM.Clusters.VwgoS23
