import NormVM.DeonticCore

-- Public verified interface for the EStG § 39f cluster (Faktorverfahren).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS39f.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s39f_faktorverfahren_anstelle_steuerklassenkombination_iii"
def statutoryCitation : String := "EStG § 39f"

/-- Verdict from the four § 39f Abs. 1 elements, in the same order as core.lean.
    Y and X are integer amounts in cents. -/
def evalVerdict (steuerklasseIvEhegatten antragBeiderEhegatten : Bool)
    (yEinkommensteuerCents xLohnsteuerSummeCents : Int) : StatutoryVerdict :=
  if steuerklasseIvEhegatten then
    (if antragBeiderEhegatten && decide (yEinkommensteuerCents < xLohnsteuerSummeCents)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true 1000000 1500000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true 1500000 1500000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false 0 0 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS39f.Export
