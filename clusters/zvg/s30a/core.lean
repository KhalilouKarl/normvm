import NormVM.DeonticCore

-- ZVG § 30a Abs. 1 (einstweilige Einstellung auf Antrag des Schuldners): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZvgS30a

open NormVM.DeonticCore

/-- Conditions of ZVG § 30a Abs. 1 Satz 1 as Boolean facts about one debtor application. -/
structure Section30aFacts where
  /-- Trigger: das Verfahren ist auf Antrag des Schuldners einzustellen. -/
  debtorApplication : Bool
  /-- Aussicht besteht, daß durch die Einstellung die Versteigerung vermieden wird. -/
  auctionAvoidanceProspect : Bool
  /-- Die Einstellung entspricht nach den persönlichen und wirtschaftlichen Verhältnissen
      des Schuldners sowie nach der Art der Schuld der Billigkeit. -/
  equitableStay : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no debtor application is filed;
    Holds only when the prospect of avoiding the auction and the equity condition both hold;
    otherwise Negated. -/
def section30aVerdict (f : Section30aFacts) : StatutoryVerdict :=
  if f.debtorApplication then
    (if f.auctionAvoidanceProspect && f.equitableStay
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No debtor application: § 30a Abs. 1 is not engaged. -/
def factsSilent : Section30aFacts :=
  { debtorApplication := false, auctionAvoidanceProspect := false, equitableStay := false }

/-- Debtor application with all conditions met. -/
def factsHolds : Section30aFacts :=
  { debtorApplication := true, auctionAvoidanceProspect := true, equitableStay := true }

/-- Same as factsHolds, but no prospect of avoiding the auction. -/
def factsNoAvoidance : Section30aFacts :=
  { debtorApplication := true, auctionAvoidanceProspect := false, equitableStay := true }

/-- Debtor application with both substantive conditions failing. -/
def factsMultiFail : Section30aFacts :=
  { debtorApplication := true, auctionAvoidanceProspect := false, equitableStay := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section30aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section30aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section30aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the auction-avoidance prospect from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section30aVerdict factsHolds = StatutoryVerdict.holds ∧
    section30aVerdict factsNoAvoidance = StatutoryVerdict.negated := by
  decide

/-- Holds forces the debtor application and every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section30aFacts)
    (h : section30aVerdict f = StatutoryVerdict.holds) :
    f.debtorApplication = true ∧ f.auctionAvoidanceProspect = true ∧
    f.equitableStay = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no debtor application is filed. -/
theorem silent_requires_no_application (f : Section30aFacts)
    (h : section30aVerdict f = StatutoryVerdict.silent) :
    f.debtorApplication = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZvgS30a
