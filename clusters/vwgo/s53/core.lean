import NormVM.DeonticCore

-- VwGO § 53 Abs. 1 (Bestimmung des zuständigen Gerichts durch das nächsthöhere Gericht): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS53

open NormVM.DeonticCore

/-- Conditions of VwGO § 53 Abs. 1 as Boolean facts about one competence question. -/
structure Section53Facts where
  /-- Trigger: die Zuständigkeit innerhalb der Verwaltungsgerichtsbarkeit ist für den Rechtsstreit zu bestimmen. -/
  zustaendigkeitOffen : Bool
  /-- Nr. 1: das an sich zuständige Gericht ist im Einzelfall verhindert. -/
  gerichtVerhindert : Bool
  /-- Nr. 2: Grenzen verschiedener Gerichtsbezirke machen die Zuständigkeit ungewiß. -/
  bezirksgrenzenUngewiss : Bool
  /-- Nr. 3: Gerichtsstand nach § 52, verschiedene Gerichte kommen in Betracht. -/
  gerichtsstand52MehrereGerichte : Bool
  /-- Nr. 4: verschiedene Gerichte haben sich rechtskräftig für zuständig erklärt. -/
  mehrereGerichteRechtskraeftigZustaendig : Bool
  /-- Nr. 5: verschiedene Gerichte haben sich rechtskräftig für unzuständig erklärt. -/
  mehrereGerichteRechtskraeftigUnzustaendig : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger fails; Holds when the trigger holds and at
    least one of Nr. 1 to 5 holds; otherwise Negated. -/
def section53Verdict (f : Section53Facts) : StatutoryVerdict :=
  if f.zustaendigkeitOffen then
    (if f.gerichtVerhindert || f.bezirksgrenzenUngewiss || f.gerichtsstand52MehrereGerichte
        || f.mehrereGerichteRechtskraeftigZustaendig || f.mehrereGerichteRechtskraeftigUnzustaendig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger absent: Abs. 1 is not engaged. -/
def factsSilent : Section53Facts :=
  { zustaendigkeitOffen := false, gerichtVerhindert := false, bezirksgrenzenUngewiss := false,
    gerichtsstand52MehrereGerichte := false, mehrereGerichteRechtskraeftigZustaendig := false,
    mehrereGerichteRechtskraeftigUnzustaendig := false }

/-- Trigger present, Nr. 1 holds (the only ground). -/
def factsHolds : Section53Facts :=
  { zustaendigkeitOffen := true, gerichtVerhindert := true, bezirksgrenzenUngewiss := false,
    gerichtsstand52MehrereGerichte := false, mehrereGerichteRechtskraeftigZustaendig := false,
    mehrereGerichteRechtskraeftigUnzustaendig := false }

/-- Trigger present, no alternative of Nr. 1 to 5 holds. -/
def factsNoGround : Section53Facts :=
  { zustaendigkeitOffen := true, gerichtVerhindert := false, bezirksgrenzenUngewiss := false,
    gerichtsstand52MehrereGerichte := false, mehrereGerichteRechtskraeftigZustaendig := false,
    mehrereGerichteRechtskraeftigUnzustaendig := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section53Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section53Verdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section53Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Nr. 1 from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section53Verdict factsHolds = StatutoryVerdict.holds ∧
    section53Verdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the alternatives Nr. 1 to 5. -/
theorem holds_requires_trigger_and_alternative (f : Section53Facts)
    (h : section53Verdict f = StatutoryVerdict.holds) :
    f.zustaendigkeitOffen = true ∧
    (f.gerichtVerhindert || f.bezirksgrenzenUngewiss || f.gerichtsstand52MehrereGerichte
      || f.mehrereGerichteRechtskraeftigZustaendig
      || f.mehrereGerichteRechtskraeftigUnzustaendig) = true := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section53Facts)
    (h : section53Verdict f = StatutoryVerdict.silent) :
    f.zustaendigkeitOffen = false := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

end NormVM.Clusters.VwgoS53
