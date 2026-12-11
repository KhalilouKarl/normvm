import NormVM.DeonticCore

-- StGB § 63 Satz 1 (Unterbringung in einem psychiatrischen Krankenhaus): formal test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StgbS63

open NormVM.DeonticCore

/-- The four elements of StGB § 63 Satz 1 as Boolean facts about one case. -/
structure StgbS63Facts where
  /-- Trigger: rechtswidrige Tat im Zustand der Schuldunfähigkeit (§ 20) oder verminderten Schuldfähigkeit (§ 21). -/
  unlawfulActDiminishedCapacity : Bool
  /-- Gesamtwürdigung ergibt: erhebliche rechtswidrige Taten sind infolge des Zustandes zu erwarten. -/
  seriousOffencesExpected : Bool
  /-- Die Taten schädigen oder gefährden Opfer erheblich oder richten schweren wirtschaftlichen Schaden an. -/
  offencesHarmVictimsOrEconomy : Bool
  /-- Der Täter ist deshalb für die Allgemeinheit gefährlich. -/
  dangerousToPublic : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 63 Satz 1 verdict. Silent when the trigger is absent;
    Holds only when all three conditions after the trigger hold; otherwise Negated. -/
def stgbS63Verdict (f : StgbS63Facts) : StatutoryVerdict :=
  if f.unlawfulActDiminishedCapacity then
    (if f.seriousOffencesExpected && f.offencesHarmVictimsOrEconomy && f.dangerousToPublic
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No unlawful act in a state of diminished capacity: § 63 Satz 1 is not engaged. -/
def factsSilent : StgbS63Facts :=
  { unlawfulActDiminishedCapacity := false, seriousOffencesExpected := false,
    offencesHarmVictimsOrEconomy := false, dangerousToPublic := false }

/-- Trigger present, but no finding of expected serious offences (Negated). -/
def factsNoDanger : StgbS63Facts :=
  { unlawfulActDiminishedCapacity := true, seriousOffencesExpected := false,
    offencesHarmVictimsOrEconomy := false, dangerousToPublic := false }

/-- All four elements present (Holds). -/
def factsOrder : StgbS63Facts :=
  { unlawfulActDiminishedCapacity := true, seriousOffencesExpected := true,
    offencesHarmVictimsOrEconomy := true, dangerousToPublic := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : stgbS63Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: trigger present, expected offences absent. -/
theorem negated_witness : stgbS63Verdict factsNoDanger = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all elements present. -/
theorem holds_witness : stgbS63Verdict factsOrder = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: removing only the public-danger finding flips Holds to Negated. -/
theorem boundary_witness :
    stgbS63Verdict factsOrder = StatutoryVerdict.holds ∧
    stgbS63Verdict { factsOrder with dangerousToPublic := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element of § 63 Satz 1, including the trigger. -/
theorem holds_requires_all_elements (f : StgbS63Facts)
    (h : stgbS63Verdict f = StatutoryVerdict.holds) :
    f.unlawfulActDiminishedCapacity = true ∧ f.seriousOffencesExpected = true ∧
    f.offencesHarmVictimsOrEconomy = true ∧ f.dangerousToPublic = true := by
  cases f with
  | mk t e h2 d =>
    cases t <;> cases e <;> cases h2 <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_trigger (f : StgbS63Facts)
    (h : stgbS63Verdict f = StatutoryVerdict.silent) :
    f.unlawfulActDiminishedCapacity = false := by
  cases f with
  | mk t e h2 d =>
    cases t <;> cases e <;> cases h2 <;> cases d <;> revert h <;> decide

end NormVM.Clusters.StgbS63
