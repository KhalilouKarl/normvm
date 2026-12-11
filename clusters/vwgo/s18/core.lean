import NormVM.DeonticCore

-- VwGO § 18 (Ernennung zum Richter auf Zeit): formal conditions of the single operative sentence.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS18

open NormVM.DeonticCore

/-- Conditions of VwGO § 18 as Boolean facts about one proposed appointment. -/
structure Section18Facts where
  /-- Trigger: eine Ernennung zum Richter auf Zeit wird in Betracht gezogen. -/
  appointmentConsidered : Bool
  /-- Zur Deckung eines nur vorübergehenden Personalbedarfs. -/
  temporaryNeed : Bool
  /-- Ein Beamter auf Lebenszeit wird ernannt. -/
  civilServantForLife : Bool
  /-- Mit der Befähigung zum Richteramt. -/
  judicialQualification : Bool
  /-- Für die Dauer von mindestens zwei Jahren, längstens für die Dauer des Hauptamts. -/
  termWithinBounds : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no appointment is under consideration;
    Holds only when every condition holds; otherwise Negated. -/
def section18Verdict (f : Section18Facts) : StatutoryVerdict :=
  if f.appointmentConsidered then
    (if f.temporaryNeed && f.civilServantForLife && f.judicialQualification && f.termWithinBounds
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No appointment under consideration: § 18 is not engaged. -/
def factsSilent : Section18Facts :=
  { appointmentConsidered := false, temporaryNeed := false, civilServantForLife := false,
    judicialQualification := false, termWithinBounds := false }

/-- Temporary need, civil servant for life, qualification and term within bounds all present. -/
def factsHolds : Section18Facts :=
  { appointmentConsidered := true, temporaryNeed := true, civilServantForLife := true,
    judicialQualification := true, termWithinBounds := true }

/-- Same as factsHolds, but the term is outside the bounds of the sentence. -/
def factsTermOut : Section18Facts :=
  { appointmentConsidered := true, temporaryNeed := true, civilServantForLife := true,
    judicialQualification := true, termWithinBounds := false }

/-- Several conditions failing (no temporary need, no Beamter auf Lebenszeit, term out of bounds). -/
def factsMultiFail : Section18Facts :=
  { appointmentConsidered := true, temporaryNeed := false, civilServantForLife := false,
    judicialQualification := true, termWithinBounds := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section18Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section18Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section18Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the term element from within bounds to outside bounds
    turns Holds into Negated. -/
theorem boundary_witness :
    section18Verdict factsHolds = StatutoryVerdict.holds ∧
    section18Verdict factsTermOut = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of the sentence. -/
theorem holds_requires_all_elements (f : Section18Facts)
    (h : section18Verdict f = StatutoryVerdict.holds) :
    f.appointmentConsidered = true ∧ f.temporaryNeed = true ∧
    f.civilServantForLife = true ∧ f.judicialQualification = true ∧
    f.termWithinBounds = true := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no appointment is under consideration. -/
theorem silent_requires_no_appointment (f : Section18Facts)
    (h : section18Verdict f = StatutoryVerdict.silent) :
    f.appointmentConsidered = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.VwgoS18
