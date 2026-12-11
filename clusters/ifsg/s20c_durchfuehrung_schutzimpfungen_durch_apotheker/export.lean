import NormVM.DeonticCore

-- Public verified interface for the IfSG § 20c Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.IfsgS20c.Export

open NormVM.DeonticCore

def clusterId : String := "ifsg_s20c_durchfuehrung_schutzimpfungen_durch_apotheker"
def statutoryCitation : String := "IfSG § 20c Abs. 1 Satz 1"

/-- Verdict from the five § 20c Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (vaccinationByPharmacist nonLiveVaccine trainedByPhysician publicPharmacyStaff
    personAdult : Bool) : StatutoryVerdict :=
  if vaccinationByPharmacist then
    (if nonLiveVaccine && trainedByPhysician && publicPharmacyStaff && personAdult
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.IfsgS20c.Export
