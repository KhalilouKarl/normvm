import NormVM.DeonticCore

-- ZPO § 47 Abs. 1 (Handlungen eines abgelehnten Richters vor Erledigung des Ablehnungsgesuchs).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS47

open NormVM.DeonticCore

/-- Conditions of ZPO § 47 Abs. 1 Satz 1 as Boolean facts about one act of a judge. -/
structure Section47Facts where
  /-- Ein abgelehnter Richter: gegen den Richter ist ein Ablehnungsgesuch gerichtet. -/
  richterAbgelehnt : Bool
  /-- Vor Erledigung des Ablehnungsgesuchs: die Handlung wird vor dessen Erledigung vorgenommen. -/
  vorErledigung : Bool
  /-- Handlungen, die keinen Aufschub gestatten. -/
  keinenAufschubGestattet : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the judge is not challenged or the challenge request is
    already decided; Holds when the act permits no delay; otherwise Negated. -/
def section47Verdict (f : Section47Facts) : StatutoryVerdict :=
  if f.richterAbgelehnt && f.vorErledigung then
    (if f.keinenAufschubGestattet then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No challenged judge acting before the decision: § 47 Abs. 1 is not engaged. -/
def factsSilent : Section47Facts :=
  { richterAbgelehnt := false, vorErledigung := false, keinenAufschubGestattet := false }

/-- Challenged judge acts before the decision, and the act permits no delay (all conditions met). -/
def factsHolds : Section47Facts :=
  { richterAbgelehnt := true, vorErledigung := true, keinenAufschubGestattet := true }

/-- Same as factsHolds, but the act permits delay. -/
def factsDelayable : Section47Facts :=
  { richterAbgelehnt := true, vorErledigung := true, keinenAufschubGestattet := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section47Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section47Verdict factsDelayable = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section47Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the keinen-Aufschub condition from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section47Verdict factsHolds = StatutoryVerdict.holds ∧
    section47Verdict factsDelayable = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section47Facts)
    (h : section47Verdict f = StatutoryVerdict.holds) :
    f.richterAbgelehnt = true ∧ f.vorErledigung = true ∧ f.keinenAufschubGestattet = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the judge is not challenged or the decision is already made. -/
theorem silent_requires_not_engaged (f : Section47Facts)
    (h : section47Verdict f = StatutoryVerdict.silent) :
    f.richterAbgelehnt = false ∨ f.vorErledigung = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS47
