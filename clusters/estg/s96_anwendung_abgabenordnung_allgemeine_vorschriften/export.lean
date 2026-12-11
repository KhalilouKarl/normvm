import NormVM.DeonticCore

-- Public verified interface for the EStG § 96 Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS96.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s96_anwendung_abgabenordnung_allgemeine_vorschriften"
def statutoryCitation : String := "EStG § 96 Abs. 2 Satz 1"

/-- Verdict from the three § 96 Abs. 2 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (providerDataFailure providerCulpable holderInfoDutyMet : Bool) : StatutoryVerdict :=
  if providerDataFailure then
    (if providerCulpable && holderInfoDutyMet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS96.Export
