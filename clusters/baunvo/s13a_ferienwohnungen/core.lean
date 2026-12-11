import NormVM.DeonticCore

-- BauNVO § 13a Satz 1 (Ferienwohnungen): formal condition test for the definition and its presumptive classification.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BaunvoS13a

open NormVM.DeonticCore

/-- The three condition elements of BauNVO § 13a Satz 1 as Boolean facts about one case. -/
structure Baunvo13aFacts where
  /-- Trigger: Räume oder Gebäude werden einem ständig wechselnden Kreis von Gästen zur Verfügung gestellt. -/
  wechselnderGaestekreis : Bool
  /-- Die Räume werden gegen Entgelt vorübergehend zur Unterkunft zur Verfügung gestellt. -/
  entgeltlichVoruebergehend : Bool
  /-- Die Räume sind zur Begründung einer eigenen Häuslichkeit geeignet und bestimmt. -/
  eigeneHaeuslichkeit : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three conditions hold;
    otherwise Negated. -/
def baunvo13aVerdict (f : Baunvo13aFacts) : StatutoryVerdict :=
  if f.wechselnderGaestekreis then
    (if f.entgeltlichVoruebergehend && f.eigeneHaeuslichkeit
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No guest rotation: the definition is not engaged. -/
def factsSilent : Baunvo13aFacts :=
  { wechselnderGaestekreis := false, entgeltlichVoruebergehend := false,
    eigeneHaeuslichkeit := false }

/-- Guest rotation present, but the rooms are not made available against payment and temporarily. -/
def factsNotPaid : Baunvo13aFacts :=
  { wechselnderGaestekreis := true, entgeltlichVoruebergehend := false,
    eigeneHaeuslichkeit := true }

/-- Guest rotation, payment and temporary use, and suitability for a separate household: all conditions met. -/
def factsHolds : Baunvo13aFacts :=
  { wechselnderGaestekreis := true, entgeltlichVoruebergehend := true,
    eigeneHaeuslichkeit := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : baunvo13aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: payment and temporary use missing. -/
theorem negated_witness : baunvo13aVerdict factsNotPaid = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : baunvo13aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the payment and temporariness element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    baunvo13aVerdict factsHolds = StatutoryVerdict.holds ∧
    baunvo13aVerdict { factsHolds with entgeltlichVoruebergehend := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element. -/
theorem holds_requires_all_elements (f : Baunvo13aFacts)
    (h : baunvo13aVerdict f = StatutoryVerdict.holds) :
    f.wechselnderGaestekreis = true ∧ f.entgeltlichVoruebergehend = true ∧
    f.eigeneHaeuslichkeit = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.BaunvoS13a
