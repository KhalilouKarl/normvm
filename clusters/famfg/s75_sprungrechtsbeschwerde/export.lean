import NormVM.DeonticCore

-- Public verified interface for the FamFG § 75 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS75.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s75_sprungrechtsbeschwerde"
def statutoryCitation : String := "FamFG § 75 Abs. 1"

/-- Verdict from the four § 75 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (antragGestellt decisionAppealableWithoutLeave partiesConsentBypass
    rechtsbeschwerdegerichtAdmits : Bool) : StatutoryVerdict :=
  if antragGestellt then
    (if decisionAppealableWithoutLeave && partiesConsentBypass && rechtsbeschwerdegerichtAdmits
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS75.Export
