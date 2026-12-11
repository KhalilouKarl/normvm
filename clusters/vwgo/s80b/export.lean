import NormVM.DeonticCore

-- Public verified interface for the VwGO § 80b Abs. 1 Satz 1 cluster (zweite Alternative).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS80b.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s80b"
def statutoryCitation : String := "VwGO § 80b Abs. 1 Satz 1"

/-- Verdict from the four § 80b Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (suspensiveEffectPending klageAbgewiesenErsterRechtszug
    dreiMonateNachBegruendungsfrist vollziehungBisUnanfechtbarkeitAusgesetzt : Bool) : StatutoryVerdict :=
  if suspensiveEffectPending then
    (if klageAbgewiesenErsterRechtszug && dreiMonateNachBegruendungsfrist
        && !vollziehungBisUnanfechtbarkeitAusgesetzt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS80b.Export
