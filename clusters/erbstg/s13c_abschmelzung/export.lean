import NormVM.DeonticCore
import NormVM.ErbStG2026

-- Public verified interface for ErbStG § 13c tapering cluster.
namespace NormVM.Clusters.ErbStGS13c.Export

def clusterId : String := "erbstg_s13c_abschmelzung"
def statutoryCitation : String := "ErbStG §§ 13a, 13b, 13c Abs. 1 S. 2"

def evalVerdict (inp : NormVM.ErbStG2026.ErbStGInput) :
    NormVM.DeonticCore.StatutoryVerdict :=
  let out := NormVM.ErbStG2026.evalErbStG2026 inp
  if out.beguenstigtesVermoegenCents ≤ 0 then .silent
  else if out.verschonungBps > 0 then .holds
  else .negated

end NormVM.Clusters.ErbStGS13c.Export
