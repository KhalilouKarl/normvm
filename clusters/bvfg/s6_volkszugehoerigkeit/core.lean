import NormVM.DeonticCore

-- BVFG § 6 Abs. 2 Satz 1 (Volkszugehörigkeit): formal test for persons born after 31 December 1923.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BvfgS6

open NormVM.DeonticCore

/-- The four elements of BVFG § 6 Abs. 2 Satz 1 as Boolean facts about one person. -/
structure Section6Facts where
  /-- E1: Wer nach dem 31. Dezember 1923 geboren worden ist (trigger). -/
  bornAfterCutoff : Bool
  /-- E2: von einem deutschen Staatsangehörigen oder deutschen Volkszugehörigen abstammt. -/
  descentGerman : Bool
  /-- E3: Bekenntnis bis zum Verlassen der Aussiedlungsgebiete, oder Zugehörigkeit nach dem Recht des Herkunftsstaates. -/
  declarationOrNationality : Bool
  /-- E4: Nachweis der Fähigkeit zu einem einfachen Gespräch auf Deutsch, oder Ausschluss durch Krankheit oder Behinderung. -/
  conversationProven : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 6 Abs. 2 verdict. Silent when the person was not born after the cutoff;
    Holds only when all four elements hold; otherwise Negated. -/
def section6Verdict (f : Section6Facts) : StatutoryVerdict :=
  if f.bornAfterCutoff then
    (if f.descentGerman && f.declarationOrNationality && f.conversationProven
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Born before the cutoff: the rule is not engaged. -/
def factsSilent : Section6Facts :=
  { bornAfterCutoff := false, descentGerman := false, declarationOrNationality := false,
    conversationProven := false }

/-- Born after the cutoff, but the conversation element is missing (3 of 4 elements). -/
def factsNoConversation : Section6Facts :=
  { bornAfterCutoff := true, descentGerman := true, declarationOrNationality := true,
    conversationProven := false }

/-- All four elements hold. -/
def factsAll : Section6Facts :=
  { bornAfterCutoff := true, descentGerman := true, declarationOrNationality := true,
    conversationProven := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section6Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section6Verdict factsNoConversation = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section6Verdict factsAll = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 3 versus 4 satisfied elements:
    proving the conversation element flips Negated to Holds. -/
theorem boundary_witness :
    factsNoConversation.conversationProven = false ∧ factsAll.conversationProven = true ∧
    section6Verdict factsNoConversation = StatutoryVerdict.negated ∧
    section6Verdict factsAll = StatutoryVerdict.holds := by
  decide

/-- Holds forces every § 6 Abs. 2 element. -/
theorem holds_requires_all_elements (f : Section6Facts)
    (h : section6Verdict f = StatutoryVerdict.holds) :
    f.bornAfterCutoff = true ∧ f.descentGerman = true ∧
    f.declarationOrNationality = true ∧ f.conversationProven = true := by
  cases f with
  | mk b d e c => cases b <;> cases d <;> cases e <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the person was not born after the cutoff. -/
theorem silent_requires_not_born_after (f : Section6Facts)
    (h : section6Verdict f = StatutoryVerdict.silent) :
    f.bornAfterCutoff = false := by
  cases f with
  | mk b d e c => cases b <;> cases d <;> cases e <;> cases c <;> revert h <;> decide

end NormVM.Clusters.BvfgS6
