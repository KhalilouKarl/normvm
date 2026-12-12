import NormVM.DeonticCore

-- ZPO § 850b Abs. 2 (Pfändung bedingt pfändbarer Bezüge nach den Vorschriften für Arbeitseinkommen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS850b

open NormVM.DeonticCore

/-- Conditions of ZPO § 850b Abs. 2 as Boolean facts about one benefit. -/
structure Section850bFacts where
  /-- Trigger: die Bezüge sind solche nach Abs. 1 Nr. 1 bis 4. -/
  incomeListedAbs1 : Bool
  /-- Vollstreckung in das sonstige bewegliche Vermögen führt nicht oder voraussichtlich nicht zur vollständigen Befriedigung. -/
  otherMovablesInsufficient : Bool
  /-- Nach den Umständen des Falles entspricht die Pfändung der Billigkeit. -/
  pfaendungBillig : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the benefits are not of a kind listed in Abs. 1;
    Holds only when both conditions of Abs. 2 hold; otherwise Negated. -/
def section850bVerdict (f : Section850bFacts) : StatutoryVerdict :=
  if f.incomeListedAbs1 then
    (if f.otherMovablesInsufficient && f.pfaendungBillig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger absent: Abs. 2 is not engaged. -/
def factsSilent : Section850bFacts :=
  { incomeListedAbs1 := false, otherMovablesInsufficient := false, pfaendungBillig := false }

/-- Benefits of a listed kind, both conditions of Abs. 2 met. -/
def factsHolds : Section850bFacts :=
  { incomeListedAbs1 := true, otherMovablesInsufficient := true, pfaendungBillig := true }

/-- Same benefits, equity condition not met. -/
def factsNotEquitable : Section850bFacts :=
  { incomeListedAbs1 := true, otherMovablesInsufficient := true, pfaendungBillig := false }

/-- Benefits of a listed kind, both conditions failing. -/
def factsMultiFail : Section850bFacts :=
  { incomeListedAbs1 := true, otherMovablesInsufficient := false, pfaendungBillig := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section850bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section850bVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section850bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the equity condition from met to not met turns Holds into Negated. -/
theorem boundary_witness :
    section850bVerdict factsHolds = StatutoryVerdict.holds ∧
    section850bVerdict factsNotEquitable = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both conditions of Abs. 2. -/
theorem holds_requires_all_elements (f : Section850bFacts)
    (h : section850bVerdict f = StatutoryVerdict.holds) :
    f.incomeListedAbs1 = true ∧ f.otherMovablesInsufficient = true ∧
    f.pfaendungBillig = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_trigger_absent (f : Section850bFacts)
    (h : section850bVerdict f = StatutoryVerdict.silent) :
    f.incomeListedAbs1 = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS850b
