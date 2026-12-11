import NormVM.DeonticCore

-- BetrVG § 37 Abs. 3 Satz 1 und 2 (Arbeitsbefreiung zum Ausgleich für Betriebsratstätigkeit
-- außerhalb der Arbeitszeit). Scientific research artifact. Provides no legal or tax advice.
-- See literate.norm.md.

namespace NormVM.Clusters.BetrvgS37

open NormVM.DeonticCore

/-- The three conditions of § 37 Abs. 3 as Boolean facts about one situation. -/
structure Section37Facts where
  /-- Betriebsratstätigkeit ist durchzuführen (Satz 1). -/
  brTaetigkeit : Bool
  /-- Die Betriebsratstätigkeit ist außerhalb der Arbeitszeit durchzuführen (Satz 1). -/
  ausserhalbArbeitszeit : Bool
  /-- Betriebsbedingte Gründe liegen vor (Satz 1; Satz 2 bei unterschiedlichen Arbeitszeiten). -/
  betriebsbedingteGruende : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 37 Abs. 3 verdict. Silent when no works-council activity is to be carried out;
    Holds only when all three conditions hold; otherwise Negated. -/
def section37Verdict (f : Section37Facts) : StatutoryVerdict :=
  if f.brTaetigkeit then
    (if f.ausserhalbArbeitszeit && f.betriebsbedingteGruende
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No works-council activity: § 37 Abs. 3 is not engaged. -/
def factsSilent : Section37Facts :=
  { brTaetigkeit := false, ausserhalbArbeitszeit := false, betriebsbedingteGruende := false }

/-- Activity carried out within working time: the outside-hours condition fails. -/
def factsInsideTime : Section37Facts :=
  { brTaetigkeit := true, ausserhalbArbeitszeit := false, betriebsbedingteGruende := true }

/-- Activity outside working time for operational reasons: all three conditions hold. -/
def factsClaim : Section37Facts :=
  { brTaetigkeit := true, ausserhalbArbeitszeit := true, betriebsbedingteGruende := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section37Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: activity within working time does not meet Abs. 3. -/
theorem negated_witness : section37Verdict factsInsideTime = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: activity outside working time for operational reasons. -/
theorem holds_witness : section37Verdict factsClaim = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the outside-hours condition moves Holds to Negated. -/
theorem boundary_witness :
    section37Verdict factsClaim = StatutoryVerdict.holds ∧
    section37Verdict factsInsideTime = StatutoryVerdict.negated ∧
    factsClaim.ausserhalbArbeitszeit = true ∧
    factsInsideTime.ausserhalbArbeitszeit = false ∧
    factsClaim.brTaetigkeit = factsInsideTime.brTaetigkeit ∧
    factsClaim.betriebsbedingteGruende = factsInsideTime.betriebsbedingteGruende := by
  decide

/-- Holds forces every § 37 Abs. 3 condition. -/
theorem holds_requires_all_elements (f : Section37Facts)
    (h : section37Verdict f = StatutoryVerdict.holds) :
    f.brTaetigkeit = true ∧ f.ausserhalbArbeitszeit = true ∧
    f.betriebsbedingteGruende = true := by
  cases f with
  | mk b a g =>
    cases b <;> cases a <;> cases g <;> revert h <;> decide

/-- Silent is reached only when no works-council activity is to be carried out. -/
theorem silent_requires_no_activity (f : Section37Facts)
    (h : section37Verdict f = StatutoryVerdict.silent) :
    f.brTaetigkeit = false := by
  cases f with
  | mk b a g =>
    cases b <;> cases a <;> cases g <;> revert h <;> decide

end NormVM.Clusters.BetrvgS37
