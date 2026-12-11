# AktG § 194 — Bedingte Kapitalerhöhung mit Sacheinlagen; Rückzahlung von Einlagen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 194, 422964, 424123, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Wird eine Sacheinlage gemacht, so müssen ihr Gegenstand, die Person, von der die Gesellschaft den Gegenstand erwirbt, und der Nennbetrag, bei Stückaktien die Zahl der bei der Sacheinlage zu gewährenden Aktien im Beschluß über die bedingte Kapitalerhöhung festgesetzt werden. Als Sacheinlage gilt nicht der Umtausch von Schuldverschreibungen gegen Bezugsaktien. Der Beschluß darf nur gefaßt werden, wenn die Einbringung von Sacheinlagen ausdrücklich und ordnungsgemäß bekanntgemacht worden ist.</P><P>(2) § 27 Abs. 3 und 4 gilt entsprechend; an die Stelle des Zeitpunkts der Anmeldung nach § 27 Abs. 3 Satz 3 und der Eintragung nach § 27 Abs. 3 Satz 4 tritt jeweils der Zeitpunkt der Ausgabe der Bezugsaktien.</P><P>(3) Die Absätze 1 und 2 gelten nicht für die Einlage von Geldforderungen, die Arbeitnehmern der Gesellschaft aus einer ihnen von der Gesellschaft eingeräumten Gewinnbeteiligung zustehen.</P><P>(4) Bei der Kapitalerhöhung mit Sacheinlagen hat eine Prüfung durch einen oder mehrere Prüfer stattzufinden. § 33 Abs. 3 bis 5, die §§ 34, 35 gelten sinngemäß.</P><P>(5) § 183a gilt entsprechend.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 194 Abs. 1** (Festsetzung im Beschluss über die bedingte Kapitalerhöhung bei Sacheinlagen). Sätze 1 und 3 carry the conditions. Sentence 2 (`Als Sacheinlage gilt nicht der Umtausch von Schuldverschreibungen gegen Bezugsaktien.`) is a definitional exclusion of the trigger and is not modelled; the input `sacheinlage_gemacht` is taken as stated.

Out of scope: Abs. 2 (reference to § 27 Abs. 3 und 4, Zeitpunkt der Ausgabe), Abs. 3 (exception for employee profit-sharing claims), Abs. 4 (Prüfung durch Prüfer, reference to §§ 33 Abs. 3 bis 5, 34, 35), Abs. 5 (reference to § 183a). These appear here only as cross-references or further rules.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `sacheinlage_gemacht` (trigger) | BOOL | `Wird eine Sacheinlage gemacht` | `sacheinlageGemacht` |
| `festsetzung_im_beschluss` | BOOL | `ihr Gegenstand, die Person, von der die Gesellschaft den Gegenstand erwirbt, und der Nennbetrag, bei Stückaktien die Zahl der bei der Sacheinlage zu gewährenden Aktien im Beschluß über die bedingte Kapitalerhöhung festgesetzt werden` | `festsetzungImBeschluss` |
| `bekanntmachung_sacheinlage` | BOOL | `Der Beschluß darf nur gefaßt werden, wenn die Einbringung von Sacheinlagen ausdrücklich und ordnungsgemäß bekanntgemacht worden ist.` | `bekanntmachungSacheinlage` |

No element is an integer: the slice states no amount, period or count as a threshold. The Nennbetrag and the Stückaktien number are part of one fact (`festsetzung_im_beschluss`) and are not split. The consequence (the resolution may only be passed, `darf nur gefaßt werden`) is not an input element. `Holds` means that the conditions of Abs. 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `festsetzung_im_beschluss` holds and `bekanntmachung_sacheinlage` holds (`holds` = `all` of the two conditions).
- **`Negated`:** the trigger holds but the resolution does not fix the required particulars or the announcement is missing.
- **`Silent`:** the trigger fails. No Sacheinlage is made, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS194`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same Sacheinlage with the particulars fixed and the announcement made, `Holds`, versus the same case without the announcement, `Negated`. Only `bekanntmachung_sacheinlage` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both conditions.
- `silent_requires_no_sacheinlage`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/anfechtungsklaeger.json` (Anfechtungskläger, Aktionär) and `seats/gesellschaft.json` (Gesellschaft). The seat question on `festsetzung_im_beschluss` covers both statutory alternatives (Nennbetrag, and for Stückaktien the Zahl der Aktien). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (announcement missing; multiple failures), `Silent` (trigger flip from the `Holds` vector, all false, and the case with only the particulars fixed), so that every element has an isolated flip.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the facts are established, whether an announcement was ordinary or expressly made in fact, or the consequences of a resolution under Abs. 2 to Abs. 5.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
