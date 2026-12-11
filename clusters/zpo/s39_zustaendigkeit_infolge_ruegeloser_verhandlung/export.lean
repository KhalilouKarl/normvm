import NormVM.DeonticCore

-- Public verified interface for the ZPO § 39 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS39.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s39_zustaendigkeit_infolge_ruegeloser_verhandlung"
def statutoryCitation : String := "ZPO § 39"

/-- Verdict from the three § 39 elements, in the same order as core.lean. -/
def evalVerdict (beklagterHauptsacheMuendlich unzustaendigkeitGerugt belehrung504Unterblieben : Bool) :
    StatutoryVerdict :=
  if beklagterHauptsacheMuendlich then
    (if !unzustaendigkeitGerugt && !belehrung504Unterblieben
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

end NormVM.Clusters.ZpoS39.Export
