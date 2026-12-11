import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 47 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS47.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s47_umdeutung_eines_fehlerhaften_verwaltungsaktes"
def statutoryCitation : String := "VwVfG § 47 Abs. 1"

/-- Verdict from the four § 47 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (defectiveAct sameObjective lawfulFormAndProcedure replacementRequirementsMet : Bool) :
    StatutoryVerdict :=
  if defectiveAct then
    (if sameObjective && lawfulFormAndProcedure && replacementRequirementsMet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwvfgS47.Export
