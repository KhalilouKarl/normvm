# FGO § 69 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(fgo, § 69, 81853, 85584, 0ca08cc0abd790da04ce3d8f7707950c8e837234a28a50669a02118729abcafe) -->
```xml-slice
<Content><P>(1) Durch Erhebung der Klage wird die Vollziehung des angefochtenen Verwaltungsakts vorbehaltlich des Absatzes 5 nicht gehemmt, insbesondere die Erhebung einer Abgabe nicht aufgehalten. Entsprechendes gilt bei Anfechtung von Grundlagenbescheiden für die darauf beruhenden Folgebescheide.</P><P>(2) Die zuständige Finanzbehörde kann die Vollziehung ganz oder teilweise aussetzen. Auf Antrag soll die Aussetzung erfolgen, wenn ernstliche Zweifel an der Rechtmäßigkeit des angefochtenen Verwaltungsakts bestehen oder wenn die Vollziehung für den Betroffenen eine unbillige, nicht durch überwiegende öffentliche Interessen gebotene Härte zur Folge hätte. Die Aussetzung kann von einer Sicherheitsleistung abhängig gemacht werden. Soweit die Vollziehung eines Grundlagenbescheides ausgesetzt wird, ist auch die Vollziehung eines Folgebescheides auszusetzen. Der Erlass eines Folgebescheides bleibt zulässig. Über eine Sicherheitsleistung ist bei der Aussetzung eines Folgebescheides zu entscheiden, es sei denn, dass bei der Aussetzung der Vollziehung des Grundlagenbescheides die Sicherheitsleistung ausdrücklich ausgeschlossen worden ist. Ist der Verwaltungsakt schon vollzogen, tritt an die Stelle der Aussetzung der Vollziehung die Aufhebung der Vollziehung. Bei Steuerbescheiden sind die Aussetzung und die Aufhebung der Vollziehung auf die festgesetzte Steuer, vermindert um die anzurechnenden Steuerabzugsbeträge, um die anzurechnende Körperschaftsteuer und um die festgesetzten Vorauszahlungen, beschränkt; dies gilt nicht, wenn die Aussetzung oder Aufhebung der Vollziehung zur Abwendung wesentlicher Nachteile nötig erscheint.</P><P>(3) Auf Antrag kann das Gericht der Hauptsache die Vollziehung ganz oder teilweise aussetzen; Absatz 2 Satz 2 bis 6 und § 100 Abs. 2 Satz 2 gelten sinngemäß. Der Antrag kann schon vor Erhebung der Klage gestellt werden. Ist der Verwaltungsakt im Zeitpunkt der Entscheidung schon vollzogen, kann das Gericht ganz oder teilweise die Aufhebung der Vollziehung, auch gegen Sicherheit, anordnen. Absatz 2 Satz 8 gilt entsprechend. In dringenden Fällen kann der Vorsitzende entscheiden.</P><P>(4) Der Antrag nach Absatz 3 ist nur zulässig, wenn die Behörde einen Antrag auf Aussetzung der Vollziehung ganz oder zum Teil abgelehnt hat. Das gilt nicht, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Finanzbehörde über den Antrag ohne Mitteilung eines zureichenden Grundes in angemessener Frist sachlich nicht entschieden hat oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">eine Vollstreckung droht.</LA></DD> </DL> </P><P>(5) Durch Erhebung der Klage gegen die Untersagung des Gewerbebetriebes oder der Berufsausübung wird die Vollziehung des angefochtenen Verwaltungsakts gehemmt. Die Behörde, die den Verwaltungsakt erlassen hat, kann die hemmende Wirkung durch besondere Anordnung ganz oder zum Teil beseitigen, wenn sie es im öffentlichen Interesse für geboten hält; sie hat das öffentliche Interesse schriftlich zu begründen. Auf Antrag kann das Gericht der Hauptsache die hemmende Wirkung wiederherstellen, wenn ernstliche Zweifel an der Rechtmäßigkeit des Verwaltungsakts bestehen. In dringenden Fällen kann der Vorsitzende entscheiden.</P><P>(6) Das Gericht der Hauptsache kann Beschlüsse über Anträge nach den Absätzen 3 und 5 Satz 3 jederzeit ändern oder aufheben. Jeder Beteiligte kann die Änderung oder Aufhebung wegen veränderter oder im ursprünglichen Verfahren ohne Verschulden nicht geltend gemachter Umstände beantragen.</P><P>(7) Lehnt die Behörde die Aussetzung der Vollziehung ab, kann das Gericht nur nach den Absätzen 3 und 5 Satz 3 angerufen werden.</P></Content>
```

