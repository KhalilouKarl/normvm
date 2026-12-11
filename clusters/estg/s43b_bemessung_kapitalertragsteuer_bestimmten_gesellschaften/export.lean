import NormVM.DeonticCore

-- Public verified interface for the EStG § 43b Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS43b.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s43b"
def statutoryCitation : String := "EStG § 43b Abs. 1"

/-- Verdict from the four § 43b Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (kapitalertragAusTochter aufAntrag recipientForeignParentOrEuPe
    liquidationOderUmwandlung : Bool) : StatutoryVerdict :=
  if kapitalertragAusTochter then
    (if aufAntrag && recipientForeignParentOrEuPe && !liquidationOderUmwandlung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS43b.Export
