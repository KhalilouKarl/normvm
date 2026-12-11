import NormVM.DeonticCore

-- Public verified interface for the SGB XI § 34 Abs. 1 Nr. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.Sgb11S34.Export

open NormVM.DeonticCore

def clusterId : String := "sgb_11_s34_ruhen_leistungsansprueche"
def statutoryCitation : String := "SGB 11 § 34 Abs. 1 Nr. 2"

/-- Verdict from the three SGB XI § 34 Abs. 1 Nr. 2 elements, in the same order as core.lean. -/
def evalVerdict (entschaedigungPflegebeduerftigkeitErhalten quelleInlaendischBenannt
    quelleVergleichbarAuslandOderZwischenstaatlich : Bool) : StatutoryVerdict :=
  if entschaedigungPflegebeduerftigkeitErhalten then
    (if quelleInlaendischBenannt || quelleVergleichbarAuslandOderZwischenstaatlich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.Sgb11S34.Export
