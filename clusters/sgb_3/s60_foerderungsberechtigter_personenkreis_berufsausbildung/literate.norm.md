# SGB 3 § 60 — Förderungsberechtigter Personenkreis bei Berufsausbildung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgb_3, § 60, 196122, 197586, d2b9c815c462ea1ef24326b859d502a39e916b0f76fe6072a680720c68043a1a) -->
```xml-slice
<Content><P>(1) Die oder der Auszubildende ist bei einer Berufsausbildung förderungsberechtigt, wenn sie oder er <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>außerhalb des Haushalts der Eltern oder eines Elternteils wohnt und</LA></DD><DT>2.</DT><DD Font="normal"><LA>die Ausbildungsstätte von der Wohnung der Eltern oder eines Elternteils aus nicht in angemessener Zeit erreichen kann.</LA></DD></DL></P><P>(2) Absatz 1 Nummer 2 gilt nicht, wenn die oder der Auszubildende <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>18 Jahre oder älter ist,</LA></DD><DT>2.</DT><DD Font="normal"><LA>verheiratet oder in einer Lebenspartnerschaft verbunden ist oder war,</LA></DD><DT>3.</DT><DD Font="normal"><LA>mit mindestens einem Kind zusammenlebt oder</LA></DD><DT>4.</DT><DD Font="normal"><LA>aus schwerwiegenden sozialen Gründen nicht auf die Wohnung der Eltern oder eines Elternteils verwiesen werden kann.</LA></DD></DL></P><P>(3) Ausländerinnen und Ausländer, die eine Aufenthaltsgestattung nach dem Asylgesetz besitzen, sind während einer Berufsausbildung nicht zum Bezug von Berufsausbildungsbeihilfe berechtigt. Geduldete Ausländerinnen und Ausländer sind während einer Berufsausbildung zum Bezug von Berufsausbildungsbeihilfe berechtigt, wenn die Voraussetzungen nach Absatz 1 in Verbindung mit Absatz 2 vorliegen und sie sich seit mindestens 15 Monaten ununterbrochen erlaubt, gestattet oder geduldet im Bundesgebiet aufhalten.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 60 Abs. 1** (Förderungsberechtigung einer oder eines Auszubildenden bei einer Berufsausbildung, Nr. 1 und Nr. 2). The other parts are out of scope: § 60 Abs. 2 (Ausnahmen von Abs. 1 Nr. 2), § 60 Abs. 3 (Ausländerinnen und Ausländer, Geduldete, Aufenthaltsdauer). The legal consequence („ist … förderungsberechtigt“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `in_berufsausbildung` | „Die oder der Auszubildende ist bei einer Berufsausbildung“ | BOOL | `trigger` and condition in `holds` |
| `ausserhalb_elternhaushalt` | „außerhalb des Haushalts der Eltern oder eines Elternteils wohnt“ (Nr. 1) | BOOL | condition in `holds` |
| `ausbildungsstaette_nicht_erreichbar` | „die Ausbildungsstätte von der Wohnung der Eltern oder eines Elternteils aus nicht in angemessener Zeit erreichen kann“ (Nr. 2) | BOOL | condition in `holds` |

The slice states no number in Abs. 1, so no integer element is used. Nr. 1 and Nr. 2 are joined by „und“ in the text and are both required, so `holds` uses `all`.

## Verdict rule

- **`Silent`:** `in_berufsausbildung` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `ausserhalb_elternhaushalt` and `ausbildungsstaette_nicht_erreichbar` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, two Silent (trigger absent, with and without the other elements), three Negated (one isolated flip per condition from the Holds vector, and both conditions missing).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `ausserhalb_elternhaushalt` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/party_a.json` (auszubildende Person) and `seats/party_b.json` (bewilligende Stelle, Leistungsträger) map the same three core fields. The Nr. 1 question names both alternatives („Haushalt der Eltern oder eines Elternteils“), and the Nr. 2 question names both („Wohnung der Eltern oder eines Elternteils“).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
