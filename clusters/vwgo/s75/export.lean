import NormVM.DeonticCore

-- Public verified interface for the VwGO § 75 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS75.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s75"
def statutoryCitation : String := "VwGO § 75"

/-- Verdict from the four § 75 elements, in the same order as core.lean. -/
def evalVerdict (widerspruchOrAntragFiled unentschiedenOhneZureichendenGrund threeMonthsElapsed
    kuerzereFristGeboten : Bool) : StatutoryVerdict :=
  if widerspruchOrAntragFiled then
    (if unentschiedenOhneZureichendenGrund && (threeMonthsElapsed || kuerzereFristGeboten)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS75.Export
