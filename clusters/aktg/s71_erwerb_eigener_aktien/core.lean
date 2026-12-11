import NormVM.DeonticCore

-- AktG § 71 Abs. 1 Nr. 1 with the Abs. 2 requirements that the text attaches to Nr. 1 cases
-- (Erwerb eigener Aktien). Scientific research artifact. Provides no legal or tax advice.
-- See literate.norm.md.

namespace NormVM.Clusters.AktgS71

open NormVM.DeonticCore

/-- Conditions of AktG § 71 Abs. 1 Nr. 1 and Abs. 2 for one acquisition of own shares. -/
structure Section71Facts where
  /-- Trigger: die Gesellschaft erwirbt eigene Aktien. -/
  companyAcquiresOwnShares : Bool
  /-- Abs. 1 Nr. 1: der Erwerb ist notwendig, um einen schweren, unmittelbar bevorstehenden Schaden abzuwenden. -/
  averts : Bool
  /-- Abs. 2 Satz 1: Anteil am Grundkapital in Basispunkten, höchstens zehn vom Hundert (1000 bps). -/
  aggregateShareBps : Int
  /-- Abs. 2 Satz 2: Rücklage bilden könnte, ohne Grundkapital oder gebundene Rücklage zu mindern. -/
  reserveCouldBeFormed : Bool
  /-- Abs. 2 Satz 3: Ausgabebetrag der Aktien ist voll geleistet. -/
  issueAmountFullyPaid : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the company does not acquire own shares;
    Holds only when every condition holds and the share stays at or below 1000 bps;
    otherwise Negated. -/
def section71Verdict (f : Section71Facts) : StatutoryVerdict :=
  if f.companyAcquiresOwnShares then
    (if f.averts && f.reserveCouldBeFormed && f.issueAmountFullyPaid
        && decide (f.aggregateShareBps ≤ 1000)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No acquisition of own shares: AktG § 71 is not engaged. -/
def factsSilent : Section71Facts :=
  { companyAcquiresOwnShares := false, averts := false, aggregateShareBps := 0,
    reserveCouldBeFormed := false, issueAmountFullyPaid := false }

/-- Acquisition under Nr. 1 with all conditions met and the share exactly at 1000 bps. -/
def factsHolds : Section71Facts :=
  { companyAcquiresOwnShares := true, averts := true, aggregateShareBps := 1000,
    reserveCouldBeFormed := true, issueAmountFullyPaid := true }

/-- Same as factsHolds, but the share is one basis point above the threshold. -/
def factsOverCap : Section71Facts :=
  { companyAcquiresOwnShares := true, averts := true, aggregateShareBps := 1001,
    reserveCouldBeFormed := true, issueAmountFullyPaid := true }

/-- Acquisition with several conditions failing. -/
def factsMultiFail : Section71Facts :=
  { companyAcquiresOwnShares := true, averts := false, aggregateShareBps := 2000,
    reserveCouldBeFormed := false, issueAmountFullyPaid := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section71Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section71Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section71Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: raising the share from 1000 to 1001 basis points turns Holds into Negated. -/
theorem boundary_witness :
    section71Verdict factsHolds = StatutoryVerdict.holds ∧
    section71Verdict factsOverCap = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition, including the share threshold. -/
theorem holds_requires_all_elements (f : Section71Facts)
    (h : section71Verdict f = StatutoryVerdict.holds) :
    f.companyAcquiresOwnShares = true ∧ f.averts = true ∧ f.reserveCouldBeFormed = true ∧
    f.issueAmountFullyPaid = true ∧ decide (f.aggregateShareBps ≤ 1000) = true := by
  unfold section71Verdict at h
  split at h
  · rename_i h0
    split at h
    · rename_i h1
      rw [Bool.and_eq_true, Bool.and_eq_true, Bool.and_eq_true] at h1
      exact ⟨h0, h1.1.1.1, h1.1.1.2, h1.1.2, h1.2⟩
    · cases h
  · cases h

/-- Silent is reached only when the company does not acquire own shares. -/
theorem silent_requires_no_acquisition (f : Section71Facts)
    (h : section71Verdict f = StatutoryVerdict.silent) :
    f.companyAcquiresOwnShares = false := by
  unfold section71Verdict at h
  split at h
  · split at h <;> cases h
  · rename_i h0
    cases hc : f.companyAcquiresOwnShares
    · rfl
    · exact absurd hc h0

end NormVM.Clusters.AktgS71
