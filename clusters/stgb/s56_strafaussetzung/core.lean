import NormVM.DeonticCore

-- StGB § 56 Abs. 1 (Strafaussetzung zur Bewährung): formal conditions and verdict.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StgbS56

open NormVM.DeonticCore

/-- The four Abs. 1 conditions as Boolean facts about one conviction. -/
structure Section56Facts where
  /-- Verurteilung zu Freiheitsstrafe (trigger). -/
  verurteilungFreiheitsstrafe : Bool
  /-- Freiheitsstrafe von nicht mehr als einem Jahr. -/
  hoechstensEinJahr : Bool
  /-- Erwartung: die Verurteilung dient dem Verurteilten zur Warnung. -/
  prognoseWarnung : Bool
  /-- Erwartung: künftig auch ohne Strafvollzug keine Straftaten mehr. -/
  prognoseKeineStraftaten : Bool
  deriving DecidableEq, Repr

/-- Three-valued Abs. 1 verdict. Silent when no imprisonment sentence is imposed;
    Holds only when all four conditions hold; otherwise Negated. -/
def section56Verdict (f : Section56Facts) : StatutoryVerdict :=
  if f.verurteilungFreiheitsstrafe then
    (if f.hoechstensEinJahr && f.prognoseWarnung && f.prognoseKeineStraftaten
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No imprisonment sentence: § 56 Abs. 1 is not engaged. -/
def factsSilent : Section56Facts :=
  { verurteilungFreiheitsstrafe := false, hoechstensEinJahr := false,
    prognoseWarnung := false, prognoseKeineStraftaten := false }

/-- Sentence of more than one year: the conditions of Abs. 1 are not met. -/
def factsOverOneYear : Section56Facts :=
  { verurteilungFreiheitsstrafe := true, hoechstensEinJahr := false,
    prognoseWarnung := true, prognoseKeineStraftaten := true }

/-- All four Abs. 1 conditions met. -/
def factsHolds : Section56Facts :=
  { verurteilungFreiheitsstrafe := true, hoechstensEinJahr := true,
    prognoseWarnung := true, prognoseKeineStraftaten := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section56Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a sentence above one year. -/
theorem negated_witness : section56Verdict factsOverOneYear = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section56Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary at the one-year condition: the same conviction flips from Holds to Negated
    when the sentence is no longer "nicht mehr als einem Jahr". -/
theorem boundary_witness :
    section56Verdict factsHolds = StatutoryVerdict.holds ∧
    section56Verdict factsOverOneYear = StatutoryVerdict.negated := by
  decide

/-- Holds forces every Abs. 1 condition, including the prognosis conditions. -/
theorem holds_requires_all_elements (f : Section56Facts)
    (h : section56Verdict f = StatutoryVerdict.holds) :
    f.verurteilungFreiheitsstrafe = true ∧ f.hoechstensEinJahr = true ∧
    f.prognoseWarnung = true ∧ f.prognoseKeineStraftaten = true := by
  cases f with
  | mk v j w k =>
    cases v <;> cases j <;> cases w <;> cases k <;> revert h <;> decide

/-- Silent is reached only when no imprisonment sentence is imposed. -/
theorem silent_requires_no_sentence (f : Section56Facts)
    (h : section56Verdict f = StatutoryVerdict.silent) :
    f.verurteilungFreiheitsstrafe = false := by
  cases f with
  | mk v j w k =>
    cases v <;> cases j <;> cases w <;> cases k <;> revert h <;> decide

end NormVM.Clusters.StgbS56
