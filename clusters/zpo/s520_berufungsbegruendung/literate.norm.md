# ZPO § 520 — Berufungsbegründung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 520, 623885, 626233, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Der Berufungskläger muss die Berufung begründen.</P><P>(2) Die Frist für die Berufungsbegründung beträgt zwei Monate und beginnt mit der Zustellung des in vollständiger Form abgefassten Urteils, spätestens aber mit Ablauf von fünf Monaten nach der Verkündung. Die Frist kann auf Antrag von dem Vorsitzenden verlängert werden, wenn der Gegner einwilligt. Ohne Einwilligung kann die Frist um bis zu einem Monat verlängert werden, wenn nach freier Überzeugung des Vorsitzenden der Rechtsstreit durch die Verlängerung nicht verzögert wird oder wenn der Berufungskläger erhebliche Gründe darlegt.</P><P>(3) Die Berufungsbegründung ist, sofern sie nicht bereits in der Berufungsschrift enthalten ist, in einem Schriftsatz bei dem Berufungsgericht einzureichen. Die Berufungsbegründung muss enthalten: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Erklärung, inwieweit das Urteil angefochten wird und welche Abänderungen des Urteils beantragt werden (Berufungsanträge);</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">die Bezeichnung der Umstände, aus denen sich die Rechtsverletzung und deren Erheblichkeit für die angefochtene Entscheidung ergibt;</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">die Bezeichnung konkreter Anhaltspunkte, die Zweifel an der Richtigkeit oder Vollständigkeit der Tatsachenfeststellungen im angefochtenen Urteil begründen und deshalb eine erneute Feststellung gebieten;</LA></DD> <DT>4.</DT><DD Font="normal"><LA Size="normal">die Bezeichnung der neuen Angriffs- und Verteidigungsmittel sowie der Tatsachen, auf Grund derer die neuen Angriffs- und Verteidigungsmittel nach § 531 Abs. 2 zuzulassen sind.</LA></DD> </DL> </P><P>(4) Die Berufungsbegründung soll ferner enthalten: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Angabe des Wertes des nicht in einer bestimmten Geldsumme bestehenden Beschwerdegegenstandes, wenn von ihm die Zulässigkeit der Berufung abhängt;</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">eine Äußerung dazu, ob einer Entscheidung der Sache durch den Einzelrichter Gründe entgegenstehen.</LA></DD> </DL> </P><P>(5) Die allgemeinen Vorschriften über die vorbereitenden Schriftsätze sind auch auf die Berufungsbegründung anzuwenden.</P></Content>
```

## Tatbestand → elements

### Modelled subsection

Modelled: **§ 520 Abs. 3** (Inhalt der Berufungsbegründung). Abs. 3 Satz 1 and Satz 2 with its Nr. 1 to 4 are the operative rule.
Out of scope: Abs. 1 (Begründungspflicht as such), Abs. 2 (Frist, Fristverlängerung), Abs. 4 (Soll-Angaben) and Abs. 5 (Verweis auf die Vorschriften über vorbereitende Schriftsätze). Their time periods and Soll-Angaben are not modelled here.

### Element mapping (`tatbestand.elements[]`)

| Element id | Statutory words (verbatim slice) | Kind |
|---|---|---|
| `begruendung_form` (trigger) | "Die Berufungsbegründung ist, sofern sie nicht bereits in der Berufungsschrift enthalten ist, in einem Schriftsatz bei dem Berufungsgericht einzureichen." | BOOL |
| `berufungsantraege` | "die Erklärung, inwieweit das Urteil angefochten wird und welche Abänderungen des Urteils beantragt werden (Berufungsanträge);" (Nr. 1) | BOOL |
| `rechtsverletzung_umstaende` | "die Bezeichnung der Umstände, aus denen sich die Rechtsverletzung und deren Erheblichkeit für die angefochtene Entscheidung ergibt;" (Nr. 2) | BOOL |
| `zweifel_anhaltspunkte` | "die Bezeichnung konkreter Anhaltspunkte, die Zweifel an der Richtigkeit oder Vollständigkeit der Tatsachenfeststellungen im angefochtenen Urteil begründen" (Nr. 3) | BOOL |
| `neue_mittel_bezeichnet` | "die Bezeichnung der neuen Angriffs- und Verteidigungsmittel sowie der Tatsachen, auf Grund derer die neuen Angriffs- und Verteidigungsmittel nach § 531 Abs. 2 zuzulassen sind." (Nr. 4) | BOOL |

The slice contains no numeric threshold inside Abs. 3. The Nr. 1 to 4 numbering is an enumeration of required contents and is not an integer input. The periods of Abs. 2 are stated in months and are therefore not modelled (months are not integer elements in this protocol).

Elements are conditions only. The legal consequence of the Abs. 3 conditions is not an element. `Holds` means only that the conditions are met.

### Verdict rule

- **Silent:** `begruendung_form` is false. The Abs. 3 form requirement is not met, so the norm is not engaged (trigger false).
- **Holds:** `begruendung_form` is true and all of `berufungsantraege`, `rechtsverletzung_umstaende`, `zweifel_anhaltspunkte`, `neue_mittel_bezeichnet` are true.
- **Negated:** `begruendung_form` is true and at least one of Nr. 1 to 4 is false.

Lean: `NormVM.Clusters.ZpoS520.Export.evalVerdict` (`export.lean`) restates this rule; `core.lean` proves it.

### Witnesses (`core.lean`)

- `silent_witness`: no filing form (`factsSilent`).
- `negated_witness`: form present, Nr. 3 missing (`factsMissingNr3`).
- `holds_witness`: form present, Nr. 1 to 4 present (`factsComplete`).
- `boundary_witness`: 4 of 5 conditions versus 5 of 5, the count rising by exactly one when Nr. 3 is added.
- `holds_requires_all_elements` and `silent_requires_no_form` as structural lemmas.

### Scope limits

- The cluster decides only whether the five Abs. 3 conditions are present as Boolean facts. It does not evaluate whether a stated fact is correct or sufficient in substance.
- Consequences attached to a missing grounds statement, and the § 531 admission question, are outside this cluster.
- Kernel inputs are the Boolean facts of one filing; no date, amount or period is an input.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
