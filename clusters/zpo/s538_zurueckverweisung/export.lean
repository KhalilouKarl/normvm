import NormVM.DeonticCore

-- Public verified interface for the ZPO § 538 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS538.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s538_zurueckverweisung"
def statutoryCitation : String := "ZPO § 538 Abs. 2"

/-- Verdict from the four § 538 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (furtherHearingRequired groundNr1to6 groundNr7Teilurteil partyRequestsRemand : Bool) :
    StatutoryVerdict :=
  if furtherHearingRequired then
    (if (groundNr1to6 || groundNr7Teilurteil)
        && (partyRequestsRemand || groundNr7Teilurteil)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS538.Export
