import NormVM.DeonticCore

-- Public verified interface for the AktG § 84 Abs. 4 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS84.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s84_bestellung_abberufung_vorstands"
def statutoryCitation : String := "AktG § 84 Abs. 4"

/-- Verdict from the three § 84 Abs. 4 elements, in the same order as core.lean. -/
def evalVerdict (revocationDecisionAtIssue wichtigerGrundVorliegt
    vertrauensentzugOffenbarUnsachlich : Bool) : StatutoryVerdict :=
  if revocationDecisionAtIssue then
    (if wichtigerGrundVorliegt && !vertrauensentzugOffenbarUnsachlich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS84.Export
