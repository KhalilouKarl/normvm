import NormVM.DeonticCore

-- Public verified interface for the VwGO § 43 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS43.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s43"
def statutoryCitation : String := "VwGO § 43 Abs. 2"

/-- Verdict from the three § 43 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (feststellungBegehrt rechteDurchLeistungOderGestaltung nichtigkeitVaBegehrt : Bool) :
    StatutoryVerdict :=
  if feststellungBegehrt then
    (if rechteDurchLeistungOderGestaltung && !nichtigkeitVaBegehrt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS43.Export
