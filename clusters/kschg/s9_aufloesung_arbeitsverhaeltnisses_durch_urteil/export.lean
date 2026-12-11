import NormVM.DeonticCore

-- Public verified interface for the KSchG § 9 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.KschgS9.Export

open NormVM.DeonticCore

def clusterId : String := "kschg_s9_aufloesung_arbeitsverhaeltnisses_durch_urteil"
def statutoryCitation : String := "KSchG § 9 Abs. 1 Satz 1"

/-- Verdict from the three § 9 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (kuendigungNichtAufgeloest fortsetzungUnzumutbar antragArbeitnehmer : Bool) :
    StatutoryVerdict :=
  if kuendigungNichtAufgeloest then
    (if fortsetzungUnzumutbar && antragArbeitnehmer
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.KschgS9.Export
