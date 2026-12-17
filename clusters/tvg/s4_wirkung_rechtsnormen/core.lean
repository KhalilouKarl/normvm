import NormVM.DeonticCore

-- TVG § 4 Abs. 1 (unmittelbare und zwingende Wirkung von Tarifnormen).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TvgS4

open NormVM.DeonticCore

/-- The three conditions of TVG § 4 Abs. 1 as Boolean facts about one case. -/
structure Section4Facts where
  /-- E1: Rechtsnorm des Tarifvertrags, die den Inhalt, den Abschluss oder die Beendigung von Arbeitsverhältnissen ordnet. -/
  tarifnormArbeitsverhaeltnis : Bool
  /-- E2: beiderseits Tarifgebundene. -/
  beiderseitsTarifgebunden : Bool
  /-- E3: Parteien fallen unter den Geltungsbereich des Tarifvertrags. -/
  imGeltungsbereich : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when E1 fails (norm not engaged);
    Holds only when E1 to E3 all hold; otherwise Negated. -/
def section4Verdict (f : Section4Facts) : StatutoryVerdict :=
  if f.tarifnormArbeitsverhaeltnis then
    (if f.beiderseitsTarifgebunden && f.imGeltungsbereich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Norm not engaged: no collective-agreement norm on employment terms. -/
def factsSilent : Section4Facts :=
  { tarifnormArbeitsverhaeltnis := false, beiderseitsTarifgebunden := false,
    imGeltungsbereich := false }

/-- Only one side is bound by the collective agreement (E2 fails). -/
def factsOneSided : Section4Facts :=
  { tarifnormArbeitsverhaeltnis := true, beiderseitsTarifgebunden := false,
    imGeltungsbereich := true }

/-- Norm engaged, both sides bound, parties within scope (3 of 3). -/
def factsHolds : Section4Facts :=
  { tarifnormArbeitsverhaeltnis := true, beiderseitsTarifgebunden := true,
    imGeltungsbereich := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section4Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: one-sided binding fails E2. -/
theorem negated_witness : section4Verdict factsOneSided = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section4Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: factsHolds and factsOneSided differ only in E2
    (beiderseits Tarifgebundene); the verdict flips from Holds to Negated. -/
theorem boundary_witness :
    factsHolds.tarifnormArbeitsverhaeltnis = factsOneSided.tarifnormArbeitsverhaeltnis ∧
    factsHolds.imGeltungsbereich = factsOneSided.imGeltungsbereich ∧
    factsHolds.beiderseitsTarifgebunden = true ∧
    factsOneSided.beiderseitsTarifgebunden = false ∧
    section4Verdict factsHolds = StatutoryVerdict.holds ∧
    section4Verdict factsOneSided = StatutoryVerdict.negated := by
  decide

/-- Holds forces every § 4 Abs. 1 element. -/
theorem holds_requires_all_elements (f : Section4Facts)
    (h : section4Verdict f = StatutoryVerdict.holds) :
    f.tarifnormArbeitsverhaeltnis = true ∧ f.beiderseitsTarifgebunden = true ∧
    f.imGeltungsbereich = true := by
  cases f with
  | mk e1 e2 e3 =>
    cases e1 <;> cases e2 <;> cases e3 <;> revert h <;> decide

/-- Silent is reached only when E1 (the norm is engaged) is absent. -/
theorem silent_requires_no_norm (f : Section4Facts)
    (h : section4Verdict f = StatutoryVerdict.silent) :
    f.tarifnormArbeitsverhaeltnis = false := by
  cases f with
  | mk e1 e2 e3 =>
    cases e1 <;> cases e2 <;> cases e3 <;> revert h <;> decide

end NormVM.Clusters.TvgS4
