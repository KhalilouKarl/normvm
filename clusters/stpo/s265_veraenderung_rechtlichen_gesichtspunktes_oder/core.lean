import NormVM.DeonticCore

-- StPO § 265 Abs. 1 (Veränderung des rechtlichen Gesichtspunktes): formal conditions
-- for a conviction under a statute other than the one named in the admitted indictment.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StpoS265

open NormVM.DeonticCore

/-- The three § 265 Abs. 1 conditions as Boolean facts about one case. -/
structure StpoS265Facts where
  /-- The conviction would rest on a statute other than the one in the admitted indictment. -/
  differentStatute : Bool
  /-- The defendant was previously given special notice of the changed legal view. -/
  priorNotice : Bool
  /-- The defendant was previously given the opportunity to defend. -/
  defenseOpportunity : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when Abs. 1 is not engaged;
    Holds when both prior notice and opportunity to defend are present;
    otherwise Negated. -/
def stpoS265Verdict (f : StpoS265Facts) : StatutoryVerdict :=
  if f.differentStatute then
    (if f.priorNotice && f.defenseOpportunity
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Abs. 1 not engaged: no change of statute. -/
def factsSilent : StpoS265Facts :=
  { differentStatute := false, priorNotice := false, defenseOpportunity := false }

/-- Different statute, but no prior notice (defense opportunity given). -/
def factsNoNotice : StpoS265Facts :=
  { differentStatute := true, priorNotice := false, defenseOpportunity := true }

/-- Different statute with prior notice and opportunity to defend. -/
def factsHolds : StpoS265Facts :=
  { differentStatute := true, priorNotice := true, defenseOpportunity := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : stpoS265Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a different statute without prior notice. -/
theorem negated_witness : stpoS265Verdict factsNoNotice = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a different statute with notice and opportunity to defend. -/
theorem holds_witness : stpoS265Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Two inputs differing only in prior notice: removing notice flips Holds to Negated. -/
theorem boundary_witness :
    factsHolds.priorNotice = true ∧ factsNoNotice.priorNotice = false ∧
    factsHolds.differentStatute = factsNoNotice.differentStatute ∧
    factsHolds.defenseOpportunity = factsNoNotice.defenseOpportunity ∧
    stpoS265Verdict factsHolds = StatutoryVerdict.holds ∧
    stpoS265Verdict factsNoNotice = StatutoryVerdict.negated := by
  decide

/-- Holds forces every § 265 Abs. 1 condition. -/
theorem holds_requires_all_elements (f : StpoS265Facts)
    (h : stpoS265Verdict f = StatutoryVerdict.holds) :
    f.differentStatute = true ∧ f.priorNotice = true ∧ f.defenseOpportunity = true := by
  cases f with
  | mk d n o =>
    cases d <;> cases n <;> cases o <;> revert h <;> decide

/-- Silent is reached only when the statute is not changed. -/
theorem silent_requires_no_statute_change (f : StpoS265Facts)
    (h : stpoS265Verdict f = StatutoryVerdict.silent) :
    f.differentStatute = false := by
  cases f with
  | mk d n o =>
    cases d <;> cases n <;> cases o <;> revert h <;> decide

end NormVM.Clusters.StpoS265
