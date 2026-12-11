import NormVM.DeonticCore

-- Public verified interface for the EStG § 48c Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS48c.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s48c_anrechnung"
def statutoryCitation : String := "EStG § 48c Abs. 2"

/-- Verdict from the three § 48c Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (abzugsbetragAngemeldet erstattungsvoraussetzungSatz2 antragFristGewahrt : Bool) :
    StatutoryVerdict :=
  if abzugsbetragAngemeldet then
    (if erstattungsvoraussetzungSatz2 && antragFristGewahrt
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

end NormVM.Clusters.EstgS48c.Export
