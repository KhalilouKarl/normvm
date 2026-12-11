import NormVM.DeonticCore

-- FGO § 116 Abs. 3 (Begründung der Beschwerde gegen die Nichtzulassung der Revision): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FgoS116

open NormVM.DeonticCore

/-- The four conditions of FGO § 116 Abs. 3 as Boolean facts about one complaint. -/
structure Abs3Facts where
  /-- E1: Gegen die Nichtzulassung der Revision wurde Beschwerde eingelegt (Auslöser). -/
  beschwerdeEingelegt : Bool
  /-- E2: Begründung innerhalb von zwei Monaten nach Zustellung, oder innerhalb der verlängerten Frist. -/
  begruendungFrist : Bool
  /-- E3: Begründung ist bei dem Bundesfinanzhof eingereicht. -/
  begruendungBeiBfh : Bool
  /-- E4: In der Begründung sind die Voraussetzungen des § 115 Abs. 2 dargelegt. -/
  darlegungVoraussetzungen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no complaint is filed; Holds only when all four
    conditions hold; otherwise Negated. -/
def abs3Verdict (f : Abs3Facts) : StatutoryVerdict :=
  if f.beschwerdeEingelegt then
    (if f.begruendungFrist && f.begruendungBeiBfh && f.darlegungVoraussetzungen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No complaint filed: Abs. 3 is not engaged. -/
def factsSilent : Abs3Facts :=
  { beschwerdeEingelegt := false, begruendungFrist := false, begruendungBeiBfh := false,
    darlegungVoraussetzungen := false }

/-- A complaint with grounds meeting all four conditions. -/
def factsHolds : Abs3Facts :=
  { beschwerdeEingelegt := true, begruendungFrist := true, begruendungBeiBfh := true,
    darlegungVoraussetzungen := true }

/-- Same as factsHolds, except that the grounds are filed outside the period (E2 fails). -/
def factsFristMissed : Abs3Facts :=
  { beschwerdeEingelegt := true, begruendungFrist := false, begruendungBeiBfh := true,
    darlegungVoraussetzungen := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : abs3Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: grounds filed outside the period. -/
theorem negated_witness : abs3Verdict factsFristMissed = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions met. -/
theorem holds_witness : abs3Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two inputs differ only in E2, and the verdict flips from Holds to Negated. -/
theorem boundary_witness :
    factsHolds.begruendungFrist = true ∧ factsFristMissed.begruendungFrist = false ∧
    factsHolds.beschwerdeEingelegt = factsFristMissed.beschwerdeEingelegt ∧
    factsHolds.begruendungBeiBfh = factsFristMissed.begruendungBeiBfh ∧
    factsHolds.darlegungVoraussetzungen = factsFristMissed.darlegungVoraussetzungen ∧
    abs3Verdict factsHolds = StatutoryVerdict.holds ∧
    abs3Verdict factsFristMissed = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition, including E1 to E4. -/
theorem holds_requires_all_elements (f : Abs3Facts)
    (h : abs3Verdict f = StatutoryVerdict.holds) :
    f.beschwerdeEingelegt = true ∧ f.begruendungFrist = true ∧
    f.begruendungBeiBfh = true ∧ f.darlegungVoraussetzungen = true := by
  cases f with
  | mk b e2 e3 e4 =>
    cases b <;> cases e2 <;> cases e3 <;> cases e4 <;> revert h <;> decide

/-- Silent is reached only when no complaint is filed. -/
theorem silent_requires_no_complaint (f : Abs3Facts)
    (h : abs3Verdict f = StatutoryVerdict.silent) :
    f.beschwerdeEingelegt = false := by
  cases f with
  | mk b e2 e3 e4 =>
    cases b <;> cases e2 <;> cases e3 <;> cases e4 <;> revert h <;> decide

end NormVM.Clusters.FgoS116
