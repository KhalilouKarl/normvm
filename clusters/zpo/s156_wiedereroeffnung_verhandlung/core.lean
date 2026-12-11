import NormVM.DeonticCore

-- ZPO § 156 Abs. 2 (Wiedereröffnung der Verhandlung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS156

open NormVM.DeonticCore

/-- Conditions of ZPO § 156 Abs. 2 as Boolean facts about one hearing. -/
structure Section156Facts where
  /-- Trigger: die Verhandlung war geschlossen (Abs. 1, Gegenstand des Abs. 2). -/
  hearingWasClosed : Bool
  /-- Nr. 1: das Gericht stellt einen entscheidungserheblichen und rügbaren Verfahrensfehler fest. -/
  proceduralErrorFound : Bool
  /-- Nr. 2: nachträglich vorgetragene Tatsachen, die einen Wiederaufnahmegrund bilden, sind glaubhaft gemacht. -/
  reopeningFactsSubstantiated : Bool
  /-- Nr. 3: zwischen Schluss der mündlichen Verhandlung und Schluss der Beratung und Abstimmung ist ein Richter ausgeschieden. -/
  judgeLeftBeforeDecision : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the hearing was not closed (trigger false);
    Holds when the trigger holds and at least one of the three alternatives holds;
    otherwise Negated. -/
def section156Verdict (f : Section156Facts) : StatutoryVerdict :=
  if f.hearingWasClosed then
    (if f.proceduralErrorFound || f.reopeningFactsSubstantiated || f.judgeLeftBeforeDecision
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger absent: the hearing was not closed, so Abs. 2 is not engaged. -/
def factsSilent : Section156Facts :=
  { hearingWasClosed := false, proceduralErrorFound := false,
    reopeningFactsSubstantiated := false, judgeLeftBeforeDecision := false }

/-- Closed hearing and a procedural error found (Nr. 1). -/
def factsHolds : Section156Facts :=
  { hearingWasClosed := true, proceduralErrorFound := true,
    reopeningFactsSubstantiated := false, judgeLeftBeforeDecision := false }

/-- Same as factsHolds, but the procedural error is not found. -/
def factsNegated : Section156Facts :=
  { hearingWasClosed := true, proceduralErrorFound := false,
    reopeningFactsSubstantiated := false, judgeLeftBeforeDecision := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section156Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section156Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section156Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Nr. 1 procedural error from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section156Verdict factsHolds = StatutoryVerdict.holds ∧
    section156Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the three alternatives of Abs. 2. -/
theorem holds_requires_trigger_and_alternative (f : Section156Facts)
    (h : section156Verdict f = StatutoryVerdict.holds) :
    f.hearingWasClosed = true ∧
    (f.proceduralErrorFound = true ∨ f.reopeningFactsSubstantiated = true ∨
     f.judgeLeftBeforeDecision = true) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the hearing was not closed. -/
theorem silent_requires_no_trigger (f : Section156Facts)
    (h : section156Verdict f = StatutoryVerdict.silent) :
    f.hearingWasClosed = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.ZpoS156
