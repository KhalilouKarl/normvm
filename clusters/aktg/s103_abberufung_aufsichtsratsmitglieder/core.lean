import NormVM.DeonticCore

-- AktG § 103 Abs. 1 (Abberufung von Aufsichtsratsmitgliedern durch die Hauptversammlung):
-- formal conditions. Scientific research artifact. Provides no legal or tax advice.
-- See literate.norm.md.

namespace NormVM.Clusters.AktgS103

open NormVM.DeonticCore

/-- Conditions of AktG § 103 Abs. 1 Satz 1 and Satz 2 as Boolean facts about one removal. -/
structure Section103Facts where
  /-- Trigger: Aufsichtsratsmitglied von der Hauptversammlung ohne Bindung an einen Wahlvorschlag gewählt. -/
  electedByHvUnbound : Bool
  /-- Satz 1: Abberufung vor Ablauf der Amtszeit. -/
  removalBeforeTermEnd : Bool
  /-- Satz 2: Beschluss umfasst mindestens drei Viertel der abgegebenen Stimmen. -/
  threeQuartersVotes : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the member was not elected by the Hauptversammlung without
    binding nomination; Holds only when every condition holds; otherwise Negated. -/
def section103Verdict (f : Section103Facts) : StatutoryVerdict :=
  if f.electedByHvUnbound then
    (if f.removalBeforeTermEnd && f.threeQuartersVotes
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Member not elected by the Hauptversammlung without binding nomination: Abs. 1 is not engaged. -/
def factsSilent : Section103Facts :=
  { electedByHvUnbound := false, removalBeforeTermEnd := false, threeQuartersVotes := false }

/-- All conditions of Abs. 1 met. -/
def factsHolds : Section103Facts :=
  { electedByHvUnbound := true, removalBeforeTermEnd := true, threeQuartersVotes := true }

/-- Same as factsHolds, but the three-quarters majority is not reached. -/
def factsMajorityMissed : Section103Facts :=
  { electedByHvUnbound := true, removalBeforeTermEnd := true, threeQuartersVotes := false }

/-- Trigger present, removal not before the end of the term, and majority not reached. -/
def factsMultiFail : Section103Facts :=
  { electedByHvUnbound := true, removalBeforeTermEnd := false, threeQuartersVotes := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section103Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section103Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section103Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the three-quarters element from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section103Verdict factsHolds = StatutoryVerdict.holds ∧
    section103Verdict factsMajorityMissed = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1. -/
theorem holds_requires_all_elements (f : Section103Facts)
    (h : section103Verdict f = StatutoryVerdict.holds) :
    f.electedByHvUnbound = true ∧ f.removalBeforeTermEnd = true ∧
    f.threeQuartersVotes = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the member was not elected by the Hauptversammlung
    without binding nomination. -/
theorem silent_requires_no_trigger (f : Section103Facts)
    (h : section103Verdict f = StatutoryVerdict.silent) :
    f.electedByHvUnbound = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS103
