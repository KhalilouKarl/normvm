import NormVM.DeonticCore

-- Public verified interface for the AktG § 62 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS62.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s62_haftung_aktionaere_beim_empfang"
def statutoryCitation : String := "AktG § 62 Abs. 1"

/-- Verdict from the four § 62 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (receivedBenefitFromCompany benefitContraryToAktg receivedAsProfitShare
    knewOrNegligentlyUnaware : Bool) : StatutoryVerdict :=
  if receivedBenefitFromCompany then
    (if benefitContraryToAktg && (!receivedAsProfitShare || knewOrNegligentlyUnaware)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS62.Export
