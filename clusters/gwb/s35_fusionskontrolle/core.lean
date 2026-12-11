import NormVM.DeonticCore

-- GWB § 35 Abs. 1 (Zusammenschlusskontrolle, Umsatzschwellen 500 Mio. und 50 Mio. / 17,5 Mio. Euro).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.GwbS35Fusionskontrolle

open NormVM.DeonticCore

/-- Gate and turnover inputs of GWB § 35 Abs. 1. Amounts are EUR cents (Int). -/
structure Gwb35Facts where
  /-- Gate: a Zusammenschluss is present (Vorschriften gelten vor dem Zusammenschluss). -/
  zusammenschlussPresent : Bool
  /-- Nr. 1: weltweite Umsatzerlöse der beteiligten Unternehmen insgesamt, in EUR cents. -/
  worldwideTurnoverCents : Int
  /-- Nr. 2: Inland, ein beteiligtes Unternehmen, in EUR cents. -/
  domesticTurnoverACents : Int
  /-- Nr. 2: Inland, ein anderes beteiligtes Unternehmen, in EUR cents. -/
  domesticTurnoverBCents : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the gate fails.
    Holds when worldwide turnover exceeds 500 million euros and the domestic pair condition holds
    (one undertaking above 50 million and another above 17.5 million, in either order).
    Negated otherwise. -/
def gwbS35Verdict (f : Gwb35Facts) : StatutoryVerdict :=
  if f.zusammenschlussPresent then
    (if decide (50000000000 < f.worldwideTurnoverCents) &&
        ((decide (5000000000 < f.domesticTurnoverACents) && decide (1750000000 < f.domesticTurnoverBCents)) ||
         (decide (5000000000 < f.domesticTurnoverBCents) && decide (1750000000 < f.domesticTurnoverACents)))
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else
    StatutoryVerdict.silent

/-- No Zusammenschluss: § 35 Abs. 1 is not engaged. -/
def factsSilent : Gwb35Facts :=
  { zusammenschlussPresent := false, worldwideTurnoverCents := 0,
    domesticTurnoverACents := 0, domesticTurnoverBCents := 0 }

/-- Worldwide 600 million, domestic pair fails: the second undertaking is at 10 million. -/
def factsNegated : Gwb35Facts :=
  { zusammenschlussPresent := true, worldwideTurnoverCents := 60000000000,
    domesticTurnoverACents := 6000000000, domesticTurnoverBCents := 1000000000 }

/-- Worldwide 600 million, domestic 60 million and 20 million: all thresholds exceeded. -/
def factsHolds : Gwb35Facts :=
  { zusammenschlussPresent := true, worldwideTurnoverCents := 60000000000,
    domesticTurnoverACents := 6000000000, domesticTurnoverBCents := 2000000000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : gwbS35Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the second domestic undertaking is below 17.5 million. -/
theorem negated_witness : gwbS35Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all turnover thresholds exceeded. -/
theorem holds_witness : gwbS35Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at the worldwide threshold: exactly 500 million euros (not more than
    500 million, so Negated) versus one cent above it (Holds), all other inputs fixed. -/
theorem boundary_witness :
    ({ factsHolds with worldwideTurnoverCents := 50000000000 }).worldwideTurnoverCents = 50000000000 ∧
    ({ factsHolds with worldwideTurnoverCents := 50000000001 }).worldwideTurnoverCents = 50000000001 ∧
    gwbS35Verdict ({ factsHolds with worldwideTurnoverCents := 50000000000 }) = StatutoryVerdict.negated ∧
    gwbS35Verdict ({ factsHolds with worldwideTurnoverCents := 50000000001 }) = StatutoryVerdict.holds ∧
    50000000001 = 50000000000 + 1 := by
  decide

end NormVM.Clusters.GwbS35Fusionskontrolle
