import NormVM.DeonticCore

-- EStG § 79 Satz 2 (Zulageberechtigung des anderen Ehegatten): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS79

open NormVM.DeonticCore

/-- Conditions of EStG § 79 Satz 2 as facts about one spouse pair. -/
structure Section79Facts where
  /-- Trigger: nur ein Ehegatte nach Satz 1 ist begünstigt. -/
  onlyOneSpouseBeneficiary : Bool
  /-- Nr. 1: beide Ehegatten leben nicht dauernd getrennt. -/
  notPermanentlySeparated : Bool
  /-- Nr. 2: beide Ehegatten haben Wohnsitz oder gewöhnlichen Aufenthalt in EU- oder EWR-Staat. -/
  bothEuEwrResidence : Bool
  /-- Nr. 3: ein auf den Namen des anderen Ehegatten lautender Altersvorsorgevertrag besteht. -/
  otherSpouseContractExists : Bool
  /-- Nr. 4: Leistung des anderen Ehegatten im Beitragsjahr in Euro-Cent. -/
  otherSpouseContributionCents : Int
  /-- Nr. 5: die Auszahlungsphase des Vertrags ist noch nicht begonnen. -/
  payoutPhaseNotBegun : Bool
  deriving DecidableEq, Repr

/-- Silent when the trigger fails; Holds when all conditions hold and the contribution
    is at least 6000 EUR cents; otherwise Negated. -/
def section79Verdict (f : Section79Facts) : StatutoryVerdict :=
  if f.onlyOneSpouseBeneficiary then
    (if f.notPermanentlySeparated && f.bothEuEwrResidence && f.otherSpouseContractExists
        && decide (6000 ≤ f.otherSpouseContributionCents) && f.payoutPhaseNotBegun
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger fails: § 79 Satz 2 is not engaged. -/
def factsSilent : Section79Facts :=
  { onlyOneSpouseBeneficiary := false, notPermanentlySeparated := false,
    bothEuEwrResidence := false, otherSpouseContractExists := false,
    otherSpouseContributionCents := 0, payoutPhaseNotBegun := false }

/-- Trigger holds and all conditions hold, contribution exactly 60 Euro. -/
def factsHolds : Section79Facts :=
  { onlyOneSpouseBeneficiary := true, notPermanentlySeparated := true,
    bothEuEwrResidence := true, otherSpouseContractExists := true,
    otherSpouseContributionCents := 6000, payoutPhaseNotBegun := true }

/-- Trigger holds, several conditions fail. -/
def factsMultiFail : Section79Facts :=
  { onlyOneSpouseBeneficiary := true, notPermanentlySeparated := false,
    bothEuEwrResidence := false, otherSpouseContractExists := false,
    otherSpouseContributionCents := 0, payoutPhaseNotBegun := false }

/-- Same as factsHolds, but the contribution is 59 Euro 99 cents (one cent below the threshold). -/
def factsBelowThreshold : Section79Facts :=
  { factsHolds with otherSpouseContributionCents := 5999 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section79Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section79Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section79Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: lowering only the Nr. 4 contribution from 6000 to 5999 cents turns Holds into Negated. -/
theorem boundary_witness :
    section79Verdict factsHolds = StatutoryVerdict.holds ∧
    section79Verdict factsBelowThreshold = StatutoryVerdict.negated := by
  decide

/-- Holds requires the trigger. -/
theorem holds_requires_trigger (f : Section79Facts)
    (h : section79Verdict f = StatutoryVerdict.holds) :
    f.onlyOneSpouseBeneficiary = true := by
  cases hT : f.onlyOneSpouseBeneficiary
  · have hs : section79Verdict f = StatutoryVerdict.silent := by
      rw [section79Verdict, hT]
      rfl
    rw [hs] at h
    cases h
  · rfl

end NormVM.Clusters.EstgS79
