# TierSchG § 16a — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tierschg, § 16a, 126083, 130063, 97f1c4bf8cf136d3e5646dfa27a911e8d8df0e7dce8729f48e4642db90b93c1c) -->
```xml-slice
<Content><P>(1) Die zuständige Behörde trifft die zur Beseitigung festgestellter Verstöße und die zur Verhütung künftiger Verstöße notwendigen Anordnungen. Sie kann insbesondere <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">im Einzelfall die zur Erfüllung der Anforderungen des § 2 erforderlichen Maßnahmen anordnen,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">ein Tier, das nach dem Gutachten des beamteten Tierarztes mangels Erfüllung der Anforderungen des § 2 erheblich vernachlässigt ist oder schwerwiegende Verhaltensstörungen aufzeigt, dem Halter fortnehmen und so lange auf dessen Kosten anderweitig pfleglich unterbringen, bis eine den Anforderungen des § 2 entsprechende Haltung des Tieres durch den Halter sichergestellt ist; ist eine anderweitige Unterbringung des Tieres nicht möglich oder ist nach Fristsetzung durch die zuständige Behörde eine den Anforderungen des § 2 entsprechende Haltung durch den Halter nicht sicherzustellen, kann die Behörde das Tier veräußern; die Behörde kann das Tier auf Kosten des Halters unter Vermeidung von Schmerzen töten lassen, wenn die Veräußerung des Tieres aus rechtlichen oder tatsächlichen Gründen nicht möglich ist oder das Tier nach dem Urteil des beamteten Tierarztes nur unter nicht behebbaren erheblichen Schmerzen, Leiden oder Schäden weiterleben kann,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">demjenigen, der den Vorschriften des § 2, einer Anordnung nach Nummer 1 oder einer Rechtsverordnung nach § 2a wiederholt oder grob zuwidergehandelt und dadurch den von ihm gehaltenen oder betreuten Tieren erhebliche oder länger anhaltende Schmerzen oder Leiden oder erhebliche Schäden zugefügt hat, das Halten oder Betreuen von Tieren einer bestimmten oder jeder Art untersagen oder es von der Erlangung eines entsprechenden Sachkundenachweises abhängig machen, wenn Tatsachen die Annahme rechtfertigen, dass er weiterhin derartige Zuwiderhandlungen begehen wird; auf Antrag ist ihm das Halten oder Betreuen von Tieren wieder zu gestatten, wenn der Grund für die Annahme weiterer Zuwiderhandlungen entfallen ist,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">die Einstellung von Tierversuchen anordnen, die ohne die erforderliche Genehmigung oder entgegen einem tierschutzrechtlichen Verbot durchgeführt werden.</LA></DD></DL></P><P>(2) Die zuständige Behörde untersagt die Durchführung eines nach § 8a Absatz 3 oder eines auf Grund einer Rechtsverordnung nach § 8a Absatz 4 anzuzeigenden Versuchsvorhabens oder die Vornahme einer auf Grund einer Rechtsverordnung nach § 8 Absatz 3 Nummer 4 oder § 8a Absatz 5 Nummer 4 anzuzeigenden Änderung eines Versuchsvorhabens, soweit die Einhaltung der für die Durchführung von Tierversuchen geltenden Vorschriften dieses Gesetzes und der auf Grund dieses Gesetzes erlassenen Rechtsverordnungen nicht sichergestellt ist und diesem Mangel nicht innerhalb einer von der zuständigen Behörde gesetzten Frist abgeholfen worden ist.</P><P>(3) Die zuständige Behörde trifft die erforderlichen Anordnungen um sicherzustellen, dass <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Anordnung der Einstellung von Tierversuchen, die Untersagung der Durchführung von Versuchsvorhaben oder der Widerruf oder die Rücknahme der Genehmigung eines Versuchsvorhabens keine nachteiligen Auswirkungen auf das Wohlergehen der Tiere hat, die in den Tierversuchen oder Versuchsvorhaben verwendet werden oder verwendet werden sollen, und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Untersagung der Ausübung einer Tätigkeit nach § 11 Absatz 1 Satz 1 Nummer 1 oder die Rücknahme oder der Widerruf einer Erlaubnis nach § 11 Absatz 1 Satz 1 Nummer 1 keine negativen Auswirkungen auf das Wohlergehen der Tiere hat, die in den der jeweiligen Tätigkeit dienenden Betrieben oder Einrichtungen gehalten werden.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **Abs. 2 Satz 1** (Untersagung der Durchführung eines anzuzeigenden Versuchsvorhabens). Abs. 1 (Anordnungen und Nummern 1 bis 4), Abs. 3 (Anordnungen zum Wohlergehen der Tiere) sind außerhalb des Modells.

Abs. 2 is chosen because it states three conditions and one consequence in a single sentence. The consequence (`untersagt`) is not an element; `Holds` means that the consequence applies.

| Element (`tatbestand.elements[]`) | Words of the slice | Kind |
|---|---|---|
| `notifiable_trial` (E1, trigger) | „eines nach § 8a Absatz 3 oder eines auf Grund einer Rechtsverordnung nach § 8a Absatz 4 anzuzeigenden Versuchsvorhabens oder … einer auf Grund einer Rechtsverordnung nach § 8 Absatz 3 Nummer 4 oder § 8a Absatz 5 Nummer 4 anzuzeigenden Änderung eines Versuchsvorhabens“ | BOOL |
| `compliance_not_ensured` (E2) | „soweit die Einhaltung der für die Durchführung von Tierversuchen geltenden Vorschriften dieses Gesetzes und der auf Grund dieses Gesetzes erlassenen Rechtsverordnungen nicht sichergestellt ist“ | BOOL |
| `defect_not_remedied` (E3) | „und diesem Mangel nicht innerhalb einer von der zuständigen Behörde gesetzten Frist abgeholfen worden ist“ | BOOL |

The slice states no number (no day, month or amount count), so every element is BOOL. No integer element is needed.

## Verdict rule

- **Silent:** `notifiable_trial` is false. § 16a Abs. 2 is not engaged.
- **Holds:** `notifiable_trial`, `compliance_not_ensured` and `defect_not_remedied` all hold.
- **Negated:** `notifiable_trial` holds, but `compliance_not_ensured` or `defect_not_remedied` fails.

Lean: `NormVM.Clusters.TierschgS16a.Export.evalVerdict` (`export.lean`) and `section16aVerdict` (`core.lean`) implement this rule. `scripts/verify_tatbestand.py` checks equivalence with the Rust kernel.

## Witnesses (`core.lean`)

- `silent_witness`: no notifiable trial.
- `negated_witness`: notifiable trial, compliance not ensured, defect remedied in time (E3 fails).
- `holds_witness`: all three conditions hold.
- `boundary_witness`: the same trial flips from Holds to Negated when only E3 changes (3 of 3 versus 2 of 3 conditions).
- `holds_requires_all_elements`: Holds forces E1, E2 and E3.

## Scope limits

- Only Abs. 2 Satz 1 is modelled. The alternative `Änderung` is covered inside E1, not as a separate element.
- The authority's discretion (`untersagt`) and the consequence itself are not modelled.
- Abs. 1 Nr. 1 to 4 (Anordnungen, Fortnahme, Veräußerung, Tötung, Tätigkeitsverbot), Abs. 3 and the consequences for animal welfare are out of scope.

## Seats

`seats/behoerde.json` (zuständige Behörde) and `seats/versuchsleitung.json` (anzeigepflichtige Person) map the same three core fields. Each E1 question covers both alternatives (Versuchsvorhaben and Änderung).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
