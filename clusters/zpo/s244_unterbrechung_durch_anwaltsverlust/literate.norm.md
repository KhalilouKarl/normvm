# ZPO § 244 — Unterbrechung durch Anwaltsverlust

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 244, 378507, 379308, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Stirbt in Anwaltsprozessen der Anwalt einer Partei oder wird er unfähig, die Vertretung der Partei fortzuführen, so tritt eine Unterbrechung des Verfahrens ein, bis der bestellte neue Anwalt seine Bestellung dem Gericht angezeigt und das Gericht die Anzeige dem Gegner von Amts wegen zugestellt hat.</P><P>(2) Wird diese Anzeige verzögert, so ist auf Antrag des Gegners die Partei selbst zur Verhandlung der Hauptsache zu laden oder zur Bestellung eines neuen Anwalts binnen einer von dem Vorsitzenden zu bestimmenden Frist aufzufordern. Wird dieser Aufforderung nicht Folge geleistet, so ist das Verfahren als aufgenommen anzusehen. Bis zur nachträglichen Anzeige der Bestellung eines neuen Anwalts erfolgen alle Zustellungen an die zur Anzeige verpflichtete Partei.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 244 Abs. 2 Satz 1 und 2** (Aufforderung bei verzögerter Anzeige eines neuen Anwalts). Sentence 1 carries the trigger (`Wird diese Anzeige verzögert`), the application of the opposing party (`auf Antrag des Gegners`) and the summons (`die Partei selbst zur Verhandlung der Hauptsache zu laden oder zur Bestellung eines neuen Anwalts binnen einer von dem Vorsitzenden zu bestimmenden Frist aufzufordern`). Sentence 2 carries the non-compliance condition (`Wird dieser Aufforderung nicht Folge geleistet`) and the consequence (`so ist das Verfahren als aufgenommen anzusehen`).

Out of scope: Abs. 1 (interruption by death or incapacity of the lawyer in Anwaltsprozessen and the end of the interruption by notice of the new lawyer), the final sentence of Abs. 2 (`Bis zur nachträglichen Anzeige der Bestellung eines neuen Anwalts erfolgen alle Zustellungen an die zur Anzeige verpflichtete Partei.`), and the time limit set by the Vorsitzende (`binnen einer von dem Vorsitzenden zu bestimmenden Frist`), which is not stated as a number in the slice and is therefore not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `anzeige_verzoegert` (trigger) | BOOL | `Wird diese Anzeige verzögert` | `anzeigeVerzoegert` |
| `antrag_des_gegners` | BOOL | `auf Antrag des Gegners` | `antragDesGegners` |
| `aufforderung_nicht_befolgt` | BOOL | `Wird dieser Aufforderung nicht Folge geleistet` | `aufforderungNichtBefolgt` |

No element is an integer: the slice states no period in days, no amount and no count for this subsection. The consequence (`das Verfahren als aufgenommen anzusehen`) is not an input element. `Holds` means that the consequence applies under Abs. 2 Satz 2.

## Verdict rule

- **`Holds`:** the trigger holds, `antrag_des_gegners` holds and `aufforderung_nicht_befolgt` holds (`holds` = `all` of the two positive elements).
- **`Negated`:** the trigger holds but the application of the opposing party or the non-compliance with the summons is absent.
- **`Silent`:** the trigger fails. The notice is not delayed, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS244`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same proceeding with the Antrag des Gegners present, `Holds`, versus the same proceeding without it, `Negated`. Only `antrag_des_gegners` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the application and the non-compliance.
- `silent_requires_no_delay`: `Silent` is reached only when the notice is not delayed.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/gegner.json` (Gegner der Partei, deren Anwalt ausgefallen ist) and `seats/anzeigepflichtige_partei.json` (Partei, die die Bestellung anzuzeigen hat). `tests/mirror_cases.json` holds six cases: `Holds` (`ZPO244-C1`), `Silent` with all elements false (`ZPO244-C2`), `Negated` with no application and the summons complied with (`ZPO244-C3`), `Negated` with the summons complied with (`ZPO244-C4`), `Silent` with the trigger absent (`ZPO244-C5`), and `Negated` with no application and the summons not complied with (`ZPO244-C6`). The isolated flips from the `Holds` vector are the non-compliance flip (`ZPO244-C4`, `Negated`), the application flip (`ZPO244-C6`, `Negated`) and the trigger flip (`ZPO244-C5`, `Silent`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 and 2 are met in the input facts. It does not model how the notice delay is established, which of the two alternatives of the summons the court chooses, the time limit set by the Vorsitzende, or the service rules of the final sentence of Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
