import NormVM.DeonticCore

-- Public verified interface for the EnWG 2005 § 28 Abs. 1 and Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.Enwg2005S28.Export

open NormVM.DeonticCore

def clusterId : String := "enwg_2005_s28_zugang_zu_gasspeicheranlagen_verordnungsermaechtigung"
def statutoryCitation : String := "EnWG 2005 § 28 Abs. 1 und Abs. 2 Satz 1"

/-- Verdict from the three EnWG 2005 § 28 elements, in the same order as core.lean. -/
def evalVerdict (zugangErforderlich untergrundspeicherOhneRoehrenspeicher nachweisUnmoeglichOderUnzumutbar : Bool) :
    StatutoryVerdict :=
  if zugangErforderlich || untergrundspeicherOhneRoehrenspeicher then
    (if !nachweisUnmoeglichOderUnzumutbar then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.Enwg2005S28.Export
