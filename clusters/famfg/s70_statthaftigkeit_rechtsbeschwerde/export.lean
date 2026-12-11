import NormVM.DeonticCore

-- Public verified interface for the FamFG § 70 Abs. 1 Rechtsbeschwerde cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS70.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s70_statthaftigkeit_rechtsbeschwerde"
def statutoryCitation : String := "FamFG § 70 Abs. 1"

/-- Verdict from the three § 70 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (rechtsbeschwerdeEinesBeteiligten zulassungDurchBeschwerdegerichtOderOlg
    zulassungInDemBeschluss : Bool) : StatutoryVerdict :=
  if rechtsbeschwerdeEinesBeteiligten then
    (if zulassungDurchBeschwerdegerichtOderOlg && zulassungInDemBeschluss
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS70.Export
