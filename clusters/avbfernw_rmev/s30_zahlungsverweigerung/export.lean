import NormVM.DeonticCore

-- Public verified interface for the AVBFernwärmeV § 30 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AvbfernwRmevS30.Export

open NormVM.DeonticCore

def clusterId : String := "avbfernw_rmev_s30_zahlungsverweigerung"
def statutoryCitation : String := "AVBFernwärmeV § 30"

/-- Verdict from the three AVBFernwärmeV § 30 elements, in the same order as core.lean. -/
def evalVerdict (einwandErhoben offensichtlicherFehler fristEingehalten : Bool) :
    StatutoryVerdict :=
  if einwandErhoben then
    (if offensichtlicherFehler && fristEingehalten
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AvbfernwRmevS30.Export
