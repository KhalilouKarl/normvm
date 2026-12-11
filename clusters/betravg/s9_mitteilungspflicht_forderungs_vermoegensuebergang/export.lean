import NormVM.DeonticCore

-- Public verified interface for the BetrAVG § 9 Abs. 1 Satz 2 und 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BetravgS9.Export

open NormVM.DeonticCore

def clusterId : String := "betravg_s9_mitteilungspflicht_forderungs_vermoegensuebergang"
def statutoryCitation : String := "BetrAVG § 9 Abs. 1 Satz 2 und 3"

/-- Verdict from the three § 9 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (mitteilungUnterblieben anmeldungInnerhalbEinesJahres verhindertOhneVerschulden : Bool) :
    StatutoryVerdict :=
  if mitteilungUnterblieben then
    (if !anmeldungInnerhalbEinesJahres && !verhindertOhneVerschulden
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BetravgS9.Export
