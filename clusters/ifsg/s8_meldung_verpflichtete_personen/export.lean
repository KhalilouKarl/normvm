import NormVM.DeonticCore

-- Public verified interface for the IfSG § 8 Abs. 3 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.IfsgS8.Export

open NormVM.DeonticCore

def clusterId : String := "ifsg_s8_meldung_verpflichtete_personen"
def statutoryCitation : String := "IfSG § 8 Abs. 3 Satz 1"

/-- Verdict from the three § 8 Abs. 3 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (nachweisVorliegt meldungBereitsErfolgt andereAngabenNichtErhoben : Bool) :
    StatutoryVerdict :=
  if nachweisVorliegt then
    (if meldungBereitsErfolgt && andereAngabenNichtErhoben
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.IfsgS8.Export
