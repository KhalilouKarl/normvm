import NormVM.DeonticCore

-- Public verified interface for the IfSG § 23a cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.IfsgS23a.Export

open NormVM.DeonticCore

def clusterId : String := "ifsg_s23a_personenbezogene_daten_ueber_den"
def statutoryCitation : String := "IfSG § 23a"

/-- Verdict from the four § 23a elements, in the same order as core.lean. -/
def evalVerdict (employeeVaccinationSerostatusProcessing necessaryForSection23Abs3Obligations
    purposeHiringOrManner diseaseNoLongerTransmissibleUnderTreatment : Bool) : StatutoryVerdict :=
  if employeeVaccinationSerostatusProcessing then
    (if necessaryForSection23Abs3Obligations && purposeHiringOrManner
        && !diseaseNoLongerTransmissibleUnderTreatment
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.IfsgS23a.Export
