import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 80 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS80.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s80_erstattung_kosten_vorverfahren"
def statutoryCitation : String := "VwVfG § 80 Abs. 1 Satz 1"

/-- Verdict from the three § 80 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (widerspruch_erfolgreich aufwendungen_notwendig durch_verschulden_entstanden : Bool) :
    StatutoryVerdict :=
  if widerspruch_erfolgreich then
    (if aufwendungen_notwendig && !durch_verschulden_entstanden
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

end NormVM.Clusters.VwvfgS80.Export
