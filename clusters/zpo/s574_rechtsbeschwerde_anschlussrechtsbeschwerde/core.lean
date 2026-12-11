import NormVM.DeonticCore

-- ZPO § 574 Abs. 2 (Zulässigkeit der Rechtsbeschwerde in den Fällen des Abs. 1 Nr. 1): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS574

open NormVM.DeonticCore

/-- Conditions of ZPO § 574 Abs. 2 as Boolean facts about one decision. -/
structure Section574Facts where
  /-- Trigger: die Rechtsbeschwerde ist im Gesetz ausdrücklich bestimmt (Abs. 1 Nr. 1). -/
  rbAusdruecklichImGesetz : Bool
  /-- Abs. 2 Nr. 1: die Rechtssache hat grundsätzliche Bedeutung. -/
  grundsaetzlicheBedeutung : Bool
  /-- Abs. 2 Nr. 2: die Fortbildung des Rechts oder die Sicherung einer einheitlichen
      Rechtsprechung erfordert eine Entscheidung des Rechtsbeschwerdegerichts. -/
  fortbildungOderSicherung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the case is not an Abs. 1 Nr. 1 case;
    Holds only when the trigger holds and at least one Abs. 2 alternative holds;
    otherwise Negated. -/
def section574Verdict (f : Section574Facts) : StatutoryVerdict :=
  if f.rbAusdruecklichImGesetz then
    (if f.grundsaetzlicheBedeutung || f.fortbildungOderSicherung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not an Abs. 1 Nr. 1 case: Abs. 2 is not engaged. -/
def factsSilent : Section574Facts :=
  { rbAusdruecklichImGesetz := false, grundsaetzlicheBedeutung := false,
    fortbildungOderSicherung := false }

/-- Abs. 1 Nr. 1 case, Abs. 2 Nr. 2 alternative holds (Nr. 1 does not). -/
def factsHolds : Section574Facts :=
  { rbAusdruecklichImGesetz := true, grundsaetzlicheBedeutung := true,
    fortbildungOderSicherung := false }

/-- Abs. 1 Nr. 1 case, Abs. 2 Nr. 1 changed to absent, no other alternative holds. -/
def factsNegated : Section574Facts :=
  { rbAusdruecklichImGesetz := true, grundsaetzlicheBedeutung := false,
    fortbildungOderSicherung := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section574Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section574Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section574Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Abs. 2 Nr. 1 (grundsätzliche Bedeutung) from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section574Verdict factsHolds = StatutoryVerdict.holds ∧
    section574Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one Abs. 2 alternative. -/
theorem holds_requires_all_elements (f : Section574Facts)
    (h : section574Verdict f = StatutoryVerdict.holds) :
    f.rbAusdruecklichImGesetz = true ∧
    (f.grundsaetzlicheBedeutung = true ∨ f.fortbildungOderSicherung = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the case is not an Abs. 1 Nr. 1 case. -/
theorem silent_requires_no_trigger (f : Section574Facts)
    (h : section574Verdict f = StatutoryVerdict.silent) :
    f.rbAusdruecklichImGesetz = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS574
