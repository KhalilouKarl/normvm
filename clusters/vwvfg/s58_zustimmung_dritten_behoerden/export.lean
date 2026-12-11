import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 58 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS58.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s58_zustimmung_dritten_behoerden"
def statutoryCitation : String := "VwVfG § 58 Abs. 2"

/-- Verdict from the three § 58 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (contractInsteadOfAct otherAuthorityApprovalRequired
    otherAuthorityParticipatedPrescribedForm : Bool) : StatutoryVerdict :=
  if contractInsteadOfAct then
    (if otherAuthorityApprovalRequired && otherAuthorityParticipatedPrescribedForm
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwvfgS58.Export
