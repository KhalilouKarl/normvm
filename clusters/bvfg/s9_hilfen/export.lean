import NormVM.DeonticCore

-- Public verified interface for the BVFG § 9 Abs. 3 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BvfgS9.Export

open NormVM.DeonticCore

def clusterId : String := "bvfg_s9_hilfen"
def statutoryCitation : String := "BVFG § 9 Abs. 3 Satz 1"

/-- Verdict from the three § 9 Abs. 3 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (originListedStates : Bool) (birthDateYmd : Int) (applicationFiled : Bool) :
    StatutoryVerdict :=
  if originListedStates then
    (if decide (birthDateYmd < 19560401) && applicationFiled
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 19500615 true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 19560401 true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 19500615 true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BvfgS9.Export
