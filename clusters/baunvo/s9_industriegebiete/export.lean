import NormVM.DeonticCore

-- Public verified interface for the BauNVO § 9 Abs. 3 Satz 1 Nr. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BaunvoS9.Export

open NormVM.DeonticCore

def clusterId : String := "baunvo_s9_industriegebiete"
def statutoryCitation : String := "BauNVO § 9 Abs. 3 Satz 1 Nr. 1"

/-- Verdict from the four § 9 Abs. 3 Nr. 1 elements, in the same order as core.lean. -/
def evalVerdict (industriegebiet wohnungAufsichtOderBetriebsperson
    demGewerbebetriebZugeordnet untergeordnetGrundflaecheBaumasse : Bool) :
    StatutoryVerdict :=
  if industriegebiet then
    (if wohnungAufsichtOderBetriebsperson && demGewerbebetriebZugeordnet
        && untergeordnetGrundflaecheBaumasse
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BaunvoS9.Export
