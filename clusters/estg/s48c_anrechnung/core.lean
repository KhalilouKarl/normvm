import NormVM.DeonticCore

-- EStG § 48c Abs. 2 (Erstattung des Abzugsbetrags auf Antrag): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS48c

open NormVM.DeonticCore

/-- Conditions of EStG § 48c Abs. 2 as Boolean facts about one withholding amount. -/
structure Section48cFacts where
  /-- Trigger: der Abzugsbetrag ist angemeldet worden (Satz 3). -/
  abzugsbetragAngemeldet : Bool
  /-- Satz 2: Erstattungsvoraussetzung (keine Pflicht zur Lohnsteueranmeldung und keine
      Veranlagung in Betracht, oder glaubhafte Machung ohne zu sichernde Steueransprüche). -/
  erstattungsvoraussetzungSatz2 : Bool
  /-- Satz 3: der elektronische Antrag ist innerhalb der Frist übermittelt worden. -/
  antragFristGewahrt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no withholding amount has been reported;
    Holds only when every condition holds; otherwise Negated. -/
def section48cVerdict (f : Section48cFacts) : StatutoryVerdict :=
  if f.abzugsbetragAngemeldet then
    (if f.erstattungsvoraussetzungSatz2 && f.antragFristGewahrt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No withholding amount reported: § 48c Abs. 2 is not engaged. -/
def factsSilent : Section48cFacts :=
  { abzugsbetragAngemeldet := false, erstattungsvoraussetzungSatz2 := false,
    antragFristGewahrt := false }

/-- Reported amount, all conditions met. -/
def factsHolds : Section48cFacts :=
  { abzugsbetragAngemeldet := true, erstattungsvoraussetzungSatz2 := true,
    antragFristGewahrt := true }

/-- Reported amount, deadline missed, refund precondition met. -/
def factsLate : Section48cFacts :=
  { abzugsbetragAngemeldet := true, erstattungsvoraussetzungSatz2 := true,
    antragFristGewahrt := false }

/-- Reported amount, both conditions failing. -/
def factsMultiFail : Section48cFacts :=
  { abzugsbetragAngemeldet := true, erstattungsvoraussetzungSatz2 := false,
    antragFristGewahrt := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section48cVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section48cVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section48cVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 3 deadline from kept to missed turns Holds into Negated. -/
theorem boundary_witness :
    section48cVerdict factsHolds = StatutoryVerdict.holds ∧
    section48cVerdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both conditions of Abs. 2. -/
theorem holds_requires_all_elements (f : Section48cFacts)
    (h : section48cVerdict f = StatutoryVerdict.holds) :
    f.abzugsbetragAngemeldet = true ∧ f.erstattungsvoraussetzungSatz2 = true ∧
    f.antragFristGewahrt = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no withholding amount has been reported. -/
theorem silent_requires_trigger (f : Section48cFacts)
    (h : section48cVerdict f = StatutoryVerdict.silent) :
    f.abzugsbetragAngemeldet = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS48c
