import NormVM.DeonticCore

-- Public verified interface for the EStG § 58 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS58.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s58_weitere_anwendung_rechtsvorschriften_vor"
def statutoryCitation : String := "EStG § 58 Abs. 1"

/-- Verdict from the two elements of EStG § 58 Abs. 1, in the same order as core.lean.
    The date is YYYYMMDD. -/
def evalVerdict (in_gebiet_angeschafft_oder_hergestellt : Bool) (anschaffung_herstellung_datum : Int) :
    StatutoryVerdict :=
  if in_gebiet_angeschafft_oder_hergestellt then
    (if decide (19891231 < anschaffung_herstellung_datum) && decide (anschaffung_herstellung_datum < 19910101)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 19900615 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 19891231 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 19900615 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS58.Export
