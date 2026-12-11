import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 5 Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS5.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s5_voraussetzungen_grenzen_amtshilfe"
def statutoryCitation : String := "VwVfG § 5 Abs. 3"

/-- Verdict from the four § 5 Abs. 3 elements, in the same order as manifest.tatbestand. -/
def evalVerdict (assistanceRequested otherAuthorityEasier disproportionateEffort
    ownTasksSeriouslyEndangered : Bool) : StatutoryVerdict :=
  if assistanceRequested then
    (if otherAuthorityEasier || disproportionateEffort || ownTasksSeriouslyEndangered
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwvfgS5.Export
