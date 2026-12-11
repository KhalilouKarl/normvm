import NormVM.DeonticCore

-- AktG § 56 Abs. 4 (Haftung der Vorstandsmitglieder bei Zeichnung unter Verletzung von Abs. 1 oder 2): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS56

open NormVM.DeonticCore

/-- Conditions of AktG § 56 Abs. 4 as Boolean facts about one capital increase and one board member. -/
structure Section56Facts where
  /-- Trigger: bei einer Kapitalerhöhung werden Aktien gezeichnet. -/
  capitalIncreaseSharesSubscribed : Bool
  /-- Satz 1: die Aktien wurden unter Verletzung des Absatzes 1 oder 2 gezeichnet. -/
  subscribedInViolationAbs1OrAbs2 : Bool
  /-- Satz 2: das Vorstandsmitglied beweist, dass es kein Verschulden trifft. -/
  boardMemberProvesNoFault : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no shares are subscribed in a capital increase;
    Holds when the subscription violates para. 1 or 2 and the board member has not proven absence of fault;
    otherwise Negated. -/
def section56Verdict (f : Section56Facts) : StatutoryVerdict :=
  if f.capitalIncreaseSharesSubscribed then
    (if f.subscribedInViolationAbs1OrAbs2 && !f.boardMemberProvesNoFault
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No subscription in a capital increase: § 56 Abs. 4 is not engaged. -/
def factsSilent : Section56Facts :=
  { capitalIncreaseSharesSubscribed := false, subscribedInViolationAbs1OrAbs2 := false,
    boardMemberProvesNoFault := false }

/-- Subscription in a capital increase in violation of para. 1 or 2, no proof of absence of fault. -/
def factsHolds : Section56Facts :=
  { capitalIncreaseSharesSubscribed := true, subscribedInViolationAbs1OrAbs2 := true,
    boardMemberProvesNoFault := false }

/-- Same as factsHolds, but the board member proves absence of fault. -/
def factsNoFault : Section56Facts :=
  { capitalIncreaseSharesSubscribed := true, subscribedInViolationAbs1OrAbs2 := true,
    boardMemberProvesNoFault := true }

/-- Subscription in a capital increase without violation of para. 1 or 2, and proof of absence of fault. -/
def factsMultiFail : Section56Facts :=
  { capitalIncreaseSharesSubscribed := true, subscribedInViolationAbs1OrAbs2 := false,
    boardMemberProvesNoFault := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section56Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section56Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section56Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the no-fault proof from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section56Verdict factsHolds = StatutoryVerdict.holds ∧
    section56Verdict factsNoFault = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the violation of para. 1 or 2, and the absence of the no-fault proof. -/
theorem holds_requires_all_elements (f : Section56Facts)
    (h : section56Verdict f = StatutoryVerdict.holds) :
    f.capitalIncreaseSharesSubscribed = true ∧ f.subscribedInViolationAbs1OrAbs2 = true ∧
    f.boardMemberProvesNoFault = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no shares are subscribed in a capital increase. -/
theorem silent_requires_no_trigger (f : Section56Facts)
    (h : section56Verdict f = StatutoryVerdict.silent) :
    f.capitalIncreaseSharesSubscribed = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS56
