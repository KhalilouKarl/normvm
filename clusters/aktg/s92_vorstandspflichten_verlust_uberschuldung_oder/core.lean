import NormVM.DeonticCore

-- AktG § 92 Abs. 1 (Einberufung der Hauptversammlung bei Verlust der Hälfte des Grundkapitals).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS92

open NormVM.DeonticCore

/-- Conditions of AktG § 92 Abs. 1 as facts about one company at one balance-sheet date. -/
structure Section92Facts where
  /-- Trigger: Verlust ergibt sich aus Jahres- oder Zwischenbilanz oder ist nach pflichtmäßigem Ermessen anzunehmen. -/
  lossIndicated : Bool
  /-- Höhe des Verlustes in Euro-Cent. -/
  lossCents : Int
  /-- Grundkapital in Euro-Cent. -/
  grundkapitalCents : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no loss is indicated; Holds when the loss reaches
    half of the Grundkapital (2 * loss >= Grundkapital); otherwise Negated. -/
def section92Verdict (f : Section92Facts) : StatutoryVerdict :=
  if f.lossIndicated then
    (if f.grundkapitalCents ≤ 2 * f.lossCents then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No indication of a loss: Abs. 1 is not engaged. -/
def factsSilent : Section92Facts :=
  { lossIndicated := false, lossCents := 0, grundkapitalCents := 0 }

/-- Loss indicated and reaching exactly half of the Grundkapital (50.000,00 EUR capital). -/
def factsHolds : Section92Facts :=
  { lossIndicated := true, lossCents := 2500000, grundkapitalCents := 5000000 }

/-- Loss indicated but below half of the Grundkapital. -/
def factsNegated : Section92Facts :=
  { lossIndicated := true, lossCents := 1000000, grundkapitalCents := 5000000 }

/-- The same as factsHolds, with the loss one cent lower. -/
def factsJustBelow : Section92Facts :=
  { lossIndicated := true, lossCents := 2499999, grundkapitalCents := 5000000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section92Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section92Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section92Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: lowering the loss by one cent from exactly half turns Holds into Negated. -/
theorem boundary_witness :
    section92Verdict factsHolds = StatutoryVerdict.holds ∧
    section92Verdict factsJustBelow = StatutoryVerdict.negated := by
  decide

/-- Holds forces an indicated loss and a loss reaching half of the Grundkapital. -/
theorem holds_requires_all_elements (f : Section92Facts)
    (h : section92Verdict f = StatutoryVerdict.holds) :
    f.lossIndicated = true ∧ f.grundkapitalCents ≤ 2 * f.lossCents := by
  unfold section92Verdict at h
  split at h
  · rename_i hind
    split at h
    · rename_i hle
      exact ⟨hind, hle⟩
    · cases h
  · cases h

/-- Silent is reached only when no loss is indicated. -/
theorem silent_requires_no_indication (f : Section92Facts)
    (h : section92Verdict f = StatutoryVerdict.silent) :
    f.lossIndicated = false := by
  cases hb : f.lossIndicated
  · rfl
  · unfold section92Verdict at h
    rw [hb, if_pos rfl] at h
    split at h <;> cases h

end NormVM.Clusters.AktgS92
