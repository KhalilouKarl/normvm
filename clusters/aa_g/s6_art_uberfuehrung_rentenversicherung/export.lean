import NormVM.DeonticCore

-- Public verified interface for the AAÜG § 6 Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AaGS6.Export

open NormVM.DeonticCore

def clusterId : String := "aa_g_s6_art_uberfuehrung_rentenversicherung"
def statutoryCitation : String := "AAÜG § 6 Abs. 2 Satz 1"

/-- Verdict from the four conditions, in the same order as core.lean. -/
def evalVerdict (membership beforeCutoff activity listedFunction : Bool) : StatutoryVerdict :=
  if membership then
    (if beforeCutoff && activity && listedFunction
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

end NormVM.Clusters.AaGS6.Export
