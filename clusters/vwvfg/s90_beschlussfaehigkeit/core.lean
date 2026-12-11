import NormVM.DeonticCore

-- VwVfG § 90 Abs. 1 Satz 1 (Beschlussfähigkeit der Ausschüsse): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS90

open NormVM.DeonticCore

/-- Conditions of VwVfG § 90 Abs. 1 Satz 1 as facts about one committee sitting. -/
structure Section90Facts where
  /-- Trigger: das Gremium ist ein Ausschuss, auf den § 90 Abs. 1 anwendbar ist. -/
  isCommittee : Bool
  /-- Alle Mitglieder sind geladen. -/
  allMembersSummoned : Bool
  /-- Anzahl der stimmberechtigten Mitglieder. -/
  votingMembersTotal : Int
  /-- Anzahl der anwesenden stimmberechtigten Mitglieder. -/
  votingMembersPresent : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the body is not a committee under § 90 Abs. 1;
    Holds when all members are summoned, more than half of the voting members are present
    (2 * present > total) and at least three are present (present >= 3); otherwise Negated. -/
def section90Verdict (f : Section90Facts) : StatutoryVerdict :=
  if f.isCommittee then
    (if f.allMembersSummoned && decide (2 * f.votingMembersPresent > f.votingMembersTotal)
        && decide (f.votingMembersPresent ≥ 3)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No committee: § 90 Abs. 1 is not engaged. -/
def factsSilent : Section90Facts :=
  { isCommittee := false, allMembersSummoned := false, votingMembersTotal := 0,
    votingMembersPresent := 0 }

/-- Committee, all members summoned, 4 of 6 voting members present: quorum met. -/
def factsHolds : Section90Facts :=
  { isCommittee := true, allMembersSummoned := true, votingMembersTotal := 6,
    votingMembersPresent := 4 }

/-- Committee, all members summoned, exactly half of the voting members present: not more than half. -/
def factsHalfPresent : Section90Facts :=
  { isCommittee := true, allMembersSummoned := true, votingMembersTotal := 6,
    votingMembersPresent := 3 }

/-- Committee, not all members summoned, and only 2 of 6 present: several conditions fail. -/
def factsMultiFail : Section90Facts :=
  { isCommittee := true, allMembersSummoned := false, votingMembersTotal := 6,
    votingMembersPresent := 2 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section90Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section90Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section90Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: lowering the number of present voting members from 4 to 3 (of 6) turns Holds
    into Negated, since 2 * 3 > 6 fails. -/
theorem boundary_witness :
    section90Verdict factsHolds = StatutoryVerdict.holds ∧
    section90Verdict factsHalfPresent = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the summoning of all members, more than half present
    and at least three present. -/
theorem holds_requires_all_elements (f : Section90Facts)
    (h : section90Verdict f = StatutoryVerdict.holds) :
    f.isCommittee = true ∧ f.allMembersSummoned = true ∧
    f.votingMembersTotal < 2 * f.votingMembersPresent ∧ 3 ≤ f.votingMembersPresent := by
  unfold section90Verdict at h
  split at h
  · rename_i hc
    split at h
    · rename_i hq
      obtain ⟨hab, hn⟩ := (Bool.and_eq_true _ _).mp hq
      obtain ⟨hs, hm⟩ := (Bool.and_eq_true _ _).mp hab
      exact ⟨hc, hs, of_decide_eq_true hm, of_decide_eq_true hn⟩
    · cases h
  · cases h

/-- Silent is reached only when the body is not a committee under § 90 Abs. 1. -/
theorem silent_requires_no_committee (f : Section90Facts)
    (h : section90Verdict f = StatutoryVerdict.silent) :
    f.isCommittee = false := by
  unfold section90Verdict at h
  split at h
  · split at h <;> cases h
  · rename_i hc
    exact Bool.eq_false_iff.mpr hc

end NormVM.Clusters.VwvfgS90
