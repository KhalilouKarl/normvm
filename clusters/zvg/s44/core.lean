import NormVM.DeonticCore

-- ZVG § 44 Abs. 1 (geringstes Gebot): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZvgS44

open NormVM.DeonticCore

/-- Conditions of ZVG § 44 Abs. 1 as Boolean facts about one bid. -/
structure Section44Facts where
  /-- Trigger: die Gebotsabgabe erfolgt bei der Versteigerung. -/
  auctionInProgress : Bool
  /-- Das Gebot deckt die dem Anspruch des Gläubigers vorgehenden Rechte. -/
  bidCoversPriorRights : Bool
  /-- Das Gebot deckt die aus dem Versteigerungserlös zu entnehmenden Kosten des Verfahrens. -/
  bidCoversProcedureCosts : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no bid is made at the auction;
    Holds only when both coverage conditions hold; otherwise Negated. -/
def section44Verdict (f : Section44Facts) : StatutoryVerdict :=
  if f.auctionInProgress then
    (if f.bidCoversPriorRights && f.bidCoversProcedureCosts
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No auction: § 44 Abs. 1 is not engaged. -/
def factsSilent : Section44Facts :=
  { auctionInProgress := false, bidCoversPriorRights := false, bidCoversProcedureCosts := false }

/-- Auction with a bid covering prior rights and procedure costs (all conditions met). -/
def factsHolds : Section44Facts :=
  { auctionInProgress := true, bidCoversPriorRights := true, bidCoversProcedureCosts := true }

/-- Auction, but the bid covers the prior rights and not the procedure costs. -/
def factsCostsUncovered : Section44Facts :=
  { auctionInProgress := true, bidCoversPriorRights := true, bidCoversProcedureCosts := false }

/-- Auction with neither coverage condition met. -/
def factsMultiFail : Section44Facts :=
  { auctionInProgress := true, bidCoversPriorRights := false, bidCoversProcedureCosts := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section44Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section44Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section44Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the procedure-cost coverage from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section44Verdict factsHolds = StatutoryVerdict.holds ∧
    section44Verdict factsCostsUncovered = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both coverage conditions. -/
theorem holds_requires_all_elements (f : Section44Facts)
    (h : section44Verdict f = StatutoryVerdict.holds) :
    f.auctionInProgress = true ∧ f.bidCoversPriorRights = true ∧
    f.bidCoversProcedureCosts = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no bid is made at the auction. -/
theorem silent_requires_no_auction (f : Section44Facts)
    (h : section44Verdict f = StatutoryVerdict.silent) :
    f.auctionInProgress = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZvgS44
