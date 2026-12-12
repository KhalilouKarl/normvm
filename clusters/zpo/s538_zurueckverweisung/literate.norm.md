# ZPO § 538 — Zurückverweisung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 538, 643171, 644982, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Das Berufungsgericht hat die notwendigen Beweise zu erheben und in der Sache selbst zu entscheiden.</P><P>(2) Das Berufungsgericht darf die Sache, soweit ihre weitere Verhandlung erforderlich ist, unter Aufhebung des Urteils und des Verfahrens an das Gericht des ersten Rechtszuges nur zurückverweisen, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">soweit das Verfahren im ersten Rechtszuge an einem wesentlichen Mangel leidet und auf Grund dieses Mangels eine umfangreiche oder aufwändige Beweisaufnahme notwendig ist,</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">wenn durch das angefochtene Urteil ein Einspruch als unzulässig verworfen ist,</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">wenn durch das angefochtene Urteil nur über die Zulässigkeit der Klage entschieden ist,</LA></DD> <DT>4.</DT><DD Font="normal"><LA Size="normal">wenn im Falle eines nach Grund und Betrag streitigen Anspruchs durch das angefochtene Urteil über den Grund des Anspruchs vorab entschieden oder die Klage abgewiesen ist, es sei denn, dass der Streit über den Betrag des Anspruchs zur Entscheidung reif ist,</LA></DD> <DT>5.</DT><DD Font="normal"><LA Size="normal">wenn das angefochtene Urteil im Urkunden- oder Wechselprozess unter Vorbehalt der Rechte erlassen ist,</LA></DD> <DT>6.</DT><DD Font="normal"><LA Size="normal">wenn das angefochtene Urteil ein Versäumnisurteil ist oder</LA></DD> <DT>7.</DT><DD Font="normal"><LA Size="normal">wenn das angefochtene Urteil ein entgegen den Voraussetzungen des § 301 erlassenes Teilurteil ist</LA></DD> </DL>und eine Partei die Zurückverweisung beantragt. Im Fall der Nummer 3 hat das Berufungsgericht sämtliche Rügen zu erledigen. Im Fall der Nummer 7 bedarf es eines Antrags nicht.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 538 Abs. 2 Satz 1** (Zurückverweisung der Sache durch das Berufungsgericht an das Gericht des ersten Rechtszuges). Out of scope: Abs. 1 (Beweiserhebung und eigene Sachentscheidung), and the content of the grounds Nr. 1 to 7 beyond the conditions listed below. The consequence (`nur zurückverweisen`, `unter Aufhebung des Urteils und des Verfahrens`) is not an input element. `Holds` means that the conditions for a remand are met.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `further_hearing_required` (trigger) | BOOL | `soweit ihre weitere Verhandlung erforderlich ist` | `furtherHearingRequired` |
| `ground_nr1_to_6` | BOOL | Nr. 1: `soweit das Verfahren im ersten Rechtszuge an einem wesentlichen Mangel leidet und auf Grund dieses Mangels eine umfangreiche oder aufwändige Beweisaufnahme notwendig ist`; Nr. 2: `wenn durch das angefochtene Urteil ein Einspruch als unzulässig verworfen ist`; Nr. 3: `wenn durch das angefochtene Urteil nur über die Zulässigkeit der Klage entschieden ist`; Nr. 4: `wenn im Falle eines nach Grund und Betrag streitigen Anspruchs durch das angefochtene Urteil über den Grund des Anspruchs vorab entschieden oder die Klage abgewiesen ist, es sei denn, dass der Streit über den Betrag des Anspruchs zur Entscheidung reif ist`; Nr. 5: `wenn das angefochtene Urteil im Urkunden- oder Wechselprozess unter Vorbehalt der Rechte erlassen ist`; Nr. 6: `wenn das angefochtene Urteil ein Versäumnisurteil ist` | `groundNr1to6` |
| `ground_nr7_teilurteil` | BOOL | `wenn das angefochtene Urteil ein entgegen den Voraussetzungen des § 301 erlassenes Teilurteil ist` (Nr. 7) | `groundNr7Teilurteil` |
| `party_requests_remand` | BOOL | `und eine Partei die Zurückverweisung beantragt` | `partyRequestsRemand` |

Notes on the mapping:
- `ground_nr1_to_6` is one Boolean for the six alternatives Nr. 1 to 6. Nr. 1 is read with its two parts (defect and extensive or complex evidence) and Nr. 4 with its exception (amount dispute ripe for decision). Each alternative is listed in the seat questions.
- `ground_nr7_teilurteil` is kept separate because the slice states `Im Fall der Nummer 7 bedarf es eines Antrags nicht.`: for Nr. 7 the request element is not needed.
- Nr. 3 (`hat das Berufungsgericht sämtliche Rügen zu erledigen`) is a consequence and is not modelled.

## Verdict rule

`holds` = `all` of: `further_hearing_required`; `any` of (`ground_nr1_to_6`, `ground_nr7_teilurteil`); `any` of (`party_requests_remand`, `ground_nr7_teilurteil`).

- **`Holds`:** the trigger holds, a ground in Nr. 1 to 6 or Nr. 7 holds, and either a party requests the remand or the Nr. 7 ground holds.
- **`Negated`:** the trigger holds but no ground applies, or a ground in Nr. 1 to 6 applies without a party request.
- **`Silent`:** the trigger fails. No further hearing is required, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ZpoS538`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same facts with a Nr. 1 to 6 ground, `Holds` with the request, versus `Negated` without it. Only `party_requests_remand` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, a ground in Nr. 1 to 6 or Nr. 7, and a request or Nr. 7.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/berufungsklaeger.json` (Berufungskläger) and `seats/berufungsbeklagter.json` (Berufungsbeklagter). `tests/mirror_cases.json` holds nine cases: `Holds` (Nr. 1 to 6 with request, Nr. 7 without request, both grounds with request), `Negated` (no request; no Nr. 1 to 6 ground; no ground at all), `Silent` (trigger absent, with and without a Nr. 7 ground, all false). The isolated flips are: trigger from the first `Holds` vector gives `Silent`; the Nr. 1 to 6 ground and the request each give `Negated` from the first `Holds` vector; the Nr. 7 ground gives `Negated` from the Nr. 7 `Holds` vector, because in the first `Holds` vector the Nr. 7 ground does not change the verdict.

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 1 are met in the input facts. It does not model the Abs. 1 duty to take evidence and decide the case, how the facts are established, or the procedural consequences of a remand.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
