import NormVM.DeonticCore

-- EStG § 48 Abs. 1 (Steuerabzug bei Bauleistungen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS48

open NormVM.DeonticCore

/-- Conditions of EStG § 48 Abs. 1 Satz 1 and Satz 2 as Boolean facts about one Bauleistung. -/
structure Section48Facts where
  /-- Trigger: jemand erbringt im Inland eine Bauleistung (Leistender). -/
  domesticConstructionService : Bool
  /-- Satz 1: Leistungsempfänger ist ein Unternehmer im Sinne des § 2 UStG oder eine jPöR. -/
  recipientIsEntrepreneurOrJpoer : Bool
  /-- Satz 2: Leistungsempfänger vermietet Wohnungen und nicht mehr als zwei Wohnungen. -/
  flatLettingException : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Bauleistung is performed domestically;
    Holds only when the recipient condition holds and the Satz 2 exception is absent;
    otherwise Negated. -/
def section48Verdict (f : Section48Facts) : StatutoryVerdict :=
  if f.domesticConstructionService then
    (if f.recipientIsEntrepreneurOrJpoer && !f.flatLettingException
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No domestic Bauleistung: § 48 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section48Facts :=
  { domesticConstructionService := false, recipientIsEntrepreneurOrJpoer := false,
    flatLettingException := false }

/-- Domestic Bauleistung to an Unternehmer or jPöR, no flat-letting exception (all conditions met). -/
def factsHolds : Section48Facts :=
  { domesticConstructionService := true, recipientIsEntrepreneurOrJpoer := true,
    flatLettingException := false }

/-- Same as factsHolds, but the Satz 2 flat-letting exception applies. -/
def factsException : Section48Facts :=
  { domesticConstructionService := true, recipientIsEntrepreneurOrJpoer := true,
    flatLettingException := true }

/-- Domestic Bauleistung, recipient condition fails, exception applies. -/
def factsMultiFail : Section48Facts :=
  { domesticConstructionService := true, recipientIsEntrepreneurOrJpoer := false,
    flatLettingException := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section48Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section48Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section48Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 2 exception from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section48Verdict factsHolds = StatutoryVerdict.holds ∧
    section48Verdict factsException = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 and the absence of the Satz 2 exception. -/
theorem holds_requires_all_elements (f : Section48Facts)
    (h : section48Verdict f = StatutoryVerdict.holds) :
    f.domesticConstructionService = true ∧ f.recipientIsEntrepreneurOrJpoer = true ∧
    f.flatLettingException = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no domestic Bauleistung is performed. -/
theorem silent_requires_no_trigger (f : Section48Facts)
    (h : section48Verdict f = StatutoryVerdict.silent) :
    f.domesticConstructionService = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS48
