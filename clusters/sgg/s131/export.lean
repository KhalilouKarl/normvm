import NormVM.DeonticCore

-- Public verified interface for the SGG § 131 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS131.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s131"
def statutoryCitation : String := "SGG § 131 Abs. 1"

/-- Verdict from the three SGG § 131 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (aufhebungVollzogenerVa behoerdeRechtlichInDerLage spruchreifInJederBeziehung : Bool) :
    StatutoryVerdict :=
  if aufhebungVollzogenerVa then
    (if behoerdeRechtlichInDerLage && spruchreifInJederBeziehung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.SggS131.Export
