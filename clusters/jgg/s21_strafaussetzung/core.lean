import NormVM.DeonticCore

-- JGG § 21 Abs. 1 Satz 1 (Strafaussetzung zur Bewährung bei Jugendstrafe): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.JggS21

open NormVM.DeonticCore

/-- The three condition elements of JGG § 21 Abs. 1 Satz 1 as Boolean facts about one case. -/
structure Jgg21Facts where
  /-- Trigger: Verurteilung zu einer Jugendstrafe. -/
  verurteilungJugendstrafe : Bool
  /-- Die Jugendstrafe beträgt nicht mehr als ein Jahr. -/
  strafeHoechstensEinJahr : Bool
  /-- Prognose: zu erwarten ist, dass der Jugendliche die Verurteilung als Warnung versteht und
      auch ohne Strafvollzug unter erzieherischer Einwirkung in der Bewährungszeit künftig
      einen rechtschaffenen Lebenswandel führen wird. -/
  prognoseRechtschaffenerLebenswandel : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all conditions hold;
    otherwise Negated. -/
def jgg21Verdict (f : Jgg21Facts) : StatutoryVerdict :=
  if f.verurteilungJugendstrafe then
    (if f.strafeHoechstensEinJahr && f.prognoseRechtschaffenerLebenswandel
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No conviction to a youth sentence: the rule is not engaged. -/
def factsSilent : Jgg21Facts :=
  { verurteilungJugendstrafe := false, strafeHoechstensEinJahr := false,
    prognoseRechtschaffenerLebenswandel := false }

/-- Conviction to a youth sentence, but the prognosis is not made. -/
def factsNoPrognose : Jgg21Facts :=
  { verurteilungJugendstrafe := true, strafeHoechstensEinJahr := false,
    prognoseRechtschaffenerLebenswandel := false }

/-- Conviction, sentence of at most one year, prognosis made: all conditions met. -/
def factsHolds : Jgg21Facts :=
  { verurteilungJugendstrafe := true, strafeHoechstensEinJahr := true,
    prognoseRechtschaffenerLebenswandel := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : jgg21Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: conditions missing. -/
theorem negated_witness : jgg21Verdict factsNoPrognose = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions met. -/
theorem holds_witness : jgg21Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the one-year element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    jgg21Verdict factsHolds = StatutoryVerdict.holds ∧
    jgg21Verdict { factsHolds with strafeHoechstensEinJahr := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element, including the prognosis element. -/
theorem holds_requires_all_elements (f : Jgg21Facts)
    (h : jgg21Verdict f = StatutoryVerdict.holds) :
    f.verurteilungJugendstrafe = true ∧ f.strafeHoechstensEinJahr = true ∧
    f.prognoseRechtschaffenerLebenswandel = true := by
  cases f with
  | mk v s p =>
    cases v <;> cases s <;> cases p <;> revert h <;> decide

end NormVM.Clusters.JggS21
