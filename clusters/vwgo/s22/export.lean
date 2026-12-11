import NormVM.DeonticCore

-- Public verified interface for the VwGO § 22 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS22.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s22"
def statutoryCitation : String := "VwGO § 22"

/-- Verdict from the six § 22 elements, in the same order as manifest.tatbestand.elements. -/
def evalVerdict (appointmentIntended legislativeOrGovernmentMember judge
    publicServiceEmployeeNotHonorary armedForcesProfessionalOrTemporarySoldier
    legalServicesProvider : Bool) : StatutoryVerdict :=
  if appointmentIntended then
    (if legislativeOrGovernmentMember || judge || publicServiceEmployeeNotHonorary
        || armedForcesProfessionalOrTemporarySoldier || legalServicesProvider
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false true false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS22.Export
