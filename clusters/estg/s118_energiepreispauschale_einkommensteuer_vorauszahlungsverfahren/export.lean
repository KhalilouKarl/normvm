import NormVM.DeonticCore

-- Public verified interface for the EStG § 118 Abs. 1 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS118.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s118_energiepreispauschale_einkommensteuer_vorauszahlungsverfahren"
def statutoryCitation : String := "EStG § 118 Abs. 1 Satz 2"

/-- Verdict from the two § 118 Abs. 1 elements, in the same order as core.lean.
    The second argument is the total of the prepayments set for 10 September 2022, in cents. -/
def evalVerdict (prepaymentSetForSep2022 : Bool) (prepaymentsSetForSep2022Cents : Int) :
    StatutoryVerdict :=
  if prepaymentSetForSep2022 then
    (if prepaymentsSetForSep2022Cents < 30000
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 15000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 30000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 15000 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS118.Export
