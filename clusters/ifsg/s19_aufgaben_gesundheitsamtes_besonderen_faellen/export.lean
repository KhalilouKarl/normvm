import NormVM.DeonticCore

-- Public verified interface for the IfSG § 19 Abs. 1 Satz 4 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.IfsgS19.Export

open NormVM.DeonticCore

def clusterId : String := "ifsg_s19_aufgaben_gesundheitsamtes_besonderen_faellen"
def statutoryCitation : String := "IfSG § 19 Abs. 1 Satz 4"

/-- Verdict from the three § 19 Abs. 1 Satz 4 elements, in the same order as core.lean. -/
def evalVerdict (diseaseStiOrTb imEinzelfall erforderlichWeiterverbreitung : Bool) : StatutoryVerdict :=
  if diseaseStiOrTb then
    (if imEinzelfall && erforderlichWeiterverbreitung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.IfsgS19.Export
