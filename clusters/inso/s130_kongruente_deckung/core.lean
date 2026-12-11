import NormVM.DeonticCore

-- InsO § 130 Abs. 1 Satz 1 Nr. 1 (kongruente Deckung, Zeitraum und Kenntnis).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.InsoS130

open NormVM.DeonticCore

/-- The four elements of InsO § 130 Abs. 1 Satz 1 Nr. 1 as Boolean facts about one act. -/
structure Section130Facts where
  /-- E1: Rechtshandlung hat einem Insolvenzgläubiger eine Sicherung oder Befriedigung gewährt oder ermöglicht. -/
  gewaehrtSicherungOderBefriedigung : Bool
  /-- E2: vorgenommen in den letzten drei Monaten vor dem Antrag auf Eröffnung des Insolvenzverfahrens. -/
  inDreiMonatenVorAntrag : Bool
  /-- E3: zur Zeit der Handlung war der Schuldner zahlungsunfähig. -/
  schuldnerZahlungsunfaehig : Bool
  /-- E4: der Gläubiger kannte zu dieser Zeit die Zahlungsunfähigkeit. -/
  glaeubigerKanntezahlungsunfaehigkeit : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when E1 is absent; Holds only when E1 to E4 all hold; otherwise Negated. -/
def section130Verdict (f : Section130Facts) : StatutoryVerdict :=
  if f.gewaehrtSicherungOderBefriedigung then
    (if f.inDreiMonatenVorAntrag && f.schuldnerZahlungsunfaehig && f.glaeubigerKanntezahlungsunfaehigkeit
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No granting or enabling act at all: § 130 is not engaged. -/
def factsSilent : Section130Facts :=
  { gewaehrtSicherungOderBefriedigung := false, inDreiMonatenVorAntrag := false,
    schuldnerZahlungsunfaehig := false, glaeubigerKanntezahlungsunfaehigkeit := false }

/-- Act inside the three-month window, debtor insolvent, but creditor without knowledge (3 of 4). -/
def factsNoKnowledge : Section130Facts :=
  { gewaehrtSicherungOderBefriedigung := true, inDreiMonatenVorAntrag := true,
    schuldnerZahlungsunfaehig := true, glaeubigerKanntezahlungsunfaehigkeit := false }

/-- Act with all four elements present (4 of 4). -/
def factsHolds : Section130Facts :=
  { gewaehrtSicherungOderBefriedigung := true, inDreiMonatenVorAntrag := true,
    schuldnerZahlungsunfaehig := true, glaeubigerKanntezahlungsunfaehigkeit := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section130Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: creditor without knowledge. -/
theorem negated_witness : section130Verdict factsNoKnowledge = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section130Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the same act with the window element flipped from true to false changes Holds to Negated. -/
theorem boundary_witness :
    section130Verdict { factsHolds with inDreiMonatenVorAntrag := false } = StatutoryVerdict.negated ∧
    section130Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Holds forces every element E1 to E4. -/
theorem holds_requires_all_elements (f : Section130Facts)
    (h : section130Verdict f = StatutoryVerdict.holds) :
    f.gewaehrtSicherungOderBefriedigung = true ∧ f.inDreiMonatenVorAntrag = true ∧
    f.schuldnerZahlungsunfaehig = true ∧ f.glaeubigerKanntezahlungsunfaehigkeit = true := by
  cases f with
  | mk e1 e2 e3 e4 =>
    cases e1 <;> cases e2 <;> cases e3 <;> cases e4 <;> revert h <;> decide

/-- Silent is reached only when E1 is absent. -/
theorem silent_requires_no_grant (f : Section130Facts)
    (h : section130Verdict f = StatutoryVerdict.silent) :
    f.gewaehrtSicherungOderBefriedigung = false := by
  cases f with
  | mk e1 e2 e3 e4 =>
    cases e1 <;> cases e2 <;> cases e3 <;> cases e4 <;> revert h <;> decide

end NormVM.Clusters.InsoS130
