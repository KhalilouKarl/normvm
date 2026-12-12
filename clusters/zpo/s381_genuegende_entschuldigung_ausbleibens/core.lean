import NormVM.DeonticCore

-- ZPO § 381 Abs. 1 (Genügende Entschuldigung des Ausbleibens eines Zeugen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS381

open NormVM.DeonticCore

/-- Conditions of ZPO § 381 Abs. 1 as Boolean facts about one absent witness. -/
structure Section381Facts where
  /-- Trigger: das Ausbleiben des Zeugen liegt vor. -/
  witnessAbsent : Bool
  /-- Satz 1: die Entschuldigung ist rechtzeitig genügend erfolgt. -/
  excuseTimelySufficient : Bool
  /-- Satz 2: bei nicht rechtzeitiger Entschuldigung ist glaubhaft gemacht, dass kein Verschulden
      an der Verspätung trifft. -/
  lateExcuseNoFaultShown : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the witness did not fail to appear;
    Holds when the excuse was timely and sufficient, or (where it was not timely)
    the no-fault showing under Satz 2 is made; otherwise Negated. -/
def section381Verdict (f : Section381Facts) : StatutoryVerdict :=
  if f.witnessAbsent then
    (if f.excuseTimelySufficient || (!f.excuseTimelySufficient && f.lateExcuseNoFaultShown)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No absence of the witness: § 381 Abs. 1 is not engaged. -/
def factsSilent : Section381Facts :=
  { witnessAbsent := false, excuseTimelySufficient := false, lateExcuseNoFaultShown := false }

/-- Absence, excuse given in time and sufficient. -/
def factsHolds : Section381Facts :=
  { witnessAbsent := true, excuseTimelySufficient := true, lateExcuseNoFaultShown := false }

/-- Absence, excuse not in time, but no-fault showing made under Satz 2. -/
def factsHoldsLate : Section381Facts :=
  { witnessAbsent := true, excuseTimelySufficient := false, lateExcuseNoFaultShown := true }

/-- Absence, no excuse, no no-fault showing. -/
def factsNegated : Section381Facts :=
  { witnessAbsent := true, excuseTimelySufficient := false, lateExcuseNoFaultShown := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section381Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section381Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section381Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the timely excuse from present to absent turns Holds into Negated
    (the late-excuse route is not made out). -/
theorem boundary_witness :
    section381Verdict factsHolds = StatutoryVerdict.holds ∧
    section381Verdict { factsHolds with excuseTimelySufficient := false } =
      StatutoryVerdict.negated := by
  decide

/-- Holds requires the trigger (the witness failed to appear). -/
theorem holds_requires_absence (f : Section381Facts)
    (h : section381Verdict f = StatutoryVerdict.holds) :
    f.witnessAbsent = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Holds requires either a timely sufficient excuse or the Satz 2 no-fault showing. -/
theorem holds_requires_excuse (f : Section381Facts)
    (h : section381Verdict f = StatutoryVerdict.holds) :
    f.excuseTimelySufficient = true ∨ f.lateExcuseNoFaultShown = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the witness did not fail to appear. -/
theorem silent_requires_no_absence (f : Section381Facts)
    (h : section381Verdict f = StatutoryVerdict.silent) :
    f.witnessAbsent = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS381
