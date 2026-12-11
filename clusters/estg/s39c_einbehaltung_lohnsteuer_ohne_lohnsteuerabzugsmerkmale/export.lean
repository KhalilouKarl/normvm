import NormVM.DeonticCore

-- Public verified interface for the EStG § 39c Abs. 3 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS39c.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s39c_einbehaltung_lohnsteuer_ohne_lohnsteuerabzugsmerkmale"
def statutoryCitation : String := "EStG § 39c Abs. 3 Satz 1"

/-- Verdict from the two § 39c Abs. 3 Satz 1 elements, in element order.
    Amounts are integers in cents; 1000000 cents is 10 000 Euro. -/
def evalVerdict (fall38Abs3aSatz1 : Bool) (jahresarbeitslohnPlusBezugCents : Int) :
    StatutoryVerdict :=
  if fall38Abs3aSatz1 then
    (if jahresarbeitslohnPlusBezugCents ≤ 1000000 then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 500000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 1000001 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 500000 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS39c.Export
