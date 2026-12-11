import NormVM.DeonticCore

-- VwGO § 132 Abs. 2 (Zulassung der Revision): admission conditions as Boolean facts.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS132

open NormVM.DeonticCore

/-- Facts for VwGO § 132 Abs. 2. The first field is the scope trigger; the other five
    are the conditions of Nr. 1 to Nr. 3. -/
structure Section132Facts where
  /-- Urteil des OVG (§ 49 Nr. 1) oder Beschluss nach § 47 Abs. 5 Satz 1 (scope). -/
  ovgDecisionInScope : Bool
  /-- Nr. 1: die Rechtssache hat grundsätzliche Bedeutung. -/
  grundsaetzlicheBedeutung : Bool
  /-- Nr. 2: das Urteil weicht von einer höherrichterlichen Entscheidung ab. -/
  abweichtVonHoeherrichterlicherEntscheidung : Bool
  /-- Nr. 2: und auf dieser Abweichung beruht das Urteil. -/
  beruhtAufAbweichung : Bool
  /-- Nr. 3: ein Verfahrensmangel wird geltend gemacht. -/
  verfahrensmangelGeltendGemacht : Bool
  /-- Nr. 3: ein Verfahrensmangel liegt vor, auf dem die Entscheidung beruhen kann. -/
  verfahrensmangelVorliegendErheblich : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict for § 132 Abs. 2. Silent when the scope trigger is absent;
    Holds when Nr. 1, or Nr. 2 (both parts), or Nr. 3 (both parts) is met; otherwise Negated. -/
def revisionVerdict (f : Section132Facts) : StatutoryVerdict :=
  if f.ovgDecisionInScope then
    (if f.grundsaetzlicheBedeutung
        || (f.abweichtVonHoeherrichterlicherEntscheidung && f.beruhtAufAbweichung)
        || (f.verfahrensmangelGeltendGemacht && f.verfahrensmangelVorliegendErheblich)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No OVG decision in scope: § 132 Abs. 2 is not engaged. -/
def factsSilent : Section132Facts :=
  { ovgDecisionInScope := false, grundsaetzlicheBedeutung := false,
    abweichtVonHoeherrichterlicherEntscheidung := false, beruhtAufAbweichung := false,
    verfahrensmangelGeltendGemacht := false, verfahrensmangelVorliegendErheblich := false }

/-- In scope, but no admission ground is met. -/
def factsNoGround : Section132Facts :=
  { ovgDecisionInScope := true, grundsaetzlicheBedeutung := false,
    abweichtVonHoeherrichterlicherEntscheidung := false, beruhtAufAbweichung := false,
    verfahrensmangelGeltendGemacht := false, verfahrensmangelVorliegendErheblich := false }

/-- In scope, with fundamental significance (Nr. 1) as the only ground. -/
def factsNr1 : Section132Facts :=
  { ovgDecisionInScope := true, grundsaetzlicheBedeutung := true,
    abweichtVonHoeherrichterlicherEntscheidung := false, beruhtAufAbweichung := false,
    verfahrensmangelGeltendGemacht := false, verfahrensmangelVorliegendErheblich := false }

/-- In scope, deviation present but not shown to rest on it (Nr. 2 fails). -/
def factsAbweichungOhneBeruhen : Section132Facts :=
  { ovgDecisionInScope := true, grundsaetzlicheBedeutung := false,
    abweichtVonHoeherrichterlicherEntscheidung := true, beruhtAufAbweichung := false,
    verfahrensmangelGeltendGemacht := false, verfahrensmangelVorliegendErheblich := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : revisionVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: in scope, no ground met. -/
theorem negated_witness : revisionVerdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: fundamental significance (Nr. 1). -/
theorem holds_witness : revisionVerdict factsNr1 = StatutoryVerdict.holds := by
  decide

/-- Boundary witnesses. Nr. 1 alone flips Negated to Holds (one element differs);
    for Nr. 2, the deviation without the causal link stays Negated, and adding
    "beruht" flips it to Holds. -/
theorem boundary_witness :
    revisionVerdict factsNoGround = StatutoryVerdict.negated ∧
    revisionVerdict factsNr1 = StatutoryVerdict.holds ∧
    revisionVerdict factsAbweichungOhneBeruhen = StatutoryVerdict.negated ∧
    revisionVerdict { factsAbweichungOhneBeruhen with beruhtAufAbweichung := true }
      = StatutoryVerdict.holds := by
  decide

/-- Holds forces the scope trigger. -/
theorem holds_requires_scope (f : Section132Facts)
    (h : revisionVerdict f = StatutoryVerdict.holds) :
    f.ovgDecisionInScope = true := by
  cases f with
  | mk o g a b m e =>
    cases o <;> cases g <;> cases a <;> cases b <;> cases m <;> cases e <;> revert h <;> decide

end NormVM.Clusters.VwgoS132
