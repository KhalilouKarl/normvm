import NormVM.DeonticCore

-- InsO § 131 Abs. 1 (Inkongruente Deckung): formal definition over four Boolean elements.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.InsoS131

open NormVM.DeonticCore

/-- The four modelled elements of InsO § 131 Abs. 1 as Boolean facts about one act. -/
structure Section131Facts where
  /-- E1: Handlung gewährt oder ermöglicht eine nicht oder nicht in der Art oder nicht zu der Zeit beanspruchbare Sicherung oder Befriedigung (trigger). -/
  inkongruenteGewaehrung : Bool
  /-- E2: Handlung im letzten Monat vor dem Eröffnungsantrag oder nach diesem Antrag (Nr. 1). -/
  imLetztenMonat : Bool
  /-- E3: Handlung innerhalb des zweiten oder dritten Monats vor dem Eröffnungsantrag (Nr. 2 und Nr. 3). -/
  imZweitenOderDrittenMonat : Bool
  /-- E4: Schuldner zur Zeit der Handlung zahlungsunfähig (Nr. 2) oder Gläubiger kannte die Benachteiligung (Nr. 3). -/
  zahlungsunfaehigkeitOderKenntnis : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when E1 fails; Holds when E2 or (E3 and E4); otherwise Negated. -/
def section131Verdict (f : Section131Facts) : StatutoryVerdict :=
  if f.inkongruenteGewaehrung then
    (if f.imLetztenMonat || (f.imZweitenOderDrittenMonat && f.zahlungsunfaehigkeitOderKenntnis)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger off: no incongruent coverage, § 131 Abs. 1 is not engaged. -/
def factsSilent : Section131Facts :=
  { inkongruenteGewaehrung := false, imLetztenMonat := true,
    imZweitenOderDrittenMonat := true, zahlungsunfaehigkeitOderKenntnis := true }

/-- Trigger on, no timing condition met (4 elements tested, E2 and E3 false). -/
def factsNegated : Section131Facts :=
  { inkongruenteGewaehrung := true, imLetztenMonat := false,
    imZweitenOderDrittenMonat := false, zahlungsunfaehigkeitOderKenntnis := false }

/-- Holds through Nr. 1: act in the last month before or after the application. -/
def factsHoldsNr1 : Section131Facts :=
  { inkongruenteGewaehrung := true, imLetztenMonat := true,
    imZweitenOderDrittenMonat := false, zahlungsunfaehigkeitOderKenntnis := false }

/-- Holds through Nr. 2: act in the second or third month and debtor insolvent. -/
def factsHoldsNr2 : Section131Facts :=
  { inkongruenteGewaehrung := true, imLetztenMonat := false,
    imZweitenOderDrittenMonat := true, zahlungsunfaehigkeitOderKenntnis := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section131Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: incongruent act outside the timing window. -/
theorem negated_witness : section131Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness through Nr. 1. -/
theorem holds_witness : section131Verdict factsHoldsNr1 = StatutoryVerdict.holds := by
  decide

/-- Boundary: in the second or third month, the insolvency or knowledge element flips
    Holds to Negated, and the two verdicts differ in exactly one element. -/
theorem boundary_witness :
    section131Verdict factsHoldsNr2 = StatutoryVerdict.holds ∧
    section131Verdict { factsHoldsNr2 with zahlungsunfaehigkeitOderKenntnis := false }
      = StatutoryVerdict.negated := by
  decide

/-- Holds requires E1 (trigger) and either E2 or both E3 and E4. -/
theorem holds_requires_trigger_and_timing (f : Section131Facts)
    (h : section131Verdict f = StatutoryVerdict.holds) :
    f.inkongruenteGewaehrung = true ∧
    (f.imLetztenMonat = true ∨
      (f.imZweitenOderDrittenMonat = true ∧ f.zahlungsunfaehigkeitOderKenntnis = true)) := by
  cases f with
  | mk e1 e2 e3 e4 =>
    cases e1 <;> cases e2 <;> cases e3 <;> cases e4 <;> revert h <;> decide

/-- Silent is reached only when E1 (the trigger) is absent. -/
theorem silent_requires_no_trigger (f : Section131Facts)
    (h : section131Verdict f = StatutoryVerdict.silent) :
    f.inkongruenteGewaehrung = false := by
  cases f with
  | mk e1 e2 e3 e4 =>
    cases e1 <;> cases e2 <;> cases e3 <;> cases e4 <;> revert h <;> decide

end NormVM.Clusters.InsoS131
