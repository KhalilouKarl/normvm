import NormVM.DeonticCore

-- AktG § 89 Abs. 1 (Kreditgewährung an Vorstandsmitglieder): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS89

open NormVM.DeonticCore

/-- Conditions of AktG § 89 Abs. 1 as Boolean facts about one loan and its resolution. -/
structure Section89Facts where
  /-- Trigger: die Gesellschaft gewährt einem Vorstandsmitglied Kredit. -/
  creditGranted : Bool
  /-- Trigger (Satz 3): der Kredit übersteigt ein Monatsgehalt. -/
  loanExceedsMonthlySalary : Bool
  /-- Satz 1: die Gewährung beruht auf einem Beschluss des Aufsichtsrats. -/
  supervisoryBoardResolution : Bool
  /-- Satz 2: der Beschluss betrifft bestimmte Kreditgeschäfte oder Arten von Kreditgeschäften. -/
  resolutionCoversSpecificLoans : Bool
  /-- Satz 2: der Beschluss ist nicht länger als drei Monate im Voraus gefasst. -/
  resolutionWithinThreeMonths : Bool
  /-- Satz 3: der Beschluss regelt die Verzinsung und Rückzahlung des Kredits. -/
  resolutionRegulatesInterestAndRepayment : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the loan is not engaged (no loan, or a loan that does not
    exceed one monthly salary). Holds when every condition of Satz 1 to 3 holds. Otherwise Negated. -/
def section89Verdict (f : Section89Facts) : StatutoryVerdict :=
  if f.creditGranted && f.loanExceedsMonthlySalary then
    (if f.supervisoryBoardResolution && f.resolutionCoversSpecificLoans
        && f.resolutionWithinThreeMonths && f.resolutionRegulatesInterestAndRepayment
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No loan granted: § 89 Abs. 1 is not engaged. -/
def factsSilent : Section89Facts :=
  { creditGranted := false, loanExceedsMonthlySalary := false,
    supervisoryBoardResolution := false, resolutionCoversSpecificLoans := false,
    resolutionWithinThreeMonths := false, resolutionRegulatesInterestAndRepayment := false }

/-- Loan granted, all conditions of Satz 1 to 3 met. -/
def factsHolds : Section89Facts :=
  { creditGranted := true, loanExceedsMonthlySalary := true,
    supervisoryBoardResolution := true, resolutionCoversSpecificLoans := true,
    resolutionWithinThreeMonths := true, resolutionRegulatesInterestAndRepayment := true }

/-- Same as factsHolds, but the resolution was made more than three months in advance. -/
def factsLateResolution : Section89Facts :=
  { creditGranted := true, loanExceedsMonthlySalary := true,
    supervisoryBoardResolution := true, resolutionCoversSpecificLoans := true,
    resolutionWithinThreeMonths := false, resolutionRegulatesInterestAndRepayment := true }

/-- Loan granted without any resolution of the supervisory board. -/
def factsMultiFail : Section89Facts :=
  { creditGranted := true, loanExceedsMonthlySalary := true,
    supervisoryBoardResolution := false, resolutionCoversSpecificLoans := false,
    resolutionWithinThreeMonths := false, resolutionRegulatesInterestAndRepayment := false }

/-- Loan that does not exceed one monthly salary, without resolution: outside Satz 1 to 3. -/
def factsSmallLoan : Section89Facts :=
  { creditGranted := true, loanExceedsMonthlySalary := false,
    supervisoryBoardResolution := false, resolutionCoversSpecificLoans := false,
    resolutionWithinThreeMonths := false, resolutionRegulatesInterestAndRepayment := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section89Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section89Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section89Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the resolution moves from within three months to more than three months in advance;
    only that element differs, and the verdict flips from Holds to Negated. -/
theorem boundary_witness :
    section89Verdict factsHolds = StatutoryVerdict.holds ∧
    section89Verdict factsLateResolution = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and every condition of Satz 1 to 3. -/
theorem holds_requires_all_elements (f : Section89Facts)
    (h : section89Verdict f = StatutoryVerdict.holds) :
    f.creditGranted = true ∧ f.loanExceedsMonthlySalary = true ∧
    f.supervisoryBoardResolution = true ∧ f.resolutionCoversSpecificLoans = true ∧
    f.resolutionWithinThreeMonths = true ∧ f.resolutionRegulatesInterestAndRepayment = true := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

/-- Silent is reached only when the trigger fails: no loan, or a loan not exceeding one monthly salary. -/
theorem silent_requires_no_trigger (f : Section89Facts)
    (h : section89Verdict f = StatutoryVerdict.silent) :
    (f.creditGranted && f.loanExceedsMonthlySalary) = false := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

end NormVM.Clusters.AktgS89
