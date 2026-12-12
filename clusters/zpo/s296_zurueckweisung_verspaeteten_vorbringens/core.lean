import NormVM.DeonticCore

-- ZPO § 296 Abs. 2 (Zurückweisung verspäteten Vorbringens): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS296

open NormVM.DeonticCore

/-- Conditions of ZPO § 296 Abs. 2 as Boolean facts about one means of attack or defence. -/
structure Section296Facts where
  /-- Trigger: Angriffs- oder Verteidigungsmittel entgegen § 282 Abs. 1 nicht rechtzeitig vorgebracht
      oder entgegen § 282 Abs. 2 nicht rechtzeitig mitgeteilt. -/
  lateUnder282 : Bool
  /-- Die Zulassung würde nach der freien Überzeugung des Gerichts die Erledigung des Rechtsstreits verzögern. -/
  delaysProceedings : Bool
  /-- Die Verspätung beruht auf grober Nachlässigkeit. -/
  grossNegligence : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the means was not submitted or notified late;
    Holds only when the delay and the gross negligence both hold;
    otherwise Negated. -/
def section296Verdict (f : Section296Facts) : StatutoryVerdict :=
  if f.lateUnder282 then
    (if f.delaysProceedings && f.grossNegligence
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No late means of attack or defence: § 296 Abs. 2 is not engaged. -/
def factsSilent : Section296Facts :=
  { lateUnder282 := false, delaysProceedings := false, grossNegligence := false }

/-- Late means that would delay the proceedings, with gross negligence (all conditions met). -/
def factsHolds : Section296Facts :=
  { lateUnder282 := true, delaysProceedings := true, grossNegligence := true }

/-- Same as factsHolds, but the delay element fails. -/
def factsNoDelay : Section296Facts :=
  { lateUnder282 := true, delaysProceedings := false, grossNegligence := true }

/-- Late means, no delay and no gross negligence (several conditions failing). -/
def factsMultiFail : Section296Facts :=
  { lateUnder282 := true, delaysProceedings := false, grossNegligence := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section296Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section296Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section296Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the gross negligence element from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section296Verdict factsHolds = StatutoryVerdict.holds ∧
    section296Verdict { factsHolds with grossNegligence := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the delay and the gross negligence. -/
theorem holds_requires_all_elements (f : Section296Facts)
    (h : section296Verdict f = StatutoryVerdict.holds) :
    f.lateUnder282 = true ∧ f.delaysProceedings = true ∧ f.grossNegligence = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the means was not submitted or notified late. -/
theorem silent_requires_no_late_means (f : Section296Facts)
    (h : section296Verdict f = StatutoryVerdict.silent) :
    f.lateUnder282 = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS296
