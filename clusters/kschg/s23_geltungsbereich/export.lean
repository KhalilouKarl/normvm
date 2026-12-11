import NormVM.DeonticCore

-- Public verified interface for the KSchG § 23 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.KschgS23.Export

open NormVM.DeonticCore

def clusterId : String := "kschg_s23_geltungsbereich"
def statutoryCitation : String := "KSchG § 23 Abs. 2"

/-- Verdict from the three Abs. 2 conditions, in the same order as core.lean. -/
def evalVerdict (betriebOderVerwaltung privatOderOeffentlichGefuehrt wirtschaftlicheZwecke : Bool) :
    StatutoryVerdict :=
  if betriebOderVerwaltung then
    (if privatOderOeffentlichGefuehrt && wirtschaftlicheZwecke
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

end NormVM.Clusters.KschgS23.Export
