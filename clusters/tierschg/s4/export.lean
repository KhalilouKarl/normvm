import NormVM.DeonticCore

-- Public verified interface for the TierSchG § 4 Abs. 1 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.TierschgS4.Export

open NormVM.DeonticCore

def clusterId : String := "tierschg_s4"
def statutoryCitation : String := "TierSchG § 4 Abs. 1 Satz 2"

/-- Verdict from the three § 4 Abs. 1 Satz 2 elements, in the same order as core.lean. -/
def evalVerdict (killedWithoutAnaesthesia lawfulHuntLawOrPestControl onlyUnavoidablePain : Bool) :
    StatutoryVerdict :=
  if killedWithoutAnaesthesia && lawfulHuntLawOrPestControl then
    (if onlyUnavoidablePain then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.TierschgS4.Export
