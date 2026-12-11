import NormVM.DeonticCore

-- Public verified interface for the SGG § 178a Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS178a.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s178a"
def statutoryCitation : String := "SGG § 178a Abs. 1"

/-- Verdict from the four SGG § 178a Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (ruegeBeschwerterBeteiligter keinRechtsbehelf
    gehoerEntscheidungserheblichVerletzt nichtVorausgehendeEntscheidung : Bool) :
    StatutoryVerdict :=
  if ruegeBeschwerterBeteiligter then
    (if keinRechtsbehelf && gehoerEntscheidungserheblichVerletzt && nichtVorausgehendeEntscheidung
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

end NormVM.Clusters.SggS178a.Export
