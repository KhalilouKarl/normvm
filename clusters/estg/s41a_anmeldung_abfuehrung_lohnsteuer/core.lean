import NormVM.DeonticCore

-- EStG § 41a Abs. 2 Satz 2 (Lohnsteuer-Anmeldungszeitraum: Kalendervierteljahr), modelled subsection.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS41a

open NormVM.DeonticCore

/-- Conditions of EStG § 41a Abs. 2 Satz 2 as facts about one employer's prior-year wage tax.
    The amount is in cents. -/
structure Section41aFacts where
  /-- Trigger: für das vorangegangene Kalenderjahr ist die abzuführende Lohnsteuer zu bemessen. -/
  vorjahrLohnsteuerZuBemessen : Bool
  /-- Die für das vorangegangene Kalenderjahr abzuführende Lohnsteuer, in Cent. -/
  vorjahrLohnsteuerCents : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the prior-year wage tax is not assessed;
    Holds when the amount is more than 108000 cents and not more than 500000 cents;
    otherwise Negated. -/
def section41aVerdict (f : Section41aFacts) : StatutoryVerdict :=
  if f.vorjahrLohnsteuerZuBemessen then
    (if decide (108000 < f.vorjahrLohnsteuerCents) && decide (f.vorjahrLohnsteuerCents ≤ 500000)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not assessed for the prior year: § 41a Abs. 2 Satz 2 is not engaged. -/
def factsSilent : Section41aFacts :=
  { vorjahrLohnsteuerZuBemessen := false, vorjahrLohnsteuerCents := 300000 }

/-- Assessed, 3000 Euro (inside the band). -/
def factsHolds : Section41aFacts :=
  { vorjahrLohnsteuerZuBemessen := true, vorjahrLohnsteuerCents := 300000 }

/-- Assessed, exactly 1080 Euro (lower limit, not exceeded). -/
def factsAtLowerLimit : Section41aFacts :=
  { vorjahrLohnsteuerZuBemessen := true, vorjahrLohnsteuerCents := 108000 }

/-- Assessed, 1080 Euro and one cent (just above the lower limit). -/
def factsAboveLowerLimit : Section41aFacts :=
  { vorjahrLohnsteuerZuBemessen := true, vorjahrLohnsteuerCents := 108001 }

/-- Assessed, zero amount. -/
def factsZeroAmount : Section41aFacts :=
  { vorjahrLohnsteuerZuBemessen := true, vorjahrLohnsteuerCents := 0 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section41aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section41aVerdict factsZeroAmount = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section41aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: raising the prior-year amount from 108000 to 108001 cents, with all else equal,
    turns Negated into Holds. -/
theorem boundary_witness :
    section41aVerdict factsAtLowerLimit = StatutoryVerdict.negated ∧
    section41aVerdict factsAboveLowerLimit = StatutoryVerdict.holds := by
  decide

/-- Holds forces the trigger: the prior-year wage tax is assessed. -/
theorem holds_requires_trigger (f : Section41aFacts)
    (h : section41aVerdict f = StatutoryVerdict.holds) :
    f.vorjahrLohnsteuerZuBemessen = true := by
  unfold section41aVerdict at h
  split at h
  · rename_i hz
    exact hz
  · cases h

/-- Helper: the two comparisons of the band in cents. -/
theorem band_bounds (c : Int)
    (h : (decide (108000 < c) && decide (c ≤ 500000)) = true) :
    108000 < c ∧ c ≤ 500000 := by
  rw [Bool.and_eq_true] at h
  exact ⟨of_decide_eq_true h.1, of_decide_eq_true h.2⟩

/-- Holds forces the amount to lie strictly above 108000 cents and at most 500000 cents. -/
theorem holds_requires_band (f : Section41aFacts)
    (h : section41aVerdict f = StatutoryVerdict.holds) :
    108000 < f.vorjahrLohnsteuerCents ∧ f.vorjahrLohnsteuerCents ≤ 500000 := by
  unfold section41aVerdict at h
  split at h
  · split at h
    · rename_i hb
      exact band_bounds _ hb
    · cases h
  · cases h

end NormVM.Clusters.EstgS41a
