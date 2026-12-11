import NormVM.DeonticCore

-- Public verified interface for the AktG § 179a Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS179a.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s179a_verpflichtung_ubertragung_ganzen_gesellschaftsvermoegens"
def statutoryCitation : String := "AktG § 179a Abs. 2 Satz 1 und 3"

/-- Verdict from the three elements, in the same order as core.lean. -/
def evalVerdict (wholeAssetsContract outsideUmwg websiteAccessSamePeriod : Bool) : StatutoryVerdict :=
  if wholeAssetsContract then
    (if outsideUmwg then
      (if websiteAccessSamePeriod then StatutoryVerdict.negated else StatutoryVerdict.holds)
     else StatutoryVerdict.silent)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS179a.Export
