import NormVM.DeonticCore

-- Public verified interface for the SGG § 172 Abs. 3 Nr. 4 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS172.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s172"
def statutoryCitation : String := "SGG § 172 Abs. 3 Nr. 4"

/-- Verdict from the SGG § 172 Abs. 3 Nr. 4 elements, in element order.
    The amount is in euro cents; the threshold is 20000 (200 Euro). -/
def evalVerdict (entscheidungNach192Abs4 keinRechtsmittelInHauptsache : Bool)
    (beschwerdegegenstandCents : Int) : StatutoryVerdict :=
  if entscheidungNach192Abs4 then
    (if keinRechtsmittelInHauptsache && decide (beschwerdegegenstandCents ≤ 20000)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true 20000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false 0 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true 30000 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.SggS172.Export
