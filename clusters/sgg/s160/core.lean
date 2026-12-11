import NormVM.DeonticCore

-- SGG § 160 Abs. 2 (Zulassung der Revision): the three admission grounds as a Boolean test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS160

open NormVM.DeonticCore

/-- Facts about one judgment or decision under review. -/
structure Sgg160Facts where
  /-- E1: Urteil eines Landessozialgerichts oder Beschluss nach § 55a Abs. 5 Satz 1 (trigger). -/
  lsgDecisionUnderReview : Bool
  /-- E2: die Rechtssache hat grundsätzliche Bedeutung (Nr. 1). -/
  grundsaetzlicheBedeutung : Bool
  /-- E3: Abweichung von einer Entscheidung des BSG, des GmS oder des BVerfG, auf der das Urteil beruht (Nr. 2). -/
  abweichungBeruht : Bool
  /-- E4: geltend gemachter Verfahrensmangel, auf dem die Entscheidung beruhen kann (Nr. 3, Satz 1). -/
  verfahrensmangelErheblich : Bool
  /-- E5: Ausschlussregel des Nr. 3 Satz 2 greift (nur §§ 109, 128 Abs. 1 Satz 1 oder § 103, ohne Beweisantrag). -/
  beweisrechtRuegeAusgeschlossen : Bool
  deriving DecidableEq, Repr

/-- The admission grounds of Abs. 2 Nr. 1 to 3 combined. -/
def admissionGround (f : Sgg160Facts) : Bool :=
  f.grundsaetzlicheBedeutung || f.abweichungBeruht
    || (f.verfahrensmangelErheblich && !f.beweisrechtRuegeAusgeschlossen)

/-- Three-valued verdict. Silent when E1 fails; Holds when E1 and at least one ground hold;
    otherwise Negated. -/
def sgg160Verdict (f : Sgg160Facts) : StatutoryVerdict :=
  if f.lsgDecisionUnderReview then
    (if admissionGround f then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No judgment under review: Abs. 2 is not engaged. A ground is present but does not matter. -/
def factsSilent : Sgg160Facts :=
  { lsgDecisionUnderReview := false, grundsaetzlicheBedeutung := true,
    abweichungBeruht := false, verfahrensmangelErheblich := false,
    beweisrechtRuegeAusgeschlossen := false }

/-- LSG judgment with no admission ground: Negated. -/
def factsNegated : Sgg160Facts :=
  { lsgDecisionUnderReview := true, grundsaetzlicheBedeutung := false,
    abweichungBeruht := false, verfahrensmangelErheblich := false,
    beweisrechtRuegeAusgeschlossen := false }

/-- LSG judgment with fundamental significance: Holds. -/
def factsHolds : Sgg160Facts :=
  { lsgDecisionUnderReview := true, grundsaetzlicheBedeutung := true,
    abweichungBeruht := false, verfahrensmangelErheblich := false,
    beweisrechtRuegeAusgeschlossen := false }

/-- Procedural defect open to review (restriction of Satz 2 does not apply): Holds. -/
def factsProcOpen : Sgg160Facts :=
  { lsgDecisionUnderReview := true, grundsaetzlicheBedeutung := false,
    abweichungBeruht := false, verfahrensmangelErheblich := true,
    beweisrechtRuegeAusgeschlossen := false }

/-- Same defect, but resting only on §§ 109, 128 Abs. 1 Satz 1 or § 103 without a Beweisantrag: Negated. -/
def factsProcBarred : Sgg160Facts :=
  { lsgDecisionUnderReview := true, grundsaetzlicheBedeutung := false,
    abweichungBeruht := false, verfahrensmangelErheblich := true,
    beweisrechtRuegeAusgeschlossen := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg160Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : sgg160Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : sgg160Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary at E5: the two procedural facts differ only in the Satz 2 restriction,
    and that single flip moves the verdict from Negated to Holds. -/
theorem boundary_witness :
    factsProcBarred.beweisrechtRuegeAusgeschlossen = true ∧
    factsProcOpen.beweisrechtRuegeAusgeschlossen = false ∧
    factsProcBarred.verfahrensmangelErheblich = factsProcOpen.verfahrensmangelErheblich ∧
    sgg160Verdict factsProcBarred = StatutoryVerdict.negated ∧
    sgg160Verdict factsProcOpen = StatutoryVerdict.holds := by
  decide

/-- Holds forces the judgment under review and at least one admission ground. -/
theorem holds_requires_trigger_and_ground (f : Sgg160Facts)
    (h : sgg160Verdict f = StatutoryVerdict.holds) :
    f.lsgDecisionUnderReview = true ∧ admissionGround f = true := by
  cases f with
  | mk l g a v b =>
    cases l <;> cases g <;> cases a <;> cases v <;> cases b <;> revert h <;> decide

/-- Silent is reached only when no judgment under review is present. -/
theorem silent_requires_no_trigger (f : Sgg160Facts)
    (h : sgg160Verdict f = StatutoryVerdict.silent) :
    f.lsgDecisionUnderReview = false := by
  cases f with
  | mk l g a v b =>
    cases l <;> cases g <;> cases a <;> cases v <;> cases b <;> revert h <;> decide

end NormVM.Clusters.SggS160
