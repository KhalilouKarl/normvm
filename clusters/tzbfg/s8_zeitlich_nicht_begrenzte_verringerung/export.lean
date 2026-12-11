import NormVM.DeonticCore

-- Public verified interface for the TzBfG § 8 Abs. 4 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.TzbfgS8.Export

open NormVM.DeonticCore

def clusterId : String := "tzbfg_s8_zeitlich_nicht_begrenzte_verringerung"
def statutoryCitation : String := "TzBfG § 8 Abs. 4 Satz 1 und 2"

/-- Verdict from the three § 8 Abs. 4 elements, in the same order as manifest.tatbestand.elements. -/
def evalVerdict (wunschVerringerung beeintraechtigungBetrieb unverhaeltnismaessigeKosten : Bool) :
    StatutoryVerdict :=
  if wunschVerringerung then
    (if !beeintraechtigungBetrieb && !unverhaeltnismaessigeKosten
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.TzbfgS8.Export
