import NormVM.DeonticCore

-- EStG § 42b Abs. 1 Satz 1 and Satz 3 (Lohnsteuer-Jahresausgleich durch den Arbeitgeber):
-- formal conditions of the bar in Satz 3.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS42b

open NormVM.DeonticCore

/-- Conditions of EStG § 42b Abs. 1 Satz 1 and Satz 3 as facts about one employee. -/
structure Section42bFacts where
  /-- Satz 1 (Trigger): der Arbeitnehmer stand im Ausgleichsjahr ständig in einem Dienstverhältnis. -/
  staendigDienstverhaeltnis : Bool
  /-- Satz 3 Nr. 1: der Arbeitnehmer beantragt es. -/
  arbeitnehmerBeantragt : Bool
  /-- Satz 3 Nr. 2, 3, 3a, 3b: Steuerklassen V/VI bzw. II/III/IV, Freibetrag oder Hinzurechnungsbetrag, Faktorverfahren. -/
  steuerklasseFreibetragFaktor : Bool
  /-- Satz 3 Nr. 4, 6: Lohnersatzleistung oder steuerfreie Einnahme, oder ausländische Einkünfte ohne inländische Lohnsteuer. -/
  lohnersatzOderAuslandseinkuenfte : Bool
  /-- Satz 3 Nr. 4a: Anzahl der eingetragenen Großbuchstaben U. -/
  uKennzeichenAnzahl : Int
  /-- Satz 3 Nr. 5, 5a: Vorsorgepauschale, Beitragszuschlag, Zusatzbeitragssatz oder Pflegeversicherung betreffende Änderungen. -/
  vorsorgepauschaleWechsel : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the employee was not continuously employed;
    Negated when the bar of Satz 3 applies (any listed condition present);
    Holds when the employer is not barred from carrying out the Jahresausgleich. -/
def section42bVerdict (f : Section42bFacts) : StatutoryVerdict :=
  if f.staendigDienstverhaeltnis then
    (if f.arbeitnehmerBeantragt || f.steuerklasseFreibetragFaktor
        || f.lohnersatzOderAuslandseinkuenfte || decide (1 ≤ f.uKennzeichenAnzahl)
        || f.vorsorgepauschaleWechsel
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

/-- No continuous employment in the Ausgleichsjahr: § 42b Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section42bFacts :=
  { staendigDienstverhaeltnis := false, arbeitnehmerBeantragt := false,
    steuerklasseFreibetragFaktor := false, lohnersatzOderAuslandseinkuenfte := false,
    uKennzeichenAnzahl := 0, vorsorgepauschaleWechsel := false }

/-- Continuous employment and none of the Satz 3 bars present. -/
def factsHolds : Section42bFacts :=
  { staendigDienstverhaeltnis := true, arbeitnehmerBeantragt := false,
    steuerklasseFreibetragFaktor := false, lohnersatzOderAuslandseinkuenfte := false,
    uKennzeichenAnzahl := 0, vorsorgepauschaleWechsel := false }

/-- Same employee as factsHolds, but one U marker is entered (Nr. 4a at its threshold). -/
def factsCountOne : Section42bFacts :=
  { factsHolds with uKennzeichenAnzahl := 1 }

/-- Continuous employment with several Satz 3 bars present. -/
def factsMultiBar : Section42bFacts :=
  { staendigDienstverhaeltnis := true, arbeitnehmerBeantragt := true,
    steuerklasseFreibetragFaktor := true, lohnersatzOderAuslandseinkuenfte := false,
    uKennzeichenAnzahl := 3, vorsorgepauschaleWechsel := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section42bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section42bVerdict factsMultiBar = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section42bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary on the Nr. 4a integer threshold: zero U markers gives Holds, one U marker gives Negated.
    Only uKennzeichenAnzahl differs between the two inputs. -/
theorem boundary_witness :
    section42bVerdict factsHolds = StatutoryVerdict.holds ∧
    section42bVerdict factsCountOne = StatutoryVerdict.negated := by
  decide

/-- Holds requires the trigger: without continuous employment the verdict is never Holds. -/
theorem holds_requires_trigger (f : Section42bFacts)
    (h : section42bVerdict f = StatutoryVerdict.holds) :
    f.staendigDienstverhaeltnis = true := by
  unfold section42bVerdict at h
  split at h
  · assumption
  · cases h

end NormVM.Clusters.EstgS42b
