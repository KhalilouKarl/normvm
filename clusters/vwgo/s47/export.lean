import NormVM.DeonticCore

-- Public verified interface for the VwGO § 47 Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS47.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s47"
def statutoryCitation : String := "VwGO § 47 Abs. 2 Satz 1"

/-- Verdict from the five § 47 Abs. 2 conditions, in the same order as the manifest elements. -/
def evalVerdict (rechtsvorschriftNachAbs1 innerhalbEinesJahres behoerde
    natuerlichOderJuristischePerson rechtsverletzungGeltend : Bool) : StatutoryVerdict :=
  if rechtsvorschriftNachAbs1 then
    (if innerhalbEinesJahres &&
        (behoerde || (natuerlichOderJuristischePerson && rechtsverletzungGeltend))
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS47.Export
