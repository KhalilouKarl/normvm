import NormVM.DeonticCore

-- Public verified interface for the ZPO § 113 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS113.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s113_fristbestimmung_prozesskostensicherheit"
def statutoryCitation : String := "ZPO § 113 Satz 2"

/-- Verdict from the three § 113 Satz 2 elements, in the same order as core.lean. -/
def evalVerdict (fristAbgelaufen antragBeklagter sicherheitNichtGeleistet : Bool) :
    StatutoryVerdict :=
  if fristAbgelaufen then
    (if antragBeklagter && sicherheitNichtGeleistet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS113.Export
