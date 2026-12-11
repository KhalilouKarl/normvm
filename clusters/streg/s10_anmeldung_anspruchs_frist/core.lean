import NormVM.DeonticCore

-- StrEG § 10 Abs. 1 (Anmeldung des Anspruchs, Frist): formal condition test for the claim-exclusion rule.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StregS10

open NormVM.DeonticCore

/-- The three condition elements of StrEG § 10 Abs. 1 as Boolean facts about one case. -/
structure Streg10Facts where
  /-- Trigger: Die Entschädigungspflicht der Staatskasse ist rechtskräftig festgestellt. -/
  entschaedigungspflichtFestgestellt : Bool
  /-- Der Anspruch auf Entschädigung ist innerhalb von sechs Monaten geltend gemacht. -/
  innerhalbFristGeltendGemacht : Bool
  /-- Der Berechtigte hat es schuldhaft versäumt, den Anspruch innerhalb der Frist zu stellen. -/
  schuldhaftVersaeumt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when the period was not met
    and the failure is culpable (the claim is excluded); otherwise Negated. -/
def streg10Verdict (f : Streg10Facts) : StatutoryVerdict :=
  if f.entschaedigungspflichtFestgestellt then
    (if (!f.innerhalbFristGeltendGemacht) && f.schuldhaftVersaeumt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No determination of the Entschädigungspflicht: the rule is not engaged. -/
def factsSilent : Streg10Facts :=
  { entschaedigungspflichtFestgestellt := false, innerhalbFristGeltendGemacht := false,
    schuldhaftVersaeumt := false }

/-- Determination present, claim filed in time: the exclusion does not apply. -/
def factsTimely : Streg10Facts :=
  { entschaedigungspflichtFestgestellt := true, innerhalbFristGeltendGemacht := true,
    schuldhaftVersaeumt := true }

/-- Determination present, period missed and the failure is culpable: the exclusion applies. -/
def factsHolds : Streg10Facts :=
  { entschaedigungspflichtFestgestellt := true, innerhalbFristGeltendGemacht := false,
    schuldhaftVersaeumt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : streg10Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: claim filed in time. -/
theorem negated_witness : streg10Verdict factsTimely = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: period missed and culpable. -/
theorem holds_witness : streg10Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the culpability element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    streg10Verdict factsHolds = StatutoryVerdict.holds ∧
    streg10Verdict { factsHolds with schuldhaftVersaeumt := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element: the trigger, the missed period and the culpable failure. -/
theorem holds_requires_all_elements (f : Streg10Facts)
    (h : streg10Verdict f = StatutoryVerdict.holds) :
    f.entschaedigungspflichtFestgestellt = true ∧ f.innerhalbFristGeltendGemacht = false ∧
    f.schuldhaftVersaeumt = true := by
  cases f with
  | mk e i s =>
    cases e <;> cases i <;> cases s <;> revert h <;> decide

end NormVM.Clusters.StregS10
