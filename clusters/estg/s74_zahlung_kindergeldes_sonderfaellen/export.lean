import NormVM.DeonticCore

-- Public verified interface for the EStG § 74 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS74.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s74"
def statutoryCitation : String := "EStG § 74 Abs. 1"

/-- Verdict from the three § 74 Abs. 1 elements, in the same order as manifest.json. -/
def evalVerdict (kindergeldFestgesetzt unterhaltNichtErfuellt mangelsLeistungsfaehigkeitOderGeringer : Bool) :
    StatutoryVerdict :=
  if kindergeldFestgesetzt then
    (if unterhaltNichtErfuellt || mangelsLeistungsfaehigkeitOderGeringer
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS74.Export
