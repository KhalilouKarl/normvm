# FamFG § 108 — Anerkennung anderer ausländischer Entscheidungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 108, 250633, 251931, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Abgesehen von Entscheidungen in Ehesachen sowie von Entscheidungen nach § 1 Absatz 2 des Adoptionswirkungsgesetzes werden ausländische Entscheidungen anerkannt, ohne dass es hierfür eines besonderen Verfahrens bedarf.</P><P>(2) Beteiligte, die ein rechtliches Interesse haben, können eine Entscheidung über die Anerkennung oder Nichtanerkennung einer ausländischen Entscheidung nicht vermögensrechtlichen Inhalts beantragen. § 107 Abs. 9 gilt entsprechend. Für die Anerkennung oder Nichtanerkennung einer Annahme als Kind gelten jedoch die Bestimmungen des Adoptionswirkungsgesetzes, wenn der Angenommene zur Zeit der Annahme das 18. Lebensjahr nicht vollendet hatte.</P><P>(3) Für die Entscheidung über den Antrag nach Absatz 2 Satz 1 ist das Gericht örtlich zuständig, in dessen Bezirk zum Zeitpunkt der Antragstellung <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Antragsgegner oder die Person, auf die sich die Entscheidung bezieht, sich gewöhnlich aufhält oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">bei Fehlen einer Zuständigkeit nach Nummer 1 das Interesse an der Feststellung bekannt wird oder das Bedürfnis der Fürsorge besteht.</LA></DD></DL>Diese Zuständigkeiten sind ausschließlich.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 108 Abs. 2 Satz 1 and Satz 3** (Antrag der Beteiligten auf Entscheidung über die Anerkennung oder Nichtanerkennung einer ausländischen Entscheidung). Satz 1 carries the conditions `Beteiligte, die ein rechtliches Interesse haben`, `nicht vermögensrechtlichen Inhalts`. Satz 3 (`Für die Anerkennung oder Nichtanerkennung einer Annahme als Kind gelten jedoch die Bestimmungen des Adoptionswirkungsgesetzes, wenn der Angenommene zur Zeit der Annahme das 18. Lebensjahr nicht vollendet hatte.`) is modelled as one carve-out condition.

Out of scope: Abs. 1 (recognition without procedure, with its exclusions for Ehesachen and § 1 Abs. 2 AdWirkG), Abs. 2 Satz 2 (cross-reference to § 107 Abs. 9) and Abs. 3 (local jurisdiction and its exclusivity). The Abs. 2 application right is modelled; the recognition effect of Abs. 1 is not.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `legal_interest` (trigger) | BOOL | `Beteiligte, die ein rechtliches Interesse haben` (Satz 1) | `legalInterest` |
| `non_monetary_decision` | BOOL | `eine ausländische Entscheidung nicht vermögensrechtlichen Inhalts` (Satz 1) | `nonMonetaryDecision` |
| `adoption_minor_carve_out` | BOOL | `Für die Anerkennung oder Nichtanerkennung einer Annahme als Kind … wenn der Angenommene zur Zeit der Annahme das 18. Lebensjahr nicht vollendet hatte` (Satz 3, exception) | `adoptionMinorCarveOut` |

No element is an integer: the age threshold (18. Lebensjahr) is stated in years, so it is modelled inside the BOOL carve-out element rather than as an integer. The consequence (`können … beantragen`, i.e. the application right) is not an input element. `Holds` means that the conditions of Satz 1 are met and the Satz 3 carve-out does not apply.

## Verdict rule

- **`Holds`:** `legal_interest` holds, `non_monetary_decision` holds, and `adoption_minor_carve_out` does not hold (`holds` = `all` of the two positive elements and `not` of the carve-out).
- **`Negated`:** `legal_interest` holds but the decision is of monetary-law content, or the Satz 3 carve-out applies.
- **`Silent`:** `legal_interest` fails. The application right of Satz 1 is not engaged for that party.

Modelling note for review: the trigger is the legal interest of the party, which the slice states as the condition of the application right. Treating its absence as `Silent` (norm not engaged) is a modelling choice of the Protocol v1 convention, not a separate statutory rule.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS108`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same application with all conditions met, `Holds`, versus the same application with the Satz 3 carve-out present, `Negated`. Only `adoption_minor_carve_out` differs.
- `holds_requires_all_elements`: `Holds` forces the legal interest, the non-monetary character and the absence of the carve-out.
- `silent_requires_no_interest`: `Silent` is reached only when the legal interest is absent.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner). Each seat covers all three elements, including the Satz 3 carve-out. `tests/mirror_cases.json` holds six distinct vectors: the `Holds` vector, the isolated flips of each element from it (trigger flip gives `Silent`, the other two give `Negated`), an all-false `Silent` vector and a `Negated` vector with several failures.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 and Satz 3 are met in the input facts. It does not model how the facts are established, whether the decision is in fact recognised under Abs. 1, the local jurisdiction under Abs. 3, or the procedure that follows an application.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
