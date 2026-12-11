import NormVM.DeonticCore

-- Public verified interface for the VwGO § 124a Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS124a.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s124a"
def statutoryCitation : String := "VwGO § 124a Abs. 2 Satz 1 und 2"

/-- Verdict from the four § 124a Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (berufungZugelassen filedWithinOneMonth filedAtVerwaltungsgericht namesAngefochtenesUrteil : Bool) :
    StatutoryVerdict :=
  if berufungZugelassen then
    (if filedWithinOneMonth && filedAtVerwaltungsgericht && namesAngefochtenesUrteil
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS124a.Export
