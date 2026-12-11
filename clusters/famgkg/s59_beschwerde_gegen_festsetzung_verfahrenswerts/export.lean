import NormVM.DeonticCore

-- Public verified interface for the FamGKG § 59 Abs. 1 cluster (Beschwerde gegen die Verfahrenswertfestsetzung).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamgkgS59.Export

open NormVM.DeonticCore

def clusterId : String := "famgkg_s59_beschwerde_gegen_festsetzung_verfahrenswerts"
def statutoryCitation : String := "FamGKG § 59 Abs. 1"

/-- Verdict from the four FamGKG § 59 Abs. 1 elements, in the same order as the manifest.
    The threshold 30000 euro cents is 300 Euro (Abs. 1 Satz 1, "übersteigt"). -/
def evalVerdict (festsetzungsbeschlussFamiliengericht : Bool) (beschwerdewertCents : Int)
    (zulassungGrundsatz : Bool) (fristgerechtEingelegt : Bool) : StatutoryVerdict :=
  if festsetzungsbeschlussFamiliengericht then
    (if (decide (30000 < beschwerdewertCents) || zulassungGrundsatz) && fristgerechtEingelegt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 50000 false true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 50000 false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 50000 false true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamgkgS59.Export
