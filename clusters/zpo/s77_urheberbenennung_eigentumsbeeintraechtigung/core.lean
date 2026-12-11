import NormVM.DeonticCore

-- ZPO § 77 (Klage wegen Beeinträchtigung des Eigentums oder eines Rechts an einer Sache):
-- formal conditions of the sentence as a whole.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS77

open NormVM.DeonticCore

/-- Conditions of ZPO § 77 as Boolean facts about one claim. -/
structure Section77Facts where
  /-- Trigger: Klage auf Beseitigung oder auf Unterlassung ist erhoben. -/
  removalOrInjunctionClaim : Bool
  /-- Kläger ist Eigentümer einer Sache oder Inhaber eines Rechts an einer Sache. -/
  claimantOwnerOrRightholder : Bool
  /-- Beklagter behauptet, in Ausübung des Rechtes eines Dritten gehandelt zu haben. -/
  defendantClaimsThirdPartyRight : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no removal or injunction claim is filed;
    Holds only when the claimant condition and the third-party assertion both hold;
    otherwise Negated. -/
def section77Verdict (f : Section77Facts) : StatutoryVerdict :=
  if f.removalOrInjunctionClaim then
    (if f.claimantOwnerOrRightholder && f.defendantClaimsThirdPartyRight
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No removal or injunction claim: § 77 is not engaged. -/
def factsSilent : Section77Facts :=
  { removalOrInjunctionClaim := false, claimantOwnerOrRightholder := false,
    defendantClaimsThirdPartyRight := false }

/-- Claim filed by the owner, defendant asserts a third party's right (all conditions met). -/
def factsHolds : Section77Facts :=
  { removalOrInjunctionClaim := true, claimantOwnerOrRightholder := true,
    defendantClaimsThirdPartyRight := true }

/-- Same claim, but the claimant is neither owner nor right holder. -/
def factsNotOwner : Section77Facts :=
  { removalOrInjunctionClaim := true, claimantOwnerOrRightholder := false,
    defendantClaimsThirdPartyRight := true }

/-- Claim by the owner, but the defendant makes no assertion of a third party's right. -/
def factsNoAssertion : Section77Facts :=
  { removalOrInjunctionClaim := true, claimantOwnerOrRightholder := true,
    defendantClaimsThirdPartyRight := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section77Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section77Verdict factsNotOwner = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section77Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the claimant condition from present to absent turns Holds into
    Negated; the same flip of the defendant's assertion also yields Negated. -/
theorem boundary_witness :
    section77Verdict factsHolds = StatutoryVerdict.holds ∧
    section77Verdict factsNotOwner = StatutoryVerdict.negated ∧
    section77Verdict factsNoAssertion = StatutoryVerdict.negated := by
  decide

/-- Holds forces the claim and both conditions. -/
theorem holds_requires_all_elements (f : Section77Facts)
    (h : section77Verdict f = StatutoryVerdict.holds) :
    f.removalOrInjunctionClaim = true ∧ f.claimantOwnerOrRightholder = true ∧
    f.defendantClaimsThirdPartyRight = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no removal or injunction claim is filed. -/
theorem silent_requires_no_claim (f : Section77Facts)
    (h : section77Verdict f = StatutoryVerdict.silent) :
    f.removalOrInjunctionClaim = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS77
