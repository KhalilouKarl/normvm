# VwVfG § 74 — Planfeststellungsbeschluss

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 74, 181866, 185424, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Die Planfeststellungsbehörde stellt den Plan fest (Planfeststellungsbeschluss). Maßgeblich ist auf entsprechendes Verlangen des Trägers des Vorhabens die Sach- und Rechtslage zum Zeitpunkt des Schlusses der Erörterung nach § 73b Absatz 1 oder falls eine Erörterung nicht stattfindet, der Zeitpunkt sechs Monate nach Ablauf der Einwendungsfrist, soweit durch Rechtsvorschrift nicht etwas anderes bestimmt ist. Dies gilt nicht, wenn der Stichtag nach Satz 2 länger als zwölf Monate zurückliegt oder die Planung nach § 73c geändert wurde. Die Vorschriften über die Entscheidung und die Anfechtung der Entscheidung im förmlichen Verwaltungsverfahren (§ 69 Absatz 1 und § 70) sind anzuwenden. Der Planfeststellungsbeschluss soll in elektronischer Form ergehen; § 69 Absatz 2 Satz 2 gilt entsprechend.</P><P>(2) Im Planfeststellungsbeschluss entscheidet die Planfeststellungsbehörde über die Einwendungen und Stellungnahmen, über die keine Einigung erzielt worden ist; nicht beachtliche Belange können zusammenfassend dargestellt werden. Sie hat dem Träger des Vorhabens Vorkehrungen oder die Errichtung und Unterhaltung von Anlagen aufzuerlegen, die zum Wohl der Allgemeinheit oder zur Vermeidung nachteiliger Wirkungen auf Rechte anderer erforderlich sind. Sind solche Vorkehrungen oder Anlagen untunlich oder mit dem Vorhaben unvereinbar, so hat der Betroffene Anspruch auf angemessene Entschädigung in Geld.</P><P>(3) Soweit eine abschließende Entscheidung noch nicht möglich ist, ist diese im Planfeststellungsbeschluss vorzubehalten; dem Träger des Vorhabens ist dabei aufzugeben, noch fehlende oder von der Planfeststellungsbehörde bestimmte Unterlagen rechtzeitig vorzulegen.</P><P>(4) Die Planfeststellungsbehörde legt den Beschluss mit einer Rechtsbehelfsbelehrung und dem festgestellten Plan für zwei Wochen zur Einsicht aus. Auf Verlangen eines Betroffenen, das bis zum Ablauf der Rechtsbehelfsfrist an die Planfeststellungsbehörde zu richten ist, wird diesem eine andere, leicht zu erreichende Zugangsmöglichkeit zur Verfügung gestellt. Mit dem Ende der Auslegungsfrist gilt der Beschluss dem Träger des Vorhabens, den Betroffenen, den Vereinigungen nach § 73 Absatz 2 Satz 1 Nummer 2 und denjenigen, die Einwendungen erhoben oder Stellungnahmen abgegeben haben, als zugestellt. Der Planfeststellungsbeschluss kann dem Träger des Vorhabens, denjenigen, über deren Einwendungen entschieden worden ist, und den Vereinigungen, über deren Stellungnahmen entschieden worden ist, auch zugestellt werden.</P><P>(5) Die Planfeststellungsbehörde macht die Auslegung des festgestellten Plans vorher öffentlich bekannt. In der Bekanntmachung weist sie darauf hin, dass <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">auf Verlangen eines Betroffenen, das bis zum Ablauf der Rechtsbehelfsfrist an die Planfeststellungsbehörde zu richten ist, ihm eine andere, leicht zu erreichende Zugangsmöglichkeit zur Verfügung gestellt wird und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">mit dem Ende der Auslegungsfrist der Beschluss dem Träger des Vorhabens, den Betroffenen, den Vereinigungen nach § 73 Absatz 2 Satz 1 Nummer 2 und denjenigen, die Einwendungen erhoben und Stellungnahmen abgegeben haben, als zugestellt gilt.</LA></DD></DL></P><P>(6) Die Planfeststellungsbehörde soll die Unterlagen nach Absatz 4 Satz 1 nach dem Ende der Auslegungsfrist mindestens bis zum Ende der Rechtsbehelfsfrist zur Information im Internet veröffentlichen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 74 Absatz 1 Satz 2 und 3** (Maßgeblichkeit der Sach- und Rechtslage zum Stichtag, und die beiden Ausnahmen in Satz 3). Die übrigen Absätze (2 bis 6) sind außerhalb dieses Clusters und nicht modelliert.

