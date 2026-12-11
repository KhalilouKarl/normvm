import NormVM.DeonticCore

-- Public verified interface for the AktG § 85 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS85.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s85_bestellung_durch_gericht"
def statutoryCitation : String := "AktG § 85 Abs. 1"

/-- Verdict from the three § 85 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (vorstandsmitgliedFehlt dringenderFall antragEinesBeteiligten : Bool) :
    StatutoryVerdict :=
  if vorstandsmitgliedFehlt then
    (if dringenderFall && antragEinesBeteiligten
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS85.Export
