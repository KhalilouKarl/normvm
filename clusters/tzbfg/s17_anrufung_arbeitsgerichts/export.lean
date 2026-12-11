import NormVM.DeonticCore

-- Public verified interface for the TzBfG § 17 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.TzbfgS17.Export

open NormVM.DeonticCore

def clusterId : String := "tzbfg_s17_anrufung_arbeitsgerichts"
def statutoryCitation : String := "TzBfG § 17 Satz 1"

/-- Verdict from the three § 17 Satz 1 elements, in the same order as the manifest. -/
def evalVerdict (geltendMachenUnwirksamkeit feststellungsklageErhoben
    klageInnerhalbDreiWochen : Bool) : StatutoryVerdict :=
  if geltendMachenUnwirksamkeit then
    (if feststellungsklageErhoben && klageInnerhalbDreiWochen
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

end NormVM.Clusters.TzbfgS17.Export
