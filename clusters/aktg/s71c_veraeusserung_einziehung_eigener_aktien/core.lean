import NormVM.DeonticCore

-- AktG § 71c Abs. 2 Satz 1 (Veräußerungspflicht bei mehr als zehn vom Hundert des Grundkapitals):
-- formal conditions only.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS71c

open NormVM.DeonticCore

/-- Conditions of AktG § 71c Abs. 2 Satz 1 as facts about one holding of own shares. -/
structure Section71cFacts where
  /-- Trigger: Aktien, die die Gesellschaft nach § 71 Abs. 1 in zulässiger Weise erworben hat und noch besitzt. -/
  lawfullyAcquiredAndHeld : Bool
  /-- Anteil dieser Aktien am Grundkapital in Basispunkten (1000 = zehn vom Hundert). -/
  heldShareBps : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds when the held share
    exceeds zehn vom Hundert (1000 bps); otherwise Negated. -/
def section71cVerdict (f : Section71cFacts) : StatutoryVerdict :=
  if f.lawfullyAcquiredAndHeld then
    (if f.heldShareBps > 1000 then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No lawfully acquired and held shares: § 71c Abs. 2 is not engaged. -/
def factsSilent : Section71cFacts :=
  { lawfullyAcquiredAndHeld := false, heldShareBps := 0 }

/-- Lawfully acquired and held shares, but no share of the Grundkapital. -/
def factsNegatedZero : Section71cFacts :=
  { lawfullyAcquiredAndHeld := true, heldShareBps := 0 }

/-- Exactly at the threshold of zehn vom Hundert (1000 bps): not more than the threshold. -/
def factsAtThreshold : Section71cFacts :=
  { lawfullyAcquiredAndHeld := true, heldShareBps := 1000 }

/-- One basis point above the threshold: more than zehn vom Hundert. -/
def factsHolds : Section71cFacts :=
  { lawfullyAcquiredAndHeld := true, heldShareBps := 1001 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section71cVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section71cVerdict factsNegatedZero = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section71cVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: 1001 bps (Holds) versus 1000 bps (Negated); only heldShareBps differs. -/
theorem boundary_witness :
    section71cVerdict factsHolds = StatutoryVerdict.holds ∧
    section71cVerdict factsAtThreshold = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and a held share strictly above zehn vom Hundert. -/
theorem holds_requires_all_elements (f : Section71cFacts)
    (h : section71cVerdict f = StatutoryVerdict.holds) :
    f.lawfullyAcquiredAndHeld = true ∧ f.heldShareBps > 1000 := by
  unfold section71cVerdict at h
  split at h
  · rename_i hA
    split at h
    · rename_i hB
      exact ⟨hA, hB⟩
    · cases h
  · cases h

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_not_held (f : Section71cFacts)
    (h : section71cVerdict f = StatutoryVerdict.silent) :
    f.lawfullyAcquiredAndHeld = false := by
  unfold section71cVerdict at h
  split at h
  · split at h <;> cases h
  · rename_i hA
    cases hb : f.lawfullyAcquiredAndHeld
    · rfl
    · exact absurd hb hA

end NormVM.Clusters.AktgS71c
