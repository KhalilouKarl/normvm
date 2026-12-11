import NormVM.DeonticCore

-- AktG § 33a Abs. 1 (Sachgründung ohne externe Gründungsprüfung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS33a

open NormVM.DeonticCore

/-- Conditions of AktG § 33a Abs. 1 as Boolean facts about one contribution item. -/
structure Section33aFacts where
  /-- Trigger: Gründung mit Sacheinlagen oder Sachübernahmen (§ 33 Abs. 2 Nr. 4). -/
  contributionInKind : Bool
  /-- Nr. 1: übertragbare Wertpapiere oder Geldmarktinstrumente, gewichteter Durchschnittspreis der letzten drei Monate. -/
  nr1ListedSecuritiesWeightedPrice : Bool
  /-- Nr. 2: andere Vermögensgegenstände, Bewertung durch unabhängigen Sachverständigen mit beizulegendem Zeitwert. -/
  nr2IndependentExpertFairValue : Bool
  /-- Nr. 2: Bewertungsstichtag nicht mehr als sechs Monate vor der Einbringung. -/
  nr2ValuationDateMaxSixMonths : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no contribution in kind is made;
    Holds when the trigger holds and either the Nr. 1 condition or the Nr. 2 conditions hold;
    otherwise Negated. -/
def section33aVerdict (f : Section33aFacts) : StatutoryVerdict :=
  if f.contributionInKind then
    (if f.nr1ListedSecuritiesWeightedPrice
        || (f.nr2IndependentExpertFairValue && f.nr2ValuationDateMaxSixMonths)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No contribution in kind: § 33a Abs. 1 is not engaged. -/
def factsSilent : Section33aFacts :=
  { contributionInKind := false, nr1ListedSecuritiesWeightedPrice := false,
    nr2IndependentExpertFairValue := false, nr2ValuationDateMaxSixMonths := false }

/-- Contribution in kind of listed securities, valued at the weighted average price (Nr. 1). -/
def factsHoldsNr1 : Section33aFacts :=
  { contributionInKind := true, nr1ListedSecuritiesWeightedPrice := true,
    nr2IndependentExpertFairValue := false, nr2ValuationDateMaxSixMonths := false }

/-- Contribution in kind of other assets, expert fair value with valuation date within six months (Nr. 2). -/
def factsHoldsNr2 : Section33aFacts :=
  { contributionInKind := true, nr1ListedSecuritiesWeightedPrice := false,
    nr2IndependentExpertFairValue := true, nr2ValuationDateMaxSixMonths := true }

/-- Same as factsHoldsNr2, but the valuation date is more than six months before the contribution. -/
def factsSixMonthsExceeded : Section33aFacts :=
  { contributionInKind := true, nr1ListedSecuritiesWeightedPrice := false,
    nr2IndependentExpertFairValue := true, nr2ValuationDateMaxSixMonths := false }

/-- Contribution in kind where no alternative of Abs. 1 is met. -/
def factsNegated : Section33aFacts :=
  { contributionInKind := true, nr1ListedSecuritiesWeightedPrice := false,
    nr2IndependentExpertFairValue := false, nr2ValuationDateMaxSixMonths := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section33aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section33aVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness (Nr. 1 alternative). -/
theorem holds_witness : section33aVerdict factsHoldsNr1 = StatutoryVerdict.holds := by
  decide

/-- Holds witness for the Nr. 2 alternative. -/
theorem holds_nr2_witness : section33aVerdict factsHoldsNr2 = StatutoryVerdict.holds := by
  decide

/-- Boundary: moving the valuation date from within six months to more than six months before
    the contribution turns Holds into Negated. Only nr2ValuationDateMaxSixMonths differs. -/
theorem boundary_witness :
    section33aVerdict factsHoldsNr2 = StatutoryVerdict.holds ∧
    section33aVerdict factsSixMonthsExceeded = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one alternative of Abs. 1 Nr. 1 or Nr. 2. -/
theorem holds_requires_trigger_and_alternative (f : Section33aFacts)
    (h : section33aVerdict f = StatutoryVerdict.holds) :
    f.contributionInKind = true ∧
    (f.nr1ListedSecuritiesWeightedPrice = true ∨
      (f.nr2IndependentExpertFairValue = true ∧ f.nr2ValuationDateMaxSixMonths = true)) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no contribution in kind is made. -/
theorem silent_requires_no_contribution (f : Section33aFacts)
    (h : section33aVerdict f = StatutoryVerdict.silent) :
    f.contributionInKind = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.AktgS33a
