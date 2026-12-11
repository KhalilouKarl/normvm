import NormVM.DeonticCore

-- SGG § 144 Abs. 1 (Berufungszulassung, Wertgrenzen): formal definition of the leave requirement.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS144

open NormVM.DeonticCore

/-- Elements of SGG § 144 Abs. 1 as facts about one appeal against a Sozialgericht judgment. -/
structure Section144Facts where
  /-- E1: Berufung gegen ein Urteil des Sozialgerichts (Trigger). -/
  sozialgerichtUrteil : Bool
  /-- E2: Klage betrifft Geld-, Dienst- oder Sachleistung oder einen hierauf gerichteten Verwaltungsakt (Nr. 1). -/
  geldDienstSachKlage : Bool
  /-- E3: Erstattungsstreitigkeit zwischen juristischen Personen des öffentlichen Rechts oder Behörden (Nr. 2). -/
  erstattungsstreitPublic : Bool
  /-- E4: Wert des Beschwerdegegenstandes in Euro-Cent. -/
  beschwerdeCents : Int
  /-- E5: wiederkehrende oder laufende Leistungen für mehr als ein Jahr (Ausnahmesatz). -/
  wiederkehrendUeberEinJahr : Bool
  deriving DecidableEq, Repr

/-- The Boolean combination the text requires for the leave requirement to apply:
    trigger, (Nr. 1 with value at most 750 Euro) or (Nr. 2 with value at most 10.000 Euro),
    and not the recurring-benefit exception. Exception checked first. -/
def holdsCond (f : Section144Facts) : Bool :=
  (!f.wiederkehrendUeberEinJahr && f.sozialgerichtUrteil) &&
    ((f.geldDienstSachKlage && decide (f.beschwerdeCents ≤ 75000)) ||
      (f.erstattungsstreitPublic && decide (f.beschwerdeCents ≤ 1000000)))

/-- Three-valued § 144 Abs. 1 verdict. Silent when the appeal is not against a Sozialgericht judgment;
    Holds when the leave requirement applies; otherwise Negated. -/
def section144Verdict (f : Section144Facts) : StatutoryVerdict :=
  if f.sozialgerichtUrteil then
    (if holdsCond f then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No appeal against a Sozialgericht judgment: § 144 Abs. 1 is not engaged. -/
def factsSilent : Section144Facts :=
  { sozialgerichtUrteil := false, geldDienstSachKlage := false, erstattungsstreitPublic := false,
    beschwerdeCents := 0, wiederkehrendUeberEinJahr := false }

/-- Money claim exactly at 750 Euro (75000 Cent), no exception: leave required. -/
def factsHolds : Section144Facts :=
  { sozialgerichtUrteil := true, geldDienstSachKlage := true, erstattungsstreitPublic := false,
    beschwerdeCents := 75000, wiederkehrendUeberEinJahr := false }

/-- Same claim one cent above the threshold: leave not required. -/
def factsNegated : Section144Facts :=
  { sozialgerichtUrteil := true, geldDienstSachKlage := true, erstattungsstreitPublic := false,
    beschwerdeCents := 75001, wiederkehrendUeberEinJahr := false }

/-- Money claim of 10 Euro under the recurring-benefit exception: leave not required. -/
def factsExceptionNegated : Section144Facts :=
  { sozialgerichtUrteil := true, geldDienstSachKlage := true, erstattungsstreitPublic := false,
    beschwerdeCents := 1000, wiederkehrendUeberEinJahr := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section144Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: value one cent above the Nr. 1 threshold. -/
theorem negated_witness : section144Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Negated witness: recurring-benefit exception applies. -/
theorem exception_negated_witness :
    section144Verdict factsExceptionNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: value exactly at the Nr. 1 threshold. -/
theorem holds_witness : section144Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at the Nr. 1 threshold: 75000 Cent (Holds) versus 75001 Cent (Negated),
    the value rising by exactly one cent. -/
theorem boundary_witness :
    factsHolds.beschwerdeCents = 75000 ∧ factsNegated.beschwerdeCents = 75001 ∧
    section144Verdict factsHolds = StatutoryVerdict.holds ∧
    section144Verdict factsNegated = StatutoryVerdict.negated ∧
    factsNegated.beschwerdeCents = factsHolds.beschwerdeCents + 1 := by
  decide

/-- Holds forces the trigger and the absence of the recurring-benefit exception. -/
theorem holds_requires_trigger_and_no_exception (f : Section144Facts)
    (h : section144Verdict f = StatutoryVerdict.holds) :
    f.sozialgerichtUrteil = true ∧ f.wiederkehrendUeberEinJahr = false := by
  cases f with
  | mk sg g e c a =>
    cases sg <;> cases a <;>
      first
      | exact ⟨rfl, rfl⟩
      | (change StatutoryVerdict.silent = StatutoryVerdict.holds at h; cases h)
      | (change StatutoryVerdict.negated = StatutoryVerdict.holds at h; cases h)

end NormVM.Clusters.SggS144
