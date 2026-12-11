import NormVM.DeonticCore

-- ZVG § 45 Abs. 1 (Rechte bei der Feststellung des geringsten Gebots).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZvgS45

open NormVM.DeonticCore

/-- Conditions of ZVG § 45 Abs. 1 Satz 1 as Boolean facts about one right. -/
structure Section45Facts where
  /-- Trigger: ein Recht ist bei der Feststellung des geringsten Gebots betroffen. -/
  rightAtMinimumBid : Bool
  /-- Erste Alternative: aus dem Grundbuch ersichtlich zur Zeit der Eintragung des Versteigerungsvermerks. -/
  apparentInGrundbuch : Bool
  /-- Zweite Alternative: rechtzeitig angemeldet. -/
  timelyRegistered : Bool
  /-- Falls der Gläubiger widerspricht. -/
  creditorObjects : Bool
  /-- Glaubhaft gemacht. -/
  glaubhaftGemacht : Bool
  deriving DecidableEq, Repr

/-- Silent when no right is involved; Holds when the land-register alternative holds, or the
    registration alternative holds (registered in time, and glaubhaft gemacht where the creditor objects);
    otherwise Negated. -/
def section45Verdict (f : Section45Facts) : StatutoryVerdict :=
  if f.rightAtMinimumBid then
    (if f.apparentInGrundbuch || (f.timelyRegistered && (!f.creditorObjects || f.glaubhaftGemacht))
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No right involved: § 45 Abs. 1 is not engaged. -/
def factsSilent : Section45Facts :=
  { rightAtMinimumBid := false, apparentInGrundbuch := false, timelyRegistered := false,
    creditorObjects := false, glaubhaftGemacht := false }

/-- Right involved, registered in time, creditor objects, substantiated (Holds via registration). -/
def factsHolds : Section45Facts :=
  { rightAtMinimumBid := true, apparentInGrundbuch := false, timelyRegistered := true,
    creditorObjects := true, glaubhaftGemacht := true }

/-- Same as factsHolds, but the creditor objects and the right is not glaubhaft gemacht. -/
def factsBoundary : Section45Facts :=
  { rightAtMinimumBid := true, apparentInGrundbuch := false, timelyRegistered := true,
    creditorObjects := true, glaubhaftGemacht := false }

/-- Right involved, neither apparent from the land register nor registered in time. -/
def factsNegated : Section45Facts :=
  { rightAtMinimumBid := true, apparentInGrundbuch := false, timelyRegistered := false,
    creditorObjects := false, glaubhaftGemacht := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section45Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section45Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section45Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only glaubhaft gemacht from true to false turns Holds into Negated. -/
theorem boundary_witness :
    section45Verdict factsHolds = StatutoryVerdict.holds ∧
    section45Verdict factsBoundary = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger. -/
theorem holds_requires_trigger (f : Section45Facts)
    (h : section45Verdict f = StatutoryVerdict.holds) :
    f.rightAtMinimumBid = true := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Holds forces one of the two alternatives: apparent from the land register, or registered in time. -/
theorem holds_requires_grundbuch_or_registration (f : Section45Facts)
    (h : section45Verdict f = StatutoryVerdict.holds) :
    (f.apparentInGrundbuch = true ∨ f.timelyRegistered = true) := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no right is involved. -/
theorem silent_requires_no_trigger (f : Section45Facts)
    (h : section45Verdict f = StatutoryVerdict.silent) :
    f.rightAtMinimumBid = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.ZvgS45
