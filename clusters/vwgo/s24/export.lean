import NormVM.DeonticCore

-- Public verified interface for the VwGO § 24 Abs. 5 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS24.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s24"
def statutoryCitation : String := "VwGO § 24 Abs. 5"

/-- Verdict from the three § 24 Abs. 5 elements, in the same order as core.lean. -/
def evalVerdict (antragDesEhrenamtlichenRichters anklageNach21Nr2Erhoben
    rechtskraeftigAusserVerfolgungOderFreigesprochen : Bool) : StatutoryVerdict :=
  if antragDesEhrenamtlichenRichters then
    (if anklageNach21Nr2Erhoben && rechtskraeftigAusserVerfolgungOderFreigesprochen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS24.Export
