import NormVM.DeonticCore

-- BetrVG § 103 Abs. 3 (Versetzung der in Absatz 1 genannten Personen).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetrvgS103

open NormVM.DeonticCore

/-- The four conditions of BetrVG § 103 Abs. 3 as Boolean facts about one transfer. -/
structure Section103Facts where
  /-- Eine Versetzung wird angeordnet (Auslöser). -/
  versetzung : Bool
  /-- Person gehört zu den in Absatz 1 genannten Personen. -/
  protectedPerson : Bool
  /-- Versetzung würde zu einem Verlust des Amtes oder der Wählbarkeit führen. -/
  verlustAmtOderWaehlbarkeit : Bool
  /-- Der betroffene Arbeitnehmer ist mit der Versetzung einverstanden. -/
  einverstanden : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no transfer is ordered; Holds when the
    protected-person and loss-of-office conditions hold and the employee has
    not agreed; otherwise Negated. -/
def section103Verdict (f : Section103Facts) : StatutoryVerdict :=
  if f.versetzung then
    (if f.protectedPerson && f.verlustAmtOderWaehlbarkeit && !f.einverstanden
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No transfer ordered: § 103 Abs. 3 is not engaged. -/
def factsSilent : Section103Facts :=
  { versetzung := false, protectedPerson := true,
    verlustAmtOderWaehlbarkeit := true, einverstanden := false }

/-- Transfer of a protected person causing loss of office, no agreement (4 of 4). -/
def factsAct : Section103Facts :=
  { versetzung := true, protectedPerson := true,
    verlustAmtOderWaehlbarkeit := true, einverstanden := false }

/-- Same transfer, but the employee agreed (boundary: only `einverstanden` differs). -/
def factsEinverstanden : Section103Facts :=
  { versetzung := true, protectedPerson := true,
    verlustAmtOderWaehlbarkeit := true, einverstanden := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section103Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the employee agreed to the transfer. -/
theorem negated_witness : section103Verdict factsEinverstanden = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section103Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only `einverstanden` moves the verdict from Holds to Negated. -/
theorem boundary_witness :
    section103Verdict factsAct = StatutoryVerdict.holds ∧
    section103Verdict factsEinverstanden = StatutoryVerdict.negated ∧
    factsAct.einverstanden = false ∧ factsEinverstanden.einverstanden = true ∧
    factsAct.protectedPerson = factsEinverstanden.protectedPerson ∧
    factsAct.verlustAmtOderWaehlbarkeit = factsEinverstanden.verlustAmtOderWaehlbarkeit ∧
    factsAct.versetzung = factsEinverstanden.versetzung := by
  decide

/-- Holds forces the transfer trigger and every required condition, including absence of agreement. -/
theorem holds_requires_all_elements (f : Section103Facts)
    (h : section103Verdict f = StatutoryVerdict.holds) :
    f.versetzung = true ∧ f.protectedPerson = true ∧
    f.verlustAmtOderWaehlbarkeit = true ∧ f.einverstanden = false := by
  cases f with
  | mk v p l e =>
    cases v <;> cases p <;> cases l <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no transfer is ordered. -/
theorem silent_requires_no_transfer (f : Section103Facts)
    (h : section103Verdict f = StatutoryVerdict.silent) :
    f.versetzung = false := by
  cases f with
  | mk v p l e =>
    cases v <;> cases p <;> cases l <;> cases e <;> revert h <;> decide

end NormVM.Clusters.BetrvgS103
