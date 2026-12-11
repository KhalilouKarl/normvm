import NormVM.DeonticCore

-- BetrVG § 102 Abs. 1 Satz 3: Kündigung ohne vorherige Anhörung des Betriebsrats.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetrvgS102

open NormVM.DeonticCore

/-- Three Boolean conditions of BetrVG § 102 Abs. 1 Satz 3 for one dismissal. -/
structure Section102Facts where
  /-- E1: Der Arbeitgeber spricht eine Kündigung aus (Trigger). -/
  kuendigungAusgesprochen : Bool
  /-- E2: Im Betrieb besteht ein Betriebsrat (Voraussetzung der Anhörungspflicht). -/
  betriebsratBesteht : Bool
  /-- E3: Der Betriebsrat ist vor dem Ausspruch der Kündigung angehört worden. -/
  anhoerungVorAusspruch : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no dismissal is pronounced; Holds when a works
    council exists and the dismissal was pronounced without prior hearing; otherwise Negated. -/
def section102Verdict (f : Section102Facts) : StatutoryVerdict :=
  if f.kuendigungAusgesprochen then
    (if f.betriebsratBesteht && !f.anhoerungVorAusspruch
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No dismissal pronounced: the norm is not engaged. -/
def factsSilent : Section102Facts :=
  { kuendigungAusgesprochen := false, betriebsratBesteht := false, anhoerungVorAusspruch := false }

/-- Dismissal pronounced after the works council was heard. -/
def factsNegated : Section102Facts :=
  { kuendigungAusgesprochen := true, betriebsratBesteht := true, anhoerungVorAusspruch := true }

/-- Dismissal pronounced without prior hearing of an existing works council. -/
def factsHolds : Section102Facts :=
  { kuendigungAusgesprochen := true, betriebsratBesteht := true, anhoerungVorAusspruch := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section102Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the hearing took place before the dismissal. -/
theorem negated_witness : section102Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: dismissal pronounced without prior hearing. -/
theorem holds_witness : section102Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two inputs differ only in E3 (hearing before dismissal), and the verdict
    flips from Holds to Negated. -/
theorem boundary_witness :
    section102Verdict factsHolds = StatutoryVerdict.holds ∧
    section102Verdict factsNegated = StatutoryVerdict.negated ∧
    factsHolds.kuendigungAusgesprochen = factsNegated.kuendigungAusgesprochen ∧
    factsHolds.betriebsratBesteht = factsNegated.betriebsratBesteht ∧
    factsHolds.anhoerungVorAusspruch = false ∧
    factsNegated.anhoerungVorAusspruch = true := by
  decide

/-- Holds forces a pronounced dismissal, an existing works council, and no prior hearing. -/
theorem holds_requires_all_elements (f : Section102Facts)
    (h : section102Verdict f = StatutoryVerdict.holds) :
    f.kuendigungAusgesprochen = true ∧ f.betriebsratBesteht = true ∧
    f.anhoerungVorAusspruch = false := by
  cases f with
  | mk k b a =>
    cases k <;> cases b <;> cases a <;> revert h <;> decide

/-- Silent is reached only when no dismissal is pronounced. -/
theorem silent_requires_no_dismissal (f : Section102Facts)
    (h : section102Verdict f = StatutoryVerdict.silent) :
    f.kuendigungAusgesprochen = false := by
  cases f with
  | mk k b a =>
    cases k <;> cases b <;> cases a <;> revert h <;> decide

end NormVM.Clusters.BetrvgS102
