import NormVM.DeonticCore

-- StPO § 244 Abs. 6 Satz 2: Ausnahme von der Pflicht zum Gerichtsbeschluss bei Ablehnung eines Beweisantrages.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StpoS244

open NormVM.DeonticCore

/-- The four elements of the modelled Satz 2 as Boolean facts about one request. -/
structure Stpo244Facts where
  /-- E0: Ablehnung nach Satz 1 (Trigger). -/
  ablehnungNachSatz1 : Bool
  /-- E1: die beantragte Beweiserhebung kann nichts Sachdienliches erbringen. -/
  beweiserhebungOhneSachdienlichkeit : Bool
  /-- E2: der Antragsteller ist sich dessen bewusst. -/
  antragstellerBewusst : Bool
  /-- E3: der Antragsteller bezweckt die Verschleppung des Verfahrens. -/
  verschleppungsabsicht : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Ablehnung nach Satz 1 is in question;
    Holds only when E0 to E3 all hold (no Gerichtsbeschluss required); otherwise Negated. -/
def stpo244Verdict (f : Stpo244Facts) : StatutoryVerdict :=
  if f.ablehnungNachSatz1 then
    (if f.ablehnungNachSatz1 && f.beweiserhebungOhneSachdienlichkeit && f.antragstellerBewusst
        && f.verschleppungsabsicht
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Ablehnung in question: the subsection is not engaged. -/
def factsSilent : Stpo244Facts :=
  { ablehnungNachSatz1 := false, beweiserhebungOhneSachdienlichkeit := false,
    antragstellerBewusst := false, verschleppungsabsicht := false }

/-- Ablehnung in question, but no intent to delay (E3 fails). -/
def factsNoIntent : Stpo244Facts :=
  { ablehnungNachSatz1 := true, beweiserhebungOhneSachdienlichkeit := true,
    antragstellerBewusst := true, verschleppungsabsicht := false }

/-- All four elements hold: the Gerichtsbeschluss is not required. -/
def factsAll : Stpo244Facts :=
  { ablehnungNachSatz1 := true, beweiserhebungOhneSachdienlichkeit := true,
    antragstellerBewusst := true, verschleppungsabsicht := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : stpo244Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: intent to delay is missing. -/
theorem negated_witness : stpo244Verdict factsNoIntent = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four elements hold. -/
theorem holds_witness : stpo244Verdict factsAll = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only E3 (Verschleppungsabsicht) turns Holds into Negated. -/
theorem boundary_witness :
    stpo244Verdict factsAll = StatutoryVerdict.holds ∧
    stpo244Verdict { factsAll with verschleppungsabsicht := false } = StatutoryVerdict.negated ∧
    ({ factsAll with verschleppungsabsicht := false } : Stpo244Facts).beweiserhebungOhneSachdienlichkeit
      = factsAll.beweiserhebungOhneSachdienlichkeit := by
  decide

/-- Holds forces every element E0 to E3. -/
theorem holds_requires_all_elements (f : Stpo244Facts)
    (h : stpo244Verdict f = StatutoryVerdict.holds) :
    f.ablehnungNachSatz1 = true ∧ f.beweiserhebungOhneSachdienlichkeit = true ∧
    f.antragstellerBewusst = true ∧ f.verschleppungsabsicht = true := by
  cases f with
  | mk t s a v =>
    cases t <;> cases s <;> cases a <;> cases v <;> revert h <;> decide

/-- Silent is reached only when the trigger E0 is absent. -/
theorem silent_requires_no_trigger (f : Stpo244Facts)
    (h : stpo244Verdict f = StatutoryVerdict.silent) :
    f.ablehnungNachSatz1 = false := by
  cases f with
  | mk t s a v =>
    cases t <;> cases s <;> cases a <;> cases v <;> revert h <;> decide

end NormVM.Clusters.StpoS244
