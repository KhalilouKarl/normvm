import NormVM.DeonticCore

-- Public verified interface for the ArbGG § 72 Abs. 1 Revisionszulassung cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ArbggS72.Export

open NormVM.DeonticCore

def clusterId : String := "arbgg_s72_grundsatz"
def statutoryCitation : String := "ArbGG § 72 Abs. 1 Satz 1"

/-- Verdict from the three elements of § 72 Abs. 1 Satz 1, in the same order as core.lean. -/
def evalVerdict (lagEndurteil zugelassenImLagUrteil zugelassenImBagBeschluss : Bool) :
    StatutoryVerdict :=
  if lagEndurteil then
    (if zugelassenImLagUrteil || zugelassenImBagBeschluss
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ArbggS72.Export
