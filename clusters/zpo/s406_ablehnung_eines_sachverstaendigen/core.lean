import NormVM.DeonticCore

-- ZPO § 406 Abs. 2 (Ablehnungsantrag gegen einen Sachverständigen: Frist und Ausnahme).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS406

open NormVM.DeonticCore

/-- Conditions of ZPO § 406 Abs. 2 as Boolean facts about one Ablehnungsantrag. -/
structure Section406Facts where
  /-- Trigger: ein Ablehnungsantrag gegen den Sachverständigen wird gestellt. -/
  antragGestellt : Bool
  /-- Satz 1: der Antrag wird vor der Vernehmung des Sachverständigen gestellt. -/
  vorVernehmung : Bool
  /-- Satz 1: der Antrag wird binnen zwei Wochen nach Verkündung oder Zustellung des Ernennungsbeschlusses gestellt. -/
  innerhalbZweiWochen : Bool
  /-- Satz 2: der Antragsteller macht glaubhaft, dass er ohne sein Verschulden verhindert war. -/
  ohneVerschuldenVerhindert : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Ablehnungsantrag is filed; Holds when the motion is
    timely (before the Vernehmung and within two weeks) or the late-filing excuse applies;
    otherwise Negated. -/
def section406Verdict (f : Section406Facts) : StatutoryVerdict :=
  if f.antragGestellt then
    (if (f.vorVernehmung && f.innerhalbZweiWochen) || f.ohneVerschuldenVerhindert
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Ablehnungsantrag: § 406 Abs. 2 is not engaged. -/
def factsSilent : Section406Facts :=
  { antragGestellt := false, vorVernehmung := true, innerhalbZweiWochen := true,
    ohneVerschuldenVerhindert := false }

/-- Motion filed before the Vernehmung and within two weeks. -/
def factsHolds : Section406Facts :=
  { antragGestellt := true, vorVernehmung := true, innerhalbZweiWochen := true,
    ohneVerschuldenVerhindert := false }

/-- Same motion, but filed after the two-week period; the excuse applies. -/
def factsHoldsExcused : Section406Facts :=
  { antragGestellt := true, vorVernehmung := false, innerhalbZweiWochen := false,
    ohneVerschuldenVerhindert := true }

/-- Same as factsHolds, but filed after the two-week period without excuse. -/
def factsNegated : Section406Facts :=
  { antragGestellt := true, vorVernehmung := true, innerhalbZweiWochen := false,
    ohneVerschuldenVerhindert := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section406Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section406Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section406Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the two-week condition from present to absent turns Holds into
    Negated (no excuse is present). -/
theorem boundary_witness :
    section406Verdict factsHolds = StatutoryVerdict.holds ∧
    section406Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the timely case or the excuse. -/
theorem holds_requires_timely_or_excused (f : Section406Facts)
    (h : section406Verdict f = StatutoryVerdict.holds) :
    (f.vorVernehmung = true ∧ f.innerhalbZweiWochen = true) ∨
    f.ohneVerschuldenVerhindert = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no Ablehnungsantrag is filed. -/
theorem silent_requires_no_motion (f : Section406Facts)
    (h : section406Verdict f = StatutoryVerdict.silent) :
    f.antragGestellt = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.ZpoS406
