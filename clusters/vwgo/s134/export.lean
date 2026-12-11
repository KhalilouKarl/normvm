import NormVM.DeonticCore

-- Public verified interface for the VwGO § 134 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS134.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s134"
def statutoryCitation : String := "VwGO § 134 Abs. 1 Satz 1"

/-- Verdict from the three § 134 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (gegenVgUrteil zustimmungBeiderSchriftlich zulassungDurchVg : Bool) :
    StatutoryVerdict :=
  if gegenVgUrteil then
    (if zustimmungBeiderSchriftlich && zulassungDurchVg then StatutoryVerdict.holds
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

end NormVM.Clusters.VwgoS134.Export
