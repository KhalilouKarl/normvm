import NormVM.DeonticCore

-- Public verified interface for the SGB XI § 22 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.Sgb11S22.Export

open NormVM.DeonticCore

def clusterId : String := "sgb_11_s22_befreiung_versicherungspflicht"
def statutoryCitation : String := "SGB XI § 22 Abs. 1"

/-- Verdict from the three SGB XI § 22 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (pflegeversicherungspflichtigNach20_3 antragGestellt gleichwertigerPrivatschutzNachgewiesen : Bool) :
    StatutoryVerdict :=
  if pflegeversicherungspflichtigNach20_3 then
    (if antragGestellt && gleichwertigerPrivatschutzNachgewiesen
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

end NormVM.Clusters.Sgb11S22.Export
