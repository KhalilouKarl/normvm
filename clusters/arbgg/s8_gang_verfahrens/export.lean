import NormVM.DeonticCore

-- Public verified interface for ArbGG § 8 Abs. 4 (Beschwerde im Beschlußverfahren).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ArbggS8.Export

open NormVM.DeonticCore

def clusterId : String := "arbgg_s8_gang_verfahrens"
def statutoryCitation : String := "ArbGG § 8 Abs. 4"

/-- Verdict from the three § 8 Abs. 4 elements, in the same order as the manifest. -/
def evalVerdict (decisionIsBeschluss issuedByArbeitsgerichtOrChair inBeschlussverfahren : Bool) :
    StatutoryVerdict :=
  if decisionIsBeschluss then
    (if issuedByArbeitsgerichtOrChair && inBeschlussverfahren
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ArbggS8.Export
