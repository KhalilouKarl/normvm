import NormVM.DeonticCore

-- EStG § 37 Abs. 5 Satz 1 (Mindestbeträge für Einkommensteuer-Vorauszahlungen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS37

open NormVM.DeonticCore

/-- Conditions of EStG § 37 Abs. 5 Satz 1 as facts. Amounts are integers in cents. -/
structure Section37Facts where
  /-- Trigger: Vorauszahlungen sind festzusetzen (Abs. 5 Satz 1 Regelungsgegenstand). -/
  vorauszahlungFestzusetzen : Bool
  /-- Satz 1: Vorauszahlungen im Kalenderjahr, in Cent. -/
  jahresbetragCents : Int
  /-- Satz 1: Vorauszahlungen für einen Vorauszahlungszeitpunkt, in Cent. -/
  zeitpunktbetragCents : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Vorauszahlung is to be fixed;
    Holds only when both minimum amounts are reached; otherwise Negated. -/
def section37Verdict (f : Section37Facts) : StatutoryVerdict :=
  if f.vorauszahlungFestzusetzen then
    (if decide (40000 ≤ f.jahresbetragCents) && decide (10000 ≤ f.zeitpunktbetragCents)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Vorauszahlung to be fixed: § 37 Abs. 5 Satz 1 is not engaged. -/
def factsSilent : Section37Facts :=
  { vorauszahlungFestzusetzen := false, jahresbetragCents := 0, zeitpunktbetragCents := 0 }

/-- Both minimum amounts reached exactly (400 Euro and 100 Euro). -/
def factsHolds : Section37Facts :=
  { vorauszahlungFestzusetzen := true, jahresbetragCents := 40000, zeitpunktbetragCents := 10000 }

/-- Annual amount one cent-unit of 400 Euro below the threshold (39999 cents). -/
def factsBelowAnnual : Section37Facts :=
  { vorauszahlungFestzusetzen := true, jahresbetragCents := 39999, zeitpunktbetragCents := 10000 }

/-- Both amounts below their thresholds. -/
def factsBelowBoth : Section37Facts :=
  { vorauszahlungFestzusetzen := true, jahresbetragCents := 39999, zeitpunktbetragCents := 9999 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section37Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section37Verdict factsBelowAnnual = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section37Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: lowering the annual amount by one cent, from 40000 to 39999, turns Holds into
    Negated. Only jahresbetragCents differs. -/
theorem boundary_witness :
    section37Verdict factsHolds = StatutoryVerdict.holds ∧
    section37Verdict factsBelowAnnual = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both minimum amounts. -/
theorem holds_requires_thresholds (f : Section37Facts)
    (h : section37Verdict f = StatutoryVerdict.holds) :
    f.vorauszahlungFestzusetzen = true ∧ 40000 ≤ f.jahresbetragCents ∧
      10000 ≤ f.zeitpunktbetragCents := by
  unfold section37Verdict at h
  split at h
  · rename_i hTrig
    split at h
    · rename_i hAmt
      rw [Bool.and_eq_true, decide_eq_true_eq, decide_eq_true_eq] at hAmt
      exact ⟨hTrig, hAmt.1, hAmt.2⟩
    · contradiction
  · contradiction

end NormVM.Clusters.EstgS37
