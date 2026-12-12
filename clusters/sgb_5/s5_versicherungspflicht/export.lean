import NormVM.DeonticCore

-- Public verified interface for the SGB V § 5 Abs. 1 Nr. 9, Abs. 5 Satz 1, Abs. 7 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.Sgb5S5.Export

open NormVM.DeonticCore

def clusterId : String := "sgb_5_s5_versicherungspflicht"
def statutoryCitation : String := "SGB V § 5 Abs. 1 Nr. 9, Abs. 5 Satz 1, Abs. 7 Satz 1"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (eingeschrieben : Bool) (keinSachleistungsanspruch : Bool) (alterJahre : Int) (gruendeRechtfertigen : Bool) (vorrangigVersichert : Bool) (rueckausnahmeAbs7 : Bool) (hauptberuflichSelbstaendig : Bool) :
    StatutoryVerdict :=
  if eingeschrieben then
    (if (keinSachleistungsanspruch && (decide (alterJahre < 30) || gruendeRechtfertigen) && (!(vorrangigVersichert) || rueckausnahmeAbs7) && !(hauptberuflichSelbstaendig)) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true 30 true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false 30 true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false 30 false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.Sgb5S5.Export
