import NormVM.DeonticCore

-- KrWG § 17 Abs. 1 Satz 1 (Überlassungspflicht für Abfälle aus privaten Haushaltungen).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.KrwgS17

open NormVM.DeonticCore

/-- The three conditions of KrWG § 17 Abs. 1 Satz 1 as Boolean facts about one case. -/
structure Section17Facts where
  /-- Erzeuger oder Besitzer (trigger). -/
  producerOrHolder : Bool
  /-- Abfälle aus privaten Haushaltungen. -/
  householdWaste : Bool
  /-- Keine Verwertung auf den eigenen Grundstücken möglich oder beabsichtigt. -/
  noOwnRecovery : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 17 Abs. 1 Satz 1 verdict. Silent when the producer/holder trigger is absent;
    Holds only when all three conditions hold; otherwise Negated. -/
def section17Verdict (f : Section17Facts) : StatutoryVerdict :=
  if f.producerOrHolder then
    (if f.householdWaste && f.noOwnRecovery then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a producer or holder: § 17 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section17Facts :=
  { producerOrHolder := false, householdWaste := true, noOwnRecovery := true }

/-- Producer of household waste without own recovery: all conditions met. -/
def factsHolds : Section17Facts :=
  { producerOrHolder := true, householdWaste := true, noOwnRecovery := true }

/-- Same producer, but the waste does not originate from private households. -/
def factsNoHousehold : Section17Facts :=
  { producerOrHolder := true, householdWaste := false, noOwnRecovery := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section17Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: household origin is missing. -/
theorem negated_witness : section17Verdict factsNoHousehold = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section17Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the household-origin element moves Holds to Negated. -/
theorem boundary_witness :
    section17Verdict factsHolds = StatutoryVerdict.holds ∧
    section17Verdict factsNoHousehold = StatutoryVerdict.negated ∧
    factsHolds.householdWaste = true ∧ factsNoHousehold.householdWaste = false ∧
    factsHolds.producerOrHolder = factsNoHousehold.producerOrHolder ∧
    factsHolds.noOwnRecovery = factsNoHousehold.noOwnRecovery := by
  decide

/-- Holds forces every § 17 Abs. 1 Satz 1 condition. -/
theorem holds_requires_all_elements (f : Section17Facts)
    (h : section17Verdict f = StatutoryVerdict.holds) :
    f.producerOrHolder = true ∧ f.householdWaste = true ∧ f.noOwnRecovery = true := by
  cases f with
  | mk p w n =>
    cases p <;> cases w <;> cases n <;> revert h <;> decide

/-- Silent is reached only when the producer/holder trigger is absent. -/
theorem silent_requires_no_trigger (f : Section17Facts)
    (h : section17Verdict f = StatutoryVerdict.silent) :
    f.producerOrHolder = false := by
  cases f with
  | mk p w n =>
    cases p <;> cases w <;> cases n <;> revert h <;> decide

end NormVM.Clusters.KrwgS17
