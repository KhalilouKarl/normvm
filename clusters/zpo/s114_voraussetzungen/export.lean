import NormVM.DeonticCore

-- Public verified interface for the ZPO § 114 Prozesskostenhilfe cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS114.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s114_voraussetzungen"
def statutoryCitation : String := "ZPO § 114 Abs. 1 Satz 1"

/-- Verdict from the four § 114 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (antragGestellt kostenNichtAufbringbar hinreichendeErfolgsaussicht nichtMutwillig : Bool) :
    StatutoryVerdict :=
  if antragGestellt then
    (if kostenNichtAufbringbar && hinreichendeErfolgsaussicht && nichtMutwillig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS114.Export
