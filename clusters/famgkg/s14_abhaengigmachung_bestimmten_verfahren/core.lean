import NormVM.DeonticCore

-- FamGKG § 14 Abs. 1 Satz 1 (Abhängigmachung der Zustellung): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamgkgS14

open NormVM.DeonticCore

/-- The three elements of FamGKG § 14 Abs. 1 Satz 1 as Boolean facts about one case. -/
structure Famgkg14Facts where
  /-- Trigger: In Ehesachen und selbständigen Familienstreitsachen. -/
  ehesacheOderFamilienstreitsache : Bool
  /-- Ausnahme nach Abs. 2 (Widerantrag, einstweilige Anordnung, Arrest, Europäischer Beschluss zur vorläufigen Kontenpfändung). -/
  ausnahmeNachAbsatz2 : Bool
  /-- Die Gebühr für das Verfahren im Allgemeinen ist noch nicht gezahlt. -/
  gebuehrNochNichtGezahlt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when the exception is absent
    and the fee is still unpaid; otherwise Negated. -/
def famgkg14Verdict (f : Famgkg14Facts) : StatutoryVerdict :=
  if f.ehesacheOderFamilienstreitsache then
    (if !f.ausnahmeNachAbsatz2 && f.gebuehrNochNichtGezahlt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not engaged: no marriage case or independent family dispute. -/
def factsSilent : Famgkg14Facts :=
  { ehesacheOderFamilienstreitsache := false, ausnahmeNachAbsatz2 := true,
    gebuehrNochNichtGezahlt := false }

/-- Engaged, but the fee is already paid. -/
def factsFeePaid : Famgkg14Facts :=
  { ehesacheOderFamilienstreitsache := true, ausnahmeNachAbsatz2 := false,
    gebuehrNochNichtGezahlt := false }

/-- Engaged, fee unpaid, no Abs. 2 exception: all conditions met. -/
def factsHolds : Famgkg14Facts :=
  { ehesacheOderFamilienstreitsache := true, ausnahmeNachAbsatz2 := false,
    gebuehrNochNichtGezahlt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : famgkg14Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: fee already paid. -/
theorem negated_witness : famgkg14Verdict factsFeePaid = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : famgkg14Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: setting only the Abs. 2 exception element from false to true flips Holds to Negated. -/
theorem boundary_witness :
    famgkg14Verdict factsHolds = StatutoryVerdict.holds ∧
    famgkg14Verdict { factsHolds with ausnahmeNachAbsatz2 := true } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition: trigger present, no Abs. 2 exception, fee unpaid. -/
theorem holds_requires_all_elements (f : Famgkg14Facts)
    (h : famgkg14Verdict f = StatutoryVerdict.holds) :
    f.ehesacheOderFamilienstreitsache = true ∧ f.ausnahmeNachAbsatz2 = false ∧
    f.gebuehrNochNichtGezahlt = true := by
  cases f with
  | mk t a g =>
    cases t <;> cases a <;> cases g <;> revert h <;> decide

end NormVM.Clusters.FamgkgS14
