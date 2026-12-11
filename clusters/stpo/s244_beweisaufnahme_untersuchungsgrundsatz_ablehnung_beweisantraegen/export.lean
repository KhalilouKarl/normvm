import NormVM.DeonticCore

-- Public verified interface for the StPO § 244 Abs. 6 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StpoS244.Export

open NormVM.DeonticCore

def clusterId : String := "stpo_s244_beweisaufnahme_untersuchungsgrundsatz_ablehnung_beweisantraegen"
def statutoryCitation : String := "StPO § 244 Abs. 6 Satz 2"

/-- Verdict from the four elements, in the same order as the manifest. -/
def evalVerdict (ablehnungNachSatz1 beweiserhebungOhneSachdienlichkeit antragstellerBewusst
    verschleppungsabsicht : Bool) : StatutoryVerdict :=
  if ablehnungNachSatz1 then
    (if ablehnungNachSatz1 && beweiserhebungOhneSachdienlichkeit && antragstellerBewusst
        && verschleppungsabsicht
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

end NormVM.Clusters.StpoS244.Export
