import NormVM.DeonticCore

-- ZPO § 114 Abs. 1 Satz 1 (Prozesskostenhilfe: Voraussetzungen).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS114

open NormVM.DeonticCore

/-- The four conditions of ZPO § 114 Abs. 1 Satz 1 as Boolean facts about one request. -/
structure Section114Facts where
  /-- E1: auf Antrag. -/
  antragGestellt : Bool
  /-- E2: Partei kann die Kosten der Prozessführung nicht, nur zum Teil oder nur in Raten aufbringen. -/
  kostenNichtAufbringbar : Bool
  /-- E3: beabsichtigte Rechtsverfolgung oder Rechtsverteidigung bietet hinreichende Aussicht auf Erfolg. -/
  hinreichendeErfolgsaussicht : Bool
  /-- E4: Rechtsverfolgung oder Rechtsverteidigung erscheint nicht mutwillig. -/
  nichtMutwillig : Bool
  deriving DecidableEq, Repr

/-- Number of the four § 114 Abs. 1 conditions that hold (0 to 4). -/
def Section114Facts.satisfiedCount (f : Section114Facts) : Nat :=
  cond f.antragGestellt 1 0 + cond f.kostenNichtAufbringbar 1 0
    + cond f.hinreichendeErfolgsaussicht 1 0 + cond f.nichtMutwillig 1 0

/-- Three-valued verdict. Silent when no application is filed; Holds only when all
    four conditions hold; otherwise Negated. -/
def section114Verdict (f : Section114Facts) : StatutoryVerdict :=
  if f.antragGestellt then
    (if f.kostenNichtAufbringbar && f.hinreichendeErfolgsaussicht && f.nichtMutwillig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application filed: § 114 is not engaged. -/
def factsSilent : Section114Facts :=
  { antragGestellt := false, kostenNichtAufbringbar := false,
    hinreichendeErfolgsaussicht := false, nichtMutwillig := false }

/-- Application filed, but the party can pay the costs (3 of 4). -/
def factsCanPay : Section114Facts :=
  { antragGestellt := true, kostenNichtAufbringbar := false,
    hinreichendeErfolgsaussicht := true, nichtMutwillig := true }

/-- Application filed, all four conditions hold (4 of 4). -/
def factsGranted : Section114Facts :=
  { antragGestellt := true, kostenNichtAufbringbar := true,
    hinreichendeErfolgsaussicht := true, nichtMutwillig := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section114Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: an applicant who can pay the costs. -/
theorem negated_witness : section114Verdict factsCanPay = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions hold. -/
theorem holds_witness : section114Verdict factsGranted = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 3 versus 4 satisfied conditions: restoring the inability
    to pay flips Negated to Holds. -/
theorem boundary_witness :
    factsCanPay.satisfiedCount = 3 ∧ factsGranted.satisfiedCount = 4 ∧
    section114Verdict factsCanPay = StatutoryVerdict.negated ∧
    section114Verdict factsGranted = StatutoryVerdict.holds ∧
    factsGranted.satisfiedCount = factsCanPay.satisfiedCount + 1 := by
  decide

/-- Holds forces every § 114 Abs. 1 condition. -/
theorem holds_requires_all_elements (f : Section114Facts)
    (h : section114Verdict f = StatutoryVerdict.holds) :
    f.antragGestellt = true ∧ f.kostenNichtAufbringbar = true ∧
    f.hinreichendeErfolgsaussicht = true ∧ f.nichtMutwillig = true := by
  cases f with
  | mk a k e m =>
    cases a <;> cases k <;> cases e <;> cases m <;> revert h <;> decide

/-- Silent is reached only when no application is filed. -/
theorem silent_requires_no_application (f : Section114Facts)
    (h : section114Verdict f = StatutoryVerdict.silent) :
    f.antragGestellt = false := by
  cases f with
  | mk a k e m =>
    cases a <;> cases k <;> cases e <;> cases m <;> revert h <;> decide

end NormVM.Clusters.ZpoS114
