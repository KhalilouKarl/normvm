import NormVM.DeonticCore

-- Public verified interface for the BImSchG § 6 Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BimschgS6.Export

open NormVM.DeonticCore

def clusterId : String := "bimschg_s6_genehmigungsvoraussetzungen"
def statutoryCitation : String := "BImSchG § 6 Abs. 3"

/-- Verdict from the trigger and the four conditions of § 6 Abs. 3 Nr. 1 to 4, in element order. -/
def evalVerdict (immissionswerteNichtEingehalten immissionsbeitragReduziert weitereLuftreinhaltung
    immissionsmanagementplan keineWiderrufsgruende : Bool) : StatutoryVerdict :=
  if immissionswerteNichtEingehalten then
    (if immissionsbeitragReduziert && weitereLuftreinhaltung && immissionsmanagementplan && keineWiderrufsgruende
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BimschgS6.Export
