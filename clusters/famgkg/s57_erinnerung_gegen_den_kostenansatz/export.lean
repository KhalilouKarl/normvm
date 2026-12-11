import NormVM.DeonticCore

-- Public verified interface for the FamGKG § 57 Abs. 2 Satz 1-2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamgkgS57.Export

open NormVM.DeonticCore

def clusterId : String := "famgkg_s57_erinnerung_gegen_den_kostenansatz"
def statutoryCitation : String := "FamGKG § 57 Abs. 2 Satz 1-2"

/-- Verdict from the three FamGKG § 57 Abs. 2 elements, in element order.
    The amount is in euro cents; 30000 cents is 300 Euro. -/
def evalVerdict (entscheidungFamiliengerichtErinnerung : Bool) (beschwerdewertCents : Int)
    (zulassungDurchFamiliengericht : Bool) : StatutoryVerdict :=
  if entscheidungFamiliengerichtErinnerung then
    (if decide (beschwerdewertCents > 30000) || zulassungDurchFamiliengericht
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 30001 false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 30000 false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 30001 false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamgkgS57.Export
