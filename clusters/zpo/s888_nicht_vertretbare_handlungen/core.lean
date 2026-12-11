import NormVM.DeonticCore

-- ZPO § 888 Abs. 1 Satz 1 (Erzwingung nicht vertretbarer Handlungen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS888

open NormVM.DeonticCore

/-- Conditions of ZPO § 888 Abs. 1 Satz 1 as Boolean facts about one act. -/
structure Section888Facts where
  /-- Trigger: die Handlung kann durch einen Dritten nicht vorgenommen werden. -/
  actNotByThirdParty : Bool
  /-- Die Handlung hängt ausschließlich von dem Willen des Schuldners ab. -/
  dependsSolelyOnDebtorWill : Bool
  /-- Die Entscheidung erfolgt auf Antrag. -/
  onApplication : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the act can be performed by a third party;
    Holds only when the act depends solely on the debtor's will and the decision is on application;
    otherwise Negated. -/
def section888Verdict (f : Section888Facts) : StatutoryVerdict :=
  if f.actNotByThirdParty then
    (if f.dependsSolelyOnDebtorWill && f.onApplication
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Act performable by a third party: § 888 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section888Facts :=
  { actNotByThirdParty := false, dependsSolelyOnDebtorWill := false, onApplication := false }

/-- All conditions met. -/
def factsHolds : Section888Facts :=
  { actNotByThirdParty := true, dependsSolelyOnDebtorWill := true, onApplication := true }

/-- Same as factsHolds, but the act does not depend solely on the debtor's will. -/
def factsNoDebtorWill : Section888Facts :=
  { actNotByThirdParty := true, dependsSolelyOnDebtorWill := false, onApplication := true }

/-- Several conditions failing. -/
def factsMultiFail : Section888Facts :=
  { actNotByThirdParty := true, dependsSolelyOnDebtorWill := false, onApplication := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section888Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section888Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section888Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the debtor-will element from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section888Verdict factsHolds = StatutoryVerdict.holds ∧
    section888Verdict factsNoDebtorWill = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section888Facts)
    (h : section888Verdict f = StatutoryVerdict.holds) :
    f.actNotByThirdParty = true ∧ f.dependsSolelyOnDebtorWill = true ∧
    f.onApplication = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the act can be performed by a third party. -/
theorem silent_requires_trigger_false (f : Section888Facts)
    (h : section888Verdict f = StatutoryVerdict.silent) :
    f.actNotByThirdParty = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS888
