import NormVM.DeonticCore

-- VwVfG § 50 (Rücknahme und Widerruf im Rechtsbehelfsverfahren): formal conditions of the single sentence.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS50

open NormVM.DeonticCore

/-- Conditions of VwVfG § 50 as Boolean facts about one beneficial administrative act. -/
structure Section50Facts where
  /-- Trigger: ein begünstigender Verwaltungsakt ist von einem Dritten angefochten worden. -/
  begunstigenderVaVonDrittenAngefochten : Bool
  /-- Der Verwaltungsakt wird während des Vorverfahrens oder während des verwaltungsgerichtlichen Verfahrens aufgehoben. -/
  aufgehobenImRechtsbehelfsverfahren : Bool
  /-- Durch die Aufhebung wird dem Widerspruch oder der Klage abgeholfen (soweit dadurch). -/
  abhilfeDemRechtsbehelf : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no beneficial act has been challenged by a third party;
    Holds only when the act is repealed during the procedure and the repeal remedies the objection
    or the action; otherwise Negated. -/
def section50Verdict (f : Section50Facts) : StatutoryVerdict :=
  if f.begunstigenderVaVonDrittenAngefochten then
    (if f.aufgehobenImRechtsbehelfsverfahren && f.abhilfeDemRechtsbehelf
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No third-party challenge to a beneficial act: § 50 is not engaged. -/
def factsSilent : Section50Facts :=
  { begunstigenderVaVonDrittenAngefochten := false, aufgehobenImRechtsbehelfsverfahren := false,
    abhilfeDemRechtsbehelf := false }

/-- Third-party challenge, repeal during the procedure, and the repeal remedies the objection or action. -/
def factsHolds : Section50Facts :=
  { begunstigenderVaVonDrittenAngefochten := true, aufgehobenImRechtsbehelfsverfahren := true,
    abhilfeDemRechtsbehelf := true }

/-- Same as factsHolds, but the repeal does not remedy the objection or the action. -/
def factsNoRemedy : Section50Facts :=
  { begunstigenderVaVonDrittenAngefochten := true, aufgehobenImRechtsbehelfsverfahren := true,
    abhilfeDemRechtsbehelf := false }

/-- Third-party challenge, but no repeal during the procedure and no remedy. -/
def factsMultiFail : Section50Facts :=
  { begunstigenderVaVonDrittenAngefochten := true, aufgehobenImRechtsbehelfsverfahren := false,
    abhilfeDemRechtsbehelf := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section50Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section50Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section50Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the remedy element from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section50Verdict factsHolds = StatutoryVerdict.holds ∧
    section50Verdict factsNoRemedy = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of § 50. -/
theorem holds_requires_all_elements (f : Section50Facts)
    (h : section50Verdict f = StatutoryVerdict.holds) :
    f.begunstigenderVaVonDrittenAngefochten = true ∧
    f.aufgehobenImRechtsbehelfsverfahren = true ∧
    f.abhilfeDemRechtsbehelf = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no beneficial act has been challenged by a third party. -/
theorem silent_requires_no_challenge (f : Section50Facts)
    (h : section50Verdict f = StatutoryVerdict.silent) :
    f.begunstigenderVaVonDrittenAngefochten = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwvfgS50
