import NormVM.DeonticCore

-- Public verified interface for the BeamtStG § 34 Abs. 2 Satz 6 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BeamtstgS34.Export

open NormVM.DeonticCore

def clusterId : String := "beamtstg_s34_wahrnehmung_aufgaben_verhalten_erscheinungsbild"
def statutoryCitation : String := "BeamtStG § 34 Abs. 2 Satz 6"

/-- Verdict from the four conditions, in the same order as core.lean. -/
def evalVerdict (faceCovered serviceContext dienstlicherGrund gesundheitlicherGrund : Bool) :
    StatutoryVerdict :=
  if faceCovered then
    (if serviceContext && !dienstlicherGrund && !gesundheitlicherGrund
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BeamtstgS34.Export
