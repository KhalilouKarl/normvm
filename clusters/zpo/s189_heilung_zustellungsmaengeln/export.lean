import NormVM.DeonticCore

-- Public verified interface for the ZPO § 189 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS189.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s189_heilung_zustellungsmaengeln"
def statutoryCitation : String := "ZPO § 189"

/-- Verdict from the three § 189 elements, in the same order as core.lean. -/
def evalVerdict (formalServiceUnprovable deliveredDespiteMandatoryRules actuallyReceived : Bool) :
    StatutoryVerdict :=
  if formalServiceUnprovable || deliveredDespiteMandatoryRules then
    (if actuallyReceived then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS189.Export
