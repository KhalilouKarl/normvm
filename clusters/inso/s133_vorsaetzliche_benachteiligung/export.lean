import NormVM.DeonticCore

-- Public verified interface for the InsO § 133 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.InsoS133.Export

open NormVM.DeonticCore

def clusterId : String := "inso_s133_vorsaetzliche_benachteiligung"
def statutoryCitation : String := "InsO § 133 Abs. 1 Satz 1"

/-- Verdict from the four § 133 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (schuldnerRechtshandlung innerhalbZehnjahresfrist schuldnerBenachteiligungsvorsatz
    anderTeilKenntnis : Bool) : StatutoryVerdict :=
  if schuldnerRechtshandlung then
    (if innerhalbZehnjahresfrist && schuldnerBenachteiligungsvorsatz && anderTeilKenntnis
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

end NormVM.Clusters.InsoS133.Export
