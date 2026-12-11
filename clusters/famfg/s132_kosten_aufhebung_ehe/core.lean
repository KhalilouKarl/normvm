import NormVM.DeonticCore

-- FamFG § 132 Abs. 1 (Kostenverteilung bei Aufhebung der Ehe): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS132

open NormVM.DeonticCore

/-- Conditions of FamFG § 132 Abs. 1 as Boolean facts about one annulment. -/
structure Section132Facts where
  /-- Trigger: die Aufhebung der Ehe wird ausgesprochen. -/
  annulmentPronounced : Bool
  /-- Satz 2, erste Alternative: bei der Eheschließung hat ein Ehegatte allein die Aufhebbarkeit gekannt. -/
  soleKnowledgeOfAnnullability : Bool
  /-- Satz 2, zweite Alternative: arglistige Täuschung oder widerrechtliche Drohung zur Eingehung der Ehe. -/
  inducedByDeceptionOrDuress : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no annulment is pronounced;
    Holds when the annulment is pronounced and at least one alternative of Satz 2 holds;
    otherwise Negated (the default of Satz 1 applies). -/
def section132Verdict (f : Section132Facts) : StatutoryVerdict :=
  if f.annulmentPronounced then
    (if f.soleKnowledgeOfAnnullability || f.inducedByDeceptionOrDuress
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No annulment pronounced: § 132 is not engaged. -/
def factsSilent : Section132Facts :=
  { annulmentPronounced := false, soleKnowledgeOfAnnullability := false,
    inducedByDeceptionOrDuress := false }

/-- Annulment pronounced, first alternative of Satz 2 holds. -/
def factsHolds : Section132Facts :=
  { annulmentPronounced := true, soleKnowledgeOfAnnullability := true,
    inducedByDeceptionOrDuress := false }

/-- Annulment pronounced, second alternative of Satz 2 holds. -/
def factsHoldsAlt : Section132Facts :=
  { annulmentPronounced := true, soleKnowledgeOfAnnullability := false,
    inducedByDeceptionOrDuress := true }

/-- Annulment pronounced, neither alternative holds. -/
def factsNegated : Section132Facts :=
  { annulmentPronounced := true, soleKnowledgeOfAnnullability := false,
    inducedByDeceptionOrDuress := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section132Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section132Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section132Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Second alternative alone is sufficient for Holds. -/
theorem holds_alt_witness : section132Verdict factsHoldsAlt = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the first alternative from absent to present
    turns Negated into Holds. -/
theorem boundary_witness :
    section132Verdict factsNegated = StatutoryVerdict.negated ∧
    section132Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Holds forces the annulment and at least one alternative of Satz 2. -/
theorem holds_requires_annulment_and_alternative (f : Section132Facts)
    (h : section132Verdict f = StatutoryVerdict.holds) :
    f.annulmentPronounced = true ∧
    (f.soleKnowledgeOfAnnullability = true ∨ f.inducedByDeceptionOrDuress = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no annulment is pronounced. -/
theorem silent_requires_no_annulment (f : Section132Facts)
    (h : section132Verdict f = StatutoryVerdict.silent) :
    f.annulmentPronounced = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS132
