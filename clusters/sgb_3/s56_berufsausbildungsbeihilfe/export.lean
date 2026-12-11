import NormVM.DeonticCore

-- Public verified interface for the SGB 3 § 56 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.Sgb3S56.Export

open NormVM.DeonticCore

def clusterId : String := "sgb_3_s56_berufsausbildungsbeihilfe"
def statutoryCitation : String := "SGB 3 § 56 Abs. 1"

/-- Verdict from the four SGB 3 § 56 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (waehrendBerufsausbildung berufsausbildungFoerderungsfaehig
    foerderungsberechtigterPersonenkreis bedarfNichtAnderweitigGedeckt : Bool) :
    StatutoryVerdict :=
  if waehrendBerufsausbildung then
    (if berufsausbildungFoerderungsfaehig && foerderungsberechtigterPersonenkreis
        && bedarfNichtAnderweitigGedeckt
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

end NormVM.Clusters.Sgb3S56.Export
