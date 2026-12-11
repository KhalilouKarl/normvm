import NormVM.DeonticCore

-- VwVfG § 55 (Vergleichsvertrag): formal conditions of the rule in the sentence.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS55

open NormVM.DeonticCore

/-- Conditions of VwVfG § 55 as Boolean facts about one settlement proposal. -/
structure Section55Facts where
  /-- Trigger: bei verständiger Würdigung des Sachverhalts oder der Rechtslage besteht eine Ungewissheit. -/
  uncertaintyExists : Bool
  /-- Die Ungewissheit wird durch gegenseitiges Nachgeben beseitigt (Vergleich). -/
  resolvedByMutualConcession : Bool
  /-- Die Behörde hält den Abschluss zur Beseitigung der Ungewissheit nach pflichtgemäßem Ermessen für zweckmäßig. -/
  authorityDeemsExpedient : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no uncertainty exists;
    Holds only when the settlement removes it by mutual concession and the authority
    considers the conclusion expedient; otherwise Negated. -/
def section55Verdict (f : Section55Facts) : StatutoryVerdict :=
  if f.uncertaintyExists then
    (if f.resolvedByMutualConcession && f.authorityDeemsExpedient
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No uncertainty: § 55 is not engaged. -/
def factsSilent : Section55Facts :=
  { uncertaintyExists := false, resolvedByMutualConcession := false,
    authorityDeemsExpedient := false }

/-- Uncertainty exists, the settlement removes it by mutual concession, and the authority
    considers it expedient (all conditions met). -/
def factsHolds : Section55Facts :=
  { uncertaintyExists := true, resolvedByMutualConcession := true,
    authorityDeemsExpedient := true }

/-- Uncertainty exists, but the authority does not consider the settlement expedient. -/
def factsNotExpedient : Section55Facts :=
  { uncertaintyExists := true, resolvedByMutualConcession := true,
    authorityDeemsExpedient := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section55Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section55Verdict factsNotExpedient = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section55Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the expedience finding from present to absent turns Holds into
    Negated. -/
theorem boundary_witness :
    section55Verdict factsHolds = StatutoryVerdict.holds ∧
    section55Verdict factsNotExpedient = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition: uncertainty, removal by mutual concession and expedience. -/
theorem holds_requires_all_elements (f : Section55Facts)
    (h : section55Verdict f = StatutoryVerdict.holds) :
    f.uncertaintyExists = true ∧ f.resolvedByMutualConcession = true ∧
    f.authorityDeemsExpedient = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no uncertainty exists. -/
theorem silent_requires_no_uncertainty (f : Section55Facts)
    (h : section55Verdict f = StatutoryVerdict.silent) :
    f.uncertaintyExists = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwvfgS55
