import NormVM.DeonticCore

-- Public verified interface for the EStG § 7a Abs. 8 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS7a.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s7a_gemeinsame_vorschriften_erhoehte_absetzungen"
def statutoryCitation : String := "EStG § 7a Abs. 8"

/-- Verdict from the three § 7a Abs. 8 elements, in the same order as core.lean. -/
def evalVerdict (betriebsvermoegen inVerzeichnisAufgenommen angabenAusBuchfuehrungErsichtlich : Bool) :
    StatutoryVerdict :=
  if betriebsvermoegen then
    (if inVerzeichnisAufgenommen || angabenAusBuchfuehrungErsichtlich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS7a.Export
