import NormVM.DeonticCore

-- ZPO § 91 Abs. 1 Satz 1 (Kostenerstattung der unterliegenden Partei für notwendige Kosten).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS91Kostenentscheidung

open NormVM.DeonticCore

/-- Inputs for one Rechtsstreit under the § 91 Abs. 1 Satz 1 cost rule. -/
structure Section91Facts where
  /-- Scope gate: a Rechtsstreit in which dem Gegner Kosten erwachsen sind. -/
  rechtsstreitWithOpponentCosts : Bool
  /-- Die Partei ist die unterliegende Partei. -/
  losingParty : Bool
  /-- Die dem Gegner erwachsenen Kosten waren zur zweckentsprechenden Rechtsverfolgung
      oder Rechtsverteidigung notwendig. -/
  costsNecessary : Bool
  deriving DecidableEq, Repr

/-- Number of the two operative § 91 Abs. 1 Satz 1 inputs that hold (0 to 2). -/
def Section91Facts.satisfiedCount (f : Section91Facts) : Nat :=
  cond f.losingParty 1 0 + cond f.costsNecessary 1 0

/-- Three-valued § 91 Abs. 1 Satz 1 verdict. Silent when the scope gate fails (no
    Rechtsstreit with opponent costs). Holds when the party is the unterliegende Partei
    and the opponent's costs were necessary; otherwise Negated. -/
def kostenerstattungVerdict (f : Section91Facts) : StatutoryVerdict :=
  if f.rechtsstreitWithOpponentCosts then
    (if f.losingParty && f.costsNecessary then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Rechtsstreit with opponent costs: § 91 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section91Facts :=
  { rechtsstreitWithOpponentCosts := false, losingParty := true, costsNecessary := true }

/-- Unterliegende Partei, but the opponent's costs were not necessary (1 of 2 inputs). -/
def factsLosingUnnecessary : Section91Facts :=
  { rechtsstreitWithOpponentCosts := true, losingParty := true, costsNecessary := false }

/-- Unterliegende Partei with necessary opponent costs (2 of 2 inputs). -/
def factsLosingNecessary : Section91Facts :=
  { rechtsstreitWithOpponentCosts := true, losingParty := true, costsNecessary := true }

/-- Obsiegende Partei: the duty to bear the costs does not arise for this party. -/
def factsWinning : Section91Facts :=
  { rechtsstreitWithOpponentCosts := true, losingParty := false, costsNecessary := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : kostenerstattungVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: unterliegende Partei, but the costs were not necessary. -/
theorem negated_witness :
    kostenerstattungVerdict factsLosingUnnecessary = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: unterliegende Partei with necessary opponent costs. -/
theorem holds_witness : kostenerstattungVerdict factsLosingNecessary = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at threshold 1 versus 2 satisfied inputs: the losing-party
    element flips Negated to Holds with necessity fixed. -/
theorem boundary_witness :
    factsLosingUnnecessary.satisfiedCount = 1 ∧ factsLosingNecessary.satisfiedCount = 2 ∧
    kostenerstattungVerdict factsLosingUnnecessary = StatutoryVerdict.negated ∧
    kostenerstattungVerdict factsLosingNecessary = StatutoryVerdict.holds ∧
    factsLosingNecessary.satisfiedCount = factsLosingUnnecessary.satisfiedCount + 1 := by
  decide

/-- Holds forces the unterliegende Partei element. -/
theorem holds_requires_losing_party (f : Section91Facts)
    (h : kostenerstattungVerdict f = StatutoryVerdict.holds) :
    f.losingParty = true := by
  cases f with
  | mk g l n =>
    cases g <;> cases l <;> cases n <;> revert h <;> decide

/-- Silent is reached only when the scope gate fails. -/
theorem silent_requires_no_gate (f : Section91Facts)
    (h : kostenerstattungVerdict f = StatutoryVerdict.silent) :
    f.rechtsstreitWithOpponentCosts = false := by
  cases f with
  | mk g l n =>
    cases g <;> cases l <;> cases n <;> revert h <;> decide

end NormVM.Clusters.ZpoS91Kostenentscheidung
