import NormVM.DeonticCore

-- SGB XI § 34 Abs. 1 Nr. 2 (Ruhen des Leistungsanspruchs bei Entschädigungsleistungen):
-- formal condition test. Scientific research artifact. Provides no legal or tax advice.
-- See literate.norm.md.

namespace NormVM.Clusters.Sgb11S34

open NormVM.DeonticCore

/-- The three condition elements of SGB XI § 34 Abs. 1 Nr. 2 as Boolean facts about one case. -/
structure Sgb34Facts where
  /-- Trigger: Versicherte erhalten Entschädigungsleistungen wegen Pflegebedürftigkeit. -/
  entschaedigungPflegebeduerftigkeitErhalten : Bool
  /-- Die Leistung stammt aus der gesetzlichen Unfallversicherung, nach dem Soldatenentschädigungsgesetz
      oder aus öffentlichen Kassen auf Grund gesetzlich geregelter Unfallversorgung oder Unfallfürsorge. -/
  quelleInlaendischBenannt : Bool
  /-- Vergleichbare Leistungen aus dem Ausland oder von einer zwischenstaatlichen oder überstaatlichen
      Einrichtung (Satz 2 der Nummer 2). -/
  quelleVergleichbarAuslandOderZwischenstaatlich : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds when the trigger and at least one
    source alternative hold; otherwise Negated. -/
def sgb34Verdict (f : Sgb34Facts) : StatutoryVerdict :=
  if f.entschaedigungPflegebeduerftigkeitErhalten then
    (if f.quelleInlaendischBenannt || f.quelleVergleichbarAuslandOderZwischenstaatlich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No compensation received: the rule is not engaged. -/
def factsSilent : Sgb34Facts :=
  { entschaedigungPflegebeduerftigkeitErhalten := false, quelleInlaendischBenannt := false,
    quelleVergleichbarAuslandOderZwischenstaatlich := false }

/-- Compensation received, but from a source that neither alternative covers. -/
def factsNegated : Sgb34Facts :=
  { entschaedigungPflegebeduerftigkeitErhalten := true, quelleInlaendischBenannt := false,
    quelleVergleichbarAuslandOderZwischenstaatlich := false }

/-- Compensation received from a listed domestic source. -/
def factsHolds : Sgb34Facts :=
  { entschaedigungPflegebeduerftigkeitErhalten := true, quelleInlaendischBenannt := true,
    quelleVergleichbarAuslandOderZwischenstaatlich := false }

/-- Compensation received as a comparable benefit from abroad (only the second alternative). -/
def factsHoldsComparable : Sgb34Facts :=
  { entschaedigungPflegebeduerftigkeitErhalten := true, quelleInlaendischBenannt := false,
    quelleVergleichbarAuslandOderZwischenstaatlich := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgb34Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : sgb34Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : sgb34Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: with only the domestic-source element flipped from true to false, Holds becomes
    Negated. -/
theorem boundary_witness :
    sgb34Verdict factsHolds = StatutoryVerdict.holds ∧
    sgb34Verdict { factsHolds with quelleInlaendischBenannt := false } = StatutoryVerdict.negated := by
  decide

/-- Boundary transition: with only the comparable-benefit element flipped from true to false, Holds
    becomes Negated. -/
theorem boundary_witness_comparable :
    sgb34Verdict factsHoldsComparable = StatutoryVerdict.holds ∧
    sgb34Verdict { factsHoldsComparable with quelleVergleichbarAuslandOderZwischenstaatlich := false }
      = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one source alternative. -/
theorem holds_requires_trigger_and_source (f : Sgb34Facts)
    (h : sgb34Verdict f = StatutoryVerdict.holds) :
    f.entschaedigungPflegebeduerftigkeitErhalten = true ∧
    (f.quelleInlaendischBenannt = true ∨ f.quelleVergleichbarAuslandOderZwischenstaatlich = true) := by
  cases f with
  | mk t a b =>
    cases t <;> cases a <;> cases b <;> revert h <;> decide

end NormVM.Clusters.Sgb11S34
