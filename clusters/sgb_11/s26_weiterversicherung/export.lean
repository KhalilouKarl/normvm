import NormVM.DeonticCore

-- Public verified interface for the SGB XI § 26 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.Sgb11S26.Export

open NormVM.DeonticCore

def clusterId : String := "sgb_11_s26_weiterversicherung"
def statutoryCitation : String := "SGB XI § 26 Abs. 2"

/-- Verdict from the three SGB XI § 26 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (auslandsverlegungAusscheiden antragGestellt antragFristEingehalten : Bool) :
    StatutoryVerdict :=
  if auslandsverlegungAusscheiden then
    (if antragGestellt && antragFristEingehalten
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.Sgb11S26.Export
