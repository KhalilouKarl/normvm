import NormVM.DeonticCore

-- Public verified interface for the VwGO § 68 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS68.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s68"
def statutoryCitation : String := "VwGO § 68 Abs. 1 Satz 1"

/-- Verdict from the four § 68 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (anfechtungsklageErhoben gesetzBestimmtEntfall oberstBehoerdeOhneNachpruefung
    erstmaligeBeschwer : Bool) : StatutoryVerdict :=
  if anfechtungsklageErhoben then
    (if !gesetzBestimmtEntfall && !oberstBehoerdeOhneNachpruefung && !erstmaligeBeschwer
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS68.Export