## Tatbestand → elements

### Modelled subsection

Modelled: **§ 69 Abs. 1 Satz 1** (keine aufschiebende Wirkung der Klage). The other subsections are out of scope: Abs. 1 Satz 2 (Grundlagenbescheide and Folgebescheide), Abs. 2 (Aussetzung durch die Finanzbehörde), Abs. 3 (Aussetzung durch das Gericht der Hauptsache), Abs. 4 (Zulässigkeit des Antrags), Abs. 5 Satz 1 to 4 (hemmende Wirkung), Abs. 6 and Abs. 7. Abs. 5 Satz 1 appears here only as the reservation (`vorbehaltlich des Absatzes 5`) that Abs. 1 Satz 1 carries.

### Element mapping

| Element id | Kind | Words of the slice (Abs. 1 Satz 1 and Abs. 5 Satz 1) |
|---|---|---|
| `klage_erhoben` (trigger, E1) | BOOL | `Durch Erhebung der Klage` |
| `klage_gegen_verwaltungsakt` (E2) | BOOL | `die Vollziehung des angefochtenen Verwaltungsakts` |
| `untersagung_nach_abs5` (E3) | BOOL | `Durch Erhebung der Klage gegen die Untersagung des Gewerbebetriebes oder der Berufsausübung` (Abs. 5 Satz 1, the reservation of Abs. 1) |

The element `untersagung_nach_abs5` covers both statutory alternatives, `des Gewerbebetriebes` and `der Berufsausübung`, in one condition. The consequence words (`wird ... nicht gehemmt`) are not elements. `Holds` stands for the consequence applying.

### Verdict rule

- **Silent:** `klage_erhoben` is false. The norm is not engaged.
- **Holds:** `klage_erhoben` is true, `klage_gegen_verwaltungsakt` is true, and `untersagung_nach_abs5` is false. The Vollziehung is not gehemmt under Abs. 1 Satz 1.
- **Negated:** `klage_erhoben` is true and at least one of the other conditions fails. This includes the Abs. 5 case (`untersagung_nach_abs5` true), where the reservation applies.

Kernel `holds`: `all[klage_erhoben, klage_gegen_verwaltungsakt, not untersagung_nach_abs5]`.

### Witnesses

`core.lean` (namespace `NormVM.Clusters.FgoS69`) proves `silent_witness`, `negated_witness` and `holds_witness` by `decide`. `boundary_witness` flips only `untersagung_nach_abs5` between `factsAct` (Holds) and `factsProhibition` (Negated). `holds_requires_all_elements` and `silent_requires_no_action` are structural lemmas.

`export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds seven vectors: Holds (C1), the isolated flip of each element from the Holds vector (C2 Silent, C3 Negated, C4 Negated), and three further vectors (C5 Negated, C6 and C7 Silent).

### Seats

`seats/klaeger.json` (Kläger) and `seats/finanzbehoerde.json` (Finanzbehörde) map the same three element ids. Each question covers every alternative of its element.

### Scope limits and open points

- The slice contains no numbers that act as thresholds, so all three elements are BOOL. No integer element is used.
- The terms `ernstliche Zweifel` and `Vollziehung` belong to Abs. 2 and Abs. 3 and are not modelled here.
- Whether an action against a Grundlagenbescheid triggers the same effect (Abs. 1 Satz 2) is not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
