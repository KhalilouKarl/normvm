import NormVM.DeonticCore

-- Public verified interface for the PStG § 48 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.PstgS48.Export

open NormVM.DeonticCore

def clusterId : String := "pstg_s48_berichtigung_anordnung_gerichts"
def statutoryCitation : String := "PStG § 48 Abs. 1"

/-- Verdict from the three PStG § 48 Abs. 1 elements, in the same order as core.lean.
    Silent unless a closed register entry is to be corrected outside the § 47 cases;
    Holds only when the correction is ordered by the court; otherwise Negated. -/
def evalVerdict (abgeschlossenerRegistereintrag fallDes47 gerichtsanordnung : Bool) :
    StatutoryVerdict :=
  if abgeschlossenerRegistereintrag && !fallDes47 then
    (if gerichtsanordnung then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.PstgS48.Export
