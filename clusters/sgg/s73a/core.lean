import NormVM.DeonticCore

-- SGG § 73a Abs. 2 (Ausschluss der Prozeßkostenhilfe bei Vertretung durch bestimmte Bevollmächtigte).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS73a

open NormVM.DeonticCore

/-- The three § 73a Abs. 2 elements as Boolean facts about one participant. -/
structure Section73aFacts where
  /-- E1: Über die Bewilligung von Prozeßkostenhilfe wird entschieden. -/
  pkhBewilligungOffen : Bool
  /-- E2: Der Beteiligte ist durch einen Bevollmächtigten vertreten. -/
  vertretenDurchBevollmaechtigten : Bool
  /-- E3: Der Bevollmächtigte ist im Sinne des § 73 Abs. 2 Satz 2 Nr. 5 bis 9. -/
  bevollmaechtigterNr5bis9 : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 73a Abs. 2 verdict. Silent when no grant decision is pending;
    Holds when the grant is barred (all three elements hold); otherwise Negated. -/
def section73aVerdict (f : Section73aFacts) : StatutoryVerdict :=
  if f.pkhBewilligungOffen then
    (if f.vertretenDurchBevollmaechtigten && f.bevollmaechtigterNr5bis9
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No grant decision pending: § 73a Abs. 2 is not engaged. -/
def factsSilent : Section73aFacts :=
  { pkhBewilligungOffen := false, vertretenDurchBevollmaechtigten := false,
    bevollmaechtigterNr5bis9 := false }

/-- Decision pending, participant represented by a representative outside Nr. 5 to 9. -/
def factsOtherRepresentative : Section73aFacts :=
  { pkhBewilligungOffen := true, vertretenDurchBevollmaechtigten := true,
    bevollmaechtigterNr5bis9 := false }

/-- Decision pending, participant represented by a representative within Nr. 5 to 9 (grant barred). -/
def factsBarred : Section73aFacts :=
  { pkhBewilligungOffen := true, vertretenDurchBevollmaechtigten := true,
    bevollmaechtigterNr5bis9 := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section73aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a representative outside Nr. 5 to 9 does not bar the grant. -/
theorem negated_witness : section73aVerdict factsOtherRepresentative = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: the grant is barred. -/
theorem holds_witness : section73aVerdict factsBarred = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the category of the representative (E3) turns Holds into Negated. -/
theorem boundary_witness :
    section73aVerdict factsBarred = StatutoryVerdict.holds ∧
    section73aVerdict factsOtherRepresentative = StatutoryVerdict.negated ∧
    factsBarred.bevollmaechtigterNr5bis9 = true ∧
    factsOtherRepresentative.bevollmaechtigterNr5bis9 = false ∧
    factsBarred.pkhBewilligungOffen = factsOtherRepresentative.pkhBewilligungOffen ∧
    factsBarred.vertretenDurchBevollmaechtigten = factsOtherRepresentative.vertretenDurchBevollmaechtigten := by
  decide

/-- Holds forces every § 73a Abs. 2 element. -/
theorem holds_requires_all_elements (f : Section73aFacts)
    (h : section73aVerdict f = StatutoryVerdict.holds) :
    f.pkhBewilligungOffen = true ∧ f.vertretenDurchBevollmaechtigten = true ∧
    f.bevollmaechtigterNr5bis9 = true := by
  cases f with
  | mk p v b =>
    cases p <;> cases v <;> cases b <;> revert h <;> decide

/-- Silent is reached only when no grant decision is pending. -/
theorem silent_requires_no_decision (f : Section73aFacts)
    (h : section73aVerdict f = StatutoryVerdict.silent) :
    f.pkhBewilligungOffen = false := by
  cases f with
  | mk p v b =>
    cases p <;> cases v <;> cases b <;> revert h <;> decide

end NormVM.Clusters.SggS73a
