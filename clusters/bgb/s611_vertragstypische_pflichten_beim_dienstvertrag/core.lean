import NormVM.DeonticCore

-- BGB § 611 Absatz 1 (Dienstvertrag): formal condition test for the duty to perform services
-- and the duty to grant the agreed remuneration. Scientific research artifact. Provides no legal
-- or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BgbS611

open NormVM.DeonticCore

/-- The three conditions of § 611 Absatz 1 as Boolean facts about one contract. -/
structure Dienstvertrag611Facts where
  /-- Trigger: a Dienstvertrag ("Durch den Dienstvertrag") exists. -/
  dienstvertragGeschlossen : Bool
  /-- One party promises services ("derjenige, welcher Dienste zusagt"). -/
  diensteZugesagt : Bool
  /-- The other party agrees on the remuneration ("die vereinbarte Vergütung"). -/
  verguetungVereinbart : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Dienstvertrag exists; Holds only when the promise of
    services and the agreed remuneration are both present; otherwise Negated. -/
def dienstvertrag611Verdict (f : Dienstvertrag611Facts) : StatutoryVerdict :=
  if f.dienstvertragGeschlossen then
    (if f.diensteZugesagt && f.verguetungVereinbart
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Dienstvertrag: § 611 Absatz 1 is not engaged. -/
def factsSilent : Dienstvertrag611Facts :=
  { dienstvertragGeschlossen := false, diensteZugesagt := false, verguetungVereinbart := false }

/-- Contract exists, but no promise of services and no agreed remuneration. -/
def factsNegated : Dienstvertrag611Facts :=
  { dienstvertragGeschlossen := true, diensteZugesagt := false, verguetungVereinbart := false }

/-- Contract exists, services are promised and remuneration is agreed. -/
def factsHolds : Dienstvertrag611Facts :=
  { dienstvertragGeschlossen := true, diensteZugesagt := true, verguetungVereinbart := true }

/-- Boundary: the same contract as factsHolds, with the remuneration element removed. -/
def factsNoRemuneration : Dienstvertrag611Facts :=
  { dienstvertragGeschlossen := true, diensteZugesagt := true, verguetungVereinbart := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : dienstvertrag611Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : dienstvertrag611Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : dienstvertrag611Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: removing only the remuneration element flips Holds to Negated. -/
theorem boundary_witness :
    dienstvertrag611Verdict factsHolds = StatutoryVerdict.holds ∧
    dienstvertrag611Verdict factsNoRemuneration = StatutoryVerdict.negated ∧
    factsHolds.diensteZugesagt = factsNoRemuneration.diensteZugesagt ∧
    factsHolds.dienstvertragGeschlossen = factsNoRemuneration.dienstvertragGeschlossen ∧
    factsHolds.verguetungVereinbart = true ∧ factsNoRemuneration.verguetungVereinbart = false := by
  decide

/-- Holds forces every condition of § 611 Absatz 1. -/
theorem holds_requires_all_elements (f : Dienstvertrag611Facts)
    (h : dienstvertrag611Verdict f = StatutoryVerdict.holds) :
    f.dienstvertragGeschlossen = true ∧ f.diensteZugesagt = true ∧
    f.verguetungVereinbart = true := by
  cases f with
  | mk t s v =>
    cases t <;> cases s <;> cases v <;> revert h <;> decide

/-- Silent is reached only when no Dienstvertrag exists. -/
theorem silent_requires_no_contract (f : Dienstvertrag611Facts)
    (h : dienstvertrag611Verdict f = StatutoryVerdict.silent) :
    f.dienstvertragGeschlossen = false := by
  cases f with
  | mk t s v =>
    cases t <;> cases s <;> cases v <;> revert h <;> decide

end NormVM.Clusters.BgbS611
