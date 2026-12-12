import NormVM.DeonticCore

-- Public verified interface for the FamFG § 150 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS150.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s150_kosten_scheidungssachen_folgesachen"
def statutoryCitation : String := "FamFG § 150 Abs. 2"

/-- Verdict from the three § 150 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (antragAbgewiesenOderZurueckgenommen beideAntraegeBetroffen hauptsacheErledigt : Bool) :
    StatutoryVerdict :=
  if antragAbgewiesenOderZurueckgenommen then
    (if !beideAntraegeBetroffen && !hauptsacheErledigt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS150.Export
