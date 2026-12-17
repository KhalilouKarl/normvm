import NormVM.DeonticCore

-- AVBFernwärmeV § 29 Abs. 3 Satz 1 (Befriedigung aus der Sicherheit): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AvbfernwRmevS29

open NormVM.DeonticCore

/-- The three condition elements of AVBFernwärmeV § 29 Abs. 3 Satz 1 as Boolean facts about one case. -/
structure AvbfernwS29Facts where
  /-- Trigger: der Kunde oder Anschlußnehmer ist in Verzug. -/
  inVerzug : Bool
  /-- Nach erneuter Zahlungsaufforderung wird den Zahlungsverpflichtungen nicht unverzüglich nachgekommen. -/
  nachErneuterAufforderungNichtNachgekommen : Bool
  /-- Die Zahlungsaufforderung enthält den Hinweis auf die Befriedigung aus der Sicherheit. -/
  hinweisInZahlungsaufforderung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three conditions hold;
    otherwise Negated. -/
def avbfernwS29Verdict (f : AvbfernwS29Facts) : StatutoryVerdict :=
  if f.inVerzug then
    (if f.nachErneuterAufforderungNichtNachgekommen && f.hinweisInZahlungsaufforderung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No default: the rule is not engaged. -/
def factsSilent : AvbfernwS29Facts :=
  { inVerzug := false, nachErneuterAufforderungNichtNachgekommen := false,
    hinweisInZahlungsaufforderung := false }

/-- Default, but the notice is missing from the payment demand. -/
def factsNoNotice : AvbfernwS29Facts :=
  { inVerzug := true, nachErneuterAufforderungNichtNachgekommen := true,
    hinweisInZahlungsaufforderung := false }

/-- Default, renewed demand unmet, notice given: all conditions met. -/
def factsHolds : AvbfernwS29Facts :=
  { inVerzug := true, nachErneuterAufforderungNichtNachgekommen := true,
    hinweisInZahlungsaufforderung := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : avbfernwS29Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the notice is missing. -/
theorem negated_witness : avbfernwS29Verdict factsNoNotice = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : avbfernwS29Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the notice element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    avbfernwS29Verdict factsHolds = StatutoryVerdict.holds ∧
    avbfernwS29Verdict { factsHolds with hinweisInZahlungsaufforderung := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element. -/
theorem holds_requires_all_elements (f : AvbfernwS29Facts)
    (h : avbfernwS29Verdict f = StatutoryVerdict.holds) :
    f.inVerzug = true ∧ f.nachErneuterAufforderungNichtNachgekommen = true ∧
    f.hinweisInZahlungsaufforderung = true := by
  cases f with
  | mk v n hw =>
    cases v <;> cases n <;> cases hw <;> revert h <;> decide

end NormVM.Clusters.AvbfernwRmevS29
