import NormVM.DeonticCore

-- TzBfG § 9 Satz 1 (bevorzugte Berücksichtigung bei Verlängerung der Arbeitszeit):
-- formal condition test for the preference duty and its four exceptions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TzbfgS9

open NormVM.DeonticCore

/-- The six condition elements of TzBfG § 9 Satz 1 as Boolean facts about one case.
    The four exception fields are stated in the positive: `true` means the exception is absent. -/
structure Tzbfg9Facts where
  /-- Trigger: teilzeitbeschäftigter Arbeitnehmer hat in Textform den Wunsch nach Verlängerung angezeigt. -/
  verlaengerungswunschTextform : Bool
  /-- Der Arbeitgeber besetzt einen Arbeitsplatz. -/
  arbeitsplatzWirdBesetzt : Bool
  /-- Ausnahme Nr. 1 nicht gegeben: es handelt sich um einen entsprechenden freien Arbeitsplatz. -/
  entsprechenderFreierArbeitsplatz : Bool
  /-- Ausnahme Nr. 2 nicht gegeben: der Arbeitnehmer ist mindestens gleich geeignet. -/
  mindestensGleichGeeignet : Bool
  /-- Ausnahme Nr. 3 nicht gegeben: keine Arbeitszeitwünsche anderer teilzeitbeschäftigter Arbeitnehmer stehen entgegen. -/
  keineArbeitszeitwuenscheAnderer : Bool
  /-- Ausnahme Nr. 4 nicht gegeben: keine dringenden betrieblichen Gründe stehen entgegen. -/
  keineDringendenBetrieblichenGruende : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all conditions hold;
    otherwise Negated. -/
def tzbfg9Verdict (f : Tzbfg9Facts) : StatutoryVerdict :=
  if f.verlaengerungswunschTextform then
    (if f.arbeitsplatzWirdBesetzt && f.entsprechenderFreierArbeitsplatz && f.mindestensGleichGeeignet
        && f.keineArbeitszeitwuenscheAnderer && f.keineDringendenBetrieblichenGruende
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No wish in text form: the rule is not engaged. -/
def factsSilent : Tzbfg9Facts :=
  { verlaengerungswunschTextform := false, arbeitsplatzWirdBesetzt := false,
    entsprechenderFreierArbeitsplatz := false, mindestensGleichGeeignet := false,
    keineArbeitszeitwuenscheAnderer := false, keineDringendenBetrieblichenGruende := false }

/-- Wish in text form, but Ausnahme Nr. 2 applies (not at least equally suited). -/
def factsNegated : Tzbfg9Facts :=
  { verlaengerungswunschTextform := true, arbeitsplatzWirdBesetzt := true,
    entsprechenderFreierArbeitsplatz := true, mindestensGleichGeeignet := false,
    keineArbeitszeitwuenscheAnderer := true, keineDringendenBetrieblichenGruende := true }

/-- Wish in text form, position filled, no exception applies: all conditions met. -/
def factsHolds : Tzbfg9Facts :=
  { verlaengerungswunschTextform := true, arbeitsplatzWirdBesetzt := true,
    entsprechenderFreierArbeitsplatz := true, mindestensGleichGeeignet := true,
    keineArbeitszeitwuenscheAnderer := true, keineDringendenBetrieblichenGruende := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : tzbfg9Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: Ausnahme Nr. 2 applies. -/
theorem negated_witness : tzbfg9Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions met. -/
theorem holds_witness : tzbfg9Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only Ausnahme Nr. 4 from absent to present flips Holds to Negated. -/
theorem boundary_witness :
    tzbfg9Verdict factsHolds = StatutoryVerdict.holds ∧
    tzbfg9Verdict { factsHolds with keineDringendenBetrieblichenGruende := false }
      = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element, including all four exception negations. -/
theorem holds_requires_all_elements (f : Tzbfg9Facts)
    (h : tzbfg9Verdict f = StatutoryVerdict.holds) :
    f.verlaengerungswunschTextform = true ∧ f.arbeitsplatzWirdBesetzt = true ∧
    f.entsprechenderFreierArbeitsplatz = true ∧ f.mindestensGleichGeeignet = true ∧
    f.keineArbeitszeitwuenscheAnderer = true ∧ f.keineDringendenBetrieblichenGruende = true := by
  cases f with
  | mk t b e g z d =>
    cases t <;> cases b <;> cases e <;> cases g <;> cases z <;> cases d <;>
      revert h <;> decide

end NormVM.Clusters.TzbfgS9
