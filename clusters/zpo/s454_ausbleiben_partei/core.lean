import NormVM.DeonticCore

-- ZPO § 454 Abs. 2 Satz 1 (Ausbleiben der Partei im Vernehmungstermin vor dem Prozessgericht): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS454

open NormVM.DeonticCore

/-- Conditions of ZPO § 454 Abs. 2 Satz 1 as Boolean facts about one examination hearing. -/
structure Section454Facts where
  /-- Trigger: der Termin zur Vernehmung oder Beeidigung der Partei war vor dem Prozessgericht bestimmt. -/
  hearingSetBeforeProzessgericht : Bool
  /-- Die Partei bleibt im Falle ihres Ausbleibens dem Termin fern. -/
  partyAbsent : Bool
  /-- Das Gericht erachtet die Anberaumung eines neuen Vernehmungstermins für geboten. -/
  newHearingDeemedNecessary : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the hearing was not set before the Prozessgericht;
    Holds only when the party is absent and the court does not deem a new hearing necessary;
    otherwise Negated. -/
def section454Verdict (f : Section454Facts) : StatutoryVerdict :=
  if f.hearingSetBeforeProzessgericht then
    (if f.partyAbsent && !f.newHearingDeemedNecessary
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Hearing not set before the Prozessgericht: Abs. 2 is not engaged. -/
def factsSilent : Section454Facts :=
  { hearingSetBeforeProzessgericht := false, partyAbsent := false, newHearingDeemedNecessary := false }

/-- Hearing before the Prozessgericht, party absent, no new hearing deemed necessary. -/
def factsHolds : Section454Facts :=
  { hearingSetBeforeProzessgericht := true, partyAbsent := true, newHearingDeemedNecessary := false }

/-- Same as factsHolds, but the court deems a new examination hearing necessary. -/
def factsNewHearing : Section454Facts :=
  { hearingSetBeforeProzessgericht := true, partyAbsent := true, newHearingDeemedNecessary := true }

/-- Hearing before the Prozessgericht, party not absent, and a new hearing deemed necessary. -/
def factsBothFail : Section454Facts :=
  { hearingSetBeforeProzessgericht := true, partyAbsent := false, newHearingDeemedNecessary := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section454Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section454Verdict factsBothFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section454Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the court-deemed-necessary element from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section454Verdict factsHolds = StatutoryVerdict.holds ∧
    section454Verdict factsNewHearing = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the party's absence, and the absence of a court-deemed-necessary new hearing. -/
theorem holds_requires_all_elements (f : Section454Facts)
    (h : section454Verdict f = StatutoryVerdict.holds) :
    f.hearingSetBeforeProzessgericht = true ∧ f.partyAbsent = true ∧
    f.newHearingDeemedNecessary = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the hearing was not set before the Prozessgericht. -/
theorem silent_requires_trigger (f : Section454Facts)
    (h : section454Verdict f = StatutoryVerdict.silent) :
    f.hearingSetBeforeProzessgericht = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS454
