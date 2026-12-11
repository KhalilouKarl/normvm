import NormVM.DeonticCore

-- Public verified interface for the AO 1977 § 164 Abs. 3 Satz 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.Ao1977S164.Export

open NormVM.DeonticCore

def clusterId : String := "ao_1977_s164_steuerfestsetzung_unter_vorbehalt_nachpruefung"
def statutoryCitation : String := "AO 1977 § 164 Abs. 3 Satz 3"

/-- Verdict from the three elements, in the same order as manifest.tatbestand.elements. -/
def evalVerdict (vorbehaltBesteht aussenpruefungErfolgt aenderungenErgebenSich : Bool) :
    StatutoryVerdict :=
  if vorbehaltBesteht then
    (if aussenpruefungErfolgt && !aenderungenErgebenSich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.Ao1977S164.Export
