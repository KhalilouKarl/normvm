import NormVM.DeonticCore

-- Public verified interface for the AGG § 22 Beweislast cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AggS22.Export

open NormVM.DeonticCore

def clusterId : String := "agg_s22_beweislast"
def statutoryCitation : String := "AGG § 22"

/-- Verdict from the three § 22 conditions, in the same order as core.lean. -/
def evalVerdict (disputeInLitigation indiciaProvenByOneParty indiciaPointToSection1Ground : Bool) :
    StatutoryVerdict :=
  if disputeInLitigation then
    (if indiciaProvenByOneParty && indiciaPointToSection1Ground
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AggS22.Export
