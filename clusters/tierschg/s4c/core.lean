import NormVM.DeonticCore

-- TierSchG § 4c Abs. 1 and Abs. 2 (Verbot der Tötung von Küken): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TierschgS4c

open NormVM.DeonticCore

/-- Conditions of TierSchG § 4c Abs. 1 (prohibition) and the exceptions of Abs. 2 Nr. 1 to 4,
    as Boolean facts about one act. -/
structure S4cFacts where
  /-- Trigger: die Handlung besteht darin, Küken zu töten. -/
  chickKillingAct : Bool
  /-- Abs. 1: Küken von Haushühnern der Art Gallus gallus. -/
  gallusGallusChicks : Bool
  /-- Abs. 2 Nr. 1: Ausnahme (tierseuchenrechtlich vorgeschrieben oder angeordnet, oder im Einzelfall aus Gründen des Tierschutzes erforderlich). -/
  exceptionNr1 : Bool
  /-- Abs. 2 Nr. 2: Ausnahme für nicht schlupffähige Küken. -/
  exceptionNr2 : Bool
  /-- Abs. 2 Nr. 3: Ausnahme für Stubenküken. -/
  exceptionNr3 : Bool
  /-- Abs. 2 Nr. 4: Ausnahme für Tierversuche oder wissenschaftliche Zwecke. -/
  exceptionNr4 : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the act is not a killing of chicks; Holds only when the
    chicks are Gallus gallus chicks and no exception of Abs. 2 applies; otherwise Negated. -/
def s4cVerdict (f : S4cFacts) : StatutoryVerdict :=
  if f.chickKillingAct then
    (if f.gallusGallusChicks && !f.exceptionNr1 && !f.exceptionNr2 && !f.exceptionNr3
        && !f.exceptionNr4
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No killing of chicks: § 4c is not engaged. -/
def factsSilent : S4cFacts :=
  { chickKillingAct := false, gallusGallusChicks := false, exceptionNr1 := false,
    exceptionNr2 := false, exceptionNr3 := false, exceptionNr4 := false }

/-- Killing of Gallus gallus chicks, no exception of Abs. 2 (all conditions met). -/
def factsHolds : S4cFacts :=
  { chickKillingAct := true, gallusGallusChicks := true, exceptionNr1 := false,
    exceptionNr2 := false, exceptionNr3 := false, exceptionNr4 := false }

/-- Same as factsHolds, but the Abs. 2 Nr. 1 exception applies. -/
def factsExceptionNr1 : S4cFacts :=
  { chickKillingAct := true, gallusGallusChicks := true, exceptionNr1 := true,
    exceptionNr2 := false, exceptionNr3 := false, exceptionNr4 := false }

/-- Killing of chicks of another species with the Abs. 2 Nr. 2 exception present. -/
def factsOtherSpecies : S4cFacts :=
  { chickKillingAct := true, gallusGallusChicks := false, exceptionNr1 := false,
    exceptionNr2 := true, exceptionNr3 := false, exceptionNr4 := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : s4cVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : s4cVerdict factsOtherSpecies = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : s4cVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Abs. 2 Nr. 1 exception from absent to present turns Holds
    into Negated. -/
theorem boundary_witness :
    s4cVerdict factsHolds = StatutoryVerdict.holds ∧
    s4cVerdict factsExceptionNr1 = StatutoryVerdict.negated := by
  decide

/-- Holds forces the Gallus gallus subject matter and the absence of every Abs. 2 exception. -/
theorem holds_requires_all_elements (f : S4cFacts)
    (h : s4cVerdict f = StatutoryVerdict.holds) :
    f.chickKillingAct = true ∧ f.gallusGallusChicks = true ∧
    f.exceptionNr1 = false ∧ f.exceptionNr2 = false ∧
    f.exceptionNr3 = false ∧ f.exceptionNr4 = false := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

/-- Silent is reached only when the act is not a killing of chicks. -/
theorem silent_requires_no_killing (f : S4cFacts)
    (h : s4cVerdict f = StatutoryVerdict.silent) :
    f.chickKillingAct = false := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

end NormVM.Clusters.TierschgS4c
