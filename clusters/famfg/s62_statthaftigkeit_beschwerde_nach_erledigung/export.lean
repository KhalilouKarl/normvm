import NormVM.DeonticCore

-- Public verified interface for the FamFG § 62 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS62.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s62_statthaftigkeit_beschwerde_nach_erledigung"
def statutoryCitation : String := "FamFG § 62 Abs. 1"

/-- Verdict from the three § 62 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (erledigt_hauptsache auf_antrag berechtigtes_interesse : Bool) : StatutoryVerdict :=
  if erledigt_hauptsache then
    (if auf_antrag && berechtigtes_interesse
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.FamfgS62.Export
