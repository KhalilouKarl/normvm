import NormVM.DeonticCore

-- StBerG § 8 Abs. 2 (Werbung um Einzelaufträge zur geschäftsmäßigen Hilfeleistung in Steuersachen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS8

open NormVM.DeonticCore

/-- Conditions of StBerG § 8 Abs. 2 as Boolean facts about one advertising act. -/
structure Section8Facts where
  /-- Trigger: es liegt Werbung für die geschäftsmäßige Hilfeleistung in Steuersachen vor. -/
  werbungSteuerhilfe : Bool
  /-- Satz 1: die Werbung ist auf einen Auftrag im Einzelfall gerichtet. -/
  werbungAufEinzelauftrag : Bool
  /-- Satz 2: die Werbung betrifft die Durchführung der Tätigkeiten nach § 6 Abs. 1 Nr. 1. -/
  ausnahmeDurchfuehrung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no advertising for tax assistance is present;
    Holds only when the advertising is aimed at an individual-case order and the Satz 2 exception is absent;
    otherwise Negated. -/
def section8Verdict (f : Section8Facts) : StatutoryVerdict :=
  if f.werbungSteuerhilfe then
    (if f.werbungAufEinzelauftrag && !f.ausnahmeDurchfuehrung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No advertising for tax assistance: § 8 Abs. 2 is not engaged. -/
def factsSilent : Section8Facts :=
  { werbungSteuerhilfe := false, werbungAufEinzelauftrag := false, ausnahmeDurchfuehrung := false }

/-- Advertising aimed at an individual-case order, no exception (all conditions met). -/
def factsHolds : Section8Facts :=
  { werbungSteuerhilfe := true, werbungAufEinzelauftrag := true, ausnahmeDurchfuehrung := false }

/-- Same as factsHolds, but the Satz 2 exception applies. -/
def factsExcluded : Section8Facts :=
  { werbungSteuerhilfe := true, werbungAufEinzelauftrag := true, ausnahmeDurchfuehrung := true }

/-- Advertising for tax assistance that is not aimed at an individual-case order, with the exception present. -/
def factsMultiFail : Section8Facts :=
  { werbungSteuerhilfe := true, werbungAufEinzelauftrag := false, ausnahmeDurchfuehrung := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section8Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section8Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section8Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 2 exception from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section8Verdict factsHolds = StatutoryVerdict.holds ∧
    section8Verdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the individual-case aim, and the absence of the Satz 2 exception. -/
theorem holds_requires_all_elements (f : Section8Facts)
    (h : section8Verdict f = StatutoryVerdict.holds) :
    f.werbungSteuerhilfe = true ∧ f.werbungAufEinzelauftrag = true ∧
    f.ausnahmeDurchfuehrung = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no advertising for tax assistance is present. -/
theorem silent_requires_no_trigger (f : Section8Facts)
    (h : section8Verdict f = StatutoryVerdict.silent) :
    f.werbungSteuerhilfe = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StbergS8
