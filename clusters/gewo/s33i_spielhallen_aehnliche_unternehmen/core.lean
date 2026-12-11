import NormVM.DeonticCore

-- GewO § 33i Abs. 2 (Versagung der Spielhallen-Erlaubnis): formal refusal test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.GewoS33i

open NormVM.DeonticCore

/-- Abs. 1 scope and the three refusal grounds of Abs. 2 as Boolean facts about one permit application. -/
structure Facts where
  /-- E1: gewerbsmäßig betriebene Spielhalle oder ähnliches Unternehmen (Geltungsbereich Abs. 1). -/
  spielhalle : Bool
  /-- E2: Versagungsgrund nach § 33c Abs. 2 Nr. 1 oder § 33d Abs. 3 liegt vor (Abs. 2 Nr. 1). -/
  versagungsgrund : Bool
  /-- E3: Räume genügen wegen Beschaffenheit oder Lage nicht den polizeilichen Anforderungen (Abs. 2 Nr. 2). -/
  raeumeUngenuegend : Bool
  /-- E4: Betrieb lässt Gefährdung der Jugend, übermäßige Ausnutzung des Spieltriebs,
      schädliche Umwelteinwirkungen oder nicht zumutbare Belästigung befürchten (Abs. 2 Nr. 3). -/
  betriebGefahr : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict of GewO § 33i Abs. 2.
    Silent when E1 fails; Holds when E1 holds and at least one of E2 to E4 holds
    (the refusal applies); otherwise Negated. -/
def gewoS33iVerdict (f : Facts) : StatutoryVerdict :=
  if f.spielhalle then
    (if f.versagungsgrund || f.raeumeUngenuegend || f.betriebGefahr
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No gewerbsmäßige Spielhalle: § 33i Abs. 2 is not engaged. -/
def factsSilent : Facts :=
  { spielhalle := false, versagungsgrund := false, raeumeUngenuegend := false,
    betriebGefahr := false }

/-- Spielhalle without any refusal ground: the refusal does not apply. -/
def factsNegated : Facts :=
  { spielhalle := true, versagungsgrund := false, raeumeUngenuegend := false,
    betriebGefahr := false }

/-- Spielhalle with a refusal ground under § 33c(2) no. 1 or § 33d(3) (E2 only). -/
def factsHolds : Facts :=
  { spielhalle := true, versagungsgrund := true, raeumeUngenuegend := false,
    betriebGefahr := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : gewoS33iVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a Spielhalle without any refusal ground. -/
theorem negated_witness : gewoS33iVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a Spielhalle with a refusal ground. -/
theorem holds_witness : gewoS33iVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: setting E2 alone from false to true flips Negated to Holds. -/
theorem boundary_witness :
    gewoS33iVerdict factsNegated = StatutoryVerdict.negated ∧
    gewoS33iVerdict factsHolds = StatutoryVerdict.holds ∧
    factsNegated.versagungsgrund = false ∧
    factsHolds.versagungsgrund = true ∧
    factsNegated.spielhalle = factsHolds.spielhalle ∧
    factsNegated.raeumeUngenuegend = factsHolds.raeumeUngenuegend ∧
    factsNegated.betriebGefahr = factsHolds.betriebGefahr := by
  decide

/-- Holds forces E1 and at least one refusal ground among E2 to E4. -/
theorem holds_requires_scope_and_ground (f : Facts)
    (h : gewoS33iVerdict f = StatutoryVerdict.holds) :
    f.spielhalle = true ∧
    (f.versagungsgrund = true ∨ f.raeumeUngenuegend = true ∨ f.betriebGefahr = true) := by
  cases f with
  | mk s v r b =>
    cases s <;> cases v <;> cases r <;> cases b <;> revert h <;> decide

/-- Silent is reached only when E1 is absent. -/
theorem silent_requires_no_scope (f : Facts)
    (h : gewoS33iVerdict f = StatutoryVerdict.silent) :
    f.spielhalle = false := by
  cases f with
  | mk s v r b =>
    cases s <;> cases v <;> cases r <;> cases b <;> revert h <;> decide

end NormVM.Clusters.GewoS33i
