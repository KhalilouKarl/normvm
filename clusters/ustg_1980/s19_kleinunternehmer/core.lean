import NormVM.DeonticCore

-- UStG § 19 Abs. 1 Satz 1 (Kleinunternehmerregelung): formal definition and threshold test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.UstgS19Kleinunternehmer

open NormVM.DeonticCore

/-- Inputs for one turnover under § 19 Abs. 1 Satz 1. Money in EUR cents. -/
structure KleinunternehmerFacts where
  /-- Scope: turnover within § 1 Abs. 1 Nr. 1 by an entrepreneur resident in Germany or in a § 1 Abs. 3 area. -/
  domesticTurnover : Bool
  /-- Gesamtumsatz (Abs. 2) of the previous calendar year, in EUR cents. -/
  prevYearGesamtumsatzCents : Int
  /-- Gesamtumsatz (Abs. 2) of the current calendar year, in EUR cents. -/
  currentYearGesamtumsatzCents : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no in-scope domestic turnover is present;
    Holds when the previous year is at most 2500000 cents (EUR 25 000) and the
    current year is at most 10000000 cents (EUR 100 000); otherwise Negated. -/
def kleinunternehmerVerdict (f : KleinunternehmerFacts) : StatutoryVerdict :=
  if f.domesticTurnover then
    (if decide (f.prevYearGesamtumsatzCents ≤ 2500000) && decide (f.currentYearGesamtumsatzCents ≤ 10000000)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Out of scope: no in-scope domestic turnover. -/
def factsSilent : KleinunternehmerFacts :=
  { domesticTurnover := false, prevYearGesamtumsatzCents := 0, currentYearGesamtumsatzCents := 0 }

/-- Previous-year Gesamtumsatz one cent above EUR 25 000. -/
def factsNegated : KleinunternehmerFacts :=
  { domesticTurnover := true, prevYearGesamtumsatzCents := 2500001, currentYearGesamtumsatzCents := 0 }

/-- Both Gesamtumsatz values exactly at the statutory limits. -/
def factsHolds : KleinunternehmerFacts :=
  { domesticTurnover := true, prevYearGesamtumsatzCents := 2500000, currentYearGesamtumsatzCents := 10000000 }

/-- Current-year Gesamtumsatz at the limit EUR 100 000. -/
def factsAtLimit : KleinunternehmerFacts :=
  { domesticTurnover := true, prevYearGesamtumsatzCents := 0, currentYearGesamtumsatzCents := 10000000 }

/-- Current-year Gesamtumsatz one cent above the limit. -/
def factsOneCentAbove : KleinunternehmerFacts :=
  { domesticTurnover := true, prevYearGesamtumsatzCents := 0, currentYearGesamtumsatzCents := 10000001 }

/-- Non-empty Silent witness. -/
theorem silent_witness : kleinunternehmerVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the previous-year limit is exceeded by one cent. -/
theorem negated_witness : kleinunternehmerVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: both limits are met exactly. -/
theorem holds_witness : kleinunternehmerVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at the current-year limit: one cent above EUR 100 000 flips Holds to Negated. -/
theorem boundary_witness :
    factsOneCentAbove.currentYearGesamtumsatzCents = factsAtLimit.currentYearGesamtumsatzCents + 1 ∧
    kleinunternehmerVerdict factsAtLimit = StatutoryVerdict.holds ∧
    kleinunternehmerVerdict factsOneCentAbove = StatutoryVerdict.negated := by
  decide

end NormVM.Clusters.UstgS19Kleinunternehmer
