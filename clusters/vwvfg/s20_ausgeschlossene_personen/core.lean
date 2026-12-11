import NormVM.DeonticCore

-- VwVfG § 20 Abs. 1 (Ausschluss von Personen in einem Verwaltungsverfahren): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS20

open NormVM.DeonticCore

/-- Conditions of VwVfG § 20 Abs. 1 Satz 1 (Nr. 1 to 4 and 6) as Boolean facts about one person. -/
structure Section20Facts where
  /-- Trigger: die Person wird in einem Verwaltungsverfahren für eine Behörde tätig. -/
  actsForAuthority : Bool
  /-- Nr. 1: die Person ist selbst Beteiligte oder selbst Beteiligter. -/
  isParticipant : Bool
  /-- Nr. 2: die Person ist Angehörige oder Angehöriger eines Beteiligten. -/
  isRelativeOfParticipant : Bool
  /-- Nr. 3: die Person vertritt einen Beteiligten kraft Gesetzes oder Vollmacht. -/
  representsParticipant : Bool
  /-- Nr. 4: die Person ist Angehörige oder Angehöriger einer Person, die einen Beteiligten vertritt. -/
  isRelativeOfRepresentative : Bool
  /-- Nr. 6: die Person hat außerhalb ihrer amtlichen Eigenschaft ein Gutachten abgegeben
      oder sonst in der Angelegenheit tätig werden. -/
  priorExpertOrOtherActivity : Bool
  deriving DecidableEq, Repr

/-- Silent when the person does not act for an authority in the procedure; Holds when at least
    one listed ground applies; otherwise Negated. -/
def section20Verdict (f : Section20Facts) : StatutoryVerdict :=
  if f.actsForAuthority then
    (if f.isParticipant || f.isRelativeOfParticipant || f.representsParticipant
        || f.isRelativeOfRepresentative || f.priorExpertOrOtherActivity
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No acting for an authority: § 20 Abs. 1 is not engaged. -/
def factsSilent : Section20Facts :=
  { actsForAuthority := false, isParticipant := false, isRelativeOfParticipant := false,
    representsParticipant := false, isRelativeOfRepresentative := false,
    priorExpertOrOtherActivity := false }

/-- Acting for an authority, and the person is a Beteiligter (Nr. 1). -/
def factsHolds : Section20Facts :=
  { actsForAuthority := true, isParticipant := true, isRelativeOfParticipant := false,
    representsParticipant := false, isRelativeOfRepresentative := false,
    priorExpertOrOtherActivity := false }

/-- Acting for an authority, with no listed ground present. -/
def factsNegated : Section20Facts :=
  { actsForAuthority := true, isParticipant := false, isRelativeOfParticipant := false,
    representsParticipant := false, isRelativeOfRepresentative := false,
    priorExpertOrOtherActivity := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section20Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section20Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section20Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Nr. 1 (Beteiligter) from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section20Verdict factsHolds = StatutoryVerdict.holds ∧
    section20Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the listed grounds. -/
theorem holds_requires_trigger_and_ground (f : Section20Facts)
    (h : section20Verdict f = StatutoryVerdict.holds) :
    f.actsForAuthority = true ∧
    (f.isParticipant = true ∨ f.isRelativeOfParticipant = true ∨
     f.representsParticipant = true ∨ f.isRelativeOfRepresentative = true ∨
     f.priorExpertOrOtherActivity = true) := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

/-- Silent is reached only when the person does not act for an authority. -/
theorem silent_requires_no_acting (f : Section20Facts)
    (h : section20Verdict f = StatutoryVerdict.silent) :
    f.actsForAuthority = false := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

end NormVM.Clusters.VwvfgS20
