import NormVM.DeonticCore

-- Public verified interface for the EStG § 33a Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS33a.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s33a_aussergewoehnliche_belastung_besonderen_faellen"
def statutoryCitation : String := "EStG § 33a Abs. 1"

/-- Verdict from the four § 33a Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (aufwendungenErwachsen unterhaltsberechtigtePerson
    keinAnspruchFreibetragOderKindergeld keinOderGeringesVermoegen : Bool) : StatutoryVerdict :=
  if aufwendungenErwachsen then
    (if unterhaltsberechtigtePerson && keinAnspruchFreibetragOderKindergeld
        && keinOderGeringesVermoegen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS33a.Export
