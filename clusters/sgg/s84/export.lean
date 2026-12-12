import NormVM.DeonticCore

-- Public verified interface for the SGG § 84 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS84.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s84"
def statutoryCitation : String := "SGG § 84 Abs. 1"

/-- Verdict from the three SGG § 84 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (verwaltungsaktBekanntgegeben innerhalbDerFrist formZulaessig : Bool) :
    StatutoryVerdict :=
  if verwaltungsaktBekanntgegeben then
    (if innerhalbDerFrist && formZulaessig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.SggS84.Export
