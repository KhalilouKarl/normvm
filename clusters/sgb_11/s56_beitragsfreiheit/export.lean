import NormVM.DeonticCore

-- Public verified interface for the SGB XI § 56 Abs. 4 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.Sgb11S56.Export

open NormVM.DeonticCore

def clusterId : String := "sgb_11_s56_beitragsfreiheit"
def statutoryCitation : String := "SGB 11 § 56 Abs. 4"

/-- Verdict from the four SGB XI § 56 Abs. 4 elements, in the same order as core.lean. -/
def evalVerdict (stationaerGepflegtUnabsehbar antragGestellt pflegeleistungenBezogen
    familienangehoerigeMitVersicherung : Bool) : StatutoryVerdict :=
  if stationaerGepflegtUnabsehbar then
    (if antragGestellt && pflegeleistungenBezogen && not familienangehoerigeMitVersicherung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.Sgb11S56.Export
