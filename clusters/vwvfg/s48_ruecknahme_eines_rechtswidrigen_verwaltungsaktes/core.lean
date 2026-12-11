import NormVM.DeonticCore

-- VwVfG § 48 Abs. 4 Satz 1 und 2: one-year limit for withdrawal after knowledge of facts.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS48

open NormVM.DeonticCore

/-- The three elements of VwVfG § 48(4) as Boolean facts about one withdrawal. -/
structure Section48Facts where
  /-- E1: Die Behörde erhält Kenntnis von Tatsachen, die die Rücknahme rechtfertigen. -/
  knowledgeOfWithdrawalFacts : Bool
  /-- E2: Die Rücknahme erfolgt innerhalb eines Jahres seit Kenntnisnahme. -/
  withinOneYearOfKnowledge : Bool
  /-- E3: Der Verwaltungsakt wurde durch arglistige Täuschung, Drohung oder Bestechung erwirkt. -/
  obtainedByFraudThreatOrBribery : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 48(4) verdict. Silent when no knowledge of facts is present;
    Holds when knowledge is present and the one-year limit is met or the fraud exception applies;
    otherwise Negated. -/
def section48Verdict (f : Section48Facts) : StatutoryVerdict :=
  if f.knowledgeOfWithdrawalFacts then
    (if f.withinOneYearOfKnowledge || f.obtainedByFraudThreatOrBribery
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Withdrawal within one year of knowledge, no fraud exception (Holds). -/
def factsWithinYear : Section48Facts :=
  { knowledgeOfWithdrawalFacts := true, withinOneYearOfKnowledge := true,
    obtainedByFraudThreatOrBribery := false }

/-- Same as factsWithinYear, but the one-year limit has passed (Negated). -/
def factsOutsideYear : Section48Facts :=
  { knowledgeOfWithdrawalFacts := true, withinOneYearOfKnowledge := false,
    obtainedByFraudThreatOrBribery := false }

/-- No knowledge of withdrawal facts: § 48(4) is not engaged (Silent). -/
def factsNoKnowledge : Section48Facts :=
  { knowledgeOfWithdrawalFacts := false, withinOneYearOfKnowledge := true,
    obtainedByFraudThreatOrBribery := false }

/-- Fraud exception applies although the one-year limit has passed (Holds). -/
def factsFraudExemption : Section48Facts :=
  { knowledgeOfWithdrawalFacts := true, withinOneYearOfKnowledge := false,
    obtainedByFraudThreatOrBribery := true }

/-- Non-empty Holds witness. -/
theorem holds_witness : section48Verdict factsWithinYear = StatutoryVerdict.holds := by
  decide

/-- Non-empty Negated witness: the one-year limit has passed and no fraud exception applies. -/
theorem negated_witness : section48Verdict factsOutsideYear = StatutoryVerdict.negated := by
  decide

/-- Non-empty Silent witness: no knowledge of withdrawal facts. -/
theorem silent_witness : section48Verdict factsNoKnowledge = StatutoryVerdict.silent := by
  decide

/-- Boundary transition at E2: within one year (Holds) versus outside the year (Negated),
    with all other elements fixed. -/
theorem boundary_witness :
    section48Verdict factsWithinYear = StatutoryVerdict.holds ∧
    section48Verdict factsOutsideYear = StatutoryVerdict.negated ∧
    factsWithinYear.withinOneYearOfKnowledge = true ∧
    factsOutsideYear.withinOneYearOfKnowledge = false := by
  decide

/-- Holds forces E1, and at least one of E2 or E3. -/
theorem holds_requires_knowledge_and_time_or_fraud (f : Section48Facts)
    (h : section48Verdict f = StatutoryVerdict.holds) :
    f.knowledgeOfWithdrawalFacts = true ∧
    (f.withinOneYearOfKnowledge = true ∨ f.obtainedByFraudThreatOrBribery = true) := by
  cases f with
  | mk k w x =>
    cases k <;> cases w <;> cases x <;> revert h <;> decide

/-- Silent is reached only when no knowledge of withdrawal facts is present. -/
theorem silent_requires_no_knowledge (f : Section48Facts)
    (h : section48Verdict f = StatutoryVerdict.silent) :
    f.knowledgeOfWithdrawalFacts = false := by
  cases f with
  | mk k w x =>
    cases k <;> cases w <;> cases x <;> revert h <;> decide

end NormVM.Clusters.VwvfgS48
