# VermG § 1 — Geltungsbereich

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vermg, § 1, 1848, 6244, a8a9e7769582337c4abb6909aec745a3a89506c36c16853ca727bf5a742b2ae6) -->
```xml-slice
<Content><P>(1) Dieses Gesetz regelt vermögensrechtliche Ansprüche an Vermögenswerten, die <DL Font="normal" Type="arabic"><DT>a)</DT><DD Font="normal"><LA Size="normal">entschädigungslos enteignet und in Volkseigentum überführt wurden;</LA></DD> <DT>b)</DT><DD Font="normal"><LA Size="normal">gegen eine geringere Entschädigung enteignet wurden, als sie Bürgern der früheren Deutschen Demokratischen Republik zustand;</LA></DD> <DT>c)</DT><DD Font="normal"><LA Size="normal">durch staatliche Verwalter oder nach Überführung in Volkseigentum durch den Verfügungsberechtigten an Dritte veräußert wurden;</LA></DD> <DT>d)</DT><DD Font="normal"><LA Size="normal">auf der Grundlage des Beschlusses des Präsidiums des Ministerrates vom 9. Februar 1972 und im Zusammenhang stehender Regelungen in Volkseigentum übergeleitet wurden.</LA></DD> </DL> </P><P>(2) Dieses Gesetz gilt des weiteren für bebaute Grundstücke und Gebäude, die auf Grund nicht kostendeckender Mieten und infolgedessen eingetretener oder unmittelbar bevorstehender Überschuldung durch Enteignung, Eigentumsverzicht, Schenkung oder Erbausschlagung in Volkseigentum übernommen wurden.</P><P>(3) Dieses Gesetz betrifft auch Ansprüche an Vermögenswerten sowie Nutzungsrechte, die auf Grund unlauterer Machenschaften, zum Beispiel durch Machtmißbrauch, Korruption, Nötigung oder Täuschung von seiten des Erwerbers, staatlicher Stellen oder Dritter, erworben wurden.</P><P>(4) Dieses Gesetz regelt ferner die Aufhebung der <DL Font="normal" Type="arabic"><DT>-</DT><DD Font="normal"><LA Size="normal">staatlichen Treuhandverwaltung über Vermögenswerte von Bürgern, die das Gebiet der Deutschen Demokratischen Republik ohne die zum damaligen Zeitpunkt erforderliche Genehmigung verlassen haben;</LA></DD> <DT>-</DT><DD Font="normal"><LA Size="normal">vorläufigen Verwaltung über Vermögenswerte von Bürgern der Bundesrepublik Deutschland und Berlin (West) sowie von juristischen Personen mit Sitz in der Bundesrepublik Deutschland oder Berlin (West), die Staatsorganen der Deutschen Demokratischen Republik durch Rechtsvorschrift übertragen wurde;</LA></DD> <DT>-</DT><DD Font="normal"><LA Size="normal">Verwaltung des ausländischen Vermögens, die der Regierung der Deutschen Demokratischen Republik übertragen wurde</LA></DD> </DL>(im folgenden staatliche Verwaltung genannt) und die damit im Zusammenhang stehenden Ansprüche der Eigentümer und Berechtigten.</P><P>(5) Dieses Gesetz schließt die Behandlung von Forderungen und anderen Rechten in bezug auf Vermögenswerte gemäß den Absätzen 1 bis 4 ein.</P><P>(6) Dieses Gesetz ist entsprechend auf vermögensrechtliche Ansprüche von Bürgern und Vereinigungen anzuwenden, die in der Zeit vom 30. Januar 1933 bis zum 8. Mai 1945 aus rassischen, politischen, religiösen oder weltanschaulichen Gründen verfolgt wurden und deshalb ihr Vermögen infolge von Zwangsverkäufen, Enteignungen oder auf andere Weise verloren haben. Zugunsten des Berechtigten wird ein verfolgungsbedingter Vermögensverlust nach Maßgabe des II. Abschnitts der Anordnung BK/O (49) 180 der Alliierten Kommandantur Berlin vom 26. Juli 1949 (VOBl. für Groß-Berlin I S. 221) vermutet.</P><P>(7) Dieses Gesetz gilt entsprechend für die Rückgabe von Vermögenswerten, die im Zusammenhang mit der nach anderen Vorschriften erfolgten Aufhebung rechtsstaatswidriger straf-, ordnungsstraf- oder verwaltungsrechtlicher Entscheidungen steht.</P><P>(8) Dieses Gesetz gilt vorbehaltlich seiner Bestimmungen über Zuständigkeiten und Verfahren nicht für <DL Font="normal" Type="arabic"><DT>a)</DT><DD Font="normal"><LA Size="normal">Enteignungen von Vermögenswerten auf besatzungsrechtlicher oder besatzungshoheitlicher Grundlage; Ansprüche nach den Absätzen 6 und 7 bleiben unberührt;</LA></DD> <DT>b)</DT><DD Font="normal"><LA Size="normal">vermögensrechtliche Ansprüche, die seitens der Deutschen Demokratischen Republik durch zwischenstaatliche Vereinbarungen geregelt wurden;</LA></DD> <DT>c)</DT><DD Font="normal"><LA Size="normal">Anteilrechte an der Altguthabenablösungsanleihe;</LA></DD> <DT>d)</DT><DD Font="normal"><LA Size="normal">Ansprüche von Gebietskörperschaften des beitretenden Gebiets gemäß Artikel 3 des Einigungsvertrages, soweit sie vom Kommunalvermögensgesetz vom 6. Juli 1990 (GBl. I Nr. 42 S. 660) erfasst sind.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 1 Abs. 6 Satz 1** (verfolgungsbedingte vermögensrechtliche Ansprüche). The other subsections (Abs. 1 to 5, Abs. 6 Satz 2 on the presumption of persecution-related loss, Abs. 7 and Abs. 8) are out of scope of this cluster.

### Element mapping (Abs. 6 Satz 1 words → element id)

| Element id | Statute words (Abs. 6 Satz 1) | Kind |
|---|---|---|
| `claimant_citizen_or_association` (trigger, E1) | „vermögensrechtliche Ansprüche von Bürgern und Vereinigungen" | BOOL |
| `persecuted_on_listed_ground` (E2) | „aus rassischen, politischen, religiösen oder weltanschaulichen Gründen verfolgt wurden" | BOOL |
| `persecution_in_period` (E3) | „in der Zeit vom 30. Januar 1933 bis zum 8. Mai 1945" | BOOL |
| `property_lost` (E4) | „ihr Vermögen infolge von Zwangsverkäufen, Enteignungen oder auf andere Weise verloren haben" | BOOL |
| `loss_caused_by_persecution` (E5) | „und deshalb" | BOOL |

The period is a stated date range and is modelled as a BOOL (no month or year counting). No threshold numbers are used.

### Verdict rule

- **Silent:** E1 is false. The claimant is not a citizen or association, so Abs. 6 is not engaged (trigger).
- **Holds:** E1 to E5 all hold. The Gesetz applies correspondingly under Abs. 6 Satz 1.
- **Negated:** E1 holds but at least one of E2 to E5 fails.

Holds is encoded as `all` over the five elements in `manifest.json`. Lean `evalVerdict` in `export.lean` uses the same rule.

### Witnesses (`core.lean`)

- `silent_witness`: E1 false (Silent).
- `negated_witness`: all elements hold except E3, the period (Negated).
- `holds_witness`: all five elements hold (Holds).
- `boundary_witness`: flipping only E3 changes the verdict from Holds (5 of 5) to Negated (4 of 5).
- `holds_requires_all_elements` and `silent_requires_no_claimant` as structural lemmas.

### Scope limits

- The presumption in Abs. 6 Satz 2 (Vermutung eines verfolgungsbedingten Vermögensverlusts) is not modelled. It is a consequence, not a condition.
- The alternatives in E2 (four grounds) and E4 (three ways of loss) are each aggregated into one BOOL. Each seat question covers every alternative.
- Abs. 8 (exclusions) is not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
