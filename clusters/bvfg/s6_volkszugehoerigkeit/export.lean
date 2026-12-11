import NormVM.DeonticCore

-- Public verified interface for the BVFG § 6 Abs. 2 Volkszugehörigkeit cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BvfgS6.Export

open NormVM.DeonticCore

def clusterId : String := "bvfg_s6_volkszugehoerigkeit"
def statutoryCitation : String := "BVFG § 6 Abs. 2 Satz 1"

/-- Verdict from the four § 6 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (geborenNachStichtag abstammungDeutsch bekenntnisOderNationalitaet
    gespraechFaehigkeitBestaetigt : Bool) : StatutoryVerdict :=
  if geborenNachStichtag then
    (if abstammungDeutsch && bekenntnisOderNationalitaet && gespraechFaehigkeitBestaetigt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BvfgS6.Export
