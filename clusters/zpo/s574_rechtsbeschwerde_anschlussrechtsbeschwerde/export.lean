import NormVM.DeonticCore

-- Public verified interface for the ZPO § 574 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS574.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s574_rechtsbeschwerde_anschlussrechtsbeschwerde"
def statutoryCitation : String := "ZPO § 574 Abs. 2"

/-- Verdict from the three § 574 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (rbAusdruecklichImGesetz grundsaetzlicheBedeutung fortbildungOderSicherung : Bool) :
    StatutoryVerdict :=
  if rbAusdruecklichImGesetz then
    (if grundsaetzlicheBedeutung || fortbildungOderSicherung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS574.Export
