import NormVM.DeonticCore

-- Public verified interface for the ZPO § 281 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS281.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s281_verweisung_unzustaendigkeit"
def statutoryCitation : String := "ZPO § 281 Abs. 1 Satz 1"

/-- Verdict from the three § 281 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (unzustaendigkeitAuszusprechen zustaendigesGerichtBestimmbar aufAntragDesKlaegers : Bool) :
    StatutoryVerdict :=
  if unzustaendigkeitAuszusprechen then
    (if zustaendigesGerichtBestimmbar && aufAntragDesKlaegers
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS281.Export
