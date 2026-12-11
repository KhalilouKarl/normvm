import NormVM.DeonticCore

-- VwGO § 124a Abs. 2 Satz 1 und 2 (Frist und Form der Berufung nach Zulassung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS124a

open NormVM.DeonticCore

/-- The four modelled conditions of VwGO § 124a Abs. 2 as Boolean facts about one appeal. -/
structure Section124aFacts where
  /-- E1: die Berufung ist von dem Verwaltungsgericht zugelassen worden (Trigger). -/
  berufungZugelassen : Bool
  /-- E2: innerhalb eines Monats nach Zustellung des vollständigen Urteils einzulegen. -/
  filedWithinOneMonth : Bool
  /-- E3: bei dem Verwaltungsgericht einzulegen. -/
  filedAtVerwaltungsgericht : Bool
  /-- E4: die Berufung muss das angefochtene Urteil bezeichnen. -/
  namesAngefochtenesUrteil : Bool
  deriving DecidableEq, Repr

/-- Number of the four modelled conditions that hold (0 to 4). -/
def Section124aFacts.satisfiedCount (f : Section124aFacts) : Nat :=
  cond f.berufungZugelassen 1 0 + cond f.filedWithinOneMonth 1 0
    + cond f.filedAtVerwaltungsgericht 1 0 + cond f.namesAngefochtenesUrteil 1 0

/-- Three-valued verdict. Silent when no admission by the Verwaltungsgericht exists;
    Holds only when all four conditions hold; otherwise Negated. -/
def section124aVerdict (f : Section124aFacts) : StatutoryVerdict :=
  if f.berufungZugelassen then
    (if f.filedWithinOneMonth && f.filedAtVerwaltungsgericht && f.namesAngefochtenesUrteil
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No admitted appeal: Abs. 2 is not engaged. -/
def factsSilent : Section124aFacts :=
  { berufungZugelassen := false, filedWithinOneMonth := false,
    filedAtVerwaltungsgericht := false, namesAngefochtenesUrteil := false }

/-- Admitted appeal filed late (E2 fails, 3 of 4 conditions). -/
def factsLate : Section124aFacts :=
  { berufungZugelassen := true, filedWithinOneMonth := false,
    filedAtVerwaltungsgericht := true, namesAngefochtenesUrteil := true }

/-- Admitted appeal with all four conditions met (4 of 4). -/
def factsAct : Section124aFacts :=
  { berufungZugelassen := true, filedWithinOneMonth := true,
    filedAtVerwaltungsgericht := true, namesAngefochtenesUrteil := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section124aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: an admitted appeal filed after the one-month period. -/
theorem negated_witness : section124aVerdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: an admitted appeal meeting all four conditions. -/
theorem holds_witness : section124aVerdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at the one-month condition: the same admitted appeal
    flips from Negated (late) to Holds (within one month), with the count rising by one. -/
theorem boundary_witness :
    factsLate.satisfiedCount = 3 ∧ factsAct.satisfiedCount = 4 ∧
    section124aVerdict factsLate = StatutoryVerdict.negated ∧
    section124aVerdict factsAct = StatutoryVerdict.holds ∧
    factsAct.satisfiedCount = factsLate.satisfiedCount + 1 := by
  decide

/-- Holds forces every modelled condition, including the trigger. -/
theorem holds_requires_all_elements (f : Section124aFacts)
    (h : section124aVerdict f = StatutoryVerdict.holds) :
    f.berufungZugelassen = true ∧ f.filedWithinOneMonth = true ∧
    f.filedAtVerwaltungsgericht = true ∧ f.namesAngefochtenesUrteil = true := by
  cases f with
  | mk z m v n =>
    cases z <;> cases m <;> cases v <;> cases n <;> revert h <;> decide

/-- Silent is reached only when no admission by the Verwaltungsgericht is present. -/
theorem silent_requires_no_admission (f : Section124aFacts)
    (h : section124aVerdict f = StatutoryVerdict.silent) :
    f.berufungZugelassen = false := by
  cases f with
  | mk z m v n =>
    cases z <;> cases m <;> cases v <;> cases n <;> revert h <;> decide

end NormVM.Clusters.VwgoS124a
