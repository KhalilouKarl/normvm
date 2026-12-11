import NormVM.DeonticCore

-- VwVfG § 42a Abs. 1 Satz 1 (Genehmigungsfiktion): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS42a

open NormVM.DeonticCore

/-- Conditions of VwVfG § 42a Abs. 1 Satz 1 as Boolean facts about one approval application. -/
structure Section42aFacts where
  /-- Trigger: eine Genehmigung ist beantragt. -/
  genehmigungBeantragt : Bool
  /-- Nach Ablauf einer für die Entscheidung festgelegten Frist. -/
  fristAbgelaufen : Bool
  /-- Wenn dies durch Rechtsvorschrift angeordnet ist. -/
  durchRechtsvorschriftAngeordnet : Bool
  /-- Und der Antrag hinreichend bestimmt ist. -/
  antragHinreichendBestimmt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no approval has been applied for;
    Holds only when every condition of Abs. 1 Satz 1 holds;
    otherwise Negated. -/
def section42aVerdict (f : Section42aFacts) : StatutoryVerdict :=
  if f.genehmigungBeantragt then
    (if f.fristAbgelaufen && f.durchRechtsvorschriftAngeordnet && f.antragHinreichendBestimmt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No approval applied for: § 42a Abs. 1 is not engaged. -/
def factsSilent : Section42aFacts :=
  { genehmigungBeantragt := false, fristAbgelaufen := false,
    durchRechtsvorschriftAngeordnet := false, antragHinreichendBestimmt := false }

/-- Approval applied for, deadline expired, ordered by legal provision, application
    sufficiently specific (all conditions met). -/
def factsHolds : Section42aFacts :=
  { genehmigungBeantragt := true, fristAbgelaufen := true,
    durchRechtsvorschriftAngeordnet := true, antragHinreichendBestimmt := true }

/-- Approval applied for, but no condition of Satz 1 otherwise met. -/
def factsMultiFail : Section42aFacts :=
  { genehmigungBeantragt := true, fristAbgelaufen := false,
    durchRechtsvorschriftAngeordnet := false, antragHinreichendBestimmt := false }

/-- Same as factsHolds, but the fiction is not ordered by a legal provision. -/
def factsNoRule : Section42aFacts :=
  { genehmigungBeantragt := true, fristAbgelaufen := true,
    durchRechtsvorschriftAngeordnet := false, antragHinreichendBestimmt := true }

/-- Same as factsHolds, but the trigger is absent. -/
def factsTriggerOff : Section42aFacts :=
  { genehmigungBeantragt := false, fristAbgelaufen := true,
    durchRechtsvorschriftAngeordnet := true, antragHinreichendBestimmt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section42aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section42aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section42aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the legal-provision condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section42aVerdict factsHolds = StatutoryVerdict.holds ∧
    section42aVerdict factsNoRule = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1 and the trigger. -/
theorem holds_requires_all_elements (f : Section42aFacts)
    (h : section42aVerdict f = StatutoryVerdict.holds) :
    f.genehmigungBeantragt = true ∧ f.fristAbgelaufen = true ∧
    f.durchRechtsvorschriftAngeordnet = true ∧ f.antragHinreichendBestimmt = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no approval has been applied for. -/
theorem silent_requires_no_application (f : Section42aFacts)
    (h : section42aVerdict f = StatutoryVerdict.silent) :
    f.genehmigungBeantragt = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwvfgS42a
