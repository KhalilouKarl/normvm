import NormVM.DeonticCore

-- Public verified interface for the EStG § 35a Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS35a.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s35a_steuerermaessigung_aufwendungen_haushaltsnahe_beschaeftigungsverhaeltnisse"
def statutoryCitation : String := "EStG § 35a Abs. 3"

/-- Verdict from the four § 35a Abs. 3 elements, in the same order as core.lean and manifest.json. -/
def evalVerdict (handwerkerRenovationService publiclySubsidizedMeasure serviceInEuEeaHousehold
    invoicePaidToProvider : Bool) : StatutoryVerdict :=
  if handwerkerRenovationService then
    (if !publiclySubsidizedMeasure && serviceInEuEeaHousehold && invoicePaidToProvider
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS35a.Export
