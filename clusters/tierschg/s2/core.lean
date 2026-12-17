import NormVM.DeonticCore

-- TierSchG § 2 (Tierhalterpflichten): formal model of the operative sentence with Nr. 1 to Nr. 3.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TierschgS2

open NormVM.DeonticCore

/-- Trigger and the three duty conditions of TierSchG § 2 as Boolean facts about one person and one animal. -/
structure Section2Facts where
  /-- Trigger: wer ein Tier hält, betreut oder zu betreuen hat. -/
  holdsOrCares : Bool
  /-- Nr. 1: angemessen ernähren, pflegen und verhaltensgerecht unterbringen. -/
  appropriateCare : Bool
  /-- Nr. 2: Möglichkeit zu artgemäßer Bewegung nicht so einschränken, dass Schmerzen, vermeidbare Leiden oder Schäden entstehen. -/
  movementNotRestricted : Bool
  /-- Nr. 3: über die erforderlichen Kenntnisse und Fähigkeiten verfügen. -/
  knowledgeSkills : Bool
  deriving DecidableEq, Repr

/-- Three-valued TierSchG § 2 verdict. Silent when the trigger is absent;
    Holds only when the trigger and all three conditions hold; otherwise Negated. -/
def tierschgS2Verdict (f : Section2Facts) : StatutoryVerdict :=
  if f.holdsOrCares then
    (if f.appropriateCare && f.movementNotRestricted && f.knowledgeSkills
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No animal holder, carer or person obliged to care: § 2 is not engaged. -/
def factsSilent : Section2Facts :=
  { holdsOrCares := false, appropriateCare := false, movementNotRestricted := false,
    knowledgeSkills := false }

/-- Keeper whose conditions Nr. 1 and Nr. 2 are met but who lacks the knowledge and skills of Nr. 3. -/
def factsNoKnowledge : Section2Facts :=
  { holdsOrCares := true, appropriateCare := true, movementNotRestricted := true,
    knowledgeSkills := false }

/-- Keeper meeting all four conditions. -/
def factsComplete : Section2Facts :=
  { holdsOrCares := true, appropriateCare := true, movementNotRestricted := true,
    knowledgeSkills := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : tierschgS2Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a keeper lacking the Nr. 3 knowledge and skills. -/
theorem negated_witness : tierschgS2Verdict factsNoKnowledge = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a keeper meeting the trigger and Nr. 1 to Nr. 3. -/
theorem holds_witness : tierschgS2Verdict factsComplete = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two keepers differ only in Nr. 3; adding the knowledge and skills flips Negated to Holds. -/
theorem boundary_witness :
    factsNoKnowledge.knowledgeSkills = false ∧ factsComplete.knowledgeSkills = true ∧
    tierschgS2Verdict factsNoKnowledge = StatutoryVerdict.negated ∧
    tierschgS2Verdict factsComplete = StatutoryVerdict.holds ∧
    factsNoKnowledge.holdsOrCares = factsComplete.holdsOrCares ∧
    factsNoKnowledge.appropriateCare = factsComplete.appropriateCare ∧
    factsNoKnowledge.movementNotRestricted = factsComplete.movementNotRestricted := by
  decide

/-- Holds forces the trigger and every one of the three conditions. -/
theorem holds_requires_all_elements (f : Section2Facts)
    (h : tierschgS2Verdict f = StatutoryVerdict.holds) :
    f.holdsOrCares = true ∧ f.appropriateCare = true ∧
    f.movementNotRestricted = true ∧ f.knowledgeSkills = true := by
  cases f with
  | mk t a m k =>
    cases t <;> cases a <;> cases m <;> cases k <;> revert h <;> decide

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_trigger (f : Section2Facts)
    (h : tierschgS2Verdict f = StatutoryVerdict.silent) :
    f.holdsOrCares = false := by
  cases f with
  | mk t a m k =>
    cases t <;> cases a <;> cases m <;> cases k <;> revert h <;> decide

end NormVM.Clusters.TierschgS2
