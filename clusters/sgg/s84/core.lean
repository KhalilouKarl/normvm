import NormVM.DeonticCore

-- SGG § 84 Abs. 1 Satz 1 (Widerspruchsfrist und Form): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS84

open NormVM.DeonticCore

/-- The three condition elements of SGG § 84 Abs. 1 as Boolean facts about one case. -/
structure Sgg84Facts where
  /-- Trigger: der Verwaltungsakt wurde dem Beschwerten bekanntgegeben. -/
  verwaltungsaktBekanntgegeben : Bool
  /-- Der Widerspruch ist innerhalb der Frist eingelegt (ein Monat; drei Monate bei Bekanntgabe im Ausland). -/
  innerhalbDerFrist : Bool
  /-- Der Widerspruch ist in einer der genannten Formen eingelegt
      (schriftlich, elektronisch, schriftformersetzend oder zur Niederschrift). -/
  formZulaessig : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all conditions hold;
    otherwise Negated. -/
def sgg84Verdict (f : Sgg84Facts) : StatutoryVerdict :=
  if f.verwaltungsaktBekanntgegeben then
    (if f.innerhalbDerFrist && f.formZulaessig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No announcement of an Verwaltungsakt: the rule is not engaged. -/
def factsSilent : Sgg84Facts :=
  { verwaltungsaktBekanntgegeben := false, innerhalbDerFrist := false,
    formZulaessig := false }

/-- Announced, but the objection is filed after the period. -/
def factsLate : Sgg84Facts :=
  { verwaltungsaktBekanntgegeben := true, innerhalbDerFrist := false,
    formZulaessig := true }

/-- Announced, objection within the period and in an admissible form: all conditions met. -/
def factsHolds : Sgg84Facts :=
  { verwaltungsaktBekanntgegeben := true, innerhalbDerFrist := true,
    formZulaessig := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg84Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the period is not kept. -/
theorem negated_witness : sgg84Verdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions met. -/
theorem holds_witness : sgg84Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the period element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgg84Verdict factsHolds = StatutoryVerdict.holds ∧
    sgg84Verdict { factsHolds with innerhalbDerFrist := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element, including the period and the form condition. -/
theorem holds_requires_all_elements (f : Sgg84Facts)
    (h : sgg84Verdict f = StatutoryVerdict.holds) :
    f.verwaltungsaktBekanntgegeben = true ∧ f.innerhalbDerFrist = true ∧
    f.formZulaessig = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.SggS84
