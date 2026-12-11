import NormVM.DeonticCore

-- Public verified interface for the SGG § 96 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS96.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s96"
def statutoryCitation : String := "SGG § 96 Abs. 1"

/-- Verdict from the three § 96 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (newActAfterKlage issuedAfterWiderspruch amendsOrReplaces : Bool) :
    StatutoryVerdict :=
  if newActAfterKlage then
    (if issuedAfterWiderspruch && amendsOrReplaces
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

end NormVM.Clusters.SggS96.Export
