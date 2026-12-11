import NormVM.DeonticCore

-- Public verified interface for the InsO § 130 Abs. 1 Satz 1 Nr. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.InsoS130.Export

open NormVM.DeonticCore

def clusterId : String := "inso_s130_kongruente_deckung"
def statutoryCitation : String := "InsO § 130 Abs. 1 Satz 1 Nr. 1"

/-- Verdict from the four elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (gewaehrtSicherungOderBefriedigung inDreiMonatenVorAntrag schuldnerZahlungsunfaehig
    glaeubigerKanntezahlungsunfaehigkeit : Bool) : StatutoryVerdict :=
  if gewaehrtSicherungOderBefriedigung then
    (if inDreiMonatenVorAntrag && schuldnerZahlungsunfaehig && glaeubigerKanntezahlungsunfaehigkeit
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.InsoS130.Export
