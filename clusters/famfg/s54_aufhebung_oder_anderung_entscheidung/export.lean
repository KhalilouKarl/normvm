import NormVM.DeonticCore

-- Public verified interface for the FamFG § 54 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS54.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s54_aufhebung_oder_anderung_entscheidung"
def statutoryCitation : String := "FamFG § 54 Abs. 2"

/-- Verdict from the three § 54 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (ohneMuendlicheVerhandlung familiensache antragGestellt : Bool) : StatutoryVerdict :=
  if ohneMuendlicheVerhandlung then
    (if familiensache && antragGestellt then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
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

end NormVM.Clusters.FamfgS54.Export
