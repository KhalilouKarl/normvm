import NormVM.DeonticCore

-- Public verified interface for the AktG § 194 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS194.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s194"
def statutoryCitation : String := "AktG § 194 Abs. 1"

/-- Verdict from the three § 194 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (sacheinlage_gemacht festsetzung_im_beschluss bekanntmachung_sacheinlage : Bool) :
    StatutoryVerdict :=
  if sacheinlage_gemacht then
    (if festsetzung_im_beschluss && bekanntmachung_sacheinlage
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

end NormVM.Clusters.AktgS194.Export
