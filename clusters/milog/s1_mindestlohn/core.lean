import NormVM.DeonticCore

-- MiLoG § 1 Abs. 3 (Vorrang von Branchenmindestlöhnen).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.MilogS1

open NormVM.DeonticCore

/-- The elements of MiLoG § 1 Abs. 3 Satz 1 as facts about one case. -/
structure Facts where
  /-- Regelung des AEntG, des AÜG oder darauf beruhende Rechtsverordnung setzt einen Branchenmindestlohn fest (Auslöser) -/
  entsendeUeberlassungsrecht : Bool
  /-- Höhe des festgesetzten Branchenmindestlohns je Zeitstunde (Cent) -/
  branchenlohnCents : Int
  /-- Geltende Höhe des Mindestlohns je Zeitstunde (Cent) -/
  mindestlohnCents : Int
  deriving DecidableEq, Repr

/-- Trigger of the norm (if false the verdict is Silent). -/
def trig (f : Facts) : Bool := f.entsendeUeberlassungsrecht

/-- Conditions that must all hold once the norm is triggered. -/
def cond (f : Facts) : Bool := decide ((f.branchenlohnCents - f.mindestlohnCents) ≥ 0)

/-- Three-valued verdict: Silent when not triggered; Holds when the conditions are met; otherwise Negated. -/
def verdict (f : Facts) : StatutoryVerdict :=
  if trig f then
    (if cond f then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

def factsHolds : Facts := { entsendeUeberlassungsrecht := true, branchenlohnCents := 0, mindestlohnCents := 0 }
def factsNegated : Facts := { entsendeUeberlassungsrecht := true, branchenlohnCents := 0, mindestlohnCents := 1 }
def factsSilent : Facts := { entsendeUeberlassungsrecht := false, branchenlohnCents := 0, mindestlohnCents := 0 }

theorem holds_witness : verdict factsHolds = StatutoryVerdict.holds := by
  decide

theorem negated_witness : verdict factsNegated = StatutoryVerdict.negated := by
  decide

theorem silent_witness : verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Boundary on `mindestlohn_cents`: one unit away from the Holds witness, all other elements equal. -/
def factsBoundary : Facts := { entsendeUeberlassungsrecht := true, branchenlohnCents := 0, mindestlohnCents := 1 }

theorem boundary_witness :
    verdict factsHolds = StatutoryVerdict.holds ∧
    verdict factsBoundary = StatutoryVerdict.negated ∧
    factsBoundary.entsendeUeberlassungsrecht = factsHolds.entsendeUeberlassungsrecht ∧
    factsBoundary.branchenlohnCents = factsHolds.branchenlohnCents := by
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

end NormVM.Clusters.MilogS1
