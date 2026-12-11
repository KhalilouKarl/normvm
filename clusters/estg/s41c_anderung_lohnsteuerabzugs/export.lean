import NormVM.DeonticCore

-- Public verified interface for the EStG § 41c Abs. 4 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS41c.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s41c_anderung_lohnsteuerabzugs"
def statutoryCitation : String := "EStG § 41c Abs. 4 Satz 2"

/-- Verdict from the two § 41c Abs. 4 Satz 2 elements, in the same order as core.lean.
    The amount is in cents. -/
def evalVerdict (faelleAbs4Satz1 : Bool) (nachzufordernderBetragCents : Int) : StatutoryVerdict :=
  if faelleAbs4Satz1 then
    (if 1000 < nachzufordernderBetragCents then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 100000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 1000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 0 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS41c.Export
