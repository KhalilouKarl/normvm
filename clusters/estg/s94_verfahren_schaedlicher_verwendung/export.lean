import NormVM.DeonticCore

-- Public verified interface for the EStG § 94 Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS94.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s94_verfahren_schaedlicher_verwendung"
def statutoryCitation : String := "EStG § 94 Abs. 3"

/-- Verdict from the three § 94 Abs. 3 elements, in the same order as core.lean. -/
def evalVerdict (mitteilungNachAbs1Satz2 meldung118Vorliegt ausscheidenAusHilfebezugAngezeigt : Bool) :
    StatutoryVerdict :=
  if mitteilungNachAbs1Satz2 then
    (if meldung118Vorliegt && !ausscheidenAusHilfebezugAngezeigt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS94.Export
