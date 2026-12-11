import NormVM.DeonticCore

-- Public verified interface for the AktG § 71d Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS71d.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s71d_erwerb_eigener_aktien_durch"
def statutoryCitation : String := "AktG § 71d"

/-- Verdict from the three § 71d Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (acquiresOrPossesses actsForCompanyAccount permittedUnder71 : Bool) :
    StatutoryVerdict :=
  if acquiresOrPossesses then
    (if actsForCompanyAccount && permittedUnder71
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS71d.Export
