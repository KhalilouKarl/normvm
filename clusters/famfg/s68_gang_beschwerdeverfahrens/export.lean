import NormVM.DeonticCore

-- Public verified interface for the FamFG § 68 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS68.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s68_gang_beschwerdeverfahrens"
def statutoryCitation : String := "FamFG § 68 Abs. 2"

/-- Verdict from the four § 68 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (beschwerdeVorgelegt statthaft gesetzlicheForm gesetzlicheFrist : Bool) :
    StatutoryVerdict :=
  if beschwerdeVorgelegt then
    (if statthaft && gesetzlicheForm && gesetzlicheFrist
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS68.Export
