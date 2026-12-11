import NormVM.DeonticCore

-- Public verified interface for the BGB § 812 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS812.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s812_herausgabeanspruch"
def statutoryCitation : String := "BGB § 812 Abs. 1 Satz 1"

/-- Verdict from the three § 812 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (etwasErlangt aufKostenDesAnderen ohneRechtlichenGrund : Bool) :
    StatutoryVerdict :=
  if etwasErlangt then
    (if aufKostenDesAnderen && ohneRechtlichenGrund
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BgbS812.Export
