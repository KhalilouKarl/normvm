import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 50 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS50.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s50_ruecknahme_widerruf_rechtsbehelfsverfahren"
def statutoryCitation : String := "VwVfG § 50"

/-- Verdict from the three § 50 elements, in the same order as core.lean. -/
def evalVerdict (begunstigenderVaVonDrittenAngefochten aufgehobenImRechtsbehelfsverfahren
    abhilfeDemRechtsbehelf : Bool) : StatutoryVerdict :=
  if begunstigenderVaVonDrittenAngefochten then
    (if aufgehobenImRechtsbehelfsverfahren && abhilfeDemRechtsbehelf
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwvfgS50.Export
