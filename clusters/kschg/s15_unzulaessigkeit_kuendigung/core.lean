import NormVM.DeonticCore

-- KSchG § 15 Abs. 1 Satz 1 (Unzulässigkeit der Kündigung): formal definition of the
-- three conditions of the exception clause. Scientific research artifact.
-- Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.KschgS15

open NormVM.DeonticCore

/-- The three conditions of KSchG § 15 Abs. 1 Satz 1 as Boolean facts about one dismissal. -/
structure Section15Facts where
  /-- E1 (trigger): Mitglied eines Betriebsrats, einer JAV, einer Bordvertretung oder eines Seebetriebsrats. -/
  protectedBodyMember : Bool
  /-- E2: Tatsachen für Kündigung aus wichtigem Grund ohne Einhaltung einer Kündigungsfrist. -/
  goodCauseDismissal : Bool
  /-- E3: nach § 103 BetrVG erforderliche Zustimmung liegt vor oder ist gerichtlich ersetzt. -/
  consentOrCourtReplacement : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when E1 fails. Holds when E1, E2 and E3 all hold.
    Otherwise Negated. -/
def section15Verdict (f : Section15Facts) : StatutoryVerdict :=
  if f.protectedBodyMember then
    (if f.goodCauseDismissal && f.consentOrCourtReplacement
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No protected body membership: § 15 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section15Facts :=
  { protectedBodyMember := false, goodCauseDismissal := false,
    consentOrCourtReplacement := false }

/-- Member of a protected body, with the exception conditions met except consent (2 of 3). -/
def factsNegated : Section15Facts :=
  { protectedBodyMember := true, goodCauseDismissal := true,
    consentOrCourtReplacement := false }

/-- Member of a protected body, with all three conditions met (3 of 3). -/
def factsHolds : Section15Facts :=
  { protectedBodyMember := true, goodCauseDismissal := true,
    consentOrCourtReplacement := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section15Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: consent missing while the other two conditions hold. -/
theorem negated_witness : section15Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions hold. -/
theorem holds_witness : section15Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two inputs differ only in E3 (consent), and the verdict flips
    from Negated to Holds. -/
theorem boundary_witness :
    section15Verdict factsNegated = StatutoryVerdict.negated ∧
    section15Verdict factsHolds = StatutoryVerdict.holds ∧
    factsHolds.protectedBodyMember = factsNegated.protectedBodyMember ∧
    factsHolds.goodCauseDismissal = factsNegated.goodCauseDismissal ∧
    factsNegated.consentOrCourtReplacement = false ∧
    factsHolds.consentOrCourtReplacement = true := by
  decide

/-- Holds forces every condition of the exception clause, including E2 and E3. -/
theorem holds_requires_all_elements (f : Section15Facts)
    (h : section15Verdict f = StatutoryVerdict.holds) :
    f.protectedBodyMember = true ∧ f.goodCauseDismissal = true ∧
    f.consentOrCourtReplacement = true := by
  cases f with
  | mk e1 e2 e3 =>
    cases e1 <;> cases e2 <;> cases e3 <;> revert h <;> decide

/-- Silent is reached only when E1 (protected body membership) is absent. -/
theorem silent_requires_no_member (f : Section15Facts)
    (h : section15Verdict f = StatutoryVerdict.silent) :
    f.protectedBodyMember = false := by
  cases f with
  | mk e1 e2 e3 =>
    cases e1 <;> cases e2 <;> cases e3 <;> revert h <;> decide

end NormVM.Clusters.KschgS15
