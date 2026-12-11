import NormVM.DeonticCore

-- Public verified interface for the AktG § 21 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS21.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s21_mitteilungspflichten_gesellschaft"
def statutoryCitation : String := "AktG § 21 Abs. 1"

/-- Verdict from the three § 21 elements, in the same order as the manifest. -/
def evalVerdict (shareOverQuarter targetDomesticKapitalgesellschaft excludedWphg334Issuer : Bool) :
    StatutoryVerdict :=
  if shareOverQuarter then
    (if targetDomesticKapitalgesellschaft && !excludedWphg334Issuer
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.AktgS21.Export
