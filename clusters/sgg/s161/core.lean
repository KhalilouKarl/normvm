import NormVM.DeonticCore

-- SGG § 161 Abs. 1 Satz 1 (Sprungrevision gegen Sozialgerichtsurteile): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS161

open NormVM.DeonticCore

/-- The three condition elements of SGG § 161 Abs. 1 Satz 1 as Boolean facts about one case. -/
structure Sgg161Facts where
  /-- Trigger: Gegen das Urteil eines Sozialgerichts. -/
  urteilSozialgericht : Bool
  /-- Der Gegner stimmt schriftlich zu. -/
  gegnerZustimmung : Bool
  /-- Die Revision wird von dem Sozialgericht im Urteil oder auf Antrag durch Beschluss zugelassen. -/
  revisionZugelassen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three conditions hold;
    otherwise Negated. -/
def sgg161Verdict (f : Sgg161Facts) : StatutoryVerdict :=
  if f.urteilSozialgericht then
    (if f.gegnerZustimmung && f.revisionZugelassen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Sozialgericht judgment at issue: the rule is not engaged. -/
def factsSilent : Sgg161Facts :=
  { urteilSozialgericht := false, gegnerZustimmung := false,
    revisionZugelassen := false }

/-- Judgment at issue, but the opposing party has not consented in writing. -/
def factsNoConsent : Sgg161Facts :=
  { urteilSozialgericht := true, gegnerZustimmung := false,
    revisionZugelassen := true }

/-- Judgment at issue, consent given, and the revision admitted: all conditions met. -/
def factsHolds : Sgg161Facts :=
  { urteilSozialgericht := true, gegnerZustimmung := true,
    revisionZugelassen := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg161Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: consent missing. -/
theorem negated_witness : sgg161Verdict factsNoConsent = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : sgg161Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the consent element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgg161Verdict factsHolds = StatutoryVerdict.holds ∧
    sgg161Verdict { factsHolds with gegnerZustimmung := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element, including the admission of the revision. -/
theorem holds_requires_all_elements (f : Sgg161Facts)
    (h : sgg161Verdict f = StatutoryVerdict.holds) :
    f.urteilSozialgericht = true ∧ f.gegnerZustimmung = true ∧
    f.revisionZugelassen = true := by
  cases f with
  | mk u g r =>
    cases u <;> cases g <;> cases r <;> revert h <;> decide

end NormVM.Clusters.SggS161
