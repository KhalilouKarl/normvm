import NormVM.DeonticCore

-- BAföG § 2 Abs. 5 Satz 1 (Ausbildungsabschnitt; Förderung nur bei Halbjahresdauer und voller
-- Inanspruchnahme). Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BafGS2

open NormVM.DeonticCore

/-- The three elements of § 2 Abs. 5 Satz 1 as Boolean facts about one training period. -/
structure Section2Facts where
  /-- Scope: Zeit an Ausbildungsstätten bis zu einem Abschluss oder Abbruch (Abs. 5 Satz 2). -/
  ausbildungsabschnitt : Bool
  /-- Nr. 1: der Ausbildungsabschnitt dauert mindestens ein Schul- oder Studienhalbjahr. -/
  mindestensEinHalbjahr : Bool
  /-- Nr. 2: die Ausbildung nimmt die Arbeitskraft im Allgemeinen voll in Anspruch. -/
  vollArbeitskraft : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the period is not an Ausbildungsabschnitt;
    Holds only when Nr. 1 and Nr. 2 both hold; otherwise Negated. -/
def section2Verdict (f : Section2Facts) : StatutoryVerdict :=
  if f.ausbildungsabschnitt then
    (if f.mindestensEinHalbjahr && f.vollArbeitskraft
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not an Ausbildungsabschnitt: § 2 Abs. 5 is not engaged. -/
def factsSilent : Section2Facts :=
  { ausbildungsabschnitt := false, mindestensEinHalbjahr := true, vollArbeitskraft := true }

/-- Half-year requirement missed, full time given: Negated. -/
def factsShort : Section2Facts :=
  { ausbildungsabschnitt := true, mindestensEinHalbjahr := false, vollArbeitskraft := true }

/-- Both conditions of Nr. 1 and Nr. 2 met inside an Ausbildungsabschnitt: Holds. -/
def factsFull : Section2Facts :=
  { ausbildungsabschnitt := true, mindestensEinHalbjahr := true, vollArbeitskraft := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section2Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section2Verdict factsShort = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section2Verdict factsFull = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the half-year element from true to false
    changes the verdict from Holds to Negated. -/
theorem boundary_witness :
    section2Verdict factsFull = StatutoryVerdict.holds ∧
    section2Verdict factsShort = StatutoryVerdict.negated ∧
    factsFull.vollArbeitskraft = factsShort.vollArbeitskraft ∧
    factsFull.ausbildungsabschnitt = factsShort.ausbildungsabschnitt := by
  decide

/-- Holds forces every element of § 2 Abs. 5 Satz 1, including the scope element. -/
theorem holds_requires_all_elements (f : Section2Facts)
    (h : section2Verdict f = StatutoryVerdict.holds) :
    f.ausbildungsabschnitt = true ∧ f.mindestensEinHalbjahr = true ∧
    f.vollArbeitskraft = true := by
  cases f with
  | mk a m v =>
    cases a <;> cases m <;> cases v <;> revert h <;> decide

/-- Silent is reached only when the period is not an Ausbildungsabschnitt. -/
theorem silent_requires_no_scope (f : Section2Facts)
    (h : section2Verdict f = StatutoryVerdict.silent) :
    f.ausbildungsabschnitt = false := by
  cases f with
  | mk a m v =>
    cases a <;> cases m <;> cases v <;> revert h <;> decide

end NormVM.Clusters.BafGS2
