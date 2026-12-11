import NormVM.DeonticCore

-- ZVG § 17 Abs. 1 (Zulässigkeit der Anordnung der Zwangsversteigerung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZvgS17

open NormVM.DeonticCore

/-- Conditions of ZVG § 17 Abs. 1 as Boolean facts about one compulsory-auction request. -/
structure Section17Facts where
  /-- Trigger: die Zwangsversteigerung soll angeordnet werden. -/
  auctionOrderRequested : Bool
  /-- Abs. 1, erste Alternative: der Schuldner ist als Eigentümer des Grundstücks eingetragen. -/
  debtorRegisteredOwner : Bool
  /-- Abs. 1, zweite Alternative: der Schuldner ist Erbe des eingetragenen Eigentümers. -/
  debtorHeirOfRegisteredOwner : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no compulsory auction order is requested;
    Holds when the debtor is registered owner or heir of the registered owner;
    otherwise Negated. -/
def section17Verdict (f : Section17Facts) : StatutoryVerdict :=
  if f.auctionOrderRequested then
    (if f.debtorRegisteredOwner || f.debtorHeirOfRegisteredOwner
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No auction order requested: § 17 Abs. 1 is not engaged. -/
def factsSilent : Section17Facts :=
  { auctionOrderRequested := false, debtorRegisteredOwner := false,
    debtorHeirOfRegisteredOwner := false }

/-- Auction requested, debtor entered as registered owner. -/
def factsHoldsRegistered : Section17Facts :=
  { auctionOrderRequested := true, debtorRegisteredOwner := true,
    debtorHeirOfRegisteredOwner := false }

/-- Auction requested, debtor is heir of the registered owner (not registered). -/
def factsHoldsHeir : Section17Facts :=
  { auctionOrderRequested := true, debtorRegisteredOwner := false,
    debtorHeirOfRegisteredOwner := true }

/-- Auction requested, neither alternative holds. -/
def factsNegated : Section17Facts :=
  { auctionOrderRequested := true, debtorRegisteredOwner := false,
    debtorHeirOfRegisteredOwner := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section17Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section17Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section17Verdict factsHoldsRegistered = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the registered-owner element from present to absent turns Holds
    into Negated (the heir alternative is also absent in the second vector). -/
theorem boundary_witness :
    section17Verdict factsHoldsRegistered = StatutoryVerdict.holds ∧
    section17Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds requires the trigger and at least one of the two alternatives of Abs. 1. -/
theorem holds_requires_trigger_and_alternative (f : Section17Facts)
    (h : section17Verdict f = StatutoryVerdict.holds) :
    f.auctionOrderRequested = true ∧
    (f.debtorRegisteredOwner = true ∨ f.debtorHeirOfRegisteredOwner = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no compulsory auction order is requested. -/
theorem silent_requires_no_trigger (f : Section17Facts)
    (h : section17Verdict f = StatutoryVerdict.silent) :
    f.auctionOrderRequested = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZvgS17
