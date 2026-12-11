import NormVM.DeonticCore

-- SGB XI § 56 Abs. 4 (Beitragsfreiheit bei stationärer Pflege): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.Sgb11S56

open NormVM.DeonticCore

/-- The four elements of SGB XI § 56 Abs. 4 as Boolean facts about one case. -/
structure Sgb11S56Facts where
  /-- Trigger: Mitglied befindet sich auf nicht absehbare Dauer in stationärer Pflege. -/
  stationaerGepflegtUnabsehbar : Bool
  /-- Beitragsfreiheit wird auf Antrag beantragt. -/
  antragGestellt : Bool
  /-- Mitglied erhält bereits Leistungen bei Pflegebedürftigkeit nach einer der in Abs. 4 genannten Vorschriften. -/
  pflegeleistungenBezogen : Bool
  /-- Mitglied hat Familienangehörige, für die eine Versicherung nach § 25 besteht (in holds verneint). -/
  familienangehoerigeMitVersicherung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when the trigger, the application
    and the care benefits hold and no family member is insured under § 25; otherwise Negated. -/
def sgb11S56Verdict (f : Sgb11S56Facts) : StatutoryVerdict :=
  if f.stationaerGepflegtUnabsehbar then
    (if f.antragGestellt && f.pflegeleistungenBezogen && not f.familienangehoerigeMitVersicherung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No case identified: the rule is not engaged. -/
def factsSilent : Sgb11S56Facts :=
  { stationaerGepflegtUnabsehbar := false, antragGestellt := false,
    pflegeleistungenBezogen := false, familienangehoerigeMitVersicherung := false }

/-- Trigger present, but no application has been made. -/
def factsNoAntrag : Sgb11S56Facts :=
  { stationaerGepflegtUnabsehbar := true, antragGestellt := false,
    pflegeleistungenBezogen := true, familienangehoerigeMitVersicherung := false }

/-- Trigger, application and care benefits present, no family member insured under § 25: all conditions met. -/
def factsHolds : Sgb11S56Facts :=
  { stationaerGepflegtUnabsehbar := true, antragGestellt := true,
    pflegeleistungenBezogen := true, familienangehoerigeMitVersicherung := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgb11S56Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: application missing. -/
theorem negated_witness : sgb11S56Verdict factsNoAntrag = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions met. -/
theorem holds_witness : sgb11S56Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the application element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgb11S56Verdict factsHolds = StatutoryVerdict.holds ∧
    sgb11S56Verdict { factsHolds with antragGestellt := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element: the trigger, the application and the care benefits hold,
    and no family member is insured under § 25. -/
theorem holds_requires_all_elements (f : Sgb11S56Facts)
    (h : sgb11S56Verdict f = StatutoryVerdict.holds) :
    f.stationaerGepflegtUnabsehbar = true ∧ f.antragGestellt = true ∧
    f.pflegeleistungenBezogen = true ∧ f.familienangehoerigeMitVersicherung = false := by
  cases f with
  | mk s a p q =>
    cases s <;> cases a <;> cases p <;> cases q <;> revert h <;> decide

end NormVM.Clusters.Sgb11S56
