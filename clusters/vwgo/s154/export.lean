import NormVM.DeonticCore

-- Public verified interface for the VwGO § 154 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS154.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s154"
def statutoryCitation : String := "VwGO § 154 Abs. 2"

/-- Verdict from the two § 154 Abs. 2 elements, in the same order as core.lean and manifest.json.
    Holds means the cost consequence (costs fall on the filer) applies. -/
def evalVerdict (rechtsmittelEingelegt ohneErfolg : Bool) : StatutoryVerdict :=
  if rechtsmittelEingelegt then
    (if ohneErfolg then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS154.Export
