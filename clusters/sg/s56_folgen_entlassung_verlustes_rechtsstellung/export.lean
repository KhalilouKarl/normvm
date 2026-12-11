import NormVM.DeonticCore

-- Public verified interface for the SG § 56 Abs. 4 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SgS56.Export

open NormVM.DeonticCore

def clusterId : String := "sg_s56_folgen_entlassung_verlustes_rechtsstellung"
def statutoryCitation : String := "SG § 56 Abs. 4 Satz 1"

/-- Verdict from the three conditions, in the same order as core.lean. -/
def evalVerdict (ausbildungMitStudium fruehererSoldatAufZeit erstattungsgrundNr1Bis6 : Bool) :
    StatutoryVerdict :=
  if ausbildungMitStudium then
    (if fruehererSoldatAufZeit && erstattungsgrundNr1Bis6
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.SgS56.Export
