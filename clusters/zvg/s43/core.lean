import NormVM.DeonticCore

-- ZVG § 43 Abs. 1 (Aufhebung des Versteigerungstermins bei fehlender Bekanntmachung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZvgS43

open NormVM.DeonticCore

/-- Conditions of ZVG § 43 Abs. 1 as Boolean facts about one auction date. -/
structure Section43Facts where
  /-- Trigger: ein Versteigerungstermin ist bestimmt. -/
  auctionDateSet : Bool
  /-- Satz 1: die Terminsbestimmung ist sechs Wochen vor dem Termin bekanntgemacht. -/
  sixWeeksPublicized : Bool
  /-- Satz 2: das Verfahren war einstweilen eingestellt. -/
  proceedingsStayed : Bool
  /-- Satz 2: die Bekanntmachung der Terminsbestimmung ist zwei Wochen vor dem Termin bewirkt. -/
  twoWeeksPublicized : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no auction date is set; Holds when the date must be
    annulled, i.e. the six-week notice is missing and the Satz 2 two-week alternative
    (proceedings stayed and two-week notice given) does not apply; otherwise Negated. -/
def section43Verdict (f : Section43Facts) : StatutoryVerdict :=
  if f.auctionDateSet then
    (if !f.sixWeeksPublicized && !(f.proceedingsStayed && f.twoWeeksPublicized)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No auction date set: § 43 Abs. 1 is not engaged. -/
def factsSilent : Section43Facts :=
  { auctionDateSet := false, sixWeeksPublicized := false, proceedingsStayed := false,
    twoWeeksPublicized := false }

/-- Auction date set, six-week notice missing, proceedings not stayed (all conditions of the
    annulment rule met). -/
def factsHolds : Section43Facts :=
  { auctionDateSet := true, sixWeeksPublicized := false, proceedingsStayed := false,
    twoWeeksPublicized := false }

/-- Same as factsHolds, but the six-week notice is given. -/
def factsSixMet : Section43Facts :=
  { auctionDateSet := true, sixWeeksPublicized := true, proceedingsStayed := false,
    twoWeeksPublicized := false }

/-- Proceedings stayed and two-week notice given (Satz 2 alternative), six-week notice missing. -/
def factsStayedTwoMet : Section43Facts :=
  { auctionDateSet := true, sixWeeksPublicized := false, proceedingsStayed := true,
    twoWeeksPublicized := true }

/-- Proceedings stayed but only the two-week notice missing (no Satz 2 alternative). -/
def factsStayedOnly : Section43Facts :=
  { auctionDateSet := true, sixWeeksPublicized := false, proceedingsStayed := true,
    twoWeeksPublicized := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section43Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section43Verdict factsSixMet = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section43Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the six-week notice from missing to given turns Holds into Negated. -/
theorem boundary_witness :
    section43Verdict factsHolds = StatutoryVerdict.holds ∧
    section43Verdict factsSixMet = StatutoryVerdict.negated := by
  decide

/-- Satz 2 boundary: with proceedings stayed, the two-week notice alone turns Holds into Negated. -/
theorem stayed_boundary_witness :
    section43Verdict factsStayedOnly = StatutoryVerdict.holds ∧
    section43Verdict factsStayedTwoMet = StatutoryVerdict.negated := by
  decide

/-- Holds forces an auction date, a missing six-week notice, and no Satz 2 alternative
    (proceedings stayed together with the two-week notice). -/
theorem holds_requires_all_elements (f : Section43Facts)
    (h : section43Verdict f = StatutoryVerdict.holds) :
    f.auctionDateSet = true ∧ f.sixWeeksPublicized = false ∧
    ¬ (f.proceedingsStayed = true ∧ f.twoWeeksPublicized = true) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no auction date is set. -/
theorem silent_requires_no_auction_date (f : Section43Facts)
    (h : section43Verdict f = StatutoryVerdict.silent) :
    f.auctionDateSet = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.ZvgS43
