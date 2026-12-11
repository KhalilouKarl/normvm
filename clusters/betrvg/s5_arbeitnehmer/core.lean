import NormVM.DeonticCore

-- BetrVG § 5 Abs. 3 Satz 2 (leitender Angestellter): formal definition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetrvgS5

open NormVM.DeonticCore

/-- The five elements of BetrVG § 5 Abs. 3 Satz 2 as Boolean facts about one person. -/
structure Section5Facts where
  /-- Trigger: nach Arbeitsvertrag und Stellung im Unternehmen oder im Betrieb. -/
  stellungNachVertrag : Bool
  /-- Nr. 1: zur selbständigen Einstellung und Entlassung berechtigt. -/
  einstellungEntlassung : Bool
  /-- Nr. 2: Generalvollmacht oder Prokura, die im Verhältnis zum Arbeitgeber nicht unbedeutend ist. -/
  generalvollmachtOderProkura : Bool
  /-- Nr. 3, Teil 1: regelmäßig sonstige bedeutende Aufgaben mit besonderen Erfahrungen und Kenntnissen. -/
  regelmaessigeAufgaben : Bool
  /-- Nr. 3, Teil 2: Entscheidungen im Wesentlichen frei von Weisungen oder maßgeblich beeinflusst. -/
  entscheidungFrei : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger fails; Holds when the trigger and at least
    one alternative of Abs. 3 Satz 2 Nr. 1 to 3 hold; otherwise Negated. -/
def section5Verdict (f : Section5Facts) : StatutoryVerdict :=
  if f.stellungNachVertrag then
    (if f.einstellungEntlassung || f.generalvollmachtOderProkura
        || (f.regelmaessigeAufgaben && f.entscheidungFrei)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger false: the definition is not engaged. -/
def factsSilent : Section5Facts :=
  { stellungNachVertrag := false, einstellungEntlassung := true,
    generalvollmachtOderProkura := true, regelmaessigeAufgaben := true,
    entscheidungFrei := true }

/-- Trigger true, Nr. 1 alone: Holds. -/
def factsHoldsNr1 : Section5Facts :=
  { stellungNachVertrag := true, einstellungEntlassung := true,
    generalvollmachtOderProkura := false, regelmaessigeAufgaben := false,
    entscheidungFrei := false }

/-- Trigger true, Nr. 1 flipped to false: no alternative holds, Negated. -/
def factsNoAlternative : Section5Facts :=
  { stellungNachVertrag := true, einstellungEntlassung := false,
    generalvollmachtOderProkura := false, regelmaessigeAufgaben := false,
    entscheidungFrei := false }

/-- Trigger true, Nr. 3 with only the first part (no decision element): Negated. -/
def factsAufgabenOhneEntscheidung : Section5Facts :=
  { stellungNachVertrag := true, einstellungEntlassung := false,
    generalvollmachtOderProkura := false, regelmaessigeAufgaben := true,
    entscheidungFrei := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section5Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: trigger holds but no alternative of Nr. 1 to 3 does. -/
theorem negated_witness : section5Verdict factsNoAlternative = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: Nr. 1 holds. -/
theorem holds_witness : section5Verdict factsHoldsNr1 = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Nr. 1 (einstellungEntlassung) changes Holds to Negated. -/
theorem boundary_witness :
    section5Verdict factsHoldsNr1 = StatutoryVerdict.holds ∧
    section5Verdict factsNoAlternative = StatutoryVerdict.negated := by
  decide

/-- Nr. 3 is a conjunction: the first part alone is Negated (second part missing). -/
theorem nr3_conjunction_witness :
    section5Verdict factsAufgabenOhneEntscheidung = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger (the position under employment contract and status). -/
theorem holds_requires_trigger (f : Section5Facts)
    (h : section5Verdict f = StatutoryVerdict.holds) :
    f.stellungNachVertrag = true := by
  cases f with
  | mk s e v a d =>
    cases s <;> cases e <;> cases v <;> cases a <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_trigger (f : Section5Facts)
    (h : section5Verdict f = StatutoryVerdict.silent) :
    f.stellungNachVertrag = false := by
  cases f with
  | mk s e v a d =>
    cases s <;> cases e <;> cases v <;> cases a <;> cases d <;> revert h <;> decide

end NormVM.Clusters.BetrvgS5
