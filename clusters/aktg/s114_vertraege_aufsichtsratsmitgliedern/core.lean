import NormVM.DeonticCore

-- AktG § 114 Abs. 2 (Vergütung aus einem Vertrag mit einem Aufsichtsratsmitglied ohne Zustimmung):
-- formal conditions. Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS114

open NormVM.DeonticCore

/-- Conditions of AktG § 114 Abs. 2 as Boolean facts about one contract. -/
structure Section114Facts where
  /-- Trigger: die Gesellschaft gewährt auf Grund eines solchen Vertrags eine Vergütung. -/
  remunerationGranted : Bool
  /-- Der Vertrag ist ein solcher nach Abs. 1 (Dienst- oder Werkvertrag, Tätigkeit höherer Art). -/
  contractAbs1Type : Bool
  /-- Der Aufsichtsrat hat dem Vertrag zugestimmt. -/
  aufsichtsratZustimmung : Bool
  /-- Ausnahme: der Aufsichtsrat genehmigt den Vertrag. -/
  aufsichtsratGenehmigung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no remuneration is granted under such a contract;
    Holds only when the contract is of the Abs. 1 kind and neither Zustimmung nor Genehmigung
    is present; otherwise Negated. -/
def section114Verdict (f : Section114Facts) : StatutoryVerdict :=
  if f.remunerationGranted then
    (if f.contractAbs1Type && !f.aufsichtsratZustimmung && !f.aufsichtsratGenehmigung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No remuneration under such a contract: § 114 Abs. 2 is not engaged. -/
def factsSilent : Section114Facts :=
  { remunerationGranted := false, contractAbs1Type := false, aufsichtsratZustimmung := false,
    aufsichtsratGenehmigung := false }

/-- Remuneration under an Abs. 1 contract without Zustimmung and without Genehmigung
    (all conditions met). -/
def factsHolds : Section114Facts :=
  { remunerationGranted := true, contractAbs1Type := true, aufsichtsratZustimmung := false,
    aufsichtsratGenehmigung := false }

/-- Same as factsHolds, but the Aufsichtsrat approves the contract (Genehmigung). -/
def factsApproved : Section114Facts :=
  { remunerationGranted := true, contractAbs1Type := true, aufsichtsratZustimmung := false,
    aufsichtsratGenehmigung := true }

/-- Remuneration under a contract that is not of the Abs. 1 kind, with Zustimmung given. -/
def factsMultiFail : Section114Facts :=
  { remunerationGranted := true, contractAbs1Type := false, aufsichtsratZustimmung := true,
    aufsichtsratGenehmigung := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section114Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section114Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section114Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Genehmigung from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section114Verdict factsHolds = StatutoryVerdict.holds ∧
    section114Verdict factsApproved = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the Abs. 1 contract type, and the absence of Zustimmung and
    Genehmigung. -/
theorem holds_requires_all_elements (f : Section114Facts)
    (h : section114Verdict f = StatutoryVerdict.holds) :
    f.remunerationGranted = true ∧ f.contractAbs1Type = true ∧
    f.aufsichtsratZustimmung = false ∧ f.aufsichtsratGenehmigung = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no remuneration is granted under such a contract. -/
theorem silent_requires_no_remuneration (f : Section114Facts)
    (h : section114Verdict f = StatutoryVerdict.silent) :
    f.remunerationGranted = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.AktgS114
