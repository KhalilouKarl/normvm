import NormVM.DeonticCore

-- BauNVO § 23 Abs. 5 Satz 1 (Nebenanlagen auf nicht überbaubaren Grundstücksflächen): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BaunvoS23

open NormVM.DeonticCore

/-- The three condition elements of BauNVO § 23 Abs. 5 Satz 1 as Boolean facts about one case. -/
structure BaunvoS23Facts where
  /-- Trigger: Wenn im Bebauungsplan nichts anderes festgesetzt ist. -/
  bebauungsplanOhneAbweichung : Bool
  /-- Es handelt sich um Nebenanlagen im Sinne des § 14. -/
  nebenanlageImSinneDesS14 : Bool
  /-- Die Nebenanlage befindet sich auf den nicht überbaubaren Grundstücksflächen. -/
  nichtUeberbaubareFlaeche : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three conditions hold;
    otherwise Negated. -/
def baunvoS23Verdict (f : BaunvoS23Facts) : StatutoryVerdict :=
  if f.bebauungsplanOhneAbweichung then
    (if f.nebenanlageImSinneDesS14 && f.nichtUeberbaubareFlaeche
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Development plan sets something else: the rule is not engaged. -/
def factsSilent : BaunvoS23Facts :=
  { bebauungsplanOhneAbweichung := false, nebenanlageImSinneDesS14 := false,
    nichtUeberbaubareFlaeche := false }

/-- Development plan silent on the point, structure is an ancillary structure, but it stands on the buildable area. -/
def factsNoLocation : BaunvoS23Facts :=
  { bebauungsplanOhneAbweichung := true, nebenanlageImSinneDesS14 := true,
    nichtUeberbaubareFlaeche := false }

/-- Development plan silent, ancillary structure, on the non-buildable plot area: all conditions met. -/
def factsHolds : BaunvoS23Facts :=
  { bebauungsplanOhneAbweichung := true, nebenanlageImSinneDesS14 := true,
    nichtUeberbaubareFlaeche := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : baunvoS23Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: location condition missing. -/
theorem negated_witness : baunvoS23Verdict factsNoLocation = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : baunvoS23Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the ancillary-structure element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    baunvoS23Verdict factsHolds = StatutoryVerdict.holds ∧
    baunvoS23Verdict { factsHolds with nebenanlageImSinneDesS14 := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element. -/
theorem holds_requires_all_elements (f : BaunvoS23Facts)
    (h : baunvoS23Verdict f = StatutoryVerdict.holds) :
    f.bebauungsplanOhneAbweichung = true ∧ f.nebenanlageImSinneDesS14 = true ∧
    f.nichtUeberbaubareFlaeche = true := by
  cases f with
  | mk t n u =>
    cases t <;> cases n <;> cases u <;> revert h <;> decide

end NormVM.Clusters.BaunvoS23
