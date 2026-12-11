import NormVM.DeonticCore

-- Public verified interface for the IfSG § 5a Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.IfsgS5a.Export

open NormVM.DeonticCore

def clusterId : String := "ifsg_s5a_ausuebung_heilkundlicher_taetigkeiten_vorliegen"
def statutoryCitation : String := "IfSG § 5a Abs. 1 Satz 1 und Satz 2"

/-- Verdict from the four § 5a Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (epidemicSituationNational listedProfession competenceSelfResponsible
    physicianTreatmentNotCompelled : Bool) : StatutoryVerdict :=
  if epidemicSituationNational then
    (if listedProfession && competenceSelfResponsible && physicianTreatmentNotCompelled
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.IfsgS5a.Export
