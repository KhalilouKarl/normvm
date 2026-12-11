import NormVM.DeonticCore

-- FamGKG § 7 Abs. 1 Satz 1 (Verjährung von Ansprüchen auf Zahlung von Kosten): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamgkgS7

open NormVM.DeonticCore

/-- The three condition elements of FamGKG § 7 Abs. 1 Satz 1 as Boolean facts about one case. -/
structure FamgkgS7Facts where
  /-- Trigger: Ansprüche auf Zahlung von Kosten. -/
  zahlungsanspruchKosten : Bool
  /-- Das Verfahren ist durch rechtskräftige Entscheidung über die Kosten, durch Vergleich
      oder in sonstiger Weise beendet. -/
  verfahrenBeendet : Bool
  /-- Vier Jahre nach Ablauf des Kalenderjahres, in dem das Verfahren beendet ist, sind abgelaufen. -/
  vierjahresfristAbgelaufen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three conditions hold;
    otherwise Negated. -/
def famgkgS7Verdict (f : FamgkgS7Facts) : StatutoryVerdict :=
  if f.zahlungsanspruchKosten then
    (if f.verfahrenBeendet && f.vierjahresfristAbgelaufen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No payment claim on costs: the rule is not engaged. -/
def factsSilent : FamgkgS7Facts :=
  { zahlungsanspruchKosten := false, verfahrenBeendet := false,
    vierjahresfristAbgelaufen := false }

/-- Payment claim present, proceedings ended, but the four-year period has not elapsed. -/
def factsNegated : FamgkgS7Facts :=
  { zahlungsanspruchKosten := true, verfahrenBeendet := true,
    vierjahresfristAbgelaufen := false }

/-- Payment claim present, proceedings ended, four-year period elapsed: all conditions met. -/
def factsHolds : FamgkgS7Facts :=
  { zahlungsanspruchKosten := true, verfahrenBeendet := true,
    vierjahresfristAbgelaufen := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : famgkgS7Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the four-year period has not elapsed. -/
theorem negated_witness : famgkgS7Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : famgkgS7Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the four-year element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    famgkgS7Verdict factsHolds = StatutoryVerdict.holds ∧
    famgkgS7Verdict { factsHolds with vierjahresfristAbgelaufen := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element, including the four-year period. -/
theorem holds_requires_all_elements (f : FamgkgS7Facts)
    (h : famgkgS7Verdict f = StatutoryVerdict.holds) :
    f.zahlungsanspruchKosten = true ∧ f.verfahrenBeendet = true ∧
    f.vierjahresfristAbgelaufen = true := by
  cases f with
  | mk z v p =>
    cases z <;> cases v <;> cases p <;> revert h <;> decide

end NormVM.Clusters.FamgkgS7
