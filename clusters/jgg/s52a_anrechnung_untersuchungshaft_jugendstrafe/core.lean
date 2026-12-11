import NormVM.DeonticCore

-- JGG § 52a Abs. 1 (Anrechnung von Untersuchungshaft bei Jugendstrafe): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.JggS52a

open NormVM.DeonticCore

/-- The three condition elements of JGG § 52a Abs. 1 as Boolean facts about one case. -/
structure Jgg52aFacts where
  /-- Trigger: Der Angeklagte hat Untersuchungshaft oder eine andere Freiheitsentziehung erlitten. -/
  freiheitsentziehungErlitten : Bool
  /-- Die Freiheitsentziehung erfolgte aus Anlass einer Tat, die Gegenstand des Verfahrens ist oder gewesen ist. -/
  ausAnlassVerfahrenstat : Bool
  /-- Die Anrechnung ist im Hinblick auf das Verhalten nach der Tat oder aus erzieherischen Gründen nicht gerechtfertigt. -/
  anrechnungNichtGerechtfertigt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when the offence link holds
    and the crediting exception does not; otherwise Negated. -/
def jgg52aVerdict (f : Jgg52aFacts) : StatutoryVerdict :=
  if f.freiheitsentziehungErlitten then
    (if f.ausAnlassVerfahrenstat && !f.anrechnungNichtGerechtfertigt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No deprivation of liberty: the rule is not engaged. -/
def factsSilent : Jgg52aFacts :=
  { freiheitsentziehungErlitten := false, ausAnlassVerfahrenstat := false,
    anrechnungNichtGerechtfertigt := false }

/-- Deprivation of liberty, but not on account of the offence that is the subject of the proceedings. -/
def factsNoAnlass : Jgg52aFacts :=
  { freiheitsentziehungErlitten := true, ausAnlassVerfahrenstat := false,
    anrechnungNichtGerechtfertigt := false }

/-- Deprivation of liberty on account of the offence, and crediting is not justified. -/
def factsExceptionApplies : Jgg52aFacts :=
  { freiheitsentziehungErlitten := true, ausAnlassVerfahrenstat := true,
    anrechnungNichtGerechtfertigt := true }

/-- Deprivation of liberty on account of the offence, no crediting exception: all conditions met. -/
def factsHolds : Jgg52aFacts :=
  { freiheitsentziehungErlitten := true, ausAnlassVerfahrenstat := true,
    anrechnungNichtGerechtfertigt := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : jgg52aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the offence link is missing. -/
theorem negated_witness : jgg52aVerdict factsNoAnlass = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions met. -/
theorem holds_witness : jgg52aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the exception element from false to true flips Holds to Negated. -/
theorem boundary_witness :
    jgg52aVerdict factsHolds = StatutoryVerdict.holds ∧
    jgg52aVerdict { factsHolds with anrechnungNichtGerechtfertigt := true } = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and the offence link, and forces the crediting exception to be absent. -/
theorem holds_requires_all_elements (f : Jgg52aFacts)
    (h : jgg52aVerdict f = StatutoryVerdict.holds) :
    f.freiheitsentziehungErlitten = true ∧ f.ausAnlassVerfahrenstat = true ∧
    f.anrechnungNichtGerechtfertigt = false := by
  cases f with
  | mk k a e =>
    cases k <;> cases a <;> cases e <;> revert h <;> decide

end NormVM.Clusters.JggS52a
