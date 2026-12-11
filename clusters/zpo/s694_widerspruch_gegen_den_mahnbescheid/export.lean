import NormVM.DeonticCore

-- Public verified interface for the ZPO § 694 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS694.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s694_widerspruch_gegen_den_mahnbescheid"
def statutoryCitation : String := "ZPO § 694 Abs. 1"

/-- Verdict from the four § 694 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (widerspruchSubmitted inWriting filedWithIssuingCourt beforeVollstreckungsbescheid : Bool) :
    StatutoryVerdict :=
  if widerspruchSubmitted then
    (if inWriting && filedWithIssuingCourt && beforeVollstreckungsbescheid
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS694.Export
