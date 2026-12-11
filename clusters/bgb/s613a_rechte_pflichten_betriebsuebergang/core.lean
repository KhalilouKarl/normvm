import NormVM.DeonticCore

-- BGB § 613a Abs. 4 Satz 1 (Kündigung wegen Betriebsübergang): formal three-element test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BgbS613a

open NormVM.DeonticCore

/-- The three elements of § 613a Abs. 4 Satz 1 as Boolean facts about one termination. -/
structure Section613aFacts where
  /-- E1: Kündigung des Arbeitsverhältnisses eines Arbeitnehmers wird erklärt. -/
  kuendigungErklaert : Bool
  /-- E2: durch den bisherigen Arbeitgeber oder durch den neuen Inhaber. -/
  durchUebergangsbeteiligten : Bool
  /-- E3: wegen des Übergangs eines Betriebs oder Betriebsteils. -/
  wegenUebergang : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no termination is declared;
    Holds only when all three elements hold; otherwise Negated. -/
def section613aVerdict (f : Section613aFacts) : StatutoryVerdict :=
  if f.kuendigungErklaert then
    (if f.durchUebergangsbeteiligten && f.wegenUebergang
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No termination declared: § 613a Abs. 4 Satz 1 is not engaged. -/
def factsSilent : Section613aFacts :=
  { kuendigungErklaert := false, durchUebergangsbeteiligten := true, wegenUebergang := true }

/-- Termination by a transferring party, but not because of the transfer. -/
def factsOtherGround : Section613aFacts :=
  { kuendigungErklaert := true, durchUebergangsbeteiligten := true, wegenUebergang := false }

/-- Termination by the previous employer or new owner because of the transfer. -/
def factsTransferTermination : Section613aFacts :=
  { kuendigungErklaert := true, durchUebergangsbeteiligten := true, wegenUebergang := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section613aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a termination for another ground. -/
theorem negated_witness : section613aVerdict factsOtherGround = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: termination by a transferring party because of the transfer. -/
theorem holds_witness : section613aVerdict factsTransferTermination = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at the single element E3: flipping wegenUebergang
    from false to true turns Negated into Holds. -/
theorem boundary_witness :
    section613aVerdict factsOtherGround = StatutoryVerdict.negated ∧
    section613aVerdict factsTransferTermination = StatutoryVerdict.holds ∧
    factsOtherGround.durchUebergangsbeteiligten = factsTransferTermination.durchUebergangsbeteiligten ∧
    factsOtherGround.kuendigungErklaert = factsTransferTermination.kuendigungErklaert := by
  decide

/-- Holds forces every § 613a Abs. 4 Satz 1 element. -/
theorem holds_requires_all_elements (f : Section613aFacts)
    (h : section613aVerdict f = StatutoryVerdict.holds) :
    f.kuendigungErklaert = true ∧ f.durchUebergangsbeteiligten = true ∧
    f.wegenUebergang = true := by
  cases f with
  | mk k d w =>
    cases k <;> cases d <;> cases w <;> revert h <;> decide

end NormVM.Clusters.BgbS613a
