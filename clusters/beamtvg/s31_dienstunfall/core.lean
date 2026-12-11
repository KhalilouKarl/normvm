import NormVM.DeonticCore

-- BeamtVG § 31 Abs. 1 Satz 1 (Dienstunfall): definition as Boolean conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BeamtvgS31

open NormVM.DeonticCore

/-- The five conditions of BeamtVG § 31 Abs. 1 Satz 1 as Boolean facts about one event. -/
structure Dienstunfall31Facts where
  /-- E1: auf äußerer Einwirkung beruhend. -/
  aeussereEinwirkung : Bool
  /-- E2: plötzlich. -/
  ploetzlich : Bool
  /-- E3: örtlich und zeitlich bestimmbar. -/
  ortZeitBestimmbar : Bool
  /-- E4 (trigger): einen Körperschaden verursachendes Ereignis. -/
  koerperschaden : Bool
  /-- E5: in Ausübung des Dienstes eingetreten. -/
  inAusuebung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no bodily-injury event is present;
    Holds only when all five conditions hold; otherwise Negated. -/
def dienstunfall31Verdict (f : Dienstunfall31Facts) : StatutoryVerdict :=
  if f.koerperschaden then
    (if f.aeussereEinwirkung && f.ploetzlich && f.ortZeitBestimmbar && f.inAusuebung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No bodily-injury event: § 31 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Dienstunfall31Facts :=
  { aeussereEinwirkung := false, ploetzlich := false, ortZeitBestimmbar := false,
    koerperschaden := false, inAusuebung := false }

/-- Injury without an external, sudden event (Negated, 2 conditions fail). -/
def factsNoExternalEvent : Dienstunfall31Facts :=
  { aeussereEinwirkung := false, ploetzlich := false, ortZeitBestimmbar := true,
    koerperschaden := true, inAusuebung := true }

/-- Event with all five conditions present (Holds). -/
def factsAct : Dienstunfall31Facts :=
  { aeussereEinwirkung := true, ploetzlich := true, ortZeitBestimmbar := true,
    koerperschaden := true, inAusuebung := true }

/-- Same as factsAct except the event did not occur in the exercise of the service. -/
def factsOutsideService : Dienstunfall31Facts :=
  { aeussereEinwirkung := true, ploetzlich := true, ortZeitBestimmbar := true,
    koerperschaden := true, inAusuebung := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : dienstunfall31Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : dienstunfall31Verdict factsNoExternalEvent = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : dienstunfall31Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the service condition changes Holds to Negated. -/
theorem boundary_witness :
    dienstunfall31Verdict factsAct = StatutoryVerdict.holds ∧
    dienstunfall31Verdict factsOutsideService = StatutoryVerdict.negated ∧
    factsAct.inAusuebung = true ∧ factsOutsideService.inAusuebung = false := by
  decide

/-- Holds forces every condition of § 31 Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Dienstunfall31Facts)
    (h : dienstunfall31Verdict f = StatutoryVerdict.holds) :
    f.aeussereEinwirkung = true ∧ f.ploetzlich = true ∧
    f.ortZeitBestimmbar = true ∧ f.koerperschaden = true ∧
    f.inAusuebung = true := by
  cases f with
  | mk a p o k d =>
    cases a <;> cases p <;> cases o <;> cases k <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no bodily-injury event is present. -/
theorem silent_requires_koerperschaden (f : Dienstunfall31Facts)
    (h : dienstunfall31Verdict f = StatutoryVerdict.silent) :
    f.koerperschaden = false := by
  cases f with
  | mk a p o k d =>
    cases a <;> cases p <;> cases o <;> cases k <;> cases d <;> revert h <;> decide

end NormVM.Clusters.BeamtvgS31
