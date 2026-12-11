import NormVM.DeonticCore

-- BetrVG § 112 Abs. 2 Satz 2 (Einigungsstelle nach gescheiterter Vermittlung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetrvgS112

open NormVM.DeonticCore

/-- The three conditions of BetrVG § 112 Abs. 2 Satz 2 as Boolean facts. -/
structure Section112Facts where
  /-- Satz 1: Interessenausgleich oder Sozialplan kommt nicht zustande (trigger). -/
  einigungNichtZustande : Bool
  /-- Satz 2: kein Vermittlungsersuchen erfolgt oder der Vermittlungsversuch bleibt ergebnislos. -/
  vermittlungGescheitertOderUnterblieben : Bool
  /-- Satz 2: der Unternehmer oder der Betriebsrat ruft die Einigungsstelle an. -/
  anruferUnternehmerOderBetriebsrat : Bool
  deriving DecidableEq, Repr

/-- Number of the three conditions that hold (0 to 3). -/
def Section112Facts.satisfiedCount (f : Section112Facts) : Nat :=
  cond f.einigungNichtZustande 1 0 + cond f.vermittlungGescheitertOderUnterblieben 1 0
    + cond f.anruferUnternehmerOderBetriebsrat 1 0

/-- Three-valued verdict. Silent when no Einigung is missing; Holds only when all
    three conditions hold; otherwise Negated. -/
def section112Verdict (f : Section112Facts) : StatutoryVerdict :=
  if f.einigungNichtZustande then
    (if f.vermittlungGescheitertOderUnterblieben && f.anruferUnternehmerOderBetriebsrat
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Norm not engaged: an Interessenausgleich or Sozialplan was reached. -/
def factsSilent : Section112Facts :=
  { einigungNichtZustande := false, vermittlungGescheitertOderUnterblieben := true,
    anruferUnternehmerOderBetriebsrat := true }

/-- Full case: no Einigung, mediation failed, Unternehmer calls the Einigungsstelle (3 of 3). -/
def factsCall : Section112Facts :=
  { einigungNichtZustande := true, vermittlungGescheitertOderUnterblieben := true,
    anruferUnternehmerOderBetriebsrat := true }

/-- Same case, but no party calls the Einigungsstelle (2 of 3). -/
def factsNoCaller : Section112Facts :=
  { einigungNichtZustande := true, vermittlungGescheitertOderUnterblieben := true,
    anruferUnternehmerOderBetriebsrat := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section112Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: without a caller the Einigungsstelle is not called under Satz 2. -/
theorem negated_witness : section112Verdict factsNoCaller = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section112Verdict factsCall = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: adding the caller flips Negated to Holds (2 of 3 versus 3 of 3). -/
theorem boundary_witness :
    factsNoCaller.satisfiedCount = 2 ∧ factsCall.satisfiedCount = 3 ∧
    section112Verdict factsNoCaller = StatutoryVerdict.negated ∧
    section112Verdict factsCall = StatutoryVerdict.holds ∧
    factsCall.satisfiedCount = factsNoCaller.satisfiedCount + 1 := by
  decide

/-- Holds forces every condition of Satz 2 together with the trigger. -/
theorem holds_requires_all_elements (f : Section112Facts)
    (h : section112Verdict f = StatutoryVerdict.holds) :
    f.einigungNichtZustande = true ∧ f.vermittlungGescheitertOderUnterblieben = true ∧
    f.anruferUnternehmerOderBetriebsrat = true := by
  cases f with
  | mk e v a =>
    cases e <;> cases v <;> cases a <;> revert h <;> decide

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_trigger (f : Section112Facts)
    (h : section112Verdict f = StatutoryVerdict.silent) :
    f.einigungNichtZustande = false := by
  cases f with
  | mk e v a =>
    cases e <;> cases v <;> cases a <;> revert h <;> decide

end NormVM.Clusters.BetrvgS112
