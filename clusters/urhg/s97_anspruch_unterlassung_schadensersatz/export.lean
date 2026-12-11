import NormVM.DeonticCore

-- Public verified interface for the UrhG § 97 Abs. 1 injunction cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.UrhgS97.Export

open NormVM.DeonticCore

def clusterId : String := "urhg_s97_anspruch_unterlassung_schadensersatz"
def statutoryCitation : String := "UrhG § 97 Abs. 1 Satz 1 und 2"

/-- Verdict from the four elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (unlawfulInfringement injuredPartyClaimant repetitionDanger
    firstThreatenedInfringement : Bool) : StatutoryVerdict :=
  if unlawfulInfringement then
    (if injuredPartyClaimant && (repetitionDanger || firstThreatenedInfringement)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.UrhgS97.Export
