import NormVM.DeonticCore

-- Public verified interface for the BetrVG § 112 Abs. 2 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BetrvgS112.Export

open NormVM.DeonticCore

def clusterId : String := "betrvg_s112_interessenausgleich_ueber_betriebsaenderung_sozialplan"
def statutoryCitation : String := "BetrVG § 112 Abs. 2 Satz 2"

/-- Verdict from the three elements, in the same order as manifest.json. -/
def evalVerdict (einigungNichtZustande vermittlungGescheitertOderUnterblieben anruferUnternehmerOderBetriebsrat : Bool) :
    StatutoryVerdict :=
  if einigungNichtZustande then
    (if vermittlungGescheitertOderUnterblieben && anruferUnternehmerOderBetriebsrat
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BetrvgS112.Export
