import NormVM.DeonticCore

-- StGB § 53 Abs. 1 (Tatmehrheit): formal test for the three elements of the rule.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StgbS53

open NormVM.DeonticCore

/-- The three elements of § 53 Abs. 1 as Boolean facts about one person's offences. -/
structure Section53Facts where
  /-- E1: Hat jemand mehrere Straftaten begangen. -/
  mehrereStraftaten : Bool
  /-- E2: die gleichzeitig abgeurteilt werden. -/
  gleichzeitigAbgeurteilt : Bool
  /-- E3: dadurch mehrere Freiheitsstrafen oder mehrere Geldstrafen verwirkt. -/
  mehrfachVerwirkt : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 53 Abs. 1 verdict. Silent when E1 fails; Holds when E1 to E3 all hold;
    otherwise Negated. -/
def section53Verdict (f : Section53Facts) : StatutoryVerdict :=
  if f.mehrereStraftaten then
    (if f.gleichzeitigAbgeurteilt && f.mehrfachVerwirkt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No multiple offences at all: § 53 is not engaged. -/
def factsSilent : Section53Facts :=
  { mehrereStraftaten := false, gleichzeitigAbgeurteilt := false, mehrfachVerwirkt := false }

/-- Several offences, but adjudicated in separate proceedings (E2 fails). -/
def factsSeparate : Section53Facts :=
  { mehrereStraftaten := true, gleichzeitigAbgeurteilt := false, mehrfachVerwirkt := true }

/-- Several offences adjudicated together and incurring several penalties (all three hold). -/
def factsAct : Section53Facts :=
  { mehrereStraftaten := true, gleichzeitigAbgeurteilt := true, mehrfachVerwirkt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section53Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: separate proceedings, so § 53 Abs. 1 does not apply. -/
theorem negated_witness : section53Verdict factsSeparate = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three elements hold. -/
theorem holds_witness : section53Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping E2 alone from true to false changes Holds to Negated. -/
theorem boundary_witness :
    section53Verdict factsAct = StatutoryVerdict.holds ∧
    section53Verdict { factsAct with gleichzeitigAbgeurteilt := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every § 53 Abs. 1 element. -/
theorem holds_requires_all_elements (f : Section53Facts)
    (h : section53Verdict f = StatutoryVerdict.holds) :
    f.mehrereStraftaten = true ∧ f.gleichzeitigAbgeurteilt = true ∧
    f.mehrfachVerwirkt = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no multiple offences are present. -/
theorem silent_requires_no_offences (f : Section53Facts)
    (h : section53Verdict f = StatutoryVerdict.silent) :
    f.mehrereStraftaten = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StgbS53
