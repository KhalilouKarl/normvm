import NormVM.DeonticCore

-- Public verified interface for the SGG § 144 Abs. 1 Berufungszulassung cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS144.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s144"
def statutoryCitation : String := "SGG § 144 Abs. 1"

/-- Verdict from the five § 144 Abs. 1 elements, in the same order as the manifest elements. -/
def evalVerdict (sozialgerichtUrteil geldDienstSachKlage erstattungsstreitPublic : Bool)
    (beschwerdeCents : Int) (wiederkehrendUeberEinJahr : Bool) : StatutoryVerdict :=
  if sozialgerichtUrteil then
    (if sozialgerichtUrteil &&
        ((geldDienstSachKlage && decide (beschwerdeCents ≤ 75000)) ||
          (erstattungsstreitPublic && decide (beschwerdeCents ≤ 1000000))) &&
        !wiederkehrendUeberEinJahr
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false 75000 false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false 75001 false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false 0 false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.SggS144.Export
