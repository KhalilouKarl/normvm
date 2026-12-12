import NormVM.DeonticCore

-- SGG § 164 Abs. 1 Satz 1 (Einlegung der Revision): formal condition test for the filing rule.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS164

open NormVM.DeonticCore

/-- The four elements of SGG § 164 Abs. 1 Satz 1 as Boolean facts about one case. -/
structure Sgg164Facts where
  /-- Trigger: Gegen ein Urteil oder einen Beschluss über die Zulassung der Revision wird Revision eingelegt. -/
  revisionEingelegt : Bool
  /-- Die Revision wird schriftlich eingelegt. -/
  schriftlichEingelegt : Bool
  /-- Die Revision wird bei dem Bundessozialgericht eingelegt. -/
  beiBundessozialgericht : Bool
  /-- Die Einlegung erfolgt innerhalb eines Monats nach Zustellung des Urteils oder des Beschlusses. -/
  innerhalbEinesMonats : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all four elements hold;
    otherwise Negated. -/
def sgg164Verdict (f : Sgg164Facts) : StatutoryVerdict :=
  if f.revisionEingelegt then
    (if f.schriftlichEingelegt && f.beiBundessozialgericht && f.innerhalbEinesMonats
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No revision filed: the rule is not engaged. -/
def factsSilent : Sgg164Facts :=
  { revisionEingelegt := false, schriftlichEingelegt := false,
    beiBundessozialgericht := false, innerhalbEinesMonats := false }

/-- Revision filed, but outside the one-month period. -/
def factsLateFiling : Sgg164Facts :=
  { revisionEingelegt := true, schriftlichEingelegt := true,
    beiBundessozialgericht := true, innerhalbEinesMonats := false }

/-- Revision filed in writing with the Bundessozialgericht within one month: all elements met. -/
def factsHolds : Sgg164Facts :=
  { revisionEingelegt := true, schriftlichEingelegt := true,
    beiBundessozialgericht := true, innerhalbEinesMonats := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg164Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: filing outside the one-month period. -/
theorem negated_witness : sgg164Verdict factsLateFiling = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four elements met. -/
theorem holds_witness : sgg164Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the period element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgg164Verdict factsHolds = StatutoryVerdict.holds ∧
    sgg164Verdict { factsHolds with innerhalbEinesMonats := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element, including the one-month period. -/
theorem holds_requires_all_elements (f : Sgg164Facts)
    (h : sgg164Verdict f = StatutoryVerdict.holds) :
    f.revisionEingelegt = true ∧ f.schriftlichEingelegt = true ∧
    f.beiBundessozialgericht = true ∧ f.innerhalbEinesMonats = true := by
  cases f with
  | mk r s b m =>
    cases r <;> cases s <;> cases b <;> cases m <;> revert h <;> decide

end NormVM.Clusters.SggS164
