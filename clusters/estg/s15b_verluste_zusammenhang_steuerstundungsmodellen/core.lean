import NormVM.DeonticCore

-- EStG § 15b Abs. 3 (Anwendungsschwelle des Verlustausgleichsverbots aus Abs. 1).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS15b

open NormVM.DeonticCore

/-- Conditions of EStG § 15b Abs. 3 as facts about one loss position.
    `lossToCapitalRatioBps` is the ratio in basis points (1000 bps = 10 Prozent). -/
structure Section15bFacts where
  /-- Trigger: die Verluste stehen im Zusammenhang mit einem Steuerstundungsmodell. -/
  lossInTaxShelterModel : Bool
  /-- Abs. 3: das Verhältnis wird innerhalb der Anfangsphase betrachtet. -/
  withinInitialPhase : Bool
  /-- Abs. 3: Verhältnis der prognostizierten Verluste zum Kapital bzw. Eigenkapital, in bps. -/
  lossToCapitalRatioBps : Int
  deriving DecidableEq, Repr

/-- Silent when no loss is connected with a tax shelter model; Holds only when the
    initial-phase condition holds and the ratio exceeds 10 Prozent; otherwise Negated. -/
def section15bVerdict (f : Section15bFacts) : StatutoryVerdict :=
  if f.lossInTaxShelterModel then
    (if f.withinInitialPhase && decide (1000 < f.lossToCapitalRatioBps)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No tax shelter model: § 15b is not engaged. -/
def factsSilent : Section15bFacts :=
  { lossInTaxShelterModel := false, withinInitialPhase := false, lossToCapitalRatioBps := 0 }

/-- Tax shelter model, initial phase, ratio above 10 Prozent. -/
def factsHolds : Section15bFacts :=
  { lossInTaxShelterModel := true, withinInitialPhase := true, lossToCapitalRatioBps := 1500 }

/-- Tax shelter model, initial phase, ratio below 10 Prozent. -/
def factsMultiFail : Section15bFacts :=
  { lossInTaxShelterModel := true, withinInitialPhase := false, lossToCapitalRatioBps := 500 }

/-- Boundary: ratio exactly 10 Prozent (1000 bps), all else as in factsHolds. -/
def factsAtThreshold : Section15bFacts :=
  { lossInTaxShelterModel := true, withinInitialPhase := true, lossToCapitalRatioBps := 1000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section15bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section15bVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section15bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the ratio at 1001 bps (above 10 Prozent) gives Holds, at 1000 bps gives Negated. -/
theorem boundary_witness :
    section15bVerdict { factsHolds with lossToCapitalRatioBps := 1001 } = StatutoryVerdict.holds ∧
    section15bVerdict factsAtThreshold = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the initial-phase condition, and a ratio above 10 Prozent. -/
theorem holds_requires_all_elements (f : Section15bFacts)
    (h : section15bVerdict f = StatutoryVerdict.holds) :
    f.lossInTaxShelterModel = true ∧ f.withinInitialPhase = true ∧
    1000 < f.lossToCapitalRatioBps := by
  cases f with
  | mk a b r =>
    cases a
    · cases h
    · cases b
      · cases h
      · exact ⟨rfl, rfl, by
          by_cases hr : 1000 < r
          · exact hr
          · exfalso
            have hf : decide (1000 < r) = false := decide_eq_false hr
            unfold section15bVerdict at h
            rw [hf] at h
            cases h⟩

/-- Silent is reached only when no loss is connected with a tax shelter model. -/
theorem silent_requires_no_tax_shelter_model (f : Section15bFacts)
    (h : section15bVerdict f = StatutoryVerdict.silent) :
    f.lossInTaxShelterModel = false := by
  cases f with
  | mk a b r =>
    cases a
    · rfl
    · unfold section15bVerdict at h
      split at h
      · split at h
        · cases h
        · cases h
      · exact absurd rfl ‹¬ (true = true)›

end NormVM.Clusters.EstgS15b
