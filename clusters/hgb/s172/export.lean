import NormVM.DeonticCore

-- Public verified interface for the HGB § 172 Abs. 5 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.HgbS172.Export

open NormVM.DeonticCore

def clusterId : String := "hgb_s172"
def statutoryCitation : String := "HGB § 172 Abs. 5"

/-- Verdict from the three § 172 Abs. 5 elements, in the same order as manifest.tatbestand.elements. -/
def evalVerdict (partnersNoNaturalPerson contributionViaGeneralPartnerShares
    generalPartnerOhgKgWithNaturalPerson : Bool) : StatutoryVerdict :=
  if partnersNoNaturalPerson then
    (if contributionViaGeneralPartnerShares && !generalPartnerOhgKgWithNaturalPerson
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

end NormVM.Clusters.HgbS172.Export
