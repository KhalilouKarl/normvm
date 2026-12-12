import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 49 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS49.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s49_widerruf_eines_rechtmaessigen_verwaltungsaktes"
def statutoryCitation : String := "VwVfG § 49 Abs. 1"

/-- Verdict from the three § 49 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (rechtmaessigNichtBeguenstigend erneutErlassErforderlich anderenGruendenUnzulaessig : Bool) :
    StatutoryVerdict :=
  if rechtmaessigNichtBeguenstigend then
    (if !erneutErlassErforderlich && !anderenGruendenUnzulaessig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwvfgS49.Export
