import NormVM.DeonticCore

-- BGB § 31a Abs. 2 (Befreiungsanspruch).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BgbS31a

open NormVM.DeonticCore

/-- The elements of BGB § 31a Abs. 2 as facts about one case. -/
structure Facts where
  /-- Person ist Organmitglied oder besonderer Vertreter (Auslöser) -/
  organOderVertreter : Bool
  /-- Gegenüber einem Dritten zum Schadensersatz verpflichtet (Auslöser) -/
  ersatzpflicht : Bool
  /-- Schaden bei der Wahrnehmung der Pflichten verursacht -/
  beiPflichtwahrnehmung : Bool
  /-- Jährliche Vergütung in Cent (0 = unentgeltlich) -/
  verguetungCent : Int
  /-- Schaden vorsätzlich oder grob fahrlässig verursacht -/
  vorsatzGrob : Bool
  deriving DecidableEq, Repr

/-- Trigger of the norm (if false the verdict is Silent). -/
def trig (f : Facts) : Bool := (f.organOderVertreter && f.ersatzpflicht)

/-- Conditions that must all hold once the norm is triggered. -/
def cond (f : Facts) : Bool := (f.beiPflichtwahrnehmung && decide (f.verguetungCent ≤ 330000) && !(f.vorsatzGrob))

/-- Three-valued verdict: Silent when not triggered; Holds when the conditions are met; otherwise Negated. -/
def verdict (f : Facts) : StatutoryVerdict :=
  if trig f then
    (if cond f then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

def factsHolds : Facts := { organOderVertreter := true, ersatzpflicht := true, beiPflichtwahrnehmung := true, verguetungCent := 330000, vorsatzGrob := false }
def factsNegated : Facts := { organOderVertreter := true, ersatzpflicht := true, beiPflichtwahrnehmung := false, verguetungCent := 330000, vorsatzGrob := false }
def factsSilent : Facts := { organOderVertreter := false, ersatzpflicht := false, beiPflichtwahrnehmung := false, verguetungCent := 330000, vorsatzGrob := false }

theorem holds_witness : verdict factsHolds = StatutoryVerdict.holds := by
  decide

theorem negated_witness : verdict factsNegated = StatutoryVerdict.negated := by
  decide

theorem silent_witness : verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Boundary on `verguetung_cent`: one unit away from the Holds witness, all other elements equal. -/
def factsBoundary : Facts := { organOderVertreter := true, ersatzpflicht := true, beiPflichtwahrnehmung := true, verguetungCent := 330001, vorsatzGrob := false }

theorem boundary_witness :
    verdict factsHolds = StatutoryVerdict.holds ∧
    verdict factsBoundary = StatutoryVerdict.negated ∧
    factsBoundary.organOderVertreter = factsHolds.organOderVertreter ∧
    factsBoundary.ersatzpflicht = factsHolds.ersatzpflicht ∧
    factsBoundary.beiPflichtwahrnehmung = factsHolds.beiPflichtwahrnehmung ∧
    factsBoundary.vorsatzGrob = factsHolds.vorsatzGrob := by
  decide

/-- Holds forces the trigger and the conjunction of conditions. -/
theorem holds_requires_trigger_and_conditions (f : Facts) (h : verdict f = StatutoryVerdict.holds) :
    trig f = true ∧ cond f = true := by
  unfold verdict at h
  split at h
  · rename_i h1
    split at h
    · rename_i h2
      exact ⟨h1, h2⟩
    · cases h
  · cases h

/-- Holds forces the trigger and each listed condition separately. -/
theorem holds_requires_each_condition (f : Facts) (h : verdict f = StatutoryVerdict.holds) :
    ((f.organOderVertreter && f.ersatzpflicht)) = true ∧ ((((f.beiPflichtwahrnehmung) = true) ∧ (decide (f.verguetungCent ≤ 330000)) = true) ∧ (!(f.vorsatzGrob)) = true) := by
  have h12 := holds_requires_trigger_and_conditions f h
  have h1 := h12.1
  have h2 := h12.2
  unfold trig at h1
  unfold cond at h2
  repeat rw [Bool.and_eq_true] at h2
  exact ⟨h1, h2⟩

/-- Negated means triggered with at least one condition failing. -/
theorem negated_means_condition_fails (f : Facts) (h : verdict f = StatutoryVerdict.negated) :
    trig f = true ∧ cond f = false := by
  unfold verdict at h
  split at h
  · rename_i h1
    split at h
    · cases h
    · rename_i h2
      exact ⟨h1, Bool.eq_false_iff.mpr h2⟩
  · cases h

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_trigger (f : Facts) (h : verdict f = StatutoryVerdict.silent) :
    trig f = false := by
  unfold verdict at h
  split at h
  · split at h
    · cases h
    · cases h
  · rename_i h1
    exact Bool.eq_false_iff.mpr h1

end NormVM.Clusters.BgbS31a
