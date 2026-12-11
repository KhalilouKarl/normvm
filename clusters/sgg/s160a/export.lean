import NormVM.DeonticCore

-- Public verified interface for the SGG § 160a Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS160a.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s160a"
def statutoryCitation : String := "SGG § 160a Abs. 2"

/-- Verdict from the three SGG § 160a Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (beschwerdeEingelegt begruendungInnerhalbFrist begruendungZulassungsgrund : Bool) :
    StatutoryVerdict :=
  if beschwerdeEingelegt then
    (if begruendungInnerhalbFrist && begruendungZulassungsgrund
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

end NormVM.Clusters.SggS160a.Export
