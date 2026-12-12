import NormVM.DeonticCore

-- Public verified interface for the FamFG § 71 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS71.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s71_frist_form_rechtsbeschwerde"
def statutoryCitation : String := "FamFG § 71 Abs. 1"

/-- Verdict from the five § 71 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (filingEngaged filedWithinOneMonth filedByPetitionToRbg
    petitionHasRequiredContent petitionSigned : Bool) : StatutoryVerdict :=
  if filingEngaged then
    (if filedWithinOneMonth && filedByPetitionToRbg
        && petitionHasRequiredContent && petitionSigned
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS71.Export
