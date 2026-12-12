import NormVM.DeonticCore

-- Public verified interface for the PartG § 18 Abs. 4 Satz 2 und 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.PartgS18.Export

open NormVM.DeonticCore

def clusterId : String := "partg_s18_grundsaetze_umfang_staatlichen_finanzierung"
def statutoryCitation : String := "PartG § 18 Abs. 4 Satz 2 und 3"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (listeNichtZugelassen : Bool) (stimmenanteilBps : Int) (nationaleMinderheit : Bool) :
    StatutoryVerdict :=
  if listeNichtZugelassen then
    (if (nationaleMinderheit || decide (stimmenanteilBps ≥ 1000)) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 1000 true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 0 false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 1000 false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.PartgS18.Export
