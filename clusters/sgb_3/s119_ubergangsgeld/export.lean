import NormVM.DeonticCore

-- Public verified interface for the SGB III § 119 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.Sgb3S119.Export

open NormVM.DeonticCore

def clusterId : String := "sgb_3_s119_ubergangsgeld"
def statutoryCitation : String := "SGB 3 § 119 Satz 2"

/-- Verdict from the three SGB III § 119 Satz 2 elements, in the same order as core.lean. -/
def evalVerdict (teilnahmeAllgemeineLeistungen keinAnspruchAlgWeiterbildung uebergangsgeldBeiBesonderen : Bool) :
    StatutoryVerdict :=
  if teilnahmeAllgemeineLeistungen then
    (if keinAnspruchAlgWeiterbildung && uebergangsgeldBeiBesonderen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.Sgb3S119.Export
