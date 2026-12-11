import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 42a Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS42a.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s42a_genehmigungsfiktion"
def statutoryCitation : String := "VwVfG § 42a Abs. 1 Satz 1"

/-- Verdict from the four § 42a Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (genehmigungBeantragt fristAbgelaufen durchRechtsvorschriftAngeordnet
    antragHinreichendBestimmt : Bool) : StatutoryVerdict :=
  if genehmigungBeantragt then
    (if fristAbgelaufen && durchRechtsvorschriftAngeordnet && antragHinreichendBestimmt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwvfgS42a.Export
