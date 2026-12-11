import NormVM.DeonticCore

-- Public verified interface for the ZPO § 522 Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS522.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s522_zulaessigkeitspruefung_zurueckweisungsbeschluss"
def statutoryCitation : String := "ZPO § 522 Abs. 2 Satz 1"

/-- Verdict from the five § 522 Abs. 2 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (unanimousConviction noProspectOfSuccess noFundamentalSignificance
    noDevelopmentNeeded noOralHearingRequired : Bool) : StatutoryVerdict :=
  if unanimousConviction then
    (if noProspectOfSuccess && noFundamentalSignificance && noDevelopmentNeeded && noOralHearingRequired
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS522.Export
