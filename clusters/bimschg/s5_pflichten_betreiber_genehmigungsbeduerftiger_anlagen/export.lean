import NormVM.DeonticCore

-- Public verified interface for the BImSchG § 5 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BimschgS5.Export

open NormVM.DeonticCore

def clusterId : String := "bimschg_s5_pflichten_betreiber_genehmigungsbeduerftiger_anlagen"
def statutoryCitation : String := "BImSchG § 5 Abs. 1"

/-- Verdict from the five § 5 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (anlageGenehmigungsbeduerftig nr1KeineSchaedlichenUmwelteinwirkungen
    nr2VorsorgeStandDerTechnik nr3AbfallVermeidungVerwertungBeseitigung nr4EnergieEffizient : Bool) :
    StatutoryVerdict :=
  if anlageGenehmigungsbeduerftig then
    (if nr1KeineSchaedlichenUmwelteinwirkungen && nr2VorsorgeStandDerTechnik
        && nr3AbfallVermeidungVerwertungBeseitigung && nr4EnergieEffizient
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BimschgS5.Export
