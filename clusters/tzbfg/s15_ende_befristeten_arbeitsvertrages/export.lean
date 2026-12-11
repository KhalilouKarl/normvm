import NormVM.DeonticCore

-- Public verified interface for the TzBfG § 15 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.TzbfgS15.Export

open NormVM.DeonticCore

def clusterId : String := "tzbfg_s15_ende_befristeten_arbeitsvertrages"
def statutoryCitation : String := "TzBfG § 15 Abs. 2"

/-- Verdict from the four TzBfG § 15 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (zweckbefristeterVertrag zweckErreicht unterrichtungZugegangen zweiWochenVerstrichen : Bool) :
    StatutoryVerdict :=
  if zweckbefristeterVertrag then
    (if zweckErreicht && unterrichtungZugegangen && zweiWochenVerstrichen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.TzbfgS15.Export
