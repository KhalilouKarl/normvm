import NormVM.DeonticCore

-- BRAO § 46 Abs. 3 Satz 1 (anwaltliche Tätigkeit als Syndikusrechtsanwalt): formal conditions and verdict.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BraoS46

open NormVM.DeonticCore

/-- The six conditions of BRAO § 46 Abs. 3 Satz 1 as Boolean facts about one employment. -/
structure Section46Facts where
  /-- E1 (trigger): Tätigkeit im Rahmen eines Arbeitsverhältnisses für den Arbeitgeber (Abs. 2 Satz 1). -/
  imArbeitsverhaeltnis : Bool
  /-- E2: Prüfung von Rechtsfragen (Abs. 3 Nr. 1). -/
  pruefungRechtsfragen : Bool
  /-- E3: Erteilung von Rechtsrat (Abs. 3 Nr. 2). -/
  erteilungRechtsrat : Bool
  /-- E4: Ausrichtung auf Gestaltung von Rechtsverhältnissen oder Verwirklichung von Rechten (Abs. 3 Nr. 3). -/
  gestaltungOderRechtsverwirklichung : Bool
  /-- E5: Befugnis, nach außen verantwortlich aufzutreten (Abs. 3 Nr. 4). -/
  befugnisNachAussen : Bool
  /-- E6: fachlich unabhängige und eigenverantwortliche Ausübung (Abs. 3, Abs. 4 Satz 1). -/
  fachlichUnabhaengig : Bool
  deriving DecidableEq, Repr

/-- Number of the six § 46 Abs. 3 conditions that hold (0 to 6). -/
def Section46Facts.satisfiedCount (f : Section46Facts) : Nat :=
  cond f.imArbeitsverhaeltnis 1 0 + cond f.pruefungRechtsfragen 1 0
    + cond f.erteilungRechtsrat 1 0 + cond f.gestaltungOderRechtsverwirklichung 1 0
    + cond f.befugnisNachAussen 1 0 + cond f.fachlichUnabhaengig 1 0

/-- Three-valued verdict. Silent when no employment activity is present;
    Holds only when all six conditions hold; otherwise Negated. -/
def section46Verdict (f : Section46Facts) : StatutoryVerdict :=
  if f.imArbeitsverhaeltnis then
    (if f.pruefungRechtsfragen && f.erteilungRechtsrat && f.gestaltungOderRechtsverwirklichung
        && f.befugnisNachAussen && f.fachlichUnabhaengig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No employment activity at all: § 46 Abs. 3 is not engaged. -/
def factsSilent : Section46Facts :=
  { imArbeitsverhaeltnis := false, pruefungRechtsfragen := false, erteilungRechtsrat := false,
    gestaltungOderRechtsverwirklichung := false, befugnisNachAussen := false,
    fachlichUnabhaengig := false }

/-- Employment activity without any of the listed legal activities (1 of 6). -/
def factsNoLegalWork : Section46Facts :=
  { imArbeitsverhaeltnis := true, pruefungRechtsfragen := false, erteilungRechtsrat := false,
    gestaltungOderRechtsverwirklichung := false, befugnisNachAussen := false,
    fachlichUnabhaengig := false }

/-- Employment activity meeting all six conditions (6 of 6). -/
def factsHolds : Section46Facts :=
  { imArbeitsverhaeltnis := true, pruefungRechtsfragen := true, erteilungRechtsrat := true,
    gestaltungOderRechtsverwirklichung := true, befugnisNachAussen := true,
    fachlichUnabhaengig := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section46Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: employment with no legal activity. -/
theorem negated_witness : section46Verdict factsNoLegalWork = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all six conditions met. -/
theorem holds_witness : section46Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 5 versus 6 satisfied conditions: losing the independence
    condition alone flips Holds to Negated. -/
theorem boundary_witness :
    factsHolds.satisfiedCount = 6 ∧
    ({ factsHolds with fachlichUnabhaengig := false } : Section46Facts).satisfiedCount = 5 ∧
    section46Verdict { factsHolds with fachlichUnabhaengig := false } = StatutoryVerdict.negated ∧
    section46Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Holds forces every § 46 Abs. 3 condition, including the trigger and independence. -/
theorem holds_requires_all_elements (f : Section46Facts)
    (h : section46Verdict f = StatutoryVerdict.holds) :
    f.imArbeitsverhaeltnis = true ∧ f.pruefungRechtsfragen = true ∧
    f.erteilungRechtsrat = true ∧ f.gestaltungOderRechtsverwirklichung = true ∧
    f.befugnisNachAussen = true ∧ f.fachlichUnabhaengig = true := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

/-- Silent is reached only when no employment activity is present. -/
theorem silent_requires_no_employment (f : Section46Facts)
    (h : section46Verdict f = StatutoryVerdict.silent) :
    f.imArbeitsverhaeltnis = false := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

end NormVM.Clusters.BraoS46
