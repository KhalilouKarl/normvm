import NormVM.DeonticCore

-- ZPO § 43 (Verlust des Ablehnungsrechts): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS43

open NormVM.DeonticCore

/-- Conditions of ZPO § 43 as Boolean facts about one party and one judge. -/
structure Section43Facts where
  /-- Trigger: die Partei kennt den Ablehnungsgrund (Besorgnis der Befangenheit). -/
  ablehnungsgrundBekannt : Bool
  /-- Die Partei hat sich bei dem Richter in eine Verhandlung eingelassen oder Anträge gestellt. -/
  eingelassenOderAntragGestellt : Bool
  /-- Die Partei hat den ihr bekannten Ablehnungsgrund vorher nicht geltend gemacht. -/
  grundNichtGeltendGemacht : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the party does not know the ground;
    Holds only when the party engaged or filed motions without first asserting the known ground;
    otherwise Negated. -/
def section43Verdict (f : Section43Facts) : StatutoryVerdict :=
  if f.ablehnungsgrundBekannt then
    (if f.eingelassenOderAntragGestellt && f.grundNichtGeltendGemacht
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Ground not known: § 43 is not engaged. -/
def factsSilent : Section43Facts :=
  { ablehnungsgrundBekannt := false, eingelassenOderAntragGestellt := false,
    grundNichtGeltendGemacht := false }

/-- Ground known, party engaged without first asserting the ground (all conditions met). -/
def factsHolds : Section43Facts :=
  { ablehnungsgrundBekannt := true, eingelassenOderAntragGestellt := true,
    grundNichtGeltendGemacht := true }

/-- Same as factsHolds, but the party has neither engaged nor filed motions. -/
def factsNoEngagement : Section43Facts :=
  { ablehnungsgrundBekannt := true, eingelassenOderAntragGestellt := false,
    grundNichtGeltendGemacht := true }

/-- Ground known, no engagement or motion, and the ground was not asserted (multiple failures). -/
def factsMultiFail : Section43Facts :=
  { ablehnungsgrundBekannt := true, eingelassenOderAntragGestellt := false,
    grundNichtGeltendGemacht := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section43Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section43Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section43Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the engagement or motion condition from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section43Verdict factsHolds = StatutoryVerdict.holds ∧
    section43Verdict factsNoEngagement = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of § 43. -/
theorem holds_requires_all_elements (f : Section43Facts)
    (h : section43Verdict f = StatutoryVerdict.holds) :
    f.ablehnungsgrundBekannt = true ∧ f.eingelassenOderAntragGestellt = true ∧
    f.grundNichtGeltendGemacht = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the party does not know the ground for rejection. -/
theorem silent_requires_ground_unknown (f : Section43Facts)
    (h : section43Verdict f = StatutoryVerdict.silent) :
    f.ablehnungsgrundBekannt = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS43
