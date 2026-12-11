import NormVM.DeonticCore

-- IfSG § 28 Abs. 1 Satz 1 (Schutzmaßnahmen): formal condition test for the protective-measure rule.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.IfsgS28

open NormVM.DeonticCore

/-- The three condition elements of IfSG § 28 Abs. 1 Satz 1 as Boolean facts about one case. -/
structure Ifsg28Facts where
  /-- Trigger: Kranke, Krankheitsverdächtige, Ansteckungsverdächtige oder Ausscheider festgestellt
      (oder ein Verstorbener war krank, krankheitsverdächtig oder Ausscheider). -/
  krankheitsfallFestgestellt : Bool
  /-- Die handelnde Stelle ist die zuständige Behörde. -/
  zustaendigeBehoerde : Bool
  /-- Die Maßnahme ist soweit und solange zur Verhinderung der Verbreitung übertragbarer Krankheiten erforderlich. -/
  verhinderungErforderlich : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three conditions hold;
    otherwise Negated. -/
def ifsg28Verdict (f : Ifsg28Facts) : StatutoryVerdict :=
  if f.krankheitsfallFestgestellt then
    (if f.zustaendigeBehoerde && f.verhinderungErforderlich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No case identified: the rule is not engaged. -/
def factsSilent : Ifsg28Facts :=
  { krankheitsfallFestgestellt := false, zustaendigeBehoerde := false,
    verhinderungErforderlich := false }

/-- Case identified, but the acting body is not the competent authority. -/
def factsNoCompetence : Ifsg28Facts :=
  { krankheitsfallFestgestellt := true, zustaendigeBehoerde := false,
    verhinderungErforderlich := true }

/-- Case identified, competent authority, measure necessary: all conditions met. -/
def factsHolds : Ifsg28Facts :=
  { krankheitsfallFestgestellt := true, zustaendigeBehoerde := true,
    verhinderungErforderlich := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : ifsg28Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: competence missing. -/
theorem negated_witness : ifsg28Verdict factsNoCompetence = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : ifsg28Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the competence element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    ifsg28Verdict factsHolds = StatutoryVerdict.holds ∧
    ifsg28Verdict { factsHolds with zustaendigeBehoerde := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element, including the necessity condition. -/
theorem holds_requires_all_elements (f : Ifsg28Facts)
    (h : ifsg28Verdict f = StatutoryVerdict.holds) :
    f.krankheitsfallFestgestellt = true ∧ f.zustaendigeBehoerde = true ∧
    f.verhinderungErforderlich = true := by
  cases f with
  | mk k z v =>
    cases k <;> cases z <;> cases v <;> revert h <;> decide

end NormVM.Clusters.IfsgS28
