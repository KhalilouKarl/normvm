import NormVM.DeonticCore

-- Public verified interface for the ZPO § 257 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS257.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s257_klage_kuenftige_zahlung_oder"
def statutoryCitation : String := "ZPO § 257"

/-- Verdict from the three § 257 elements, in the same order as core.lean. -/
def evalVerdict (calendarDayTied moneyClaimNoCounterPerformance evictionNonResidential : Bool) :
    StatutoryVerdict :=
  if calendarDayTied then
    (if moneyClaimNoCounterPerformance || evictionNonResidential
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS257.Export
