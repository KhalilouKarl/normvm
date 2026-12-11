import NormVM.DeonticCore

-- Public verified interface for the EStG § 42b Abs. 1 Satz 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS42b.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s42b_lohnsteuer_jahresausgleich_durch_den"
def statutoryCitation : String := "EStG § 42b Abs. 1 Satz 3"

/-- Verdict from the six elements, in the same order as manifest.tatbestand.elements. -/
def evalVerdict (staendigDienstverhaeltnis arbeitnehmerBeantragt steuerklasseFreibetragFaktor
    lohnersatzOderAuslandseinkuenfte : Bool) (uKennzeichenAnzahl : Int)
    (vorsorgepauschaleWechsel : Bool) : StatutoryVerdict :=
  if staendigDienstverhaeltnis then
    (if arbeitnehmerBeantragt || steuerklasseFreibetragFaktor
        || lohnersatzOderAuslandseinkuenfte || decide (1 ≤ uKennzeichenAnzahl)
        || vorsorgepauschaleWechsel
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false false 0 false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false false 0 false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false 0 false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS42b.Export
