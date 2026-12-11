import NormVM.DeonticCore

-- StGB § 64 (Unterbringung in einer Entziehungsanstalt): the condition set of the single
-- paragraph in the pinned slice, as Boolean facts.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StgbS64

open NormVM.DeonticCore

/-- The six § 64 conditions as Boolean facts about one person. -/
structure Section64Facts where
  /-- E1: Hang zum übermäßigen Konsum alkoholischer Getränke oder anderer berauschender Mittel. -/
  hangIntoxicants : Bool
  /-- E2: Substanzkonsumstörung mit dauernder und schwerwiegender Beeinträchtigung, eingetreten und fortdauernd. -/
  substanceDisorderImpairment : Bool
  /-- E3: rechtswidrige Tat, die überwiegend auf den Hang zurückgeht. -/
  offenceDueToHang : Bool
  /-- E4: verurteilt, oder nur deshalb nicht verurteilt, weil Schuldunfähigkeit erwiesen oder nicht auszuschließen ist. -/
  convictedOrIncapacity : Bool
  /-- E5: Gefahr erheblicher rechtswidriger Taten infolge des Hanges. -/
  dangerFurtherOffences : Bool
  /-- E6: tatsächliche Anhaltspunkte für Heilung oder Bewahrung vor Rückfall, innerhalb der Frist. -/
  treatmentProspect : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 64 verdict. Silent unless E4 holds (trigger);
    Holds only when E1 to E6 all hold; otherwise Negated. -/
def section64Verdict (f : Section64Facts) : StatutoryVerdict :=
  if f.convictedOrIncapacity then
    (if f.hangIntoxicants && f.substanceDisorderImpairment && f.offenceDueToHang
        && f.dangerFurtherOffences && f.treatmentProspect
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No conviction and no incapacity acquittal: § 64 is not engaged. -/
def factsSilent : Section64Facts :=
  { hangIntoxicants := true, substanceDisorderImpairment := true, offenceDueToHang := true,
    convictedOrIncapacity := false, dangerFurtherOffences := true, treatmentProspect := true }

/-- Conviction present, but no danger of further significant unlawful acts (E5 fails). -/
def factsNoDanger : Section64Facts :=
  { hangIntoxicants := true, substanceDisorderImpairment := true, offenceDueToHang := true,
    convictedOrIncapacity := true, dangerFurtherOffences := false, treatmentProspect := true }

/-- All six conditions hold. -/
def factsAll : Section64Facts :=
  { hangIntoxicants := true, substanceDisorderImpairment := true, offenceDueToHang := true,
    convictedOrIncapacity := true, dangerFurtherOffences := true, treatmentProspect := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section64Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: conviction present, danger missing. -/
theorem negated_witness : section64Verdict factsNoDanger = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all six conditions hold. -/
theorem holds_witness : section64Verdict factsAll = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only E5 (danger) moves the verdict between Holds and Negated. -/
theorem boundary_witness :
    section64Verdict factsAll = StatutoryVerdict.holds ∧
    section64Verdict factsNoDanger = StatutoryVerdict.negated ∧
    factsAll.dangerFurtherOffences = true ∧ factsNoDanger.dangerFurtherOffences = false := by
  decide

/-- Holds forces every § 64 condition. -/
theorem holds_requires_all_elements (f : Section64Facts)
    (h : section64Verdict f = StatutoryVerdict.holds) :
    f.hangIntoxicants = true ∧ f.substanceDisorderImpairment = true ∧
    f.offenceDueToHang = true ∧ f.convictedOrIncapacity = true ∧
    f.dangerFurtherOffences = true ∧ f.treatmentProspect = true := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

/-- Silent is reached only when the trigger E4 is absent. -/
theorem silent_requires_no_conviction (f : Section64Facts)
    (h : section64Verdict f = StatutoryVerdict.silent) :
    f.convictedOrIncapacity = false := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

end NormVM.Clusters.StgbS64
