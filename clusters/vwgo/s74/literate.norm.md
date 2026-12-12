# VwGO § 74 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 74, 106929, 107357, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Die Anfechtungsklage muß innerhalb eines Monats nach Zustellung des Widerspruchsbescheids erhoben werden. Ist nach § 68 ein Widerspruchsbescheid nicht erforderlich, so muß die Klage innerhalb eines Monats nach Bekanntgabe des Verwaltungsakts erhoben werden.</P><P>(2) Für die Verpflichtungsklage gilt Absatz 1 entsprechend, wenn der Antrag auf Vornahme des Verwaltungsakts abgelehnt worden ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 74 Abs. 2** (Verpflichtungsklage: die Klagefrist des Abs. 1 gilt entsprechend, wenn der Antrag auf Vornahme des Verwaltungsakts abgelehnt worden ist). Abs. 1 is only the referenced period and is not modelled as a separate rule; its one-month period enters as the element `innerhalb_eines_monats`. Abs. 1 was not chosen as the operative rule because its only time-limit condition does not yield six distinct test vectors (the brief requires one rule with 2 to 6 conditions).

Out of scope: Abs. 1 as a standalone rule (Anfechtungsklage), the start of the period under Abs. 1 Satz 1 and Satz 2 as separate facts, and the procedural rules of § 68 (Widerspruchsbescheid), which appear only as the start-event wording inside the element label.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `verpflichtungsklage_erhoben` (trigger) | BOOL | `Für die Verpflichtungsklage` (Abs. 2 Satz 1) | `verpflichtungsklageErhoben` |
| `antrag_auf_vornahme_abgelehnt` | BOOL | `wenn der Antrag auf Vornahme des Verwaltungsakts abgelehnt worden ist` | `antragAufVornahmeAbgelehnt` |
| `innerhalb_eines_monats` | BOOL | `gilt Absatz 1 entsprechend` together with `muß die Klage innerhalb eines Monats` (Abs. 1 Satz 1 and Satz 2) | `innerhalbEinesMonats` |

No element is an integer: the period is stated in months, so it is modelled as a BOOL ("innerhalb eines Monats"). The consequence (the Klagefrist applies) is not an input element. `Holds` means that the conditions of Abs. 2 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `antrag_auf_vornahme_abgelehnt` holds and `innerhalb_eines_monats` holds (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the application was not rejected or the period is not met.
- **`Silent`:** the trigger fails. No Verpflichtungsklage is brought, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS74`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same action with all conditions met, `Holds`, versus the same action with the one-month element absent, `Negated`. Only `innerhalb_eines_monats` differs.
- `holds_requires_all_elements`: `Holds` forces every condition.
- `silent_requires_no_action`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/klaeger.json` (Verpflichtungskläger) and `seats/behoerde.json` (Beklagte, Behörde). The seat question for `innerhalb_eines_monats` covers both starting events of Abs. 1 (Zustellung des Widerspruchsbescheids and, where § 68 requires no Widerspruchsbescheid, Bekanntgabe des Verwaltungsakts).

`tests/mirror_cases.json` holds seven cases with distinct input vectors: `Holds`, `Negated` (single failures and multiple failures), and `Silent` (trigger absent). The isolated flips of the `Holds` vector are `VWGO74-C2` (application element), `VWGO74-C3` (period element) and `VWGO74-C5` (trigger, Silent).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model how the facts are established, the reasons given in a decision, or the procedural consequences of a filing under Abs. 1 or Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
