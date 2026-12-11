import NormVM.DeonticCore

-- SGG § 54 Abs. 1 Satz 1 und 2 (Klage gegen Verwaltungsakt; Klagebefugnis).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS54

open NormVM.DeonticCore

/-- Three conditions of SGG § 54 Abs. 1 as Boolean facts about one action. -/
structure Section54Facts where
  /-- Trigger: Klage begehrt Aufhebung, Abänderung oder Verurteilung zum Erlass (Satz 1). -/
  klagebegehren : Bool
  /-- Soweit gesetzlich nichts anderes bestimmt ist (Satz 2). -/
  keineAnderslautendeGesetzlicheBestimmung : Bool
  /-- Der Kläger behauptet, beschwert zu sein (Satz 2). -/
  behauptetBeschwert : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict for the admissibility consequence of § 54 Abs. 1 Satz 2.
    Silent when the trigger fails; Holds when all conditions hold; otherwise Negated. -/
def section54Verdict (f : Section54Facts) : StatutoryVerdict :=
  if f.klagebegehren then
    (if f.keineAnderslautendeGesetzlicheBestimmung && f.behauptetBeschwert
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No action of the listed kind: § 54 Abs. 1 is not engaged. -/
def factsSilent : Section54Facts :=
  { klagebegehren := false, keineAnderslautendeGesetzlicheBestimmung := false,
    behauptetBeschwert := false }

/-- Trigger present, but the plaintiff does not claim to be aggrieved. -/
def factsNegated : Section54Facts :=
  { klagebegehren := true, keineAnderslautendeGesetzlicheBestimmung := true,
    behauptetBeschwert := false }

/-- Trigger present, no contrary statute, and the plaintiff claims to be aggrieved. -/
def factsHolds : Section54Facts :=
  { klagebegehren := true, keineAnderslautendeGesetzlicheBestimmung := true,
    behauptetBeschwert := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section54Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section54Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section54Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the single element behauptetBeschwert flips the verdict
    from Negated (false) to Holds (true), all other elements unchanged. -/
theorem boundary_witness :
    factsNegated.behauptetBeschwert = false ∧ factsHolds.behauptetBeschwert = true ∧
    section54Verdict factsNegated = StatutoryVerdict.negated ∧
    section54Verdict factsHolds = StatutoryVerdict.holds ∧
    factsNegated.klagebegehren = factsHolds.klagebegehren ∧
    factsNegated.keineAnderslautendeGesetzlicheBestimmung =
      factsHolds.keineAnderslautendeGesetzlicheBestimmung := by
  decide

/-- Holds forces every condition of § 54 Abs. 1, including the trigger. -/
theorem holds_requires_all_elements (f : Section54Facts)
    (h : section54Verdict f = StatutoryVerdict.holds) :
    f.klagebegehren = true ∧ f.keineAnderslautendeGesetzlicheBestimmung = true ∧
    f.behauptetBeschwert = true := by
  cases f with
  | mk k a b =>
    cases k <;> cases a <;> cases b <;> revert h <;> decide

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_trigger (f : Section54Facts)
    (h : section54Verdict f = StatutoryVerdict.silent) :
    f.klagebegehren = false := by
  cases f with
  | mk k a b =>
    cases k <;> cases a <;> cases b <;> revert h <;> decide

end NormVM.Clusters.SggS54
