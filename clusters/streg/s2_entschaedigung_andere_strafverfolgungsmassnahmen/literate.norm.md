# StrEG § 2 — Entschädigung für andere Strafverfolgungsmaßnahmen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(streg, § 2, 2525, 4130, 20074440838e0afbead91097f581e544964df21a69a8a57aa796e4f2fc58b0b3) -->
```xml-slice
<Content><P>(1) Wer durch den Vollzug der Untersuchungshaft oder einer anderen Strafverfolgungsmaßnahme einen Schaden erlitten hat, wird aus der Staatskasse entschädigt, soweit er freigesprochen oder das Verfahren gegen ihn eingestellt wird oder soweit das Gericht die Eröffnung des Hauptverfahrens gegen ihn ablehnt.</P><P>(2) Andere Strafverfolgungsmaßnahmen sind <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die einstweilige Unterbringung und die Unterbringung zur Beobachtung nach den Vorschriften der Strafprozeßordnung und des Jugendgerichtsgesetzes,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die vorläufige Festnahme nach § 127 Abs. 2 der Strafprozeßordnung,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Maßnahmen des Richters, der den Vollzug des Haftbefehls aussetzt (§ 116 der Strafprozeßordnung),</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">die Sicherstellung, die Beschlagnahme, der Vermögensarrest nach § 111e der Strafprozeßordnung und die Durchsuchung, soweit die Entschädigung nicht in anderen Gesetzen geregelt ist,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">die vorläufige Entziehung der Fahrerlaubnis,</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">das vorläufige Berufsverbot.</LA></DD></DL></P><P>(3) Als Strafverfolgungsmaßnahmen im Sinne dieser Vorschrift gelten die Auslieferungshaft, die vorläufige Auslieferungshaft, die Sicherstellung, die Beschlagnahme und die Durchsuchung, die im Ausland auf Ersuchen einer deutschen Behörde angeordnet worden sind.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 2 Abs. 1** (Entschädigung aus der Staatskasse für einen Schaden, der durch den Vollzug der Untersuchungshaft oder einer anderen Strafverfolgungsmaßnahme entstanden ist, wenn der Betroffene freigesprochen wird, das Verfahren eingestellt wird oder das Gericht die Eröffnung des Hauptverfahrens ablehnt). The other parts are out of scope: § 2 Abs. 2 (Aufzählung der anderen Strafverfolgungsmaßnahmen, a definition list), § 2 Abs. 3 (Auslieferungshaft und Maßnahmen im Ausland, a definition), and the consequence „wird aus der Staatskasse entschädigt“, which is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `schaden_durch_vollzug` | „Wer durch den Vollzug der Untersuchungshaft oder einer anderen Strafverfolgungsmaßnahme einen Schaden erlitten hat“ | BOOL | `trigger` |
| `freispruch` | „soweit er freigesprochen“ | BOOL | alternative 1 in `holds` (any) |
| `verfahrenseinstellung` | „oder das Verfahren gegen ihn eingestellt wird“ | BOOL | alternative 2 in `holds` (any) |
| `ablehnung_hauptverfahren` | „oder soweit das Gericht die Eröffnung des Hauptverfahrens gegen ihn ablehnt“ | BOOL | alternative 3 in `holds` (any) |

The three outcome alternatives are the three ways the slice lists for the „soweit“ condition. Each is a separate Boolean so that the seats and the tests can cover each alternative on its own. The slice states no number in Abs. 1, so no integer element is used. The extent limit „soweit“ (how far the compensation reaches) is not modelled as an amount; no threshold is stated in the slice.

## Verdict rule

- **`Silent`:** `schaden_durch_vollzug` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and at least one of `freispruch`, `verfahrenseinstellung`, `ablehnung_hauptverfahren` is true.
- **`Negated`:** the trigger is true, but none of the three outcome alternatives is true.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds seven distinct input vectors: four Holds (one per alternative, plus all alternatives together), one Negated (the boundary where the single outcome alternative of the Holds vector is removed), and two Silent (the boundary where the trigger is removed, and the all-false vector). Input vectors are not repeated under different ids. Because the three outcome alternatives are OR-combined, flipping a single false alternative of a Holds vector does not change the verdict; the remaining alternative-level cases are therefore covered by the Holds vectors and the Negated vector above.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the acquittal vector, and the same vector with only `freispruch` set to false, which gives Negated.
- `holds_requires_trigger_and_outcome` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/entschaedigungsberechtigte_person.json` (betroffene Person) and `seats/staatskasse.json` (Staatskasse als Entschädigungsschuldner) map the same four core fields. The trigger question on each seat names the damage through the execution of Untersuchungshaft or another Strafverfolgungsmaßnahme. The outcome questions each name one of the three alternatives: Freispruch, Einstellung des Verfahrens, and Ablehnung der Eröffnung des Hauptverfahrens.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
