import NormVM.DeonticCore

-- AktG § 65 Abs. 1 (Zahlungspflicht der Vormänner): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS65

open NormVM.DeonticCore

/-- Conditions of AktG § 65 Abs. 1 as Boolean facts about one excluded shareholder's claim. -/
structure Section65Facts where
  /-- Trigger: die Person ist im Aktienregister verzeichnete Vormann des ausgeschlossenen Aktionärs. -/
  registeredPriorHolder : Bool
  /-- Satz 1: der rückständige Betrag ist von den Nachmännern nicht zu erlangen. -/
  notRecoverableFromSuccessors : Bool
  /-- Satz 3: Vermutung, Zahlungsaufforderung und Benachrichtigung ohne Eingang innerhalb eines Monats. -/
  presumptionNonReceiptApplies : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the person is not a registered prior holder;
    Holds when the prior holder is registered and the non-recoverability is established
    (by fact or by the presumption); otherwise Negated. -/
def section65Verdict (f : Section65Facts) : StatutoryVerdict :=
  if f.registeredPriorHolder then
    (if f.notRecoverableFromSuccessors || f.presumptionNonReceiptApplies
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a registered prior holder: § 65 Abs. 1 is not engaged. -/
def factsSilent : Section65Facts :=
  { registeredPriorHolder := false, notRecoverableFromSuccessors := false,
    presumptionNonReceiptApplies := false }

/-- Registered prior holder, non-recoverability established by fact. -/
def factsHolds : Section65Facts :=
  { registeredPriorHolder := true, notRecoverableFromSuccessors := true,
    presumptionNonReceiptApplies := false }

/-- Registered prior holder, non-recoverability established only by the presumption of Satz 3. -/
def factsPresumed : Section65Facts :=
  { registeredPriorHolder := true, notRecoverableFromSuccessors := false,
    presumptionNonReceiptApplies := true }

/-- Registered prior holder, neither the fact nor the presumption is present. -/
def factsNegated : Section65Facts :=
  { registeredPriorHolder := true, notRecoverableFromSuccessors := false,
    presumptionNonReceiptApplies := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section65Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section65Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section65Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the non-recoverability element from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section65Verdict factsHolds = StatutoryVerdict.holds ∧
    section65Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the registered prior-holder trigger and at least one route to non-recoverability. -/
theorem holds_requires_trigger_and_recovery (f : Section65Facts)
    (h : section65Verdict f = StatutoryVerdict.holds) :
    f.registeredPriorHolder = true ∧
    (f.notRecoverableFromSuccessors = true ∨ f.presumptionNonReceiptApplies = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section65Facts)
    (h : section65Verdict f = StatutoryVerdict.silent) :
    f.registeredPriorHolder = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS65
