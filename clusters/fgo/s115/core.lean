import NormVM.DeonticCore

-- FGO § 115 Abs. 2 (Zulassung der Revision): formal condition set.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FgoS115

open NormVM.DeonticCore

/-- The four elements of FGO § 115 Abs. 2 as Boolean facts about one case. -/
structure Section115Facts where
  /-- E0: Über die Zulassung der Revision ist nach Abs. 2 zu entscheiden. -/
  revisionZulassungsfrage : Bool
  /-- Nr. 1: die Rechtssache hat grundsätzliche Bedeutung. -/
  grundsaetzlicheBedeutung : Bool
  /-- Nr. 2: Fortbildung des Rechts oder Sicherung einer einheitlichen Rechtsprechung erfordert eine Entscheidung des Bundesfinanzhofs. -/
  fortbildungOderEinheitlichkeit : Bool
  /-- Nr. 3: ein Verfahrensmangel wird geltend gemacht und liegt vor, auf dem die Entscheidung beruhen kann. -/
  verfahrensmangel : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the admission question is not engaged;
    Holds when at least one of Nr. 1 to Nr. 3 is met; otherwise Negated. -/
def section115Verdict (f : Section115Facts) : StatutoryVerdict :=
  if f.revisionZulassungsfrage then
    (if f.grundsaetzlicheBedeutung || f.fortbildungOderEinheitlichkeit || f.verfahrensmangel
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Admission question not engaged. -/
def factsSilent : Section115Facts :=
  { revisionZulassungsfrage := false, grundsaetzlicheBedeutung := true,
    fortbildungOderEinheitlichkeit := true, verfahrensmangel := true }

/-- Admission question engaged, but no ground of Nr. 1 to Nr. 3 is met. -/
def factsNoGround : Section115Facts :=
  { revisionZulassungsfrage := true, grundsaetzlicheBedeutung := false,
    fortbildungOderEinheitlichkeit := false, verfahrensmangel := false }

/-- Admission question engaged, and fundamental significance (Nr. 1) is met. -/
def factsGroundNr1 : Section115Facts :=
  { revisionZulassungsfrage := true, grundsaetzlicheBedeutung := true,
    fortbildungOderEinheitlichkeit := false, verfahrensmangel := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section115Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: no ground of Nr. 1 to Nr. 3 is met. -/
theorem negated_witness : section115Verdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: fundamental significance (Nr. 1) is met. -/
theorem holds_witness : section115Verdict factsGroundNr1 = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only Nr. 1 from false to true moves the verdict
    from Negated to Holds, with all other elements unchanged. -/
theorem boundary_witness :
    section115Verdict factsNoGround = StatutoryVerdict.negated ∧
    section115Verdict factsGroundNr1 = StatutoryVerdict.holds ∧
    factsNoGround.revisionZulassungsfrage = factsGroundNr1.revisionZulassungsfrage ∧
    factsNoGround.fortbildungOderEinheitlichkeit = factsGroundNr1.fortbildungOderEinheitlichkeit ∧
    factsNoGround.verfahrensmangel = factsGroundNr1.verfahrensmangel ∧
    factsNoGround.grundsaetzlicheBedeutung = false ∧
    factsGroundNr1.grundsaetzlicheBedeutung = true := by
  decide

/-- Holds forces the admission question to be engaged. -/
theorem holds_requires_zulassungsfrage (f : Section115Facts)
    (h : section115Verdict f = StatutoryVerdict.holds) :
    f.revisionZulassungsfrage = true := by
  cases f with
  | mk z g fb v => cases z <;> cases g <;> cases fb <;> cases v <;> revert h <;> decide

/-- Holds forces at least one of Nr. 1 to Nr. 3. -/
theorem holds_requires_some_ground (f : Section115Facts)
    (h : section115Verdict f = StatutoryVerdict.holds) :
    f.grundsaetzlicheBedeutung = true ∨ f.fortbildungOderEinheitlichkeit = true ∨
    f.verfahrensmangel = true := by
  cases f with
  | mk z g fb v => cases z <;> cases g <;> cases fb <;> cases v <;> revert h <;> decide

end NormVM.Clusters.FgoS115
