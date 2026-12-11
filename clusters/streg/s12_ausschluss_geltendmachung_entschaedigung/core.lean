import NormVM.DeonticCore

-- StrEG § 12 Satz 1 (Ausschluß der Geltendmachung der Entschädigung): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StregS12

open NormVM.DeonticCore

/-- The three condition elements of StrEG § 12 Satz 1 as Boolean facts about one case. -/
structure Streg12Facts where
  /-- Trigger: Die Entschädigungspflicht ist rechtskräftig festgestellt. -/
  entschaedigungspflichtRechtskraeftig : Bool
  /-- Seit dem Ablauf des Tages der rechtskräftigen Feststellung ist ein Jahr verstrichen. -/
  einJahrVerstrichen : Bool
  /-- Ein Antrag nach § 10 Abs. 1 ist gestellt worden. -/
  antragGestellt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds when the year has elapsed
    and no application was filed; otherwise Negated. -/
def streg12Verdict (f : Streg12Facts) : StatutoryVerdict :=
  if f.entschaedigungspflichtRechtskraeftig then
    (if f.einJahrVerstrichen && !f.antragGestellt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No final establishment: the rule is not engaged. -/
def factsSilent : Streg12Facts :=
  { entschaedigungspflichtRechtskraeftig := false, einJahrVerstrichen := false,
    antragGestellt := false }

/-- Final establishment, but the one-year period has not elapsed. -/
def factsYearNotElapsed : Streg12Facts :=
  { entschaedigungspflichtRechtskraeftig := true, einJahrVerstrichen := false,
    antragGestellt := false }

/-- Final establishment, year elapsed, application under § 10 Abs. 1 filed. -/
def factsApplicationFiled : Streg12Facts :=
  { entschaedigungspflichtRechtskraeftig := true, einJahrVerstrichen := true,
    antragGestellt := true }

/-- Final establishment, year elapsed, no application filed: all conditions met. -/
def factsHolds : Streg12Facts :=
  { entschaedigungspflichtRechtskraeftig := true, einJahrVerstrichen := true,
    antragGestellt := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : streg12Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the one-year period has not elapsed. -/
theorem negated_witness : streg12Verdict factsYearNotElapsed = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions met. -/
theorem holds_witness : streg12Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the year element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    streg12Verdict factsHolds = StatutoryVerdict.holds ∧
    streg12Verdict { factsHolds with einJahrVerstrichen := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element, including the absence of an application. -/
theorem holds_requires_all_elements (f : Streg12Facts)
    (h : streg12Verdict f = StatutoryVerdict.holds) :
    f.entschaedigungspflichtRechtskraeftig = true ∧ f.einJahrVerstrichen = true ∧
    f.antragGestellt = false := by
  cases f with
  | mk r j a =>
    cases r <;> cases j <;> cases a <;> revert h <;> decide

end NormVM.Clusters.StregS12
