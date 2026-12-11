# EStG § 63 — Kinder

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 63, 1332559, 1334660, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Als Kinder werden berücksichtigt <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>Kinder im Sinne des § 32 Absatz 1,</LA></DD><DT>2.</DT><DD Font="normal"><LA>vom Berechtigten in seinen Haushalt aufgenommene Kinder seines Ehegatten,</LA></DD><DT>3.</DT><DD Font="normal"><LA>vom Berechtigten in seinen Haushalt aufgenommene Enkel.</LA></DD></DL><SUP class="Rec">2</SUP>§ 32 Absatz 3 bis 5 gilt entsprechend. <SUP class="Rec">3</SUP>Voraussetzung für die Berücksichtigung ist die Identifizierung des Kindes durch die an dieses Kind vergebene Identifikationsnummer (§ 139b der Abgabenordnung). <SUP class="Rec">4</SUP>Ist das Kind nicht nach einem Steuergesetz steuerpflichtig (§ 139a Absatz 2 der Abgabenordnung), ist es in anderer geeigneter Weise zu identifizieren. <SUP class="Rec">5</SUP>Die nachträgliche Identifizierung oder nachträgliche Vergabe der Identifikationsnummer wirkt auf Monate zurück, in denen die Voraussetzungen der Sätze 1 bis 4 vorliegen. <SUP class="Rec">6</SUP>Kinder, die weder einen Wohnsitz noch ihren gewöhnlichen Aufenthalt im Inland, in einem Mitgliedstaat der Europäischen Union oder in einem Staat, auf den das Abkommen über den Europäischen Wirtschaftsraum Anwendung findet, haben, werden nicht berücksichtigt, es sei denn, sie leben im Haushalt eines Berechtigten im Sinne des § 62 Absatz 1 Satz 1 Nummer 2 Buchstabe a. <SUP class="Rec">7</SUP>Kinder im Sinne von § 2 Absatz 4 Satz 2 des Bundeskindergeldgesetzes werden nicht berücksichtigt.</P><P>(2) Die Bundesregierung wird ermächtigt, durch Rechtsverordnung, die nicht der Zustimmung des Bundesrates bedarf, zu bestimmen, dass einem Berechtigten, der im Inland erwerbstätig ist oder sonst seine hauptsächlichen Einkünfte erzielt, für seine in Absatz 1 Satz 3 erster Halbsatz bezeichneten Kinder Kindergeld ganz oder teilweise zu leisten ist, soweit dies mit Rücksicht auf die durchschnittlichen Lebenshaltungskosten für Kinder in deren Wohnsitzstaat und auf die dort gewährten dem Kindergeld vergleichbaren Leistungen geboten ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 63 Abs. 1** (Berücksichtigung von Kindern). The conditions are read from Satz 1 (category list), Satz 3 and Satz 4 (identification), Satz 6 (residence or household) and Satz 7 (BKGG exclusion). Satz 1 Nr. 1 to 3 form the trigger.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `listed_child_category` (trigger) | BOOL | `Als Kinder werden berücksichtigt` with `Kinder im Sinne des § 32 Absatz 1,` / `vom Berechtigten in seinen Haushalt aufgenommene Kinder seines Ehegatten,` / `vom Berechtigten in seinen Haushalt aufgenommene Enkel.` (Satz 1 Nr. 1 to 3) | `listedChildCategory` |
| `identified_for_consideration` | BOOL | `Voraussetzung für die Berücksichtigung ist die Identifizierung des Kindes durch die an dieses Kind vergebene Identifikationsnummer` (Satz 3); `Ist das Kind nicht nach einem Steuergesetz steuerpflichtig ..., ist es in anderer geeigneter Weise zu identifizieren.` (Satz 4) | `identifiedForConsideration` |
| `residence_or_household` | BOOL | `Kinder, die weder einen Wohnsitz noch ihren gewöhnlichen Aufenthalt im Inland, in einem Mitgliedstaat der Europäischen Union oder in einem Staat, auf den das Abkommen über den Europäischen Wirtschaftsraum Anwendung findet, haben,` ... `es sei denn, sie leben im Haushalt eines Berechtigten` (Satz 6) | `residenceOrHousehold` |
| `bkgg_s2_abs4_child` | BOOL | `Kinder im Sinne von § 2 Absatz 4 Satz 2 des Bundeskindergeldgesetzes werden nicht berücksichtigt.` (Satz 7) | `bkggS2Abs4Child` |

Notes on the mapping:
- `residence_or_household` is one element because Satz 6 states one exception: residence or habitual abode in the listed area, or life in the household of an entitled person, is the alternative to the exclusion. Both alternatives are asked in the seats.
- `identified_for_consideration` is one element because Satz 4 supplies the alternative identification for a child that is not taxable under a tax law. Both alternatives are asked in the seats.
- The Satz 6 exclusion and the Satz 7 exclusion enter as conditions of `Holds`. The consequence (`werden berücksichtigt` / `werden nicht berücksichtigt`) is not an input element. `Holds` means that the child is considered.
- No element is an integer. The slice states no amount, period or count for this subsection.

## Verdict rule

- **`Holds`:** the trigger holds, `identified_for_consideration` holds, `residence_or_household` holds and `bkgg_s2_abs4_child` does not hold (`holds` = `all` of the three positive elements and `not` of the BKGG exclusion).
- **`Negated`:** the trigger holds but the identification or residence-or-household condition fails, or the BKGG exclusion applies.
- **`Silent`:** the trigger fails. The child is not in a category of Satz 1 Nr. 1 to 3, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS63`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same child with all conditions met, `Holds`, versus the same child without residence in the listed area and without household membership, `Negated`. Only `residence_or_household` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the identification, the residence-or-household condition and the absence of the BKGG exclusion.
- `silent_requires_no_category`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/berechtigter.json` (Kindergeldberechtigter) and `seats/familienkasse.json` (Familienkasse). `tests/mirror_cases.json` holds seven cases: `Holds`, `Silent` (trigger absent), `Negated` for each failing condition (one isolated flip per element from the `Holds` vector), `Silent` with all elements false, and `Negated` with several failures.

## Scope and limits

- Modelled: § 63 Abs. 1 Satz 1, Satz 3, Satz 4, Satz 6 and Satz 7.
- Not modelled: Abs. 1 Satz 2 (`§ 32 Absatz 3 bis 5 gilt entsprechend`, cross-reference only), Abs. 1 Satz 5 (retroactive identification, a temporal rule), Abs. 2 (authorisation for a Rechtsverordnung). The content of § 32 Abs. 1, § 62 Abs. 1 Satz 1 Nr. 2 Buchst. a, § 139a Abs. 2 and § 139b AO, and § 2 Abs. 4 Satz 2 BKGG enter only as Boolean facts.
- The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established or the Kindergeld and Freibetrag consequences.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
