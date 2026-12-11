import NormVM.DeonticCore

-- Public verified interface for the VwGO § 6 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS6.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s6"
def statutoryCitation : String := "VwGO § 6 Abs. 1"

/-- Verdict from the four § 6 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (rechtsstreitVorKammer sacheOhneBesondereSchwierigkeiten
    rechtssacheOhneGrundsaetzlicheBedeutung designeeProbationFirstYear : Bool) : StatutoryVerdict :=
  if rechtsstreitVorKammer then
    (if sacheOhneBesondereSchwierigkeiten && rechtssacheOhneGrundsaetzlicheBedeutung
        && !designeeProbationFirstYear
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS6.Export
