import NormVM.DeonticCore

-- SGB XI § 26a Abs. 1 (Beitrittsrecht): formal condition test for the Beitrittsrecht rule.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.Sgb11S26a

open NormVM.DeonticCore

/-- The five elements of SGB XI § 26a Abs. 1 as Boolean facts about one case. -/
structure Sgb11S26aFacts where
  /-- Trigger: Personen mit Wohnsitz im Inland. -/
  wohnsitzImInland : Bool
  /-- Nicht pflegeversichert, weil am 1. Januar 1995 trotz Wohnsitz im Inland kein Tatbestand der
      Versicherungspflicht oder Mitversicherung erfüllt war. -/
  nichtPflegeversichert1995 : Bool
  /-- Ausschluss: laufende Hilfe zum Lebensunterhalt nach dem Zwölften Buch wird bezogen. -/
  laufendeHilfeLebensunterhalt : Bool
  /-- Ausschluss: die Person ist nicht selbst in der Lage, einen Beitrag zu zahlen. -/
  nichtSelbstBeitragsfaehig : Bool
  /-- Der Beitritt ist bis zum 30. Juni 2002 schriftlich zu erklären. -/
  beitrittFrist30Juni2002 : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when the trigger holds, both
    conditions hold and neither exclusion applies; otherwise Negated. -/
def sgb11S26aVerdict (f : Sgb11S26aFacts) : StatutoryVerdict :=
  if f.wohnsitzImInland then
    (if f.nichtPflegeversichert1995 && !f.laufendeHilfeLebensunterhalt
        && !f.nichtSelbstBeitragsfaehig && f.beitrittFrist30Juni2002
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No residence in Germany: the rule is not engaged. -/
def factsSilent : Sgb11S26aFacts :=
  { wohnsitzImInland := false, nichtPflegeversichert1995 := false,
    laufendeHilfeLebensunterhalt := false, nichtSelbstBeitragsfaehig := false,
    beitrittFrist30Juni2002 := false }

/-- Residence in Germany, all conditions met, no exclusion applies. -/
def factsHolds : Sgb11S26aFacts :=
  { wohnsitzImInland := true, nichtPflegeversichert1995 := true,
    laufendeHilfeLebensunterhalt := false, nichtSelbstBeitragsfaehig := false,
    beitrittFrist30Juni2002 := true }

/-- Same case, but the person receives ongoing assistance for living costs (Ausschluss). -/
def factsExcluded : Sgb11S26aFacts :=
  { factsHolds with laufendeHilfeLebensunterhalt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgb11S26aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the exclusion applies. -/
theorem negated_witness : sgb11S26aVerdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions met, no exclusion. -/
theorem holds_witness : sgb11S26aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the Ausschluss element from false to true flips Holds to Negated. -/
theorem boundary_witness :
    sgb11S26aVerdict factsHolds = StatutoryVerdict.holds ∧
    sgb11S26aVerdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the 1995 condition and the deadline, and excludes both Ausschlussgründe. -/
theorem holds_requires_all_elements (f : Sgb11S26aFacts)
    (h : sgb11S26aVerdict f = StatutoryVerdict.holds) :
    f.wohnsitzImInland = true ∧ f.nichtPflegeversichert1995 = true ∧
    f.laufendeHilfeLebensunterhalt = false ∧ f.nichtSelbstBeitragsfaehig = false ∧
    f.beitrittFrist30Juni2002 = true := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.Sgb11S26a
