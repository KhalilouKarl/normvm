import NormVM.DeonticCore

-- ZPO § 811a Abs. 1 (Austauschpfändung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS811a

open NormVM.DeonticCore

/-- Conditions of ZPO § 811a Abs. 1 as Boolean facts about one seizure. -/
structure Section811aFacts where
  /-- Trigger: die Pfändung betrifft eine nach § 811 Abs. 1 Nr. 1 Buchst. a und b und Nr. 2 unpfändbare Sache. -/
  seizedItem811Protected : Bool
  /-- Halbsatz 1: der Gläubiger überlässt dem Schuldner vor der Wegnahme ein Ersatzstück oder den Geldbetrag. -/
  creditorReplacementBeforeSeizure : Bool
  /-- Halbsatz 2: die rechtzeitige Ersatzbeschaffung ist dem Gläubiger nicht möglich oder nicht zuzumuten. -/
  replacementNotTimelyOrUnzumutbar : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the seized item is not a protected item under § 811 Abs. 1;
    Holds when the creditor provides the replacement (Halbsatz 1) or timely procurement is not
    possible or reasonable (Halbsatz 2); otherwise Negated. -/
def section811aVerdict (f : Section811aFacts) : StatutoryVerdict :=
  if f.seizedItem811Protected then
    (if f.creditorReplacementBeforeSeizure || f.replacementNotTimelyOrUnzumutbar
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Item outside § 811 Abs. 1: § 811a Abs. 1 is not engaged. -/
def factsSilent : Section811aFacts :=
  { seizedItem811Protected := false, creditorReplacementBeforeSeizure := true,
    replacementNotTimelyOrUnzumutbar := true }

/-- Protected item, creditor hands over the replacement before the seizure (Halbsatz 1). -/
def factsHolds : Section811aFacts :=
  { seizedItem811Protected := true, creditorReplacementBeforeSeizure := true,
    replacementNotTimelyOrUnzumutbar := false }

/-- Same as factsHolds, but the creditor does not hand over a replacement. -/
def factsNoReplacement : Section811aFacts :=
  { seizedItem811Protected := true, creditorReplacementBeforeSeizure := false,
    replacementNotTimelyOrUnzumutbar := false }

/-- Protected item, no replacement handed over, but timely procurement is not possible (Halbsatz 2). -/
def factsCourtAlternative : Section811aFacts :=
  { seizedItem811Protected := true, creditorReplacementBeforeSeizure := false,
    replacementNotTimelyOrUnzumutbar := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section811aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section811aVerdict factsNoReplacement = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section811aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the creditor's replacement from present to absent turns Holds into
    Negated, with the timely-procurement condition absent in both inputs. -/
theorem boundary_witness :
    section811aVerdict factsHolds = StatutoryVerdict.holds ∧
    section811aVerdict factsNoReplacement = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the two alternatives. -/
theorem holds_requires_trigger_and_alternative (f : Section811aFacts)
    (h : section811aVerdict f = StatutoryVerdict.holds) :
    f.seizedItem811Protected = true ∧
    (f.creditorReplacementBeforeSeizure = true ∨ f.replacementNotTimelyOrUnzumutbar = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the seized item is not a protected item under § 811 Abs. 1. -/
theorem silent_requires_no_protected_item (f : Section811aFacts)
    (h : section811aVerdict f = StatutoryVerdict.silent) :
    f.seizedItem811Protected = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS811a
