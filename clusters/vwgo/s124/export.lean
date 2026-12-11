import NormVM.DeonticCore

-- Public verified interface for the VwGO § 124 Abs. 2 appeal-admission cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS124.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s124"
def statutoryCitation : String := "VwGO § 124 Abs. 2 Nr. 1 bis 5"

/-- Verdict from the scope element and the five alternative grounds, in the same order as core.lean. -/
def evalVerdict (berufungsfaehigesUrteil ernstlicheZweifel besondereSchwierigkeiten
    grundsaetzlicheBedeutung abweichungBeruhend verfahrensmangel : Bool) :
    StatutoryVerdict :=
  if berufungsfaehigesUrteil then
    (if ernstlicheZweifel || besondereSchwierigkeiten || grundsaetzlicheBedeutung
        || abweichungBeruhend || verfahrensmangel
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS124.Export
