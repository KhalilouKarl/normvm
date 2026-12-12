import NormVM.DeonticCore

-- ZPO § 531 Abs. 2 Satz 1 (neue Angriffs- und Verteidigungsmittel im Berufungsrechtszug): Zulassungsgründe.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS531

open NormVM.DeonticCore

/-- Conditions of ZPO § 531 Abs. 2 Satz 1 as Boolean facts about one new means. -/
structure Section531Facts where
  /-- Trigger: das Angriffs- oder Verteidigungsmittel ist neu (im ersten Rechtszug nicht geltend gemacht). -/
  newMeansInAppeal : Bool
  /-- Nr. 1: Gesichtspunkt, der vom Gericht des ersten Rechtszuges erkennbar übersehen oder für unerheblich gehalten worden ist. -/
  overlookedInFirstInstance : Bool
  /-- Nr. 2: infolge eines Verfahrensmangels im ersten Rechtszug nicht geltend gemacht. -/
  proceduralDefectInFirstInstance : Bool
  /-- Nr. 3: die Nichtgeltendmachung beruht nicht auf einer Nachlässigkeit der Partei. -/
  noPartyNegligence : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the means is not new; Holds only when the means is new
    and at least one of the grounds Nr. 1 to Nr. 3 holds; otherwise Negated. -/
def section531Verdict (f : Section531Facts) : StatutoryVerdict :=
  if f.newMeansInAppeal then
    (if f.overlookedInFirstInstance || f.proceduralDefectInFirstInstance || f.noPartyNegligence
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a new means: § 531 Abs. 2 is not engaged. -/
def factsSilent : Section531Facts :=
  { newMeansInAppeal := false, overlookedInFirstInstance := false,
    proceduralDefectInFirstInstance := false, noPartyNegligence := false }

/-- New means, ground Nr. 1 alone (all other grounds absent). -/
def factsHolds : Section531Facts :=
  { newMeansInAppeal := true, overlookedInFirstInstance := true,
    proceduralDefectInFirstInstance := false, noPartyNegligence := false }

/-- New means with no ground at all. -/
def factsNoGround : Section531Facts :=
  { newMeansInAppeal := true, overlookedInFirstInstance := false,
    proceduralDefectInFirstInstance := false, noPartyNegligence := false }

/-- New means, all three grounds present. -/
def factsAllGrounds : Section531Facts :=
  { newMeansInAppeal := true, overlookedInFirstInstance := true,
    proceduralDefectInFirstInstance := true, noPartyNegligence := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section531Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section531Verdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section531Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: removing the only present ground Nr. 1 turns Holds into Negated. -/
theorem boundary_witness :
    section531Verdict factsHolds = StatutoryVerdict.holds ∧
    section531Verdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the grounds Nr. 1 to Nr. 3. -/
theorem holds_requires_trigger_and_ground (f : Section531Facts)
    (h : section531Verdict f = StatutoryVerdict.holds) :
    f.newMeansInAppeal = true ∧
    (f.overlookedInFirstInstance = true ∨ f.proceduralDefectInFirstInstance = true ∨
     f.noPartyNegligence = true) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the means is not new. -/
theorem silent_requires_not_new (f : Section531Facts)
    (h : section531Verdict f = StatutoryVerdict.silent) :
    f.newMeansInAppeal = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.ZpoS531
