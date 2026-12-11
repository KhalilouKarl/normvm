import NormVM.DeonticCore

-- IfSG § 49 Abs. 2 (Aufnahme vor Ablauf der Frist mit Zustimmung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.IfsgS49

open NormVM.DeonticCore

/-- Conditions of IfSG § 49 Abs. 2 as facts about one planned start of activities. -/
structure Section49Facts where
  /-- Trigger (Frist): Anzahl Tage zwischen Anzeige und beabsichtigtem Beginn. -/
  daysNoticeToStart : Int
  /-- Mit Zustimmung der zuständigen Behörde. -/
  authorityConsent : Bool
  deriving DecidableEq, Repr

/-- Silent when the start is not before the end of the 30-day period; otherwise Holds
    when the authority consented and Negated when it did not. -/
def section49Verdict (f : Section49Facts) : StatutoryVerdict :=
  if f.daysNoticeToStart < 30 then
    (if f.authorityConsent then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Start after the 30-day period: Abs. 2 is not engaged. -/
def factsSilent : Section49Facts :=
  { daysNoticeToStart := 45, authorityConsent := false }

/-- Early start 29 days after the notice, with the authority's consent. -/
def factsHolds : Section49Facts :=
  { daysNoticeToStart := 29, authorityConsent := true }

/-- Early start 10 days after the notice, without the authority's consent. -/
def factsNegated : Section49Facts :=
  { daysNoticeToStart := 10, authorityConsent := false }

/-- Same consent as factsHolds, but the start is exactly 30 days after the notice. -/
def factsAtPeriodEnd : Section49Facts :=
  { daysNoticeToStart := 30, authorityConsent := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section49Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section49Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section49Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the day count moves from 29 to 30 (x versus x+1 on the 30-day threshold),
    turning Holds into Silent. -/
theorem boundary_witness :
    section49Verdict factsHolds = StatutoryVerdict.holds ∧
    section49Verdict factsAtPeriodEnd = StatutoryVerdict.silent := by
  decide

/-- Holds forces both the early-start window (fewer than 30 days) and the authority's consent. -/
theorem holds_requires_all_elements (f : Section49Facts)
    (h : section49Verdict f = StatutoryVerdict.holds) :
    f.daysNoticeToStart < 30 ∧ f.authorityConsent = true := by
  unfold section49Verdict at h
  split at h
  · rename_i hd
    split at h
    · rename_i hc
      exact ⟨hd, hc⟩
    · exact absurd h (by decide)
  · exact absurd h (by decide)

end NormVM.Clusters.IfsgS49
