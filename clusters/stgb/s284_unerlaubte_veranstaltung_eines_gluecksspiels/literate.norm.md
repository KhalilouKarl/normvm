# StGB § 284 — Unerlaubte Veranstaltung eines Glücksspiels

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stgb, § 284, 710565, 711507, 2762d32c5254858eafdaa537d715d36e0cafe2803921b3fa6d39f6ad44d9b6c9) -->
```xml-slice
<Content><P>(1) Wer ohne behördliche Erlaubnis öffentlich ein Glücksspiel veranstaltet oder hält oder die Einrichtungen hierzu bereitstellt, wird mit Freiheitsstrafe bis zu zwei Jahren oder mit Geldstrafe bestraft.</P><P>(2) Als öffentlich veranstaltet gelten auch Glücksspiele in Vereinen oder geschlossenen Gesellschaften, in denen Glücksspiele gewohnheitsmäßig veranstaltet werden.</P><P>(3) Wer in den Fällen des Absatzes 1 <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">gewerbsmäßig oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">als Mitglied einer Bande handelt, die sich zur fortgesetzten Begehung solcher Taten verbunden hat,</LA></DD> </DL>wird mit Freiheitsstrafe von drei Monaten bis zu fünf Jahren bestraft.</P><P>(4) Wer für ein öffentliches Glücksspiel (Absätze 1 und 2) wirbt, wird mit Freiheitsstrafe bis zu einem Jahr oder mit Geldstrafe bestraft.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 284 Abs. 1** (the operative rule). Abs. 2 (Vereine und geschlossene Gesellschaften), Abs. 3 (Nr. 1 gewerbsmäßig, Nr. 2 Bande) and Abs. 4 (Werbung) are out of scope of this cluster.

| Element id | Statutory words (verbatim from the slice) | Kind | Role |
|---|---|---|---|
| `glucksspiel_handlung` (E1) | "veranstaltet", "hält", "oder die Einrichtungen hierzu bereitstellt" | BOOL | trigger (norm engaged) |
| `oeffentlich` (E2) | "öffentlich" | BOOL | holds condition |
| `ohne_erlaubnis` (E3) | "ohne behördliche Erlaubnis" | BOOL | holds condition |

E1 covers all three alternatives of the statutory act: organising ("veranstaltet"), holding ("hält") and providing the facilities ("die Einrichtungen hierzu bereitstellt"). The consequence clause ("wird mit Freiheitsstrafe bis zu zwei Jahren oder mit Geldstrafe bestraft") is not an element.

### Verdict rule

- **Silent:** E1 is false. The norm is not engaged.
- **Holds:** E1, E2 and E3 all hold.
- **Negated:** E1 holds, but E2 or E3 fails.

### Witnesses

`core.lean`: `silent_witness`, `negated_witness`, `holds_witness`, and `boundary_witness` (factsHolds and factsPermit differ only in E3, with verdicts Holds and Negated). Structural theorems: `holds_requires_all_elements`, `silent_requires_no_act`.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json` holds six cases: C1 Holds, C5 and C4 Silent, C2, C3 and C6 Negated. Each element has one isolated flip from the Holds vector (C2 oeffentlich, C3 ohne_erlaubnis, C4 glucksspiel_handlung).

### Scope limits

Publicity under Abs. 2 (deemed public in clubs and closed societies) and the qualified cases of Abs. 3 are not modelled. E2 takes the word "öffentlich" as a Boolean input and does not decide its scope. Penalty ranges are not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