| Element | Statutory anchor (slice) | Kind |
|---|---|---|
| `verlangen_des_traegers` | „auf entsprechendes Verlangen des Trägers des Vorhabens" (Satz 2) | BOOL (trigger) |
| `stichtag_mehr_als_zwoelf_monate` | „der Stichtag nach Satz 2 länger als zwölf Monate zurückliegt" (Satz 3, erste Alternative der Ausnahme) | BOOL |
| `planung_nach_73c_geaendert` | „die Planung nach § 73c geändert wurde" (Satz 3, zweite Alternative der Ausnahme) | BOOL |

Die Wörter „zwölf Monate" und „sechs Monate" sind Zeiträume in Monaten und werden deshalb als BOOL-Elemente ausgedrückt (keine Ganzzahl, kein ENUM). Der Stichtag selbst (Schluss der Erörterung oder sechs Monate nach Ablauf der Einwendungsfrist) wird nicht als Element modelliert, weil die Verdict-Regel nur die Anwendbarkeit der Maßgeblichkeitsregel betrifft, nicht welcher Stichtag gilt.

## Verdict rule

- **Trigger:** `verlangen_des_traegers`. Ohne Verlangen des Trägers ist die Regel nicht eingeschaltet: **Silent**.
- **Holds:** Verlangen liegt vor und keine Ausnahme aus Satz 3 greift (`not stichtag_mehr_als_zwoelf_monate` und `not planung_nach_73c_geaendert`). Die Sach- und Rechtslage zum Stichtag gilt.
- **Negated:** Verlangen liegt vor, aber mindestens eine Ausnahme aus Satz 3 greift.

## Witnesses

`core.lean` (Namespace `NormVM.Clusters.VwvfgS74`):
- `silent_witness`: kein Verlangen (`factsSilent`).
- `negated_witness`: Verlangen, Stichtag länger als zwölf Monate zurück (`factsStichtagOld`).
- `holds_witness`: Verlangen, keine Ausnahme (`factsHolds`).
- `boundary_witness`: `factsHolds` (Holds) und `factsStichtagOld` (Negated) unterscheiden sich nur im Element `stichtag_mehr_als_zwoelf_monate`.
- `holds_requires_all_elements`: Holds verlangt das Verlangen und das Fehlen beider Ausnahmen.

`export.lean` enthält `export_holds_witness`, `export_negated_witness` und `export_silent_witness`.

Die Testfälle in `tests/mirror_cases.json` enthalten die Basisfälle Holds, Negated und Silent sowie je einen isolierten Grenzfall pro Element (Basisvektor Holds, jeweils ein Element umgekehrt).

## Opposing seats

- `seats/vorhabentraeger.json` (Träger des Vorhabens) und `seats/betroffener.json` (Betroffene Person, Einwender) bilden dieselben drei `core_field`s ab.

## Scope limits

- Nicht modelliert: Abs. 2 (Entscheidung über Einwendungen, Vorkehrungen, Entschädigung), Abs. 3 (Vorbehalt), Abs. 4 (Auslegung und Zustellung), Abs. 5 (Bekanntmachung), Abs. 6 (Veröffentlichung im Internet). Diese Absätze stehen im verbatim Slice, werden aber nicht in das Verdict übernommen.
- Die Rechtsfolge „ist maßgeblich" wird nicht als Element geführt; sie ist im Verdict **Holds** enthalten.
- Der Verweis auf § 69 Absatz 1 und § 70 (Satz 3) sowie § 73b und § 73c wird nur als Bezugspunkt der Elemente genannt, nicht selbst modelliert.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
