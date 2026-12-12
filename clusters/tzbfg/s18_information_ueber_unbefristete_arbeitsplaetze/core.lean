import NormVM.DeonticCore

-- TzBfG § 18 Abs. 2 (Antwort auf den Wunsch nach einem unbefristeten Arbeitsvertrag): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TzbfgS18

open NormVM.DeonticCore

/-- The three condition elements of TzBfG § 18 Abs. 2 as Boolean facts about one case. -/
structure Tzbfg18Facts where
  /-- Trigger: der Arbeitnehmer hat dem Arbeitgeber in Textform den Wunsch nach einem unbefristeten
      Arbeitsvertrag angezeigt. -/
  wunschInTextformAngezeigt : Bool
  /-- Das Arbeitsverhältnis hat länger als sechs Monate bestanden. -/
  arbeitsverhaeltnisLaengerSechsMonate : Bool
  /-- Exception (Satz 2): der Wunsch wurde in den letzten zwölf Monaten vor Zugang der Anzeige bereits einmal angezeigt. -/
  vorherigeAnzeigeZwoelfMonate : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when the employment relationship
    lasted longer than six months and the exception of Satz 2 does not apply; otherwise Negated. -/
def tzbfg18Verdict (f : Tzbfg18Facts) : StatutoryVerdict :=
  if f.wunschInTextformAngezeigt then
    (if f.arbeitsverhaeltnisLaengerSechsMonate && !f.vorherigeAnzeigeZwoelfMonate
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No wish shown: the rule is not engaged. -/
def factsSilent : Tzbfg18Facts :=
  { wunschInTextformAngezeigt := false, arbeitsverhaeltnisLaengerSechsMonate := true,
    vorherigeAnzeigeZwoelfMonate := false }

/-- Wish shown, but the employment relationship did not last longer than six months. -/
def factsTooShort : Tzbfg18Facts :=
  { wunschInTextformAngezeigt := true, arbeitsverhaeltnisLaengerSechsMonate := false,
    vorherigeAnzeigeZwoelfMonate := false }

/-- Wish shown, relationship longer than six months, no earlier wish within twelve months: Holds. -/
def factsHolds : Tzbfg18Facts :=
  { wunschInTextformAngezeigt := true, arbeitsverhaeltnisLaengerSechsMonate := true,
    vorherigeAnzeigeZwoelfMonate := false }

/-- Wish shown, but the exception of Satz 2 applies because of an earlier wish. -/
def factsExceptionApplies : Tzbfg18Facts :=
  { wunschInTextformAngezeigt := true, arbeitsverhaeltnisLaengerSechsMonate := true,
    vorherigeAnzeigeZwoelfMonate := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : tzbfg18Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: relationship not longer than six months. -/
theorem negated_witness : tzbfg18Verdict factsTooShort = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : tzbfg18Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the six-month element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    tzbfg18Verdict factsHolds = StatutoryVerdict.holds ∧
    tzbfg18Verdict { factsHolds with arbeitsverhaeltnisLaengerSechsMonate := false }
      = StatutoryVerdict.negated := by
  decide

/-- Exception witness: an earlier wish within twelve months flips Holds to Negated. -/
theorem exception_witness :
    tzbfg18Verdict factsExceptionApplies = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and the six-month element, and excludes the Satz 2 exception. -/
theorem holds_requires_all_elements (f : Tzbfg18Facts)
    (h : tzbfg18Verdict f = StatutoryVerdict.holds) :
    f.wunschInTextformAngezeigt = true ∧ f.arbeitsverhaeltnisLaengerSechsMonate = true ∧
    f.vorherigeAnzeigeZwoelfMonate = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.TzbfgS18
