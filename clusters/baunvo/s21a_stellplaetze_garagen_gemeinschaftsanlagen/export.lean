import NormVM.DeonticCore

-- Public verified interface for the BauNVO § 21a Abs. 3 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BaunvoS21a.Export

open NormVM.DeonticCore

def clusterId : String := "baunvo_s21a_stellplaetze_garagen_gemeinschaftsanlagen"
def statutoryCitation : String := "BauNVO § 21a Abs. 3 Satz 1"

/-- Verdict from the three BauNVO § 21a Abs. 3 Satz 1 elements, in the same order as core.lean.
    `anteilBps` is the exceedance in basis points of the building plot area (1000 = 0,1). -/
def evalVerdict (ueberdachteStellplaetzeUeberschreitung s19Abs4NichtEntgegen : Bool)
    (anteilBps : Int) : StatutoryVerdict :=
  if ueberdachteStellplaetzeUeberschreitung then
    (if s19Abs4NichtEntgegen then
      (if anteilBps ≤ 1000 then StatutoryVerdict.holds else StatutoryVerdict.negated)
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true 1000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true 1001 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true 1000 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BaunvoS21a.Export
