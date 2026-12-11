import NormVM.DeonticCore

-- Public verified interface for the SGG § 66 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS66.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s66"
def statutoryCitation : String := "SGG § 66 Abs. 2 Satz 1"

/-- Verdict from the four SGG § 66 Abs. 2 elements, in the same order as the manifest. -/
def evalVerdict (belehrungFehlerhaft einlegungInnerhalbJahresfrist hoehereGewaltUnmoeglich
    belehrungKeinRechtsbehelf : Bool) : StatutoryVerdict :=
  if belehrungFehlerhaft then
    (if einlegungInnerhalbJahresfrist || hoehereGewaltUnmoeglich || belehrungKeinRechtsbehelf
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_holds_exception_witness :
    evalVerdict true false true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.SggS66.Export
