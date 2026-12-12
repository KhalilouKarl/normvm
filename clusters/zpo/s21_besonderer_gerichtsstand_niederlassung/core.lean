import NormVM.DeonticCore

-- ZPO § 21 Abs. 1 (besonderer Gerichtsstand der Niederlassung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS21

open NormVM.DeonticCore

/-- Conditions of ZPO § 21 Abs. 1 as Boolean facts about one set of claims against one defendant. -/
structure Section21Facts where
  /-- Trigger: der Beklagte betreibt zum Betrieb einer Fabrik, einer Handlung oder eines anderen Gewerbes. -/
  operatesTradeEnterprise : Bool
  /-- Eine Niederlassung, von der aus unmittelbar Geschäfte geschlossen werden. -/
  directContractBranch : Bool
  /-- Die Klage bezieht sich auf den Geschäftsbetrieb der Niederlassung. -/
  claimRelatesToBranchBusiness : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no trade enterprise is operated in the sense of Abs. 1;
    Holds only when the branch and the claim conditions both hold; otherwise Negated. -/
def section21Verdict (f : Section21Facts) : StatutoryVerdict :=
  if f.operatesTradeEnterprise then
    (if f.directContractBranch && f.claimRelatesToBranchBusiness
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No trade enterprise operated: § 21 Abs. 1 is not engaged. -/
def factsSilent : Section21Facts :=
  { operatesTradeEnterprise := false, directContractBranch := false,
    claimRelatesToBranchBusiness := false }

/-- Trade enterprise with a direct-contract branch, and a claim relating to its business: all conditions met. -/
def factsHolds : Section21Facts :=
  { operatesTradeEnterprise := true, directContractBranch := true,
    claimRelatesToBranchBusiness := true }

/-- Same as factsHolds, but the claim does not relate to the branch business. -/
def factsClaimUnrelated : Section21Facts :=
  { operatesTradeEnterprise := true, directContractBranch := true,
    claimRelatesToBranchBusiness := false }

/-- Trade enterprise without a branch that concludes contracts directly, and an unrelated claim. -/
def factsMultiFail : Section21Facts :=
  { operatesTradeEnterprise := true, directContractBranch := false,
    claimRelatesToBranchBusiness := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section21Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section21Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section21Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the claim-relation element from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section21Verdict factsHolds = StatutoryVerdict.holds ∧
    section21Verdict factsClaimUnrelated = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1. -/
theorem holds_requires_all_elements (f : Section21Facts)
    (h : section21Verdict f = StatutoryVerdict.holds) :
    f.operatesTradeEnterprise = true ∧ f.directContractBranch = true ∧
    f.claimRelatesToBranchBusiness = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no trade enterprise is operated. -/
theorem silent_requires_no_trade (f : Section21Facts)
    (h : section21Verdict f = StatutoryVerdict.silent) :
    f.operatesTradeEnterprise = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS21
