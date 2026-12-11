import NormVM.DeonticCore

-- Public verified interface for the VwGO § 132 Abs. 2 Revision admission cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS132.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s132"
def statutoryCitation : String := "VwGO § 132 Abs. 2"

/-- Verdict from the six elements, in the same order as the manifest elements. -/
def evalVerdict (ovgDecisionInScope grundsaetzlicheBedeutung abweichtVonHoeherrichterlicherEntscheidung
    beruhtAufAbweichung verfahrensmangelGeltendGemacht verfahrensmangelVorliegendErheblich : Bool) :
    StatutoryVerdict :=
  if ovgDecisionInScope then
    (if grundsaetzlicheBedeutung || (abweichtVonHoeherrichterlicherEntscheidung && beruhtAufAbweichung)
        || (verfahrensmangelGeltendGemacht && verfahrensmangelVorliegendErheblich)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS132.Export
