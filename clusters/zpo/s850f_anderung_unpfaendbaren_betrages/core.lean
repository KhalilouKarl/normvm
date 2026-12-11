import NormVM.DeonticCore

-- ZPO § 850f Abs. 1 (Änderung des unpfändbaren Betrages): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS850f

open NormVM.DeonticCore

/-- Conditions of ZPO § 850f Abs. 1 as Boolean facts about one application. -/
structure Section850fFacts where
  /-- Trigger: der Schuldner beantragt, ihm einen Teil zu belassen (auf Antrag). -/
  schuldnerAntrag : Bool
  /-- Nr. 1: der Schuldner weist nach, dass der notwendige Lebensunterhalt nicht gedeckt ist. -/
  lebensunterhaltNichtGedeckt : Bool
  /-- Nr. 2: besondere Bedürfnisse des Schuldners aus persönlichen oder beruflichen Gründen. -/
  besondereBeduerfnisse : Bool
  /-- Nr. 3: der besondere Umfang der gesetzlichen Unterhaltspflichten erfordert dies. -/
  unterhaltspflichtenUmfang : Bool
  /-- Überwiegende Belange des Gläubigers stehen nicht entgegen. -/
  glaeubigerBelangeNichtEntgegen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no application is made; Holds only when at least one
    of Nr. 1 to 3 holds and the creditor's overriding interests do not oppose; otherwise Negated. -/
def section850fVerdict (f : Section850fFacts) : StatutoryVerdict :=
  if f.schuldnerAntrag then
    (if (f.lebensunterhaltNichtGedeckt || f.besondereBeduerfnisse || f.unterhaltspflichtenUmfang)
        && f.glaeubigerBelangeNichtEntgegen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application by the debtor: § 850f Abs. 1 is not engaged. -/
def factsSilent : Section850fFacts :=
  { schuldnerAntrag := false, lebensunterhaltNichtGedeckt := false,
    besondereBeduerfnisse := false, unterhaltspflichtenUmfang := false,
    glaeubigerBelangeNichtEntgegen := false }

/-- Application with Nr. 1 proven and the creditor's interests not opposed. -/
def factsHolds : Section850fFacts :=
  { schuldnerAntrag := true, lebensunterhaltNichtGedeckt := true,
    besondereBeduerfnisse := false, unterhaltspflichtenUmfang := false,
    glaeubigerBelangeNichtEntgegen := true }

/-- Same as factsHolds, but the creditor's overriding interests oppose the retention. -/
def factsOpposed : Section850fFacts :=
  { schuldnerAntrag := true, lebensunterhaltNichtGedeckt := true,
    besondereBeduerfnisse := false, unterhaltspflichtenUmfang := false,
    glaeubigerBelangeNichtEntgegen := false }

/-- Application with none of Nr. 1 to 3 shown. -/
def factsMultiFail : Section850fFacts :=
  { schuldnerAntrag := true, lebensunterhaltNichtGedeckt := false,
    besondereBeduerfnisse := false, unterhaltspflichtenUmfang := false,
    glaeubigerBelangeNichtEntgegen := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section850fVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section850fVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section850fVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the creditor condition from not opposed to opposed turns
    Holds into Negated. -/
theorem boundary_witness :
    section850fVerdict factsHolds = StatutoryVerdict.holds ∧
    section850fVerdict factsOpposed = StatutoryVerdict.negated := by
  decide

/-- Holds forces the application, at least one of Nr. 1 to 3, and the absence of
    overriding creditor interests. -/
theorem holds_requires_all_elements (f : Section850fFacts)
    (h : section850fVerdict f = StatutoryVerdict.holds) :
    f.schuldnerAntrag = true ∧
    (f.lebensunterhaltNichtGedeckt = true ∨ f.besondereBeduerfnisse = true ∨
      f.unterhaltspflichtenUmfang = true) ∧
    f.glaeubigerBelangeNichtEntgegen = true := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no application is made. -/
theorem silent_requires_no_application (f : Section850fFacts)
    (h : section850fVerdict f = StatutoryVerdict.silent) :
    f.schuldnerAntrag = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.ZpoS850f
