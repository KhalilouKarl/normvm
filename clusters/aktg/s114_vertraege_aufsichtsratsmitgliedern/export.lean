import NormVM.DeonticCore

-- Public verified interface for the AktG § 114 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS114.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s114_vertraege_aufsichtsratsmitgliedern"
def statutoryCitation : String := "AktG § 114 Abs. 2"

/-- Verdict from the four § 114 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (remunerationGranted contractAbs1Type aufsichtsratZustimmung
    aufsichtsratGenehmigung : Bool) : StatutoryVerdict :=
  if remunerationGranted then
    (if contractAbs1Type && !aufsichtsratZustimmung && !aufsichtsratGenehmigung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS114.Export
