import NormVM.DeonticCore

-- Public verified interface for the FamFG § 57 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS57.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s57_rechtsmittel"
def statutoryCitation : String := "FamFG § 57"

/-- Verdict from the three § 57 elements, in the same order as core.lean. -/
def evalVerdict (eaFamilyDecision verfahren151Nr67 muendlicheErorterungEntscheidung : Bool) :
    StatutoryVerdict :=
  if eaFamilyDecision then
    (if !verfahren151Nr67 && !muendlicheErorterungEntscheidung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS57.Export
