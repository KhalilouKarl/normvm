import NormVM.DeonticCore

-- TierSchG § 5 Abs. 1 Satz 1 (Verbot des schmerzhaften Eingriffs ohne Betäubung an einem Wirbeltier): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TierschgS5

open NormVM.DeonticCore

/-- Conditions of TierSchG § 5 Abs. 1 Satz 1 as Boolean facts about one intervention. -/
structure Section5Facts where
  /-- Trigger: der Eingriff wird an einem Wirbeltier vorgenommen. -/
  interventionOnVertebrate : Bool
  /-- Der Eingriff ist mit Schmerzen verbunden. -/
  interventionPainful : Bool
  /-- Der Eingriff wird ohne Betäubung vorgenommen. -/
  anesthesiaAbsent : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no intervention on a vertebrate is performed;
    Holds only when the intervention is painful and performed without anesthesia;
    otherwise Negated. -/
def section5Verdict (f : Section5Facts) : StatutoryVerdict :=
  if f.interventionOnVertebrate then
    (if f.interventionPainful && f.anesthesiaAbsent
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No intervention on a vertebrate: Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section5Facts :=
  { interventionOnVertebrate := false, interventionPainful := false, anesthesiaAbsent := false }

/-- Painful intervention on a vertebrate performed without anesthesia (all conditions met). -/
def factsHolds : Section5Facts :=
  { interventionOnVertebrate := true, interventionPainful := true, anesthesiaAbsent := true }

/-- Same as factsHolds, but anesthesia is applied. -/
def factsAnesthetized : Section5Facts :=
  { interventionOnVertebrate := true, interventionPainful := true, anesthesiaAbsent := false }

/-- Vertebrate intervention without pain and with anesthesia applied (several conditions failing). -/
def factsMultiFail : Section5Facts :=
  { interventionOnVertebrate := true, interventionPainful := false, anesthesiaAbsent := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section5Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section5Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section5Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the anesthesia condition from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section5Verdict factsHolds = StatutoryVerdict.holds ∧
    section5Verdict factsAnesthetized = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section5Facts)
    (h : section5Verdict f = StatutoryVerdict.holds) :
    f.interventionOnVertebrate = true ∧ f.interventionPainful = true ∧
    f.anesthesiaAbsent = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no intervention on a vertebrate is performed. -/
theorem silent_requires_vertebrate (f : Section5Facts)
    (h : section5Verdict f = StatutoryVerdict.silent) :
    f.interventionOnVertebrate = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.TierschgS5
