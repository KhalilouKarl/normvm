import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 51 Abs. 1 cluster (Wiederaufgreifen des Verfahrens).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS51.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s51_wiederaufgreifen_verfahrens"
def statutoryCitation : String := "VwVfG § 51 Abs. 1"

/-- Verdict from the five § 51 Abs. 1 elements, in the same order as the manifest. -/
def evalVerdict (antragDesBetroffenen unanfechtbarerVa sachOderRechtslageZugunsten
    neueBeweismittelGuenstiger wiederaufnahmegrundZpo : Bool) : StatutoryVerdict :=
  if antragDesBetroffenen then
    (if unanfechtbarerVa &&
        (sachOderRechtslageZugunsten || neueBeweismittelGuenstiger || wiederaufnahmegrundZpo)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwvfgS51.Export
