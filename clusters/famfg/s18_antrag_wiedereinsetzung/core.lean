import NormVM.DeonticCore

-- FamFG § 18 Abs. 1 (Frist für den Antrag auf Wiedereinsetzung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS18

open NormVM.DeonticCore

/-- Conditions of FamFG § 18 Abs. 1 Satz 1 and Satz 2 as Boolean facts about one application. -/
structure Famfg18Facts where
  /-- Trigger: das Hindernis ist weggefallen. -/
  obstacleCeased : Bool
  /-- Satz 2: der Beteiligte ist verhindert, die Frist zur Begründung der Rechtsbeschwerde einzuhalten. -/
  rbBegruendungObstacle : Bool
  /-- Satz 1: der Antrag wird binnen zwei Wochen nach Wegfall des Hindernisses gestellt. -/
  filedWithinTwoWeeks : Bool
  /-- Satz 2: der Antrag wird innerhalb eines Monats gestellt. -/
  filedWithinOneMonth : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the obstacle has not ceased; Holds when the
    period of the applicable sentence is kept (two weeks under Satz 1, or one month
    under Satz 2 if the Rechtsbeschwerde condition holds); otherwise Negated. -/
def famfg18Verdict (f : Famfg18Facts) : StatutoryVerdict :=
  if f.obstacleCeased then
    (if (!f.rbBegruendungObstacle && f.filedWithinTwoWeeks)
        || (f.rbBegruendungObstacle && f.filedWithinOneMonth)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Obstacle has not ceased: § 18 Abs. 1 is not engaged. -/
def factsSilent : Famfg18Facts :=
  { obstacleCeased := false, rbBegruendungObstacle := false, filedWithinTwoWeeks := false,
    filedWithinOneMonth := false }

/-- Obstacle ceased, no Rechtsbeschwerde condition, application filed within two weeks. -/
def factsHolds : Famfg18Facts :=
  { obstacleCeased := true, rbBegruendungObstacle := false, filedWithinTwoWeeks := true,
    filedWithinOneMonth := true }

/-- Obstacle ceased, Rechtsbeschwerde condition holds, application filed within one month
    (the period under Satz 2). -/
def factsHoldsRb : Famfg18Facts :=
  { obstacleCeased := true, rbBegruendungObstacle := true, filedWithinTwoWeeks := false,
    filedWithinOneMonth := true }

/-- Obstacle ceased, no Rechtsbeschwerde condition, application not filed within two weeks. -/
def factsMissedTwoWeeks : Famfg18Facts :=
  { obstacleCeased := true, rbBegruendungObstacle := false, filedWithinTwoWeeks := false,
    filedWithinOneMonth := true }

/-- Obstacle ceased, Rechtsbeschwerde condition holds, application not filed within one month. -/
def factsMissedOneMonth : Famfg18Facts :=
  { obstacleCeased := true, rbBegruendungObstacle := true, filedWithinTwoWeeks := false,
    filedWithinOneMonth := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : famfg18Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : famfg18Verdict factsMissedTwoWeeks = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness (two-week path). -/
theorem holds_witness : famfg18Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Non-empty Holds witness (one-month path under Satz 2). -/
theorem holds_rb_witness : famfg18Verdict factsHoldsRb = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the two-week filing element from present to absent turns
    Holds into Negated (no Rechtsbeschwerde condition). -/
theorem boundary_witness :
    famfg18Verdict factsHolds = StatutoryVerdict.holds ∧
    famfg18Verdict factsMissedTwoWeeks = StatutoryVerdict.negated := by
  decide

/-- Boundary under Satz 2: flipping only the one-month filing element turns Holds into Negated. -/
theorem boundary_rb_witness :
    famfg18Verdict factsHoldsRb = StatutoryVerdict.holds ∧
    famfg18Verdict factsMissedOneMonth = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and a kept period for the applicable sentence. -/
theorem holds_requires_trigger_and_period (f : Famfg18Facts)
    (h : famfg18Verdict f = StatutoryVerdict.holds) :
    f.obstacleCeased = true ∧
    ((f.rbBegruendungObstacle = false ∧ f.filedWithinTwoWeeks = true) ∨
     (f.rbBegruendungObstacle = true ∧ f.filedWithinOneMonth = true)) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the obstacle has not ceased. -/
theorem silent_requires_no_trigger (f : Famfg18Facts)
    (h : famfg18Verdict f = StatutoryVerdict.silent) :
    f.obstacleCeased = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.FamfgS18
