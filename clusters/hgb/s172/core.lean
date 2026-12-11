import NormVM.DeonticCore

-- HGB § 172 Abs. 5 (Haftsumme; Einlage in Anteilen an persönlich haftenden Gesellschaftern).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.HgbS172

open NormVM.DeonticCore

/-- The three conditions of HGB § 172 Abs. 5 as Boolean facts about one company. -/
structure HgbS172Facts where
  /-- Trigger: kein persönlich haftender Gesellschafter ist eine natürliche Person. -/
  partnersNoNaturalPerson : Bool
  /-- Einlage eines Kommanditisten ist in Anteilen an den persönlich haftenden Gesellschaftern bewirkt. -/
  contributionViaGeneralPartnerShares : Bool
  /-- Ausnahme: zu den persönlich haftenden Gesellschaftern gehört eine OHG oder KG mit natürlicher Person als persönlich haftendem Gesellschafter. -/
  generalPartnerOhgKgWithNaturalPerson : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds when the
    contribution is made in general-partner shares and the exception does not apply;
    otherwise Negated. -/
def hgbS172Verdict (f : HgbS172Facts) : StatutoryVerdict :=
  if f.partnersNoNaturalPerson then
    (if f.contributionViaGeneralPartnerShares && !f.generalPartnerOhgKgWithNaturalPerson
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger absent: the norm is not engaged. -/
def factsSilent : HgbS172Facts :=
  { partnersNoNaturalPerson := false, contributionViaGeneralPartnerShares := true,
    generalPartnerOhgKgWithNaturalPerson := false }

/-- Trigger present, contribution not made in general-partner shares. -/
def factsNoContribution : HgbS172Facts :=
  { partnersNoNaturalPerson := true, contributionViaGeneralPartnerShares := false,
    generalPartnerOhgKgWithNaturalPerson := false }

/-- Trigger present, contribution made in shares, exception applies. -/
def factsBase : HgbS172Facts :=
  { partnersNoNaturalPerson := true, contributionViaGeneralPartnerShares := true,
    generalPartnerOhgKgWithNaturalPerson := false }

/-- Same as factsBase except that the exception applies. -/
def factsExcepted : HgbS172Facts :=
  { partnersNoNaturalPerson := true, contributionViaGeneralPartnerShares := true,
    generalPartnerOhgKgWithNaturalPerson := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : hgbS172Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: trigger present, contribution not made in shares. -/
theorem negated_witness : hgbS172Verdict factsNoContribution = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: trigger present, contribution made in shares, no exception. -/
theorem holds_witness : hgbS172Verdict factsBase = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the exception turns Holds into Negated. -/
theorem boundary_witness :
    hgbS172Verdict factsBase = StatutoryVerdict.holds ∧
    hgbS172Verdict factsExcepted = StatutoryVerdict.negated ∧
    factsBase.partnersNoNaturalPerson = factsExcepted.partnersNoNaturalPerson ∧
    factsBase.contributionViaGeneralPartnerShares = factsExcepted.contributionViaGeneralPartnerShares ∧
    factsBase.generalPartnerOhgKgWithNaturalPerson = false ∧
    factsExcepted.generalPartnerOhgKgWithNaturalPerson = true := by
  decide

/-- Holds forces the trigger, the contribution condition and the absence of the exception. -/
theorem holds_requires_all_elements (f : HgbS172Facts)
    (h : hgbS172Verdict f = StatutoryVerdict.holds) :
    f.partnersNoNaturalPerson = true ∧
    f.contributionViaGeneralPartnerShares = true ∧
    f.generalPartnerOhgKgWithNaturalPerson = false := by
  cases f with
  | mk t c e =>
    cases t <;> cases c <;> cases e <;> revert h <;> decide

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_trigger (f : HgbS172Facts)
    (h : hgbS172Verdict f = StatutoryVerdict.silent) :
    f.partnersNoNaturalPerson = false := by
  cases f with
  | mk t c e =>
    cases t <;> cases c <;> cases e <;> revert h <;> decide

end NormVM.Clusters.HgbS172
