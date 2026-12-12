import NormVM.DeonticCore

-- ZPO § 540 Abs. 1 Satz 1 (Inhalt des Berufungsurteils): formal content test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS540

open NormVM.DeonticCore

/-- The three § 540 Abs. 1 Satz 1 elements as Boolean facts about one judgment. -/
structure Section540Facts where
  /-- Trigger: the judgment is a Berufungsurteil (applicability only; content is checked by the two conditions). -/
  isBerufungsurteil : Bool
  /-- Nr. 1: Bezugnahme auf die tatsächlichen Feststellungen im angefochtenen Urteil. -/
  bezugnahmeFeststellungen : Bool
  /-- Nr. 2: kurze Begründung für die Abänderung, Aufhebung oder Bestätigung. -/
  kurzeBegruendung : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 540 verdict. Silent when the judgment is not a Berufungsurteil;
    Holds only when Nr. 1 and Nr. 2 both hold; otherwise Negated. -/
def zpo540Verdict (f : Section540Facts) : StatutoryVerdict :=
  if f.isBerufungsurteil then
    (if f.bezugnahmeFeststellungen && f.kurzeBegruendung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a Berufungsurteil: § 540 is not engaged. -/
def factsSilent : Section540Facts :=
  { isBerufungsurteil := false, bezugnahmeFeststellungen := false, kurzeBegruendung := false }

/-- Berufungsurteil without the short reasoning (Nr. 2 missing). -/
def factsNoReasoning : Section540Facts :=
  { isBerufungsurteil := true, bezugnahmeFeststellungen := true, kurzeBegruendung := false }

/-- Berufungsurteil with Bezugnahme and short reasoning (all elements). -/
def factsComplete : Section540Facts :=
  { isBerufungsurteil := true, bezugnahmeFeststellungen := true, kurzeBegruendung := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : zpo540Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a Berufungsurteil without the Nr. 2 reasoning. -/
theorem negated_witness : zpo540Verdict factsNoReasoning = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a Berufungsurteil with Nr. 1 and Nr. 2. -/
theorem holds_witness : zpo540Verdict factsComplete = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two inputs differ only in kurzeBegruendung and flip Holds/Negated. -/
theorem boundary_witness :
    factsComplete.kurzeBegruendung = true ∧ factsNoReasoning.kurzeBegruendung = false ∧
    factsComplete.isBerufungsurteil = factsNoReasoning.isBerufungsurteil ∧
    factsComplete.bezugnahmeFeststellungen = factsNoReasoning.bezugnahmeFeststellungen ∧
    zpo540Verdict factsComplete = StatutoryVerdict.holds ∧
    zpo540Verdict factsNoReasoning = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both Nr. 1 and Nr. 2. -/
theorem holds_requires_each_element (f : Section540Facts)
    (h : zpo540Verdict f = StatutoryVerdict.holds) :
    f.isBerufungsurteil = true ∧ f.bezugnahmeFeststellungen = true ∧
    f.kurzeBegruendung = true := by
  cases f with
  | mk t b k =>
    cases t <;> cases b <;> cases k <;> revert h <;> decide

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_not_engaged (f : Section540Facts)
    (h : zpo540Verdict f = StatutoryVerdict.silent) :
    f.isBerufungsurteil = false := by
  cases f with
  | mk t b k =>
    cases t <;> cases b <;> cases k <;> revert h <;> decide

end NormVM.Clusters.ZpoS540
