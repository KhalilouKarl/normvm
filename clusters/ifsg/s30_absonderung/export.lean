import NormVM.DeonticCore

-- Public verified interface for the IfSG § 30 Abs. 1 Satz 2 (Ausscheider) cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.IfsgS30.Export

open NormVM.DeonticCore

def clusterId : String := "ifsg_s30_absonderung"
def statutoryCitation : String := "IfSG § 30 Abs. 1 Satz 2 (Ausscheider)"

/-- Verdict from the three conditions, in the same order as core.lean. -/
def evalVerdict (ausscheider schutzmassnahmenNichtBefolgt umgebungGefaehrdet : Bool) :
    StatutoryVerdict :=
  if ausscheider then
    (if schutzmassnahmenNichtBefolgt && umgebungGefaehrdet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.IfsgS30.Export
