import NormVM.DeonticCore

-- Public verified interface for the AktG § 57 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS57.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s57_keine_rueckgewaehr_keine_verzinsung"
def statutoryCitation : String := "AktG § 57 Abs. 1"

/-- Verdict from the five AktG § 57 elements, in the same order as core.lean and manifest.json. -/
def evalVerdict (einlageRueckgewaehr erwerbspreisEigeneAktien beherrschungGewinnabfuehrung
    gegenleistungGedeckt aktionaerdarlehen : Bool) : StatutoryVerdict :=
  if einlageRueckgewaehr && !erwerbspreisEigeneAktien then
    (if !beherrschungGewinnabfuehrung && !gegenleistungGedeckt && !aktionaerdarlehen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false true false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS57.Export
