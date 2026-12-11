import NormVM.DeonticCore

-- VwGO § 124 Abs. 2 (Zulassungsgründe der Berufung): formal admission test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS124

open NormVM.DeonticCore

/-- Scope element (E0) and the five alternative grounds of § 124 Abs. 2 Nr. 1 to 5 as Boolean facts. -/
structure Section124Facts where
  /-- E0: Endurteil (einschließlich Teilurteil) oder Zwischenurteil nach § 124 Abs. 1. -/
  berufungsfaehigesUrteil : Bool
  /-- E1: ernstliche Zweifel an der Richtigkeit des Urteils (Nr. 1). -/
  ernstlicheZweifel : Bool
  /-- E2: besondere tatsächliche oder rechtliche Schwierigkeiten (Nr. 2). -/
  besondereSchwierigkeiten : Bool
  /-- E3: grundsätzliche Bedeutung der Rechtssache (Nr. 3). -/
  grundsaetzlicheBedeutung : Bool
  /-- E4: Abweichung von einer genannten Entscheidung, die auf der Abweichung beruht (Nr. 4). -/
  abweichungBeruhend : Bool
  /-- E5: geltend gemachter und vorliegender Verfahrensmangel, auf dem die Entscheidung beruhen kann (Nr. 5). -/
  verfahrensmangel : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 124 Abs. 2 verdict. Silent when the scope element E0 is absent;
    Holds when E0 holds and at least one ground Nr. 1 to 5 holds; otherwise Negated. -/
def verdictOf (f : Section124Facts) : StatutoryVerdict :=
  if f.berufungsfaehigesUrteil then
    (if f.ernstlicheZweifel || f.besondereSchwierigkeiten || f.grundsaetzlicheBedeutung
        || f.abweichungBeruhend || f.verfahrensmangel
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No appealable judgment: § 124 is not engaged. -/
def factsSilent : Section124Facts :=
  { berufungsfaehigesUrteil := false, ernstlicheZweifel := false,
    besondereSchwierigkeiten := false, grundsaetzlicheBedeutung := false,
    abweichungBeruhend := false, verfahrensmangel := false }

/-- Appealable judgment, but no ground of Nr. 1 to 5 is present. -/
def factsNegated : Section124Facts :=
  { berufungsfaehigesUrteil := true, ernstlicheZweifel := false,
    besondereSchwierigkeiten := false, grundsaetzlicheBedeutung := false,
    abweichungBeruhend := false, verfahrensmangel := false }

/-- Appealable judgment with serious doubts as to correctness (Nr. 1). -/
def factsHolds : Section124Facts :=
  { berufungsfaehigesUrteil := true, ernstlicheZweifel := true,
    besondereSchwierigkeiten := false, grundsaetzlicheBedeutung := false,
    abweichungBeruhend := false, verfahrensmangel := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : verdictOf factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: appealable judgment, no ground of Nr. 1 to 5. -/
theorem negated_witness : verdictOf factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: serious doubts as to correctness (Nr. 1). -/
theorem holds_witness : verdictOf factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two inputs differ only in E1 (ernstliche Zweifel),
    and that single change flips Negated to Holds. -/
theorem boundary_witness :
    verdictOf factsNegated = StatutoryVerdict.negated ∧
    verdictOf factsHolds = StatutoryVerdict.holds ∧
    factsNegated.ernstlicheZweifel = false ∧ factsHolds.ernstlicheZweifel = true ∧
    factsHolds.berufungsfaehigesUrteil = factsNegated.berufungsfaehigesUrteil ∧
    factsHolds.besondereSchwierigkeiten = factsNegated.besondereSchwierigkeiten ∧
    factsHolds.grundsaetzlicheBedeutung = factsNegated.grundsaetzlicheBedeutung ∧
    factsHolds.abweichungBeruhend = factsNegated.abweichungBeruhend ∧
    factsHolds.verfahrensmangel = factsNegated.verfahrensmangel := by
  decide

/-- Holds forces the scope element E0 (appealable judgment). -/
theorem holds_requires_trigger (f : Section124Facts)
    (h : verdictOf f = StatutoryVerdict.holds) :
    f.berufungsfaehigesUrteil = true := by
  cases f with
  | mk u e b g a v =>
    cases u <;> cases e <;> cases b <;> cases g <;> cases a <;> cases v <;> revert h <;> decide

/-- Holds forces at least one of the alternative grounds Nr. 1 to 5. -/
theorem holds_requires_some_ground (f : Section124Facts)
    (h : verdictOf f = StatutoryVerdict.holds) :
    f.ernstlicheZweifel = true ∨ f.besondereSchwierigkeiten = true ∨
    f.grundsaetzlicheBedeutung = true ∨ f.abweichungBeruhend = true ∨
    f.verfahrensmangel = true := by
  cases f with
  | mk u e b g a v =>
    cases u <;> cases e <;> cases b <;> cases g <;> cases a <;> cases v <;> revert h <;> decide

end NormVM.Clusters.VwgoS124
