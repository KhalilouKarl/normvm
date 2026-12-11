import NormVM.DeonticCore

-- Public verified interface for the BDG § 13 Abs. 4 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BdgS13.Export

open NormVM.DeonticCore

def clusterId : String := "bdg_s13_bemessung_disziplinarmassnahme"
def statutoryCitation : String := "BDG § 13 Abs. 4 Satz 1"

/-- Verdict from the three elements, in the same order as manifest.json. -/
def evalVerdict (beamter schwereDienstvergehen vertrauenEndgueltigVerloren : Bool) :
    StatutoryVerdict :=
  if schwereDienstvergehen then
    (if beamter && vertrauenEndgueltigVerloren
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict true false true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BdgS13.Export
