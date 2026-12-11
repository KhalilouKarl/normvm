import NormVM.DeonticCore

-- BUrlG § 7 Abs. 2 Satz 2: Teilung des Urlaubs (zwölf aufeinanderfolgende Werktage).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BurlgS7

open NormVM.DeonticCore

/-- The three conditions of BUrlG § 7 Abs. 2 Satz 2 about one leave entitlement. -/
structure Section7Facts where
  /-- C1: Kann der Urlaub aus diesen Gründen nicht zusammenhängend gewährt werden. -/
  notContinuousForReasons : Bool
  /-- C2: dringende betriebliche oder in der Person des Arbeitnehmers liegende Gründe. -/
  urgentReasons : Bool
  /-- C3: Anspruch auf Urlaub von mehr als zwölf Werktagen (in Werktagen). -/
  entitlementWorkdays : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict of § 7 Abs. 2 Satz 2. Silent when the split is not engaged;
    Holds only when the split is engaged, the reasons hold and the entitlement exceeds
    twelve Werktage; otherwise Negated. -/
def section7Verdict (f : Section7Facts) : StatutoryVerdict :=
  if f.notContinuousForReasons then
    (if f.urgentReasons && decide (12 < f.entitlementWorkdays)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Norm not engaged: the leave can be granted continuously. -/
def factsSilent : Section7Facts :=
  { notContinuousForReasons := false, urgentReasons := true, entitlementWorkdays := 13 }

/-- Engaged, reasons hold, entitlement above twelve: the block requirement applies. -/
def factsSplit : Section7Facts :=
  { notContinuousForReasons := true, urgentReasons := true, entitlementWorkdays := 13 }

/-- Engaged, but no urgent reasons: the requirement does not apply. -/
def factsNoReasons : Section7Facts :=
  { notContinuousForReasons := true, urgentReasons := false, entitlementWorkdays := 13 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section7Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: reasons missing although the split is engaged. -/
theorem negated_witness : section7Verdict factsNoReasons = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section7Verdict factsSplit = StatutoryVerdict.holds := by
  decide

/-- Integer boundary at twelve versus thirteen Werktage: the same facts flip from
    Negated to Holds when the entitlement rises by exactly one day. -/
theorem boundary_witness :
    section7Verdict { factsSplit with entitlementWorkdays := 12 } = StatutoryVerdict.negated ∧
    section7Verdict factsSplit = StatutoryVerdict.holds ∧
    (13 : Int) = 12 + 1 := by
  decide

/-- Holds forces the trigger. -/
theorem holds_requires_trigger (f : Section7Facts)
    (h : section7Verdict f = StatutoryVerdict.holds) :
    f.notContinuousForReasons = true := by
  unfold section7Verdict at h
  split at h
  · assumption
  · exact absurd h (by decide)

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_trigger (f : Section7Facts)
    (h : section7Verdict f = StatutoryVerdict.silent) :
    f.notContinuousForReasons = false := by
  unfold section7Verdict at h
  split at h
  · split at h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
  · exact Bool.eq_false_iff.mpr ‹_›

end NormVM.Clusters.BurlgS7
