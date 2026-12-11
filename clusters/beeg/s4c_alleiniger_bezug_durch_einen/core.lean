import NormVM.DeonticCore

-- BEEG § 4c Abs. 1 Satz 1 (zusaetzlicher Bezug der Partnermonate durch einen Elternteil): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BeegS4c

open NormVM.DeonticCore

/-- Conditions of BEEG § 4c Abs. 1 Satz 1 as Boolean facts about one parent. -/
structure Section4cFacts where
  /-- Trigger: das Einkommen aus Erwerbstaetigkeit ist fuer zwei Lebensmonate gemindert. -/
  incomeReduced : Bool
  /-- Nr. 1: Entlastungsbetrag fuer Alleinerziehende, anderer Elternteil lebt nicht im Haushalt. -/
  alleinerziehendNr1 : Bool
  /-- Nr. 2: Gefaehrdung des Kindeswohls durch Betreuung durch den anderen Elternteil. -/
  kindeswohlGefaehrdungNr2 : Bool
  /-- Nr. 3: Betreuung durch den anderen Elternteil ist unmoeglich. -/
  betreuungUnmoeglichNr3 : Bool
  deriving DecidableEq, Repr

/-- Silent when the income is not reduced; Holds when at least one of Nr. 1 to 3 holds;
    otherwise Negated. -/
def section4cVerdict (f : Section4cFacts) : StatutoryVerdict :=
  if f.incomeReduced then
    (if f.alleinerziehendNr1 || f.kindeswohlGefaehrdungNr2 || f.betreuungUnmoeglichNr3
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger absent: § 4c Abs. 1 is not engaged. -/
def factsSilent : Section4cFacts :=
  { incomeReduced := false, alleinerziehendNr1 := false, kindeswohlGefaehrdungNr2 := false,
    betreuungUnmoeglichNr3 := false }

/-- Income reduced and Nr. 1 holds (one alternative suffices). -/
def factsHolds : Section4cFacts :=
  { incomeReduced := true, alleinerziehendNr1 := true, kindeswohlGefaehrdungNr2 := false,
    betreuungUnmoeglichNr3 := false }

/-- Income reduced, no alternative of Nr. 1 to 3 holds. Differs from factsHolds in one element. -/
def factsNoAlternative : Section4cFacts :=
  { incomeReduced := true, alleinerziehendNr1 := false, kindeswohlGefaehrdungNr2 := false,
    betreuungUnmoeglichNr3 := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section4cVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section4cVerdict factsNoAlternative = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section4cVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Nr. 1 from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section4cVerdict factsHolds = StatutoryVerdict.holds ∧
    section4cVerdict factsNoAlternative = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the alternatives Nr. 1 to 3. -/
theorem holds_requires_all_elements (f : Section4cFacts)
    (h : section4cVerdict f = StatutoryVerdict.holds) :
    f.incomeReduced = true ∧
    (f.alleinerziehendNr1 = true ∨ f.kindeswohlGefaehrdungNr2 = true ∨
     f.betreuungUnmoeglichNr3 = true) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_income_reduction (f : Section4cFacts)
    (h : section4cVerdict f = StatutoryVerdict.silent) :
    f.incomeReduced = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.BeegS4c
