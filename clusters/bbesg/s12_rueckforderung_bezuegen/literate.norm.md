# BBesG § 12 — Rückforderung von Bezügen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bbesg, § 12, 45097, 47350, 003eb5e7381f32951546006be17a28a0af1a4bc815d3d765fc80bbcce4b39560) -->
```xml-slice
<Content><P>(1) Wird ein Beamter, Richter oder Soldat durch eine gesetzliche Änderung seiner Bezüge einschließlich der Einreihung seines Amtes in die Besoldungsgruppen der Besoldungsordnungen rückwirkend schlechter gestellt, so sind die Unterschiedsbeträge nicht zu erstatten.</P><P>(2) Im Übrigen regelt sich die Rückforderung zuviel gezahlter Bezüge nach den Vorschriften des Bürgerlichen Gesetzbuchs über die Herausgabe einer ungerechtfertigten Bereicherung, soweit gesetzlich nichts anderes bestimmt ist. Der Kenntnis des Mangels des rechtlichen Grundes der Zahlung steht es gleich, wenn der Mangel so offensichtlich war, dass der Empfänger ihn hätte erkennen müssen. Von der Rückforderung kann aus Billigkeitsgründen mit Zustimmung der obersten Dienstbehörde oder der von ihr bestimmten Stelle ganz oder teilweise abgesehen werden.</P><P>(3) Geldleistungen, die für die Zeit nach dem Tode des Beamten, Richters oder Soldaten auf ein Konto bei einem Geldinstitut überwiesen wurden, gelten als unter Vorbehalt erbracht. Das Geldinstitut hat sie der überweisenden Stelle zurück zu überweisen, wenn diese sie als zu Unrecht erbracht zurückfordert. Eine Verpflichtung zur Rücküberweisung besteht nicht, soweit über den entsprechenden Betrag bei Eingang der Rückforderung bereits anderweitig verfügt wurde, es sei denn, dass die Rücküberweisung aus einem Guthaben erfolgen kann. Das Geldinstitut darf den überwiesenen Betrag nicht zur Befriedigung eigener Forderungen verwenden.</P><P>(4) Soweit Geldleistungen für die Zeit nach dem Tode des Beamten, Richters oder Soldaten zu Unrecht erbracht worden sind, haben die Personen, die die Geldleistungen in Empfang genommen oder über den entsprechenden Betrag verfügt haben, diesen Betrag der überweisenden Stelle zu erstatten, sofern er nicht nach Absatz 3 von dem Geldinstitut zurücküberwiesen wird. Ein Geldinstitut, das eine Rücküberweisung mit dem Hinweis abgelehnt hat, dass über den entsprechenden Betrag bereits anderweitig verfügt wurde, hat der überweisenden Stelle auf Verlangen Namen und Anschrift der Personen, die über den Betrag verfügt haben, und etwaiger neuer Kontoinhaber zu benennen. Ein Anspruch gegen die Erben bleibt unberührt.</P></Content>
```

## Tatbestand → elements

This cluster models § 12 Abs. 1 (the first sentence of the pinned slice, "Wird ... so sind die Unterschiedsbeträge nicht zu erstatten"). Absätze 2, 3 and 4 are out of scope for this cluster.

### Element mapping (Abs. 1)

| Element id | Words of the slice | Kind |
|---|---|---|
| `personal_status` (E1) | "ein Beamter, Richter oder Soldat" | BOOL |
| `statutory_pay_change` (E2, trigger) | "durch eine gesetzliche Änderung seiner Bezüge einschließlich der Einreihung seines Amtes in die Besoldungsgruppen der Besoldungsordnungen" | BOOL |
| `retroactive` (E3) | "rückwirkend" | BOOL |
| `worse_off` (E4) | "schlechter gestellt" | BOOL |

The consequence "so sind die Unterschiedsbeträge nicht zu erstatten" is not an element. It is the verdict `Holds`.

## Verdict rule

- `Silent`: E2 is false. The statutory pay change is absent, so Abs. 1 is not engaged.
- `Holds`: E1, E2, E3 and E4 all hold.
- `Negated`: E2 holds but at least one of E1, E3 or E4 fails.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `holds_witness`: all four elements true.
- `negated_witness`: E4 flipped to false.
- `silent_witness`: E2 false.
- `boundary_witness`: two inputs differing only in E4 (`worse_off`), with verdicts `Holds` and `Negated`.
- `holds_requires_all_elements` and `silent_requires_no_pay_change` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Scope limits

- Only Abs. 1 is modelled. Abs. 2 (Bereicherungsrecht, Kenntnis des Mangels, Billigkeit), Abs. 3 (Geldinstitut) and Abs. 4 (Erben) are not formalized here.
- The seats use the same four elements for both parties. Seat questions are phrased separately for the affected person and the employer.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
