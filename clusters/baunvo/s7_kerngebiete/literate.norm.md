# BauNVO § 7 — Kerngebiete

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(baunvo, § 7, 29821, 31892, d654896409b6a0604c3bada96e9730b278f30dcbf391ce756507dc928e947c88) -->
```xml-slice
<Content><P>(1) Kerngebiete dienen vorwiegend der Unterbringung von Handelsbetrieben sowie der zentralen Einrichtungen der Wirtschaft, der Verwaltung und der Kultur.</P><P>(2) Zulässig sind <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>Geschäfts- , Büro- und Verwaltungsgebäude,</LA></DD><DT>2.</DT><DD Font="normal"><LA>Einzelhandelsbetriebe, Schank- und Speisewirtschaften, Betriebe des Beherbergungsgewerbes und Vergnügungsstätten,</LA></DD><DT>3.</DT><DD Font="normal"><LA>sonstige nicht wesentlich störende Gewerbebetriebe,</LA></DD><DT>4.</DT><DD Font="normal"><LA>Anlagen für kirchliche, kulturelle, soziale, gesundheitliche und sportliche Zwecke,</LA></DD><DT>5.</DT><DD Font="normal"><LA>Tankstellen im Zusammenhang mit Parkhäusern und Großgaragen,</LA></DD><DT>6.</DT><DD Font="normal"><LA>Wohnungen für Aufsichts- und Bereitschaftspersonen sowie für Betriebsinhaber und Betriebsleiter,</LA></DD><DT>7.</DT><DD Font="normal"><LA>sonstige Wohnungen nach Maßgabe von Festsetzungen des Bebauungsplans.</LA></DD></DL></P><P>(3) Ausnahmsweise können zugelassen werden <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>Tankstellen, die nicht unter Absatz 2 Nummer 5 fallen,</LA></DD><DT>2.</DT><DD Font="normal"><LA>Wohnungen, die nicht unter Absatz 2 Nummer 6 und 7 fallen.</LA></DD></DL></P><P>(4) Für Teile eines Kerngebiets kann, wenn besondere städtebauliche Gründe dies rechtfertigen (§ 9 Absatz 3 des Baugesetzbuchs), festgesetzt werden, dass <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>oberhalb eines im Bebauungsplan bestimmten Geschosses nur Wohnungen zulässig sind oder</LA></DD><DT>2.</DT><DD Font="normal"><LA>in Gebäuden ein im Bebauungsplan bestimmter Anteil der zulässigen Geschossfläche oder eine bestimmte Größe der Geschossfläche für Wohnungen zu verwenden ist.</LA></DD></DL>Dies gilt auch, wenn durch solche Festsetzungen dieser Teil des Kerngebiets nicht vorwiegend der Unterbringung von Handelsbetrieben sowie der zentralen Einrichtungen der Wirtschaft, der Verwaltung und der Kultur dient.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 7 Abs. 4 Satz 1** (Festsetzung für Teile eines Kerngebiets). The other subsections are out of scope: Abs. 1 (Zweckbestimmung), Abs. 2 and Abs. 3 (Katalog zulässiger und ausnahmsweise zulassungsfähiger Nutzungen) and Abs. 4 Satz 2 (Klarstellung, dass die Festsetzung auch gilt, wenn der Teil nicht vorwiegend Handelsbetrieben dient) are not modelled as elements.

| Element id | Statutory words (slice) | Kind |
|---|---|---|
| `teil_kerngebiet` (E1, trigger) | „Für Teile eines Kerngebiets" | BOOL |
| `besondere_gruende` (E2) | „wenn besondere städtebauliche Gründe dies rechtfertigen (§ 9 Absatz 3 des Baugesetzbuchs)" | BOOL |
| `wohnungen_oberhalb_geschoss` (E3, Nr. 1) | „oberhalb eines im Bebauungsplan bestimmten Geschosses nur Wohnungen zulässig sind" | BOOL |
| `wohnanteil_geschossflaeche` (E4, Nr. 2) | „ein im Bebauungsplan bestimmter Anteil der zulässigen Geschossfläche oder eine bestimmte Größe der Geschossfläche für Wohnungen" | BOOL |

No element is an integer: the modelled Satz 1 states no amount, day count or rate. The Geschoss and the Anteil are fixed in the Bebauungsplan and are not numbers in the text, so they enter only as the Boolean facts E3 and E4.

The legal consequence (that the Festsetzung may be made, „festgesetzt werden") is not an element.

### Verdict rule

- trigger: `teil_kerngebiet`. If false, the verdict is **Silent** (the norm is not engaged).
- holds: `teil_kerngebiet` and `besondere_gruende` and (`wohnungen_oberhalb_geschoss` or `wohnanteil_geschossflaeche`). The conditions are met, so the consequence applies (**Holds**).
- otherwise **Negated** (a part of a Kerngebiet is concerned, but a condition of Satz 1 fails).

### Witnesses

`core.lean` (namespace `NormVM.Clusters.BaunvoS7`): `silent_witness`, `negated_witness`, `holds_witness`, and `boundary_witness` (the Nr. 2 alternative added to a Negated case flips it to Holds). Structural lemmas `holds_requires_elements` and `silent_requires_no_kerngebiet`.

`export.lean`: `export_holds_witness` (Nr. 1), `export_holds_alt2_witness` (Nr. 2), `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json` holds six cases: two Holds (one per alternative), two Negated (C3 flips `besondere_gruende`; C4 flips both alternatives and is also the isolated flip of `wohnanteil_geschossflaeche` from C2), and two Silent (C5 flips the trigger; C6 is the all-false vector).

### Opposing seats

`seats/gemeinde.json` (Plangeber) and `seats/eigentuemer.json` (betroffene Person) each map the four core fields. Each seat question covers both alternatives Nr. 1 and Nr. 2.

### Scope limits

- Only Abs. 4 Satz 1 is decided. Whether an Abs. 4 designation is valid under BauGB § 9 Abs. 3 is not decided here; E2 is a Boolean input.
- Satz 2 is not modelled, so the verdict does not depend on whether the part predominantly serves Handelsbetriebe.
- The Bebauungsplan contents (Geschoss, Anteil, Größe) are inputs, not checked against any plan.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
