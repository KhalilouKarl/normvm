import NormVM.DeonticCore

-- Public verified interface for the BauNVO § 12 Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BaunvoS12.Export

open NormVM.DeonticCore

def clusterId : String := "baunvo_s12_stellplaetze_garagen"
def statutoryCitation : String := "BauNVO § 12 Abs. 3"

/-- Verdict from the four BauNVO § 12 Abs. 3 elements, in the same order as core.lean. -/
def evalVerdict (inReinemWohngebiet inKleinsiedlungOderAllgemeinem
    fahrzeugLkwKraftomnibusOderAnhaenger kfzEigengewichtUeber35t : Bool) : StatutoryVerdict :=
  if inReinemWohngebiet || inKleinsiedlungOderAllgemeinem then
    (if (inReinemWohngebiet && fahrzeugLkwKraftomnibusOderAnhaenger)
        || (inKleinsiedlungOderAllgemeinem && kfzEigengewichtUeber35t)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BaunvoS12.Export
