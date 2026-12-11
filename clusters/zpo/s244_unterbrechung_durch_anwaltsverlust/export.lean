import NormVM.DeonticCore

-- Public verified interface for the ZPO § 244 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS244.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s244_unterbrechung_durch_anwaltsverlust"
def statutoryCitation : String := "ZPO § 244 Abs. 2 Satz 1 und 2"

/-- Verdict from the three § 244 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (anzeigeVerzoegert antragDesGegners aufforderungNichtBefolgt : Bool) :
    StatutoryVerdict :=
  if anzeigeVerzoegert then
    (if antragDesGegners && aufforderungNichtBefolgt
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

end NormVM.Clusters.ZpoS244.Export
