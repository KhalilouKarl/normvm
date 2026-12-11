import NormVM.DeonticCore

-- BauNVO § 6 Absatz 2 Nummer 8 (Vergnügungsstätten in Mischgebieten): formal conditions only.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BaunvoS6

open NormVM.DeonticCore

/-- The three conditions of BauNVO § 6 Absatz 2 Nummer 8 as Boolean facts about one use. -/
structure Section6Facts where
  /-- E1: Vergnügungsstätte im Sinne des § 4a Absatz 3 Nummer 2. -/
  entertainmentVenue : Bool
  /-- E2: Lage in den Teilen des Gebiets. -/
  inPartOfArea : Bool
  /-- E3: dieser Teil ist überwiegend durch gewerbliche Nutzungen geprägt. -/
  partPredominantlyCommercial : Bool
  deriving DecidableEq, Repr

/-- Number of the three conditions that hold (0 to 3). -/
def Section6Facts.satisfiedCount (f : Section6Facts) : Nat :=
  cond f.entertainmentVenue 1 0 + cond f.inPartOfArea 1 0 + cond f.partPredominantlyCommercial 1 0

/-- Three-valued verdict. Silent when E1 fails; Holds only when E1 to E3 all hold; otherwise Negated. -/
def section6Verdict (f : Section6Facts) : StatutoryVerdict :=
  if f.entertainmentVenue then
    (if f.inPartOfArea && f.partPredominantlyCommercial
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No entertainment venue: the subsection is not engaged. -/
def factsSilent : Section6Facts :=
  { entertainmentVenue := false, inPartOfArea := false, partPredominantlyCommercial := false }

/-- Venue located in a part of the area that is not predominantly commercial (2 of 3). -/
def factsNotCommercial : Section6Facts :=
  { entertainmentVenue := true, inPartOfArea := true, partPredominantlyCommercial := false }

/-- Venue in a predominantly commercial part of the area (3 of 3). -/
def factsPermitted : Section6Facts :=
  { entertainmentVenue := true, inPartOfArea := true, partPredominantlyCommercial := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section6Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section6Verdict factsNotCommercial = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section6Verdict factsPermitted = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 2 versus 3 satisfied conditions:
    the predominantly-commercial condition flips Negated to Holds. -/
theorem boundary_witness :
    factsNotCommercial.satisfiedCount = 2 ∧ factsPermitted.satisfiedCount = 3 ∧
    section6Verdict factsNotCommercial = StatutoryVerdict.negated ∧
    section6Verdict factsPermitted = StatutoryVerdict.holds ∧
    factsPermitted.satisfiedCount = factsNotCommercial.satisfiedCount + 1 := by
  decide

/-- Holds forces every condition E1 to E3. -/
theorem holds_requires_all_elements (f : Section6Facts)
    (h : section6Verdict f = StatutoryVerdict.holds) :
    f.entertainmentVenue = true ∧ f.inPartOfArea = true ∧
    f.partPredominantlyCommercial = true := by
  cases f with
  | mk e m p =>
    cases e <;> cases m <;> cases p <;> revert h <;> decide

/-- Silent is reached only when E1 fails. -/
theorem silent_requires_no_venue (f : Section6Facts)
    (h : section6Verdict f = StatutoryVerdict.silent) :
    f.entertainmentVenue = false := by
  cases f with
  | mk e m p =>
    cases e <;> cases m <;> cases p <;> revert h <;> decide

end NormVM.Clusters.BaunvoS6
