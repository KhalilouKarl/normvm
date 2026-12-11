import NormVM.DeonticCore

-- AktG § 111b Abs. 1 (Zustimmungsvorbehalt des Aufsichtsrats bei Geschäften mit nahestehenden Personen).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS111b

open NormVM.DeonticCore

/-- Conditions of AktG § 111b Abs. 1 as facts about one transaction. Amounts in EUR cents. -/
structure RelatedPartyFacts where
  /-- Trigger: Geschäft der börsennotierten Gesellschaft mit nahestehenden Personen. -/
  listedRelatedPartyTransaction : Bool
  /-- Wirtschaftlicher Wert, allein oder zusammen mit den früheren Geschäften mit derselben Person (Cent). -/
  transactionValueCents : Int
  /-- Summe aus Anlage- und Umlaufvermögen nach dem zuletzt festgestellten Jahresabschluss (Cent). -/
  assetSumCents : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the transaction is not a transaction of the listed company
    with related persons; Holds when the value exceeds 1,5 Prozent of the asset sum
    (value * 1000 > asset sum * 15); otherwise Negated. -/
def relatedPartyVerdict (f : RelatedPartyFacts) : StatutoryVerdict :=
  if f.listedRelatedPartyTransaction then
    (if f.transactionValueCents * 1000 > f.assetSumCents * 15
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a transaction of the listed company with related persons: § 111b Abs. 1 is not engaged. -/
def factsSilent : RelatedPartyFacts :=
  { listedRelatedPartyTransaction := false, transactionValueCents := 200000000,
    assetSumCents := 10000000000 }

/-- Listed-company transaction with value 2 Mio. EUR against an asset sum of 100 Mio. EUR (above 1,5 Prozent). -/
def factsHolds : RelatedPartyFacts :=
  { listedRelatedPartyTransaction := true, transactionValueCents := 200000000,
    assetSumCents := 10000000000 }

/-- Listed-company transaction with value 500.000 EUR against an asset sum of 100 Mio. EUR (below 1,5 Prozent). -/
def factsNegated : RelatedPartyFacts :=
  { listedRelatedPartyTransaction := true, transactionValueCents := 50000000,
    assetSumCents := 10000000000 }

/-- Value exactly equal to 1,5 Prozent of the asset sum (1.500.000 EUR of 100 Mio. EUR): not exceeded. -/
def factsAtThreshold : RelatedPartyFacts :=
  { listedRelatedPartyTransaction := true, transactionValueCents := 150000000,
    assetSumCents := 10000000000 }

/-- Value one cent above 1,5 Prozent of the asset sum: exceeded. -/
def factsOneCentAbove : RelatedPartyFacts :=
  { listedRelatedPartyTransaction := true, transactionValueCents := 150000001,
    assetSumCents := 10000000000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : relatedPartyVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : relatedPartyVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : relatedPartyVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the value moving from exactly 1,5 Prozent to one cent above flips Negated to Holds. -/
theorem boundary_witness :
    relatedPartyVerdict factsAtThreshold = StatutoryVerdict.negated ∧
    relatedPartyVerdict factsOneCentAbove = StatutoryVerdict.holds := by
  decide

/-- Holds forces the trigger: the transaction is one of the listed company with related persons. -/
theorem holds_requires_trigger (f : RelatedPartyFacts)
    (h : relatedPartyVerdict f = StatutoryVerdict.holds) :
    f.listedRelatedPartyTransaction = true := by
  unfold relatedPartyVerdict at h
  split at h
  · assumption
  · exact absurd h (by decide)

end NormVM.Clusters.AktgS111b
