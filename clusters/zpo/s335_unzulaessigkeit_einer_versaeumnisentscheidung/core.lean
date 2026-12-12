import NormVM.DeonticCore

-- ZPO § 335 Abs. 1 (Zurückweisung des Antrags auf Versäumnisurteil): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS335

open NormVM.DeonticCore

/-- Trigger and the five alternative grounds of § 335 Abs. 1 Nr. 1 to 5 as Boolean facts. -/
structure Section335Facts where
  /-- Trigger: ein Antrag auf Erlass eines Versäumnisurteils oder einer Entscheidung nach Lage der Akten ist gestellt. -/
  antragGestellt : Bool
  /-- Nr. 1: die erschienene Partei vermag die erforderte Nachweisung nicht zu beschaffen. -/
  nachweisNichtBeschaffbar : Bool
  /-- Nr. 2: die nicht erschienene Partei war nicht ordnungsmäßig, insbesondere nicht rechtzeitig geladen. -/
  nichtOrdnungsgemaessGeladen : Bool
  /-- Nr. 3: Vorbringen oder Antrag wurde nicht rechtzeitig mittels Schriftsatzes mitgeteilt. -/
  vorbringenOderAntragVerspaetet : Bool
  /-- Nr. 4: im Fall des § 331 Abs. 3 Frist nicht mitgeteilt oder nicht nach § 276 Abs. 2 belehrt. -/
  fristOderBelehrung331_3Fehlt : Bool
  /-- Nr. 5: in den Fällen des § 79 Abs. 3 Zurückweisung erst im Termin oder nicht rechtzeitig mitgeteilt. -/
  zurueckweisung79_3Verspaetet : Bool
  deriving DecidableEq, Repr

/-- Silent when no application is made; Holds when at least one ground of Nr. 1 to 5 is present;
    otherwise Negated. -/
def section335Verdict (f : Section335Facts) : StatutoryVerdict :=
  if f.antragGestellt then
    (if f.nachweisNichtBeschaffbar || f.nichtOrdnungsgemaessGeladen
        || f.vorbringenOderAntragVerspaetet || f.fristOderBelehrung331_3Fehlt
        || f.zurueckweisung79_3Verspaetet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application made: § 335 Abs. 1 is not engaged. -/
def factsSilent : Section335Facts :=
  { antragGestellt := false, nachweisNichtBeschaffbar := false, nichtOrdnungsgemaessGeladen := false,
    vorbringenOderAntragVerspaetet := false, fristOderBelehrung331_3Fehlt := false,
    zurueckweisung79_3Verspaetet := false }

/-- Application made, no ground of Nr. 1 to 5 present. -/
def factsNegated : Section335Facts :=
  { antragGestellt := true, nachweisNichtBeschaffbar := false, nichtOrdnungsgemaessGeladen := false,
    vorbringenOderAntragVerspaetet := false, fristOderBelehrung331_3Fehlt := false,
    zurueckweisung79_3Verspaetet := false }

/-- Application made, only the Nr. 1 ground present. -/
def factsHolds : Section335Facts :=
  { antragGestellt := true, nachweisNichtBeschaffbar := true, nichtOrdnungsgemaessGeladen := false,
    vorbringenOderAntragVerspaetet := false, fristOderBelehrung331_3Fehlt := false,
    zurueckweisung79_3Verspaetet := false }

/-- No application made, but a Nr. 1 ground is present: Silent, the grounds do not engage the norm. -/
def factsSilentWithGround : Section335Facts :=
  { antragGestellt := false, nachweisNichtBeschaffbar := true, nichtOrdnungsgemaessGeladen := false,
    vorbringenOderAntragVerspaetet := false, fristOderBelehrung331_3Fehlt := false,
    zurueckweisung79_3Verspaetet := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section335Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section335Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section335Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Nr. 1 ground from absent to present turns Negated into Holds. -/
theorem boundary_witness :
    section335Verdict factsNegated = StatutoryVerdict.negated ∧
    section335Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Silent ignores the grounds: without an application the verdict is Silent even if a ground is present. -/
theorem silent_with_ground_witness :
    section335Verdict factsSilentWithGround = StatutoryVerdict.silent := by
  decide

/-- Holds requires the application and at least one ground of Nr. 1 to 5. -/
theorem holds_requires_application_and_ground (f : Section335Facts)
    (h : section335Verdict f = StatutoryVerdict.holds) :
    f.antragGestellt = true ∧
    (f.nachweisNichtBeschaffbar || f.nichtOrdnungsgemaessGeladen
      || f.vorbringenOderAntragVerspaetet || f.fristOderBelehrung331_3Fehlt
      || f.zurueckweisung79_3Verspaetet) = true := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

/-- Silent is reached only when no application is made. -/
theorem silent_requires_no_application (f : Section335Facts)
    (h : section335Verdict f = StatutoryVerdict.silent) :
    f.antragGestellt = false := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

end NormVM.Clusters.ZpoS335
