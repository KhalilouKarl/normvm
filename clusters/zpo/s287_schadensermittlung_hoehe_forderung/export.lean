import NormVM.DeonticCore

-- Public verified interface for the ZPO § 287 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS287.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s287_schadensermittlung_hoehe_forderung"
def statutoryCitation : String := "ZPO § 287 Abs. 2"

/-- Verdict from the four § 287 Abs. 2 elements, in the same order as manifest.json. -/
def evalVerdict (vermoegensrechtlich forderungStreitig aufklaerungSchwierig ausserVerhaeltnis : Bool) :
    StatutoryVerdict :=
  if vermoegensrechtlich then
    (if forderungStreitig && aufklaerungSchwierig && ausserVerhaeltnis
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS287.Export
