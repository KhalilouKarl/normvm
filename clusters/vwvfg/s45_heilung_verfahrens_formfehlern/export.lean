import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 45 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS45.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s45_heilung_verfahrens_formfehlern"
def statutoryCitation : String := "VwVfG § 45 Abs. 1"

/-- Verdict from the three § 45 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (proceduralDefect notNullityS44 curativeAct : Bool) : StatutoryVerdict :=
  if proceduralDefect then
    (if notNullityS44 && curativeAct then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.VwvfgS45.Export
