import NormVM.DeonticCore

-- BVFG § 9 Abs. 3 Satz 1 (pauschale Eingliederungshilfe fuer Spaetaussiedler): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BvfgS9

open NormVM.DeonticCore

/-- Conditions of BVFG § 9 Abs. 3 Satz 1 as facts about one applicant. -/
structure BvfgS9Facts where
  /-- Trigger: Spaetaussiedler aus der ehemaligen UdSSR, Estland, Lettland oder Litauen. -/
  originListedStates : Bool
  /-- Geburtsdatum als JJJJMMTT (YYYYMMDD). -/
  birthDateYmd : Int
  /-- Antrag auf pauschale Eingliederungshilfe ist gestellt. -/
  applicationFiled : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the applicant is not from a listed state;
    Holds only when the birth date lies before 1 April 1956 and the application is filed;
    otherwise Negated. -/
def bvfgS9Verdict (f : BvfgS9Facts) : StatutoryVerdict :=
  if f.originListedStates then
    (if decide (f.birthDateYmd < 19560401) && f.applicationFiled
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not from a listed state: § 9 Abs. 3 Satz 1 is not engaged. -/
def factsSilent : BvfgS9Facts :=
  { originListedStates := false, birthDateYmd := 19500615, applicationFiled := true }

/-- Listed origin, born well before the cutoff, application filed (all conditions met). -/
def factsHolds : BvfgS9Facts :=
  { originListedStates := true, birthDateYmd := 19500615, applicationFiled := true }

/-- Same as factsHolds, but born on 1 April 1956 (not before that date). -/
def factsOnCutoff : BvfgS9Facts :=
  { originListedStates := true, birthDateYmd := 19560401, applicationFiled := true }

/-- Listed origin, born before the cutoff, but no application filed. -/
def factsNoApplication : BvfgS9Facts :=
  { originListedStates := true, birthDateYmd := 19500615, applicationFiled := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : bvfgS9Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: born after the cutoff and no application filed. -/
theorem negated_witness :
    bvfgS9Verdict { originListedStates := true, birthDateYmd := 19600101,
                    applicationFiled := false } = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : bvfgS9Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: moving the birth date from 31 March 1956 to 1 April 1956 (the threshold x-1 vs x)
    turns Holds into Negated. -/
theorem boundary_witness :
    bvfgS9Verdict { originListedStates := true, birthDateYmd := 19560331,
                    applicationFiled := true } = StatutoryVerdict.holds ∧
    bvfgS9Verdict { originListedStates := true, birthDateYmd := 19560401,
                    applicationFiled := true } = StatutoryVerdict.negated := by
  decide

/-- Helper: the verdict is Holds only if the trigger, the birth-date test and the application hold. -/
theorem holds_only_if_all (a d c : Bool)
    (h : (if a then (if d && c then StatutoryVerdict.holds else StatutoryVerdict.negated)
          else StatutoryVerdict.silent) = StatutoryVerdict.holds) :
    a = true ∧ d = true ∧ c = true := by
  revert h
  cases a <;> cases d <;> cases c <;> decide

/-- Holds forces the listed origin, a birth date before 1 April 1956 and a filed application. -/
theorem holds_requires_all_elements (f : BvfgS9Facts)
    (h : bvfgS9Verdict f = StatutoryVerdict.holds) :
    f.originListedStates = true ∧ decide (f.birthDateYmd < 19560401) = true ∧
    f.applicationFiled = true := by
  cases f with
  | mk a b c =>
    exact holds_only_if_all a (decide (b < 19560401)) c h

end NormVM.Clusters.BvfgS9
