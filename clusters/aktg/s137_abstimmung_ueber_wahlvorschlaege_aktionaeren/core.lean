import NormVM.DeonticCore

-- AktG § 137 (Abstimmung über Wahlvorschläge von Aktionären): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS137

open NormVM.DeonticCore

/-- Conditions of AktG § 137 Satz 1 as facts about one shareholder nominee motion.
    `minorityShareBps` is the combined share of the demanding minority in basis points
    of the represented share capital (1000 bps = one tenth). -/
structure Section137Facts where
  /-- Trigger: ein Aktionär hat einen Vorschlag zur Wahl von Aufsichtsratsmitgliedern nach § 127 gemacht. -/
  proposalMade : Bool
  /-- Der Aktionär beantragt in der Hauptversammlung die Wahl des von ihm Vorgeschlagenen. -/
  nomineeRequested : Bool
  /-- Eine Minderheit der Aktionäre verlangt dies. -/
  minorityDemands : Bool
  /-- Die Anteile der verlangenden Minderheit erreichen zusammen den zehnten Teil (bps). -/
  minorityShareBps : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no § 127 proposal was made; Holds when the nominee
    election is requested, the minority demands it and its shares reach one tenth;
    otherwise Negated. -/
def section137Verdict (f : Section137Facts) : StatutoryVerdict :=
  if f.proposalMade then
    (if f.nomineeRequested && f.minorityDemands && decide (1000 ≤ f.minorityShareBps)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No § 127 proposal: § 137 is not engaged. -/
def factsSilent : Section137Facts :=
  { proposalMade := false, nomineeRequested := false, minorityDemands := false,
    minorityShareBps := 0 }

/-- All conditions met, minority shares exactly one tenth. -/
def factsHolds : Section137Facts :=
  { proposalMade := true, nomineeRequested := true, minorityDemands := true,
    minorityShareBps := 1000 }

/-- Same as factsHolds, but the minority shares are one basis point below one tenth. -/
def factsBelowTenth : Section137Facts :=
  { proposalMade := true, nomineeRequested := true, minorityDemands := true,
    minorityShareBps := 999 }

/-- Several conditions failing. -/
def factsMultiFail : Section137Facts :=
  { proposalMade := true, nomineeRequested := false, minorityDemands := false,
    minorityShareBps := 0 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section137Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section137Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section137Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: lowering the minority share from one tenth (1000 bps) to 999 bps turns
    Holds into Negated; only `minorityShareBps` differs. -/
theorem boundary_witness :
    section137Verdict factsHolds = StatutoryVerdict.holds ∧
    section137Verdict factsBelowTenth = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of § 137 Satz 1, including the one-tenth threshold. -/
theorem holds_requires_all_elements (f : Section137Facts)
    (h : section137Verdict f = StatutoryVerdict.holds) :
    f.proposalMade = true ∧ f.nomineeRequested = true ∧
    f.minorityDemands = true ∧ 1000 ≤ f.minorityShareBps := by
  unfold section137Verdict at h
  split at h
  · rename_i hp
    split at h
    · rename_i hc
      rw [Bool.and_eq_true, Bool.and_eq_true, decide_eq_true_eq] at hc
      exact ⟨hp, hc.1.1, hc.1.2, hc.2⟩
    · cases h
  · cases h

end NormVM.Clusters.AktgS137
