import NormVM.DeonticCore

-- Public verified interface for the VwGO § 74 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS74.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s74"
def statutoryCitation : String := "VwGO § 74 Abs. 2"

/-- Verdict from the three § 74 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (verpflichtungsklageErhoben antragAufVornahmeAbgelehnt innerhalbEinesMonats : Bool) :
    StatutoryVerdict :=
  if verpflichtungsklageErhoben then
    (if antragAufVornahmeAbgelehnt && innerhalbEinesMonats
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

end NormVM.Clusters.VwgoS74.Export
