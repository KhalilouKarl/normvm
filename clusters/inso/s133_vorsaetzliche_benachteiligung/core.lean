import NormVM.DeonticCore

-- InsO § 133 Abs. 1 Satz 1 (vorsätzliche Benachteiligung): formal test of four conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.InsoS133

open NormVM.DeonticCore

/-- The four conditions of InsO § 133 Abs. 1 Satz 1 as Boolean facts about one act. -/
structure Section133Facts where
  /-- E1: Rechtshandlung, die der Schuldner vorgenommen hat. -/
  schuldnerRechtshandlung : Bool
  /-- E2: vorgenommen in den letzten zehn Jahren vor dem Antrag oder nach diesem Antrag. -/
  innerhalbZehnjahresfrist : Bool
  /-- E3: mit dem Vorsatz, seine Gläubiger zu benachteiligen. -/
  schuldnerBenachteiligungsvorsatz : Bool
  /-- E4: der andere Teil kannte zur Zeit der Handlung den Vorsatz des Schuldners. -/
  anderTeilKenntnis : Bool
  deriving DecidableEq, Repr

/-- Number of the four conditions that hold (0 to 4). -/
def Section133Facts.satisfiedCount (f : Section133Facts) : Nat :=
  cond f.schuldnerRechtshandlung 1 0 + cond f.innerhalbZehnjahresfrist 1 0
    + cond f.schuldnerBenachteiligungsvorsatz 1 0 + cond f.anderTeilKenntnis 1 0

/-- Three-valued verdict. Silent when no debtor act is present;
    Holds only when all four conditions hold; otherwise Negated. -/
def section133Verdict (f : Section133Facts) : StatutoryVerdict :=
  if f.schuldnerRechtshandlung then
    (if f.innerhalbZehnjahresfrist && f.schuldnerBenachteiligungsvorsatz && f.anderTeilKenntnis
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No debtor act at all: § 133 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section133Facts :=
  { schuldnerRechtshandlung := false, innerhalbZehnjahresfrist := false,
    schuldnerBenachteiligungsvorsatz := false, anderTeilKenntnis := false }

/-- Debtor act with intent, but the counterparty did not know of it (3 of 4). -/
def factsUnaware : Section133Facts :=
  { schuldnerRechtshandlung := true, innerhalbZehnjahresfrist := true,
    schuldnerBenachteiligungsvorsatz := true, anderTeilKenntnis := false }

/-- Debtor act with intent and counterparty knowledge within the window (4 of 4). -/
def factsAnfechtbar : Section133Facts :=
  { schuldnerRechtshandlung := true, innerhalbZehnjahresfrist := true,
    schuldnerBenachteiligungsvorsatz := true, anderTeilKenntnis := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section133Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the counterparty was not aware of the intent. -/
theorem negated_witness : section133Verdict factsUnaware = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions present. -/
theorem holds_witness : section133Verdict factsAnfechtbar = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 3 versus 4 satisfied conditions:
    the counterparty's knowledge alone flips Negated to Holds. -/
theorem boundary_witness :
    factsUnaware.satisfiedCount = 3 ∧ factsAnfechtbar.satisfiedCount = 4 ∧
    section133Verdict factsUnaware = StatutoryVerdict.negated ∧
    section133Verdict factsAnfechtbar = StatutoryVerdict.holds ∧
    factsAnfechtbar.satisfiedCount = factsUnaware.satisfiedCount + 1 := by
  decide

/-- Holds forces every § 133 Abs. 1 Satz 1 condition. -/
theorem holds_requires_all_elements (f : Section133Facts)
    (h : section133Verdict f = StatutoryVerdict.holds) :
    f.schuldnerRechtshandlung = true ∧ f.innerhalbZehnjahresfrist = true ∧
    f.schuldnerBenachteiligungsvorsatz = true ∧ f.anderTeilKenntnis = true := by
  cases f with
  | mk r z v k =>
    cases r <;> cases z <;> cases v <;> cases k <;> revert h <;> decide

end NormVM.Clusters.InsoS133
