import NormVM.DeonticCore

-- ZPO § 287 Abs. 2 (Schadensermittlung; Höhe der Forderung): formal elements and verdict.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS287

open NormVM.DeonticCore

/-- The four modelled § 287 Abs. 2 conditions as Boolean facts about one proceeding. -/
structure Section287Facts where
  /-- E1: vermögensrechtliche Streitigkeit (gate: Silent when false). -/
  vermoegensrechtlich : Bool
  /-- E2: die Höhe einer Forderung ist unter den Parteien streitig. -/
  forderungStreitig : Bool
  /-- E3: die vollständige Aufklärung ist mit Schwierigkeiten verbunden. -/
  aufklaerungSchwierig : Bool
  /-- E4: die Schwierigkeiten stehen zur Bedeutung des streitigen Teils in keinem Verhältnis. -/
  ausserVerhaeltnis : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 287 Abs. 2 verdict. Silent when the dispute is not vermögensrechtlich;
    Holds only when E2 to E4 also hold; otherwise Negated. -/
def section287Verdict (f : Section287Facts) : StatutoryVerdict :=
  if f.vermoegensrechtlich then
    (if f.forderungStreitig && f.aufklaerungSchwierig && f.ausserVerhaeltnis
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a vermögensrechtliche Streitigkeit: Abs. 2 is not engaged, even if E2 to E4 hold. -/
def factsSilent : Section287Facts :=
  { vermoegensrechtlich := false, forderungStreitig := true,
    aufklaerungSchwierig := true, ausserVerhaeltnis := true }

/-- Gate met, but the difficulties are not out of proportion (E4 fails). -/
def factsNegated : Section287Facts :=
  { vermoegensrechtlich := true, forderungStreitig := true,
    aufklaerungSchwierig := true, ausserVerhaeltnis := false }

/-- All four conditions hold. -/
def factsHolds : Section287Facts :=
  { vermoegensrechtlich := true, forderungStreitig := true,
    aufklaerungSchwierig := true, ausserVerhaeltnis := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section287Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section287Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section287Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: factsHolds and factsNegated differ only in E4, and the verdict flips
    from Holds to Negated. -/
theorem boundary_witness :
    factsHolds.ausserVerhaeltnis = true ∧ factsNegated.ausserVerhaeltnis = false ∧
    factsHolds.vermoegensrechtlich = factsNegated.vermoegensrechtlich ∧
    factsHolds.forderungStreitig = factsNegated.forderungStreitig ∧
    factsHolds.aufklaerungSchwierig = factsNegated.aufklaerungSchwierig ∧
    section287Verdict factsHolds = StatutoryVerdict.holds ∧
    section287Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces every modelled condition, including the disproportion test. -/
theorem holds_requires_all_elements (f : Section287Facts)
    (h : section287Verdict f = StatutoryVerdict.holds) :
    f.vermoegensrechtlich = true ∧ f.forderungStreitig = true ∧
    f.aufklaerungSchwierig = true ∧ f.ausserVerhaeltnis = true := by
  cases f with
  | mk v w a d =>
    cases v <;> cases w <;> cases a <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the gate E1 is absent. -/
theorem silent_requires_no_gate (f : Section287Facts)
    (h : section287Verdict f = StatutoryVerdict.silent) :
    f.vermoegensrechtlich = false := by
  cases f with
  | mk v w a d =>
    cases v <;> cases w <;> cases a <;> cases d <;> revert h <;> decide

end NormVM.Clusters.ZpoS287
