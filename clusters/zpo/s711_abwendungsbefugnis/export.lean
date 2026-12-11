import NormVM.DeonticCore

-- Public verified interface for the ZPO § 711 Satz 1 Abwendungsbefugnis cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS711.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s711_abwendungsbefugnis"
def statutoryCitation : String := "ZPO § 711 Satz 1"

/-- Verdict from the two elements, in the same order as the tatbestand element list. -/
def evalVerdict (case_under_708_nr_4_to_11 creditor_provided_security : Bool) : StatutoryVerdict :=
  if case_under_708_nr_4_to_11 then
    (if creditor_provided_security then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS711.Export
