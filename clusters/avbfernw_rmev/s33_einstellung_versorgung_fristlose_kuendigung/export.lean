import NormVM.DeonticCore

-- Public verified interface for the AVBFernwärmeV § 33 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AvbfernwRmevS33.Export

open NormVM.DeonticCore

def clusterId : String := "avbfernw_rmev_s33_einstellung_versorgung_fristlose_kuendigung"
def statutoryCitation : String := "AVBFernwärmeV § 33 Abs. 2 Satz 1 und 2"

/-- Verdict from the three AVBFernwärmeV § 33 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (andereZuwiderhandlung fristVerstrichen ausnahmeGreift : Bool) :
    StatutoryVerdict :=
  if andereZuwiderhandlung then
    (if fristVerstrichen && !ausnahmeGreift
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AvbfernwRmevS33.Export
