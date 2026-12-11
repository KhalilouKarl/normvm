import NormVM.DeonticCore

-- Public verified interface for the KrWG § 18 Absatz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.KrwgS18.Export

open NormVM.DeonticCore

def clusterId : String := "krwg_s18_anzeigeverfahren_sammlungen"
def statutoryCitation : String := "KrWG § 18 Absatz 1"

/-- Verdict from the four § 18 Absatz 1 conditions, in the same order as core.lean. -/
def evalVerdict (collectionInScope filedByCarrier filedWithCompetentAuthority filedThreeMonthsBeforeStart : Bool) :
    StatutoryVerdict :=
  if collectionInScope then
    (if filedByCarrier && filedWithCompetentAuthority && filedThreeMonthsBeforeStart
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.KrwgS18.Export
