import NormVM.DeonticCore

-- Public verified interface for the AktG § 46 Abs. 4 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS46.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s46"
def statutoryCitation : String := "AktG § 46 Abs. 4"

/-- Verdict from the three § 46 Abs. 4 elements, in the same order as core.lean. -/
def evalVerdict (shortfallArises shortfallByShareholderIncapacity founderAcceptedWithKnowledge : Bool) :
    StatutoryVerdict :=
  if shortfallArises then
    (if shortfallByShareholderIncapacity && founderAcceptedWithKnowledge
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS46.Export
