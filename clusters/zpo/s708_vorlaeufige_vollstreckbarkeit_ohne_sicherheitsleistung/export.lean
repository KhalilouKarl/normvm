import NormVM.DeonticCore

-- Public verified interface for the ZPO § 708 Nr. 11 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS708.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s708_vorlaeufige_vollstreckbarkeit_ohne_sicherheitsleistung"
def statutoryCitation : String := "ZPO § 708 Nr. 11"

/-- Verdict from the five elements, in the same order as manifest.tatbestand.elements.
    Amounts in euro cents. -/
def evalVerdict (vermoegensrechtlich nichtNr1bis10 : Bool) (hauptsacheCents : Int)
    (nurKosten : Bool) (vollstreckungCents : Int) : StatutoryVerdict :=
  if vermoegensrechtlich = true then
    (if nichtNr1bis10 = true then
      (if hauptsacheCents ≤ 125000 ∨ (nurKosten = true ∧ vollstreckungCents ≤ 150000)
       then StatutoryVerdict.holds else StatutoryVerdict.negated)
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true 125000 false 0 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true 125001 false 0 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true 200000 true 150000 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS708.Export
