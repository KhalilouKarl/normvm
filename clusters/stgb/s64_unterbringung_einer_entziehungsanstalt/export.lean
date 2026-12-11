import NormVM.DeonticCore

-- Public verified interface for the StGB § 64 Unterbringung cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StgbS64.Export

open NormVM.DeonticCore

def clusterId : String := "stgb_s64_unterbringung_einer_entziehungsanstalt"
def statutoryCitation : String := "StGB § 64"

/-- Verdict from the six § 64 elements, in the same order as the manifest element list.
    Silent unless the conviction-or-incapacity condition holds (trigger). -/
def evalVerdict (hangIntoxicants substanceDisorderImpairment offenceDueToHang
    convictedOrIncapacity dangerFurtherOffences treatmentProspect : Bool) : StatutoryVerdict :=
  if convictedOrIncapacity then
    (if hangIntoxicants && substanceDisorderImpairment && offenceDueToHang
        && dangerFurtherOffences && treatmentProspect
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict true true true false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StgbS64.Export
