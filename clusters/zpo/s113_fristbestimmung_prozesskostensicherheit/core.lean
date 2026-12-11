import NormVM.DeonticCore

-- ZPO § 113 Satz 2 (Fristablauf bei der Prozesskostensicherheit): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS113

open NormVM.DeonticCore

/-- Conditions of ZPO § 113 Satz 2 as Boolean facts about one security order. -/
structure Section113Facts where
  /-- Trigger: nach Ablauf der Frist. -/
  fristAbgelaufen : Bool
  /-- Auf Antrag des Beklagten. -/
  antragBeklagter : Bool
  /-- Die Sicherheit bis zur Entscheidung nicht geleistet. -/
  sicherheitNichtGeleistet : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the deadline has not expired;
    Holds only when the defendant has applied and the security is still unpaid;
    otherwise Negated. -/
def section113Verdict (f : Section113Facts) : StatutoryVerdict :=
  if f.fristAbgelaufen then
    (if f.antragBeklagter && f.sicherheitNichtGeleistet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Deadline not expired: § 113 Satz 2 is not engaged. -/
def factsSilent : Section113Facts :=
  { fristAbgelaufen := false, antragBeklagter := false, sicherheitNichtGeleistet := false }

/-- Deadline expired, defendant applies, security still not provided (all conditions met). -/
def factsHolds : Section113Facts :=
  { fristAbgelaufen := true, antragBeklagter := true, sicherheitNichtGeleistet := true }

/-- Same as factsHolds, but no application by the defendant. -/
def factsNoMotion : Section113Facts :=
  { fristAbgelaufen := true, antragBeklagter := false, sicherheitNichtGeleistet := true }

/-- Deadline expired with both remaining conditions failing. -/
def factsMultiFail : Section113Facts :=
  { fristAbgelaufen := true, antragBeklagter := false, sicherheitNichtGeleistet := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section113Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section113Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section113Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the defendant's application from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section113Verdict factsHolds = StatutoryVerdict.holds ∧
    section113Verdict factsNoMotion = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 2. -/
theorem holds_requires_all_elements (f : Section113Facts)
    (h : section113Verdict f = StatutoryVerdict.holds) :
    f.fristAbgelaufen = true ∧ f.antragBeklagter = true ∧
    f.sicherheitNichtGeleistet = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the deadline has not expired. -/
theorem silent_requires_no_deadline (f : Section113Facts)
    (h : section113Verdict f = StatutoryVerdict.silent) :
    f.fristAbgelaufen = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS113
