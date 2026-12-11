import NormVM.DeonticCore

-- Public verified interface for the InsO § 131 Abs. 1 (Inkongruente Deckung) cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.InsoS131.Export

open NormVM.DeonticCore

def clusterId : String := "inso_s131_inkongruente_deckung"
def statutoryCitation : String := "InsO § 131 Abs. 1"

/-- Verdict from the four § 131 Abs. 1 elements, in the same order as manifest.tatbestand.elements. -/
def evalVerdict (inkongruenteGewaehrung imLetztenMonat imZweitenOderDrittenMonat
    zahlungsunfaehigkeitOderKenntnis : Bool) : StatutoryVerdict :=
  if inkongruenteGewaehrung then
    (if imLetztenMonat || (imZweitenOderDrittenMonat && zahlungsunfaehigkeitOderKenntnis)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.InsoS131.Export
