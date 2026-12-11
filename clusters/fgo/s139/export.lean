import NormVM.DeonticCore

-- Public verified interface for the FGO § 139 Abs. 3 Satz 1 cost-reimbursement cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FgoS139.Export

open NormVM.DeonticCore

def clusterId : String := "fgo_s139"
def statutoryCitation : String := "FGO § 139 Abs. 3 Satz 1"

/-- Verdict from the three § 139 Abs. 3 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (kostenBevollmaechtigter gesetzlichVorgesehen stbBefugt : Bool) :
    StatutoryVerdict :=
  if kostenBevollmaechtigter then
    (if gesetzlichVorgesehen && stbBefugt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FgoS139.Export
