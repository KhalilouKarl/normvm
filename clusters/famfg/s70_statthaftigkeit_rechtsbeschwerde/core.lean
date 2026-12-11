import NormVM.DeonticCore

-- FamFG § 70 Abs. 1 (Statthaftigkeit der Rechtsbeschwerde): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS70

open NormVM.DeonticCore

/-- The three conditions of FamFG § 70 Abs. 1 as Boolean facts about one decision. -/
structure Section70Facts where
  /-- E1: Die Rechtsbeschwerde ist eine Rechtsbeschwerde eines Beteiligten. -/
  rechtsbeschwerdeEinesBeteiligten : Bool
  /-- E2: Zugelassen vom Beschwerdegericht oder, im ersten Rechtszug, vom Oberlandesgericht. -/
  zulassungDurchBeschwerdegerichtOderOlg : Bool
  /-- E3: Die Zulassung ist in dem Beschluss ausgesprochen. -/
  zulassungInDemBeschluss : Bool
  deriving DecidableEq, Repr

/-- Number of the three § 70 Abs. 1 conditions that hold (0 to 3). -/
def Section70Facts.satisfiedCount (f : Section70Facts) : Nat :=
  cond f.rechtsbeschwerdeEinesBeteiligten 1 0 + cond f.zulassungDurchBeschwerdegerichtOderOlg 1 0
    + cond f.zulassungInDemBeschluss 1 0

/-- Three-valued verdict. Silent when no Rechtsbeschwerde of a party is present;
    Holds only when the admission by the court is stated in the decision; otherwise Negated. -/
def section70Verdict (f : Section70Facts) : StatutoryVerdict :=
  if f.rechtsbeschwerdeEinesBeteiligten then
    (if f.zulassungDurchBeschwerdegerichtOderOlg && f.zulassungInDemBeschluss
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Rechtsbeschwerde of a party: § 70 Abs. 1 is not engaged. -/
def factsSilent : Section70Facts :=
  { rechtsbeschwerdeEinesBeteiligten := false, zulassungDurchBeschwerdegerichtOderOlg := false,
    zulassungInDemBeschluss := false }

/-- Party's Rechtsbeschwerde without any admission in the decision (0 of 2 admission conditions). -/
def factsNoAdmission : Section70Facts :=
  { rechtsbeschwerdeEinesBeteiligten := true, zulassungDurchBeschwerdegerichtOderOlg := false,
    zulassungInDemBeschluss := false }

/-- Party's Rechtsbeschwerde admitted by the court in the decision itself (3 of 3). -/
def factsAdmitted : Section70Facts :=
  { rechtsbeschwerdeEinesBeteiligten := true, zulassungDurchBeschwerdegerichtOderOlg := true,
    zulassungInDemBeschluss := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section70Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a party's Rechtsbeschwerde without admission. -/
theorem negated_witness : section70Verdict factsNoAdmission = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a party's Rechtsbeschwerde admitted in the decision. -/
theorem holds_witness : section70Verdict factsAdmitted = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: removing the admission statement from the decision (E3) flips
    Holds to Negated; the satisfied count drops from 3 to 2. -/
theorem boundary_witness :
    (Section70Facts.satisfiedCount
        { rechtsbeschwerdeEinesBeteiligten := true, zulassungDurchBeschwerdegerichtOderOlg := true,
          zulassungInDemBeschluss := true } = 3) ∧
    (Section70Facts.satisfiedCount
        { rechtsbeschwerdeEinesBeteiligten := true, zulassungDurchBeschwerdegerichtOderOlg := true,
          zulassungInDemBeschluss := false } = 2) ∧
    section70Verdict
        { rechtsbeschwerdeEinesBeteiligten := true, zulassungDurchBeschwerdegerichtOderOlg := true,
          zulassungInDemBeschluss := true } = StatutoryVerdict.holds ∧
    section70Verdict
        { rechtsbeschwerdeEinesBeteiligten := true, zulassungDurchBeschwerdegerichtOderOlg := true,
          zulassungInDemBeschluss := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every § 70 Abs. 1 condition. -/
theorem holds_requires_all_elements (f : Section70Facts)
    (h : section70Verdict f = StatutoryVerdict.holds) :
    f.rechtsbeschwerdeEinesBeteiligten = true ∧ f.zulassungDurchBeschwerdegerichtOderOlg = true ∧
    f.zulassungInDemBeschluss = true := by
  cases f with
  | mk r g b =>
    cases r <;> cases g <;> cases b <;> revert h <;> decide

/-- Silent is reached only when no Rechtsbeschwerde of a party is present. -/
theorem silent_requires_no_appeal (f : Section70Facts)
    (h : section70Verdict f = StatutoryVerdict.silent) :
    f.rechtsbeschwerdeEinesBeteiligten = false := by
  cases f with
  | mk r g b =>
    cases r <;> cases g <;> cases b <;> revert h <;> decide

end NormVM.Clusters.FamfgS70
