import NormVM.DeonticCore

-- Public verified interface for the GewO § 33i Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.GewoS33i.Export

open NormVM.DeonticCore

def clusterId : String := "gewo_s33i_spielhallen_aehnliche_unternehmen"
def statutoryCitation : String := "GewO § 33i Abs. 2"

/-- Verdict from the four § 33i Abs. 2 elements, in the same order as the manifest elements. -/
def evalVerdict (trigger_spielhalle versagungsgrund_33c_33d raeume_polizeilich_ungenuegend
    betrieb_gefahr_oder_belaestigung : Bool) : StatutoryVerdict :=
  if trigger_spielhalle then
    (if versagungsgrund_33c_33d || raeume_polizeilich_ungenuegend || betrieb_gefahr_oder_belaestigung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.GewoS33i.Export
