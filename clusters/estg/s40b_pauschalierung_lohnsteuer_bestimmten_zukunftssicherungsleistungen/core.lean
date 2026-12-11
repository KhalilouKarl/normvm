import NormVM.DeonticCore

-- EStG § 40b Abs. 1 with the exclusion in Abs. 2 Satz 1: formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS40b

open NormVM.DeonticCore

/-- Conditions of EStG § 40b Abs. 1 and Abs. 2 Satz 1 as facts about one employer contribution.
    Amounts are in EUR cents. -/
structure Section40bFacts where
  /-- Trigger: Zuwendungen zum Aufbau einer nicht kapitalgedeckten betrieblichen Altersversorgung an eine Pensionskasse. -/
  pensionskasseZuwendung : Bool
  /-- Abs. 2 Satz 1: die zu besteuernden Zuwendungen für den Arbeitnehmer im Kalenderjahr (in cents). -/
  zuwendungenKalenderjahrCents : Int
  /-- Abs. 2 Satz 1: die Zuwendungen werden aus dem ersten Dienstverhältnis bezogen. -/
  erstesDienstverhaeltnis : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no contribution to a Pensionskasse is made;
    Holds when the amount is at most 175200 cents and the contribution stems from the first
    employment relationship; otherwise Negated. -/
def section40bVerdict (f : Section40bFacts) : StatutoryVerdict :=
  if f.pensionskasseZuwendung then
    (if decide (f.zuwendungenKalenderjahrCents ≤ 175200) && f.erstesDienstverhaeltnis
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Pensionskasse contribution: § 40b Abs. 1 is not engaged. -/
def factsSilent : Section40bFacts :=
  { pensionskasseZuwendung := false, zuwendungenKalenderjahrCents := 0,
    erstesDienstverhaeltnis := false }

/-- Contribution of 1 000 Euro from the first employment relationship: all conditions met. -/
def factsHolds : Section40bFacts :=
  { pensionskasseZuwendung := true, zuwendungenKalenderjahrCents := 100000,
    erstesDienstverhaeltnis := true }

/-- Same as factsHolds, but the amount is one cent above the threshold of 175200 cents. -/
def factsOneCentAbove : Section40bFacts :=
  { pensionskasseZuwendung := true, zuwendungenKalenderjahrCents := 175201,
    erstesDienstverhaeltnis := true }

/-- Same as factsHolds, but the contribution does not stem from the first employment relationship. -/
def factsNotFirst : Section40bFacts :=
  { pensionskasseZuwendung := true, zuwendungenKalenderjahrCents := 100000,
    erstesDienstverhaeltnis := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section40bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section40bVerdict factsOneCentAbove = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section40bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the amount at exactly 175200 cents gives Holds, one cent more gives Negated. -/
theorem boundary_witness :
    section40bVerdict { factsHolds with zuwendungenKalenderjahrCents := 175200 }
        = StatutoryVerdict.holds ∧
    section40bVerdict factsOneCentAbove = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the threshold and the first-employment condition. -/
theorem holds_requires_all_elements (f : Section40bFacts)
    (h : section40bVerdict f = StatutoryVerdict.holds) :
    f.pensionskasseZuwendung = true ∧ f.zuwendungenKalenderjahrCents ≤ 175200 ∧
    f.erstesDienstverhaeltnis = true := by
  unfold section40bVerdict at h
  by_cases ha : f.pensionskasseZuwendung = true
  · rw [if_pos ha] at h
    split at h
    · rename_i hbc
      rw [Bool.and_eq_true, decide_eq_true_eq] at hbc
      exact ⟨ha, hbc.1, hbc.2⟩
    · cases h
  · rw [if_neg ha] at h
    cases h

/-- Silent is reached only when no Pensionskasse contribution is made. -/
theorem silent_requires_trigger (f : Section40bFacts)
    (h : section40bVerdict f = StatutoryVerdict.silent) :
    f.pensionskasseZuwendung = false := by
  unfold section40bVerdict at h
  by_cases ha : f.pensionskasseZuwendung = true
  · rw [if_pos ha] at h
    split at h <;> cases h
  · exact Bool.eq_false_iff.mpr ha

end NormVM.Clusters.EstgS40b
