import NormVM.DeonticCore

-- Public verified interface for the FamGKG § 7 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamgkgS7.Export

open NormVM.DeonticCore

def clusterId : String := "famgkg_s7_verjaehrung_verzinsung"
def statutoryCitation : String := "FamGKG § 7 Abs. 1 Satz 1"

/-- Verdict from the three FamGKG § 7 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (zahlungsanspruchKosten verfahrenBeendet vierjahresfristAbgelaufen : Bool) :
    StatutoryVerdict :=
  if zahlungsanspruchKosten then
    (if verfahrenBeendet && vierjahresfristAbgelaufen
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

end NormVM.Clusters.FamgkgS7.Export
