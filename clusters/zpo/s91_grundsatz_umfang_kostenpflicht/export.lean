import NormVM.DeonticCore

-- Public verified interface for the ZPO § 91 Abs. 2 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS91.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s91_grundsatz_umfang_kostenpflicht"
def statutoryCitation : String := "ZPO § 91 Abs. 2 Satz 2"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (mehrereAnwaelte : Bool) (kostenMehrererCents : Int) (kostenEinesCents : Int) (wechselNotwendig : Bool) :
    StatutoryVerdict :=
  if mehrereAnwaelte then
    (if (decide ((kostenMehrererCents - kostenEinesCents) ≤ 0) || wechselNotwendig) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 0 0 true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 1 0 false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 0 0 false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS91.Export
