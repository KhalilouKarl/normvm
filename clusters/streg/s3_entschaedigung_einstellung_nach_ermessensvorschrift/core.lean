import NormVM.DeonticCore

-- StrEG § 3 Satz 1 (Entschädigung bei Einstellung nach Ermessensvorschrift): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StregS3

open NormVM.DeonticCore

/-- The three elements of StrEG § 3 Satz 1 as Boolean facts about one case. -/
structure StregS3Facts where
  /-- Trigger: Verfahren nach einer Vorschrift eingestellt, die dies nach dem Ermessen des Gerichts
      oder der Staatsanwaltschaft zuläßt. -/
  verfahrenNachErmessensvorschriftEingestellt : Bool
  /-- Die Strafverfolgungsmaßnahme ist eine der in § 2 genannten. -/
  massnahmeInPar2Genannt : Bool
  /-- Die Gewährung entspricht nach den Umständen des Falles der Billigkeit. -/
  billigkeitEntspricht : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three elements hold;
    otherwise Negated. -/
def stregS3Verdict (f : StregS3Facts) : StatutoryVerdict :=
  if f.verfahrenNachErmessensvorschriftEingestellt then
    (if f.massnahmeInPar2Genannt && f.billigkeitEntspricht
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No discretionary discontinuation: the rule is not engaged. -/
def factsSilent : StregS3Facts :=
  { verfahrenNachErmessensvorschriftEingestellt := false, massnahmeInPar2Genannt := false,
    billigkeitEntspricht := false }

/-- Discontinuation engaged, but the measure is not one named in § 2. -/
def factsNoMassnahme : StregS3Facts :=
  { verfahrenNachErmessensvorschriftEingestellt := true, massnahmeInPar2Genannt := false,
    billigkeitEntspricht := true }

/-- Discontinuation engaged, measure named in § 2, and equity holds: all elements met. -/
def factsHolds : StregS3Facts :=
  { verfahrenNachErmessensvorschriftEingestellt := true, massnahmeInPar2Genannt := true,
    billigkeitEntspricht := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : stregS3Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the measure is not named in § 2. -/
theorem negated_witness : stregS3Verdict factsNoMassnahme = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three elements met. -/
theorem holds_witness : stregS3Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the equity element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    stregS3Verdict factsHolds = StatutoryVerdict.holds ∧
    stregS3Verdict { factsHolds with billigkeitEntspricht := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element, including the equity element. -/
theorem holds_requires_all_elements (f : StregS3Facts)
    (h : stregS3Verdict f = StatutoryVerdict.holds) :
    f.verfahrenNachErmessensvorschriftEingestellt = true ∧ f.massnahmeInPar2Genannt = true ∧
    f.billigkeitEntspricht = true := by
  cases f with
  | mk t m b =>
    cases t <;> cases m <;> cases b <;> revert h <;> decide

end NormVM.Clusters.StregS3
