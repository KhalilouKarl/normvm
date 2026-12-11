import NormVM.DeonticCore

-- GewStG § 7 Satz 2 (Gewinn aus Veräußerung oder Aufgabe, Nr. 1 bis 3, soweit nicht auf eine
-- natürliche Person als unmittelbar beteiligter Mitunternehmer entfällt).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.GewstgS7

open NormVM.DeonticCore

/-- The three conditions of GewStG § 7 Satz 2 as Boolean facts about one gain. -/
structure GewstgS7Facts where
  /-- Gewinn aus der Veräußerung oder Aufgabe liegt vor (Trigger). -/
  disposalOrAbandonment : Bool
  /-- Gegenstand ist einer der Fälle Nr. 1 bis 3 (Betrieb oder Teilbetrieb einer
      Mitunternehmerschaft; Anteil eines Mitunternehmers; Anteil eines persönlich haftenden
      Gesellschafters einer KGaA). -/
  listedObject : Bool
  /-- Der Gewinn entfällt auf eine natürliche Person als unmittelbar beteiligter Mitunternehmer. -/
  naturalPersonShare : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no disposal or abandonment is present;
    Holds when the object is listed and no natural-person share is involved;
    otherwise Negated. -/
def gewstgS7Verdict (f : GewstgS7Facts) : StatutoryVerdict :=
  if f.disposalOrAbandonment then
    (if f.listedObject && !f.naturalPersonShare
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No disposal or abandonment: § 7 Satz 2 is not engaged. -/
def factsSilent : GewstgS7Facts :=
  { disposalOrAbandonment := false, listedObject := false, naturalPersonShare := false }

/-- Listed object, no natural-person share (all conditions met). -/
def factsHolds : GewstgS7Facts :=
  { disposalOrAbandonment := true, listedObject := true, naturalPersonShare := false }

/-- Listed object, but the gain falls on a natural person as direct co-entrepreneur. -/
def factsNaturalShare : GewstgS7Facts :=
  { disposalOrAbandonment := true, listedObject := true, naturalPersonShare := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : gewstgS7Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the natural-person share blocks the inclusion. -/
theorem negated_witness : gewstgS7Verdict factsNaturalShare = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : gewstgS7Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the natural-person share (false to true) turns Holds into Negated. -/
theorem boundary_witness :
    gewstgS7Verdict factsHolds = StatutoryVerdict.holds ∧
    gewstgS7Verdict factsNaturalShare = StatutoryVerdict.negated ∧
    factsHolds.listedObject = factsNaturalShare.listedObject ∧
    factsHolds.disposalOrAbandonment = factsNaturalShare.disposalOrAbandonment := by
  decide

/-- Holds forces the trigger and both positive conditions, and excludes the natural-person share. -/
theorem holds_requires_all_elements (f : GewstgS7Facts)
    (h : gewstgS7Verdict f = StatutoryVerdict.holds) :
    f.disposalOrAbandonment = true ∧ f.listedObject = true ∧
    f.naturalPersonShare = false := by
  cases f with
  | mk d l n =>
    cases d <;> cases l <;> cases n <;> revert h <;> decide

/-- Silent is reached only when no disposal or abandonment is present. -/
theorem silent_requires_no_disposal (f : GewstgS7Facts)
    (h : gewstgS7Verdict f = StatutoryVerdict.silent) :
    f.disposalOrAbandonment = false := by
  cases f with
  | mk d l n =>
    cases d <;> cases l <;> cases n <;> revert h <;> decide

end NormVM.Clusters.GewstgS7
