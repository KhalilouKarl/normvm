import NormVM.DeonticCore

-- VwGO § 75 (Untätigkeitsklage): formal conditions of sentences 1 and 2.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS75

open NormVM.DeonticCore

/-- Conditions of VwGO § 75 Satz 1 and Satz 2 as Boolean facts about one Widerspruch or Antrag. -/
structure Section75Facts where
  /-- Trigger: ein Widerspruch oder ein Antrag auf Vornahme eines Verwaltungsakts liegt vor. -/
  widerspruchOrAntragFiled : Bool
  /-- Satz 1: ohne zureichenden Grund in angemessener Frist sachlich nicht entschieden. -/
  unentschiedenOhneZureichendenGrund : Bool
  /-- Satz 2: seit Einlegung bzw. Antrag sind drei Monate abgelaufen. -/
  threeMonthsElapsed : Bool
  /-- Satz 2 (Ausnahme): wegen besonderer Umstände des Falles ist eine kürzere Frist geboten. -/
  kuerzereFristGeboten : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Widerspruch or Antrag is pending;
    Holds when the failure to decide holds and either the three-month period has run
    or a shorter period is geboten; otherwise Negated. -/
def section75Verdict (f : Section75Facts) : StatutoryVerdict :=
  if f.widerspruchOrAntragFiled then
    (if f.unentschiedenOhneZureichendenGrund && (f.threeMonthsElapsed || f.kuerzereFristGeboten)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Widerspruch or Antrag: § 75 is not engaged. -/
def factsSilent : Section75Facts :=
  { widerspruchOrAntragFiled := false, unentschiedenOhneZureichendenGrund := false,
    threeMonthsElapsed := false, kuerzereFristGeboten := false }

/-- Filed, not decided, three months have elapsed, no shorter period (Holds). -/
def factsHolds : Section75Facts :=
  { widerspruchOrAntragFiled := true, unentschiedenOhneZureichendenGrund := true,
    threeMonthsElapsed := true, kuerzereFristGeboten := false }

/-- Same as factsHolds, but the three-month period has not run (Negated). -/
def factsNoDelay : Section75Facts :=
  { widerspruchOrAntragFiled := true, unentschiedenOhneZureichendenGrund := true,
    threeMonthsElapsed := false, kuerzereFristGeboten := false }

/-- Filed, not decided, and a shorter period is geboten (Holds via the second alternative). -/
def factsShorterPeriod : Section75Facts :=
  { widerspruchOrAntragFiled := true, unentschiedenOhneZureichendenGrund := true,
    threeMonthsElapsed := false, kuerzereFristGeboten := true }

/-- Filed, but the matter was decided in time with sufficient reason, and neither alternative
    of Satz 2 applies (Negated). -/
def factsMultiFail : Section75Facts :=
  { widerspruchOrAntragFiled := true, unentschiedenOhneZureichendenGrund := false,
    threeMonthsElapsed := false, kuerzereFristGeboten := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section75Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section75Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section75Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the three-month element from elapsed to not elapsed
    turns Holds into Negated (the shorter-period alternative is absent). -/
theorem boundary_witness :
    section75Verdict factsHolds = StatutoryVerdict.holds ∧
    section75Verdict factsNoDelay = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the failure to decide, and at least one alternative of Satz 2. -/
theorem holds_requires_all_elements (f : Section75Facts)
    (h : section75Verdict f = StatutoryVerdict.holds) :
    f.widerspruchOrAntragFiled = true ∧
    f.unentschiedenOhneZureichendenGrund = true ∧
    (f.threeMonthsElapsed = true ∨ f.kuerzereFristGeboten = true) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no Widerspruch or Antrag is pending. -/
theorem silent_requires_no_filing (f : Section75Facts)
    (h : section75Verdict f = StatutoryVerdict.silent) :
    f.widerspruchOrAntragFiled = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwgoS75
