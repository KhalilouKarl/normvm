import NormVM.DeonticCore

-- ZPO § 817a Abs. 1 Satz 1 (Mindestgebot): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS817a

open NormVM.DeonticCore

/-- Conditions of ZPO § 817a Abs. 1 Satz 1 as facts about one auction bid.
    Amounts are in euro cents. -/
structure Section817aFacts where
  /-- Trigger: ein Gebot liegt in der Versteigerung vor. -/
  bidPlaced : Bool
  /-- Höhe des Gebots in Cent. -/
  bidCents : Int
  /-- Gewöhnlicher Verkaufswert der Sache in Cent. -/
  marketValueCents : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no bid is present;
    Holds when the bid reaches at least half of the market value (2 * bid >= value);
    otherwise Negated. -/
def section817aVerdict (f : Section817aFacts) : StatutoryVerdict :=
  if f.bidPlaced then
    (if 2 * f.bidCents ≥ f.marketValueCents then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No bid present: § 817a Abs. 1 is not engaged. -/
def factsSilent : Section817aFacts :=
  { bidPlaced := false, bidCents := 0, marketValueCents := 0 }

/-- Bid of 600 EUR against a market value of 1000 EUR: the half-value threshold is reached. -/
def factsHolds : Section817aFacts :=
  { bidPlaced := true, bidCents := 60000, marketValueCents := 100000 }

/-- Bid of 100 EUR against a market value of 1000 EUR: well below the half-value threshold. -/
def factsNegated : Section817aFacts :=
  { bidPlaced := true, bidCents := 10000, marketValueCents := 100000 }

/-- Bid of exactly half the market value (500 EUR of 1000 EUR). -/
def factsAtThreshold : Section817aFacts :=
  { bidPlaced := true, bidCents := 50000, marketValueCents := 100000 }

/-- Bid one cent below half the market value. -/
def factsOneCentBelow : Section817aFacts :=
  { bidPlaced := true, bidCents := 49999, marketValueCents := 100000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section817aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section817aVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section817aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: a bid of exactly half the market value is Holds, one cent less is Negated.
    Only bidCents differs between the two inputs. -/
theorem boundary_witness :
    section817aVerdict factsAtThreshold = StatutoryVerdict.holds ∧
    section817aVerdict factsOneCentBelow = StatutoryVerdict.negated := by
  decide

/-- Holds forces a bid present and a bid that reaches half the market value. -/
theorem holds_requires_all_elements (f : Section817aFacts)
    (h : section817aVerdict f = StatutoryVerdict.holds) :
    f.bidPlaced = true ∧ 2 * f.bidCents ≥ f.marketValueCents := by
  by_cases hb : f.bidPlaced = true
  · by_cases hc : 2 * f.bidCents ≥ f.marketValueCents
    · exact ⟨hb, hc⟩
    · have h2 : section817aVerdict f = StatutoryVerdict.negated := by
        unfold section817aVerdict
        rw [if_pos hb, if_neg hc]
      rw [h2] at h
      exact absurd h (by decide)
  · have h2 : section817aVerdict f = StatutoryVerdict.silent := by
      unfold section817aVerdict
      rw [if_neg hb]
    rw [h2] at h
    exact absurd h (by decide)

/-- Silent is reached only when no bid is present. -/
theorem silent_requires_no_bid (f : Section817aFacts)
    (h : section817aVerdict f = StatutoryVerdict.silent) :
    f.bidPlaced = false := by
  by_cases hb : f.bidPlaced = true
  · have h2 : section817aVerdict f = StatutoryVerdict.holds ∨
        section817aVerdict f = StatutoryVerdict.negated := by
      unfold section817aVerdict
      rw [if_pos hb]
      by_cases hc : 2 * f.bidCents ≥ f.marketValueCents
      · rw [if_pos hc]; exact Or.inl rfl
      · rw [if_neg hc]; exact Or.inr rfl
    rw [h] at h2
    rcases h2 with h2 | h2 <;> exact absurd h2 (by decide)
  · exact Bool.eq_false_iff.mpr hb

end NormVM.Clusters.ZpoS817a
