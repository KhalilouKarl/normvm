import NormVM.DeonticCore

-- ZPO § 568 Satz 2 (Übertragung durch den Einzelrichter an das Beschwerdegericht in Kollegialbesetzung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS568

open NormVM.DeonticCore

/-- Conditions of ZPO § 568 as Boolean facts about one appeal. -/
structure Section568Facts where
  /-- Trigger: die angefochtene Entscheidung wurde von einem Einzelrichter oder Rechtspfleger erlassen (Satz 1). -/
  singleJudgeAppeal : Bool
  /-- Satz 2 Nr. 1: besondere Schwierigkeiten tatsächlicher oder rechtlicher Art. -/
  besondereSchwierigkeiten : Bool
  /-- Satz 2 Nr. 2: grundsätzliche Bedeutung der Rechtssache. -/
  grundsaetzlicheBedeutung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the appeal is not decided by a single judge;
    Holds when the single judge's transfer condition is met (either alternative);
    otherwise Negated. -/
def section568Verdict (f : Section568Facts) : StatutoryVerdict :=
  if f.singleJudgeAppeal then
    (if f.besondereSchwierigkeiten || f.grundsaetzlicheBedeutung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No single-judge appeal: § 568 is not engaged. -/
def factsSilent : Section568Facts :=
  { singleJudgeAppeal := false, besondereSchwierigkeiten := false,
    grundsaetzlicheBedeutung := false }

/-- Single-judge appeal with special difficulties, no fundamental significance. -/
def factsHolds : Section568Facts :=
  { singleJudgeAppeal := true, besondereSchwierigkeiten := true,
    grundsaetzlicheBedeutung := false }

/-- Single-judge appeal with neither alternative met. -/
def factsNegated : Section568Facts :=
  { singleJudgeAppeal := true, besondereSchwierigkeiten := false,
    grundsaetzlicheBedeutung := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section568Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section568Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section568Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Satz 2 Nr. 1 from present to absent turns Holds into Negated
    (grundsaetzlicheBedeutung is absent in both vectors). -/
theorem boundary_witness :
    section568Verdict factsHolds = StatutoryVerdict.holds ∧
    section568Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the two alternatives of Satz 2. -/
theorem holds_requires_trigger_and_alternative (f : Section568Facts)
    (h : section568Verdict f = StatutoryVerdict.holds) :
    f.singleJudgeAppeal = true ∧
    (f.besondereSchwierigkeiten = true ∨ f.grundsaetzlicheBedeutung = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the appeal is not decided by a single judge. -/
theorem silent_requires_no_single_judge (f : Section568Facts)
    (h : section568Verdict f = StatutoryVerdict.silent) :
    f.singleJudgeAppeal = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS568
