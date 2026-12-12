import NormVM.DeonticCore

-- ZPO § 885a Abs. 5 (Herausgabe unpfändbarer Sachen auf Verlangen des Schuldners): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS885a

open NormVM.DeonticCore

/-- Conditions of ZPO § 885a Abs. 5 as Boolean facts about one set of goods. -/
structure Section885aFacts where
  /-- Trigger: auf Verlangen des Schuldners. -/
  debtorDemandsSurrender : Bool
  /-- First alternative: unpfändbare Sachen. -/
  unseizableGoods : Bool
  /-- Second alternative: Sachen, bei denen ein Verwertungserlös nicht zu erwarten ist. -/
  noExpectedProceeds : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the debtor does not demand surrender;
    Holds when the debtor demands it and at least one alternative holds;
    otherwise Negated. -/
def section885aVerdict (f : Section885aFacts) : StatutoryVerdict :=
  if f.debtorDemandsSurrender then
    (if f.unseizableGoods || f.noExpectedProceeds then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No demand by the debtor: § 885a Abs. 5 is not engaged. -/
def factsSilent : Section885aFacts :=
  { debtorDemandsSurrender := false, unseizableGoods := false, noExpectedProceeds := false }

/-- Demand by the debtor and unseizable goods, no expected proceeds. -/
def factsHoldsUnseizable : Section885aFacts :=
  { debtorDemandsSurrender := true, unseizableGoods := true, noExpectedProceeds := false }

/-- Demand by the debtor, goods seizable, but no sale proceeds to be expected. -/
def factsHoldsNoProceeds : Section885aFacts :=
  { debtorDemandsSurrender := true, unseizableGoods := false, noExpectedProceeds := true }

/-- Demand by the debtor, neither alternative holds. -/
def factsNeither : Section885aFacts :=
  { debtorDemandsSurrender := true, unseizableGoods := false, noExpectedProceeds := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section885aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section885aVerdict factsNeither = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section885aVerdict factsHoldsUnseizable = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the second alternative (no expected proceeds) from absent to
    present turns Negated into Holds. -/
theorem boundary_witness :
    section885aVerdict factsNeither = StatutoryVerdict.negated ∧
    section885aVerdict factsHoldsNoProceeds = StatutoryVerdict.holds := by
  decide

/-- Holds forces the trigger and at least one of the two alternatives. -/
theorem holds_requires_trigger_and_alternative (f : Section885aFacts)
    (h : section885aVerdict f = StatutoryVerdict.holds) :
    f.debtorDemandsSurrender = true ∧
    (f.unseizableGoods = true ∨ f.noExpectedProceeds = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the debtor does not demand surrender. -/
theorem silent_requires_no_demand (f : Section885aFacts)
    (h : section885aVerdict f = StatutoryVerdict.silent) :
    f.debtorDemandsSurrender = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS885a
