import NormVM.DeonticCore

-- TierSchG § 16a Abs. 2 Satz 1 (Untersagung eines Versuchsvorhabens): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TierschgS16a

open NormVM.DeonticCore

/-- The three conditions of § 16a Abs. 2 as Boolean facts about one case. -/
structure Section16aFacts where
  /-- E1: anzeigepflichtiges Versuchsvorhaben oder anzeigepflichtige Änderung eines Versuchsvorhabens. -/
  notifiableTrial : Bool
  /-- E2: Einhaltung der für Tierversuche geltenden Vorschriften nicht sichergestellt. -/
  complianceNotEnsured : Bool
  /-- E3: Mangel nicht innerhalb einer von der zuständigen Behörde gesetzten Frist abgeholfen. -/
  defectNotRemedied : Bool
  deriving DecidableEq, Repr

/-- Number of the three § 16a Abs. 2 conditions that hold (0 to 3). -/
def Section16aFacts.satisfiedCount (f : Section16aFacts) : Nat :=
  cond f.notifiableTrial 1 0 + cond f.complianceNotEnsured 1 0 + cond f.defectNotRemedied 1 0

/-- Three-valued verdict. Silent when E1 fails; Holds only when E1, E2 and E3 all hold; otherwise Negated. -/
def section16aVerdict (f : Section16aFacts) : StatutoryVerdict :=
  if f.notifiableTrial then
    (if f.complianceNotEnsured && f.defectNotRemedied
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No notifiable trial at all: § 16a Abs. 2 is not engaged. -/
def factsSilent : Section16aFacts :=
  { notifiableTrial := false, complianceNotEnsured := false, defectNotRemedied := false }

/-- Notifiable trial with compliance not ensured, but the defect was not remedied in time (3 of 3). -/
def factsProhibition : Section16aFacts :=
  { notifiableTrial := true, complianceNotEnsured := true, defectNotRemedied := true }

/-- Notifiable trial where the defect was remedied within the deadline (E3 fails, 2 of 3). -/
def factsRemedied : Section16aFacts :=
  { notifiableTrial := true, complianceNotEnsured := true, defectNotRemedied := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section16aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: remedied defect, so the prohibition does not apply. -/
theorem negated_witness : section16aVerdict factsRemedied = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: notifiable trial, compliance not ensured, defect not remedied in time. -/
theorem holds_witness : section16aVerdict factsProhibition = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the same notifiable trial flips from Holds to Negated when the
    deadline is met (E3 flips), with every other condition unchanged. -/
theorem boundary_witness :
    factsProhibition.satisfiedCount = 3 ∧ factsRemedied.satisfiedCount = 2 ∧
    section16aVerdict factsProhibition = StatutoryVerdict.holds ∧
    section16aVerdict factsRemedied = StatutoryVerdict.negated ∧
    factsRemedied.satisfiedCount + 1 = factsProhibition.satisfiedCount := by
  decide

/-- Holds forces every § 16a Abs. 2 condition. -/
theorem holds_requires_all_elements (f : Section16aFacts)
    (h : section16aVerdict f = StatutoryVerdict.holds) :
    f.notifiableTrial = true ∧ f.complianceNotEnsured = true ∧ f.defectNotRemedied = true := by
  cases f with
  | mk n c d =>
    cases n <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.TierschgS16a
