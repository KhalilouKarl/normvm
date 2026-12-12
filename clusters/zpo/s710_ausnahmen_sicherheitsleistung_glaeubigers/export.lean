import NormVM.DeonticCore

-- Public verified interface for the ZPO § 710 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS710.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s710_ausnahmen_sicherheitsleistung_glaeubigers"
def statutoryCitation : String := "ZPO § 710"

/-- Verdict from the three § 710 elements, in the same order as core.lean. -/
def evalVerdict (creditorCannotFurnishSecurity suspensionHarmOrUnfair onApplication : Bool) :
    StatutoryVerdict :=
  if creditorCannotFurnishSecurity then
    (if suspensionHarmOrUnfair && onApplication
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS710.Export
