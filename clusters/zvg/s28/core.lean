import NormVM.DeonticCore

-- ZVG § 28 Abs. 1 Satz 1 (Hindernis durch ein aus dem Grundbuch ersichtliches Recht): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZvgS28

open NormVM.DeonticCore

/-- Conditions of ZVG § 28 Abs. 1 Satz 1 as Boolean facts about one known right. -/
structure Section28Facts where
  /-- Trigger: dem Vollstreckungsgericht wird ein Recht bekannt. -/
  rightBecomesKnown : Bool
  /-- Das Recht ist aus dem Grundbuch ersichtlich. -/
  rightInGrundbuch : Bool
  /-- Das Recht steht der Zwangsversteigerung oder der Fortsetzung des Verfahrens entgegen. -/
  opposesAuctionOrContinuation : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no right becomes known to the court;
    Holds only when the right is apparent from the Grundbuch and opposes the auction
    or the continuation; otherwise Negated. -/
def section28Verdict (f : Section28Facts) : StatutoryVerdict :=
  if f.rightBecomesKnown then
    (if f.rightInGrundbuch && f.opposesAuctionOrContinuation
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No right becomes known to the enforcement court: Abs. 1 is not engaged. -/
def factsSilent : Section28Facts :=
  { rightBecomesKnown := false, rightInGrundbuch := false, opposesAuctionOrContinuation := false }

/-- Known right apparent from the Grundbuch that opposes the auction or the continuation. -/
def factsHolds : Section28Facts :=
  { rightBecomesKnown := true, rightInGrundbuch := true, opposesAuctionOrContinuation := true }

/-- Same as factsHolds, but the right is not apparent from the Grundbuch. -/
def factsNotInGrundbuch : Section28Facts :=
  { rightBecomesKnown := true, rightInGrundbuch := false, opposesAuctionOrContinuation := true }

/-- Known right that is neither apparent from the Grundbuch nor opposing the auction or continuation. -/
def factsMultiFail : Section28Facts :=
  { rightBecomesKnown := true, rightInGrundbuch := false, opposesAuctionOrContinuation := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section28Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section28Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section28Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Grundbuch element from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section28Verdict factsHolds = StatutoryVerdict.holds ∧
    section28Verdict factsNotInGrundbuch = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section28Facts)
    (h : section28Verdict f = StatutoryVerdict.holds) :
    f.rightBecomesKnown = true ∧ f.rightInGrundbuch = true ∧
    f.opposesAuctionOrContinuation = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZvgS28
