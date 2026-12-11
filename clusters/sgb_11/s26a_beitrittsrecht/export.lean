import NormVM.DeonticCore

-- Public verified interface for the SGB XI § 26a Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.Sgb11S26a.Export

open NormVM.DeonticCore

def clusterId : String := "sgb_11_s26a_beitrittsrecht"
def statutoryCitation : String := "SGB 11 § 26a Abs. 1"

/-- Verdict from the five SGB XI § 26a Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (wohnsitzImInland nichtPflegeversichert1995 laufendeHilfeLebensunterhalt
    nichtSelbstBeitragsfaehig beitrittFrist30Juni2002 : Bool) : StatutoryVerdict :=
  if wohnsitzImInland then
    (if nichtPflegeversichert1995 && !laufendeHilfeLebensunterhalt
        && !nichtSelbstBeitragsfaehig && beitrittFrist30Juni2002
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false false true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.Sgb11S26a.Export
