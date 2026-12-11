import NormVM.DeonticCore

-- Public verified interface for the SGG § 78 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS78.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s78"
def statutoryCitation : String := "SGG § 78 Abs. 1"

/-- Verdict from the four SGG § 78 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (anfechtungsklage gesetzBesondereFaelle obersteBehoerdeOhneNachpruefung
    landVersicherungstraegerKlagt : Bool) : StatutoryVerdict :=
  if anfechtungsklage then
    (if !gesetzBesondereFaelle && !obersteBehoerdeOhneNachpruefung && !landVersicherungstraegerKlagt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.SggS78.Export
