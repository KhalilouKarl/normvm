import NormVM.DeonticCore

-- KSchG § 17 Abs. 1 (Anzeigepflicht bei Massenentlassungen): formal test of the
-- notification duty. Scientific research artifact. Provides no legal or tax advice.
-- See literate.norm.md.

namespace NormVM.Clusters.KschgS17

open NormVM.DeonticCore

/-- The four facts of § 17 Abs. 1 about one planned set of dismissals. -/
structure Section17Facts where
  /-- Entlassung durch den Arbeitgeber oder andere vom Arbeitgeber veranlasste Beendigung. -/
  employerDismissal : Bool
  /-- Zeitspanne, in der entlassen wird, in Kalendertagen ("innerhalb von 30 Kalendertagen"). -/
  windowDays : Int
  /-- In der Regel im Betrieb beschäftigte Arbeitnehmer. -/
  regularStaff : Int
  /-- Anzahl der zu entlassenden Arbeitnehmer. -/
  dismissedCount : Int
  deriving DecidableEq, Repr

/-- Size bands of § 17 Abs. 1 Nr. 1 to 3, as a Boolean test on staff and dismissal count.
    Nr. 1: more than 20 and fewer than 60 staff, more than 5 dismissed.
    Nr. 2: at least 60 and fewer than 500 staff, at least 10 percent or more than 25 dismissed.
    Nr. 3: at least 500 staff, at least 30 dismissed. -/
def sizeBandsMet (regular dismissed : Int) : Bool :=
  (decide (regular > 20) && decide (regular < 60) && decide (dismissed > 5)) ||
  (decide (regular ≥ 60) && decide (regular < 500) &&
    (decide (dismissed * 100 ≥ regular * 10) || decide (dismissed > 25))) ||
  (decide (regular ≥ 500) && decide (dismissed ≥ 30))

/-- Three-valued § 17 Abs. 1 verdict. Silent when no employer dismissal is present;
    Holds when the 30-day window and a size band are both met; otherwise Negated. -/
def section17Verdict (f : Section17Facts) : StatutoryVerdict :=
  if f.employerDismissal then
    (if decide (f.windowDays ≤ 30) && sizeBandsMet f.regularStaff f.dismissedCount
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No employer dismissal: § 17 is not engaged. -/
def factsSilent : Section17Facts :=
  { employerDismissal := false, windowDays := 30, regularStaff := 21, dismissedCount := 6 }

/-- Nr. 1 band, 30 days, 6 dismissed of 21 staff. -/
def factsAct : Section17Facts :=
  { employerDismissal := true, windowDays := 30, regularStaff := 21, dismissedCount := 6 }

/-- Same facts, but the dismissals span 31 calendar days. -/
def factsWindowExceeded : Section17Facts :=
  { employerDismissal := true, windowDays := 31, regularStaff := 21, dismissedCount := 6 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section17Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the 31-day span is outside Abs. 1. -/
theorem negated_witness : section17Verdict factsWindowExceeded = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: employer dismissal within 30 days, Nr. 1 band met. -/
theorem holds_witness : section17Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary transitions: the 30-day window (30 versus 31 days), and the Nr. 1
    dismissal threshold (6 versus 5 dismissed, "mehr als 5"). -/
theorem boundary_witness :
    section17Verdict factsAct = StatutoryVerdict.holds ∧
    section17Verdict factsWindowExceeded = StatutoryVerdict.negated ∧
    section17Verdict { factsAct with dismissedCount := 5 } = StatutoryVerdict.negated ∧
    section17Verdict { factsAct with dismissedCount := 6 } = StatutoryVerdict.holds := by
  decide

/-- Holds forces an employer dismissal. -/
theorem holds_requires_employer_dismissal (f : Section17Facts)
    (h : section17Verdict f = StatutoryVerdict.holds) :
    f.employerDismissal = true := by
  unfold section17Verdict at h
  split at h
  · assumption
  · cases h

/-- Holds forces the 30-day window: dismissals within 30 calendar days. -/
theorem holds_requires_window (f : Section17Facts)
    (h : section17Verdict f = StatutoryVerdict.holds) :
    f.windowDays ≤ 30 := by
  unfold section17Verdict at h
  split at h
  · split at h
    · have hw := (Bool.and_eq_true _ _).mp (by assumption)
      exact of_decide_eq_true hw.1
    · cases h
  · cases h

end NormVM.Clusters.KschgS17
