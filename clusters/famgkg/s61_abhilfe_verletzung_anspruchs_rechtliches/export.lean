import NormVM.DeonticCore

-- Public verified interface for the FamGKG § 61 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamgkgS61.Export

open NormVM.DeonticCore

def clusterId : String := "famgkg_s61_abhilfe_verletzung_anspruchs_rechtliches"
def statutoryCitation : String := "FamGKG § 61 Abs. 1"

/-- Verdict from the three FamGKG § 61 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (ruegeBeschwerterBeteiligter keinRechtsbehelfGegeben
    gehoerEntscheidungserheblichVerletzt : Bool) : StatutoryVerdict :=
  if ruegeBeschwerterBeteiligter then
    (if keinRechtsbehelfGegeben && gehoerEntscheidungserheblichVerletzt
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

end NormVM.Clusters.FamgkgS61.Export
