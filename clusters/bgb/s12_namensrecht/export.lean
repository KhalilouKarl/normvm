import NormVM.DeonticCore

-- Public verified interface for the BGB § 12 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS12.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s12_namensrecht"
def statutoryCitation : String := "BGB § 12 Satz 1"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (rechtBestritten : Bool) (gleicherNameGebraucht : Bool) (unbefugt : Bool) (interesseVerletzt : Bool) :
    StatutoryVerdict :=
  if (rechtBestritten || gleicherNameGebraucht) then
    (if (rechtBestritten || (gleicherNameGebraucht && unbefugt && interesseVerletzt)) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict false true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BgbS12.Export
