import NormVM.DeonticCore

-- Public verified interface for the FamFG § 132 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS132.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s132_kosten_aufhebung_ehe"
def statutoryCitation : String := "FamFG § 132 Abs. 1"

/-- Verdict from the three § 132 Abs. 1 elements, in the same order as manifest.json. -/
def evalVerdict (annulmentPronounced soleKnowledgeOfAnnullability inducedByDeceptionOrDuress : Bool) :
    StatutoryVerdict :=
  if annulmentPronounced then
    (if soleKnowledgeOfAnnullability || inducedByDeceptionOrDuress
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_holds_alt_witness :
    evalVerdict true false true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS132.Export
