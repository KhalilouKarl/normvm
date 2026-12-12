import NormVM.DeonticCore

-- SGG § 91 Abs. 1 (Fristwahrung bei Eingang an anderer Stelle): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS91

open NormVM.DeonticCore

/-- The three condition elements of SGG § 91 Abs. 1 as Boolean facts about one case. -/
structure Sgg91Facts where
  /-- Trigger: die Klageschrift ist statt bei dem zuständigen Gericht der Sozialgerichtsbarkeit eingegangen. -/
  klageschriftStattGericht : Bool
  /-- Der Eingang erfolgte bei einer in Abs. 1 genannten Stelle (andere inländische Behörde,
      Versicherungsträger, deutsche Konsularbehörde, bei Seeleuten deutsches Seemannsamt im Ausland). -/
  eingangBeiGenannterStelle : Bool
  /-- Die Klageschrift ist innerhalb der Frist eingegangen. -/
  innerhalbDerFrist : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three conditions hold;
    otherwise Negated. -/
def sgg91Verdict (f : Sgg91Facts) : StatutoryVerdict :=
  if f.klageschriftStattGericht then
    (if f.eingangBeiGenannterStelle && f.innerhalbDerFrist
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No alternative filing: the rule is not engaged. -/
def factsSilent : Sgg91Facts :=
  { klageschriftStattGericht := false, eingangBeiGenannterStelle := false,
    innerhalbDerFrist := false }

/-- Filed at a listed body, but outside the deadline. -/
def factsLate : Sgg91Facts :=
  { klageschriftStattGericht := true, eingangBeiGenannterStelle := true,
    innerhalbDerFrist := false }

/-- Filed at a listed body within the deadline: all conditions met. -/
def factsHolds : Sgg91Facts :=
  { klageschriftStattGericht := true, eingangBeiGenannterStelle := true,
    innerhalbDerFrist := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg91Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: filed outside the deadline. -/
theorem negated_witness : sgg91Verdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : sgg91Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the deadline element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgg91Verdict factsHolds = StatutoryVerdict.holds ∧
    sgg91Verdict { factsHolds with innerhalbDerFrist := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element, including the deadline condition. -/
theorem holds_requires_all_elements (f : Sgg91Facts)
    (h : sgg91Verdict f = StatutoryVerdict.holds) :
    f.klageschriftStattGericht = true ∧ f.eingangBeiGenannterStelle = true ∧
    f.innerhalbDerFrist = true := by
  cases f with
  | mk k e i =>
    cases k <;> cases e <;> cases i <;> revert h <;> decide

end NormVM.Clusters.SggS91
