# VwGO § 47 — Antragsbefugnis im Normenkontrollverfahren (Abs. 2 Satz 1)

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 47, 44948, 47436, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Das Oberverwaltungsgericht entscheidet im Rahmen seiner Gerichtsbarkeit auf Antrag über die Gültigkeit <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">von Satzungen, die nach den Vorschriften des Baugesetzbuchs erlassen worden sind, sowie von Rechtsverordnungen auf Grund des § 246 Abs. 2 des Baugesetzbuchs</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">von anderen im Rang unter dem Landesgesetz stehenden Rechtsvorschriften, sofern das Landesrecht dies bestimmt.</LA></DD></DL></P><P>(2) Den Antrag kann jede natürliche oder juristische Person, die geltend macht, durch die Rechtsvorschrift oder deren Anwendung in ihren Rechten verletzt zu sein oder in absehbarer Zeit verletzt zu werden, sowie jede Behörde innerhalb eines Jahres nach Bekanntmachung der Rechtsvorschrift stellen. Er ist gegen die Körperschaft, Anstalt oder Stiftung zu richten, welche die Rechtsvorschrift erlassen hat. Das Oberverwaltungsgericht kann dem Land und anderen juristischen Personen des öffentlichen Rechts, deren Zuständigkeit durch die Rechtsvorschrift berührt wird, Gelegenheit zur Äußerung binnen einer zu bestimmenden Frist geben. § 65 Abs. 1 und 4 und § 66 sind entsprechend anzuwenden.</P><P>(2a) (weggefallen)</P><P>(3) Das Oberverwaltungsgericht prüft die Vereinbarkeit der Rechtsvorschrift mit Landesrecht nicht, soweit gesetzlich vorgesehen ist, daß die Rechtsvorschrift ausschließlich durch das Verfassungsgericht eines Landes nachprüfbar ist.</P><P>(4) Ist ein Verfahren zur Überprüfung der Gültigkeit der Rechtsvorschrift bei einem Verfassungsgericht anhängig, so kann das Oberverwaltungsgericht anordnen, daß die Verhandlung bis zur Erledigung des Verfahrens vor dem Verfassungsgericht auszusetzen sei.</P><P>(5) Das Oberverwaltungsgericht entscheidet durch Urteil oder, wenn es eine mündliche Verhandlung nicht für erforderlich hält, durch Beschluß. Kommt das Oberverwaltungsgericht zu der Überzeugung, daß die Rechtsvorschrift ungültig ist, so erklärt es sie für unwirksam; in diesem Fall ist die Entscheidung allgemein verbindlich und die Entscheidungsformel vom Antragsgegner ebenso zu veröffentlichen wie die Rechtsvorschrift bekanntzumachen wäre. Für die Wirkung der Entscheidung gilt § 183 entsprechend.</P><P>(6) Das Gericht kann auf Antrag eine einstweilige Anordnung erlassen, wenn dies zur Abwehr schwerer Nachteile oder aus anderen wichtigen Gründen dringend geboten ist.</P></Content>
```

## Modelled subsection

Modelled: **§ 47 Abs. 2 Satz 1** (who may file the application and within which period). It was chosen because it has the clearest conditions and a single, direct consequence (the application may be filed). Out of scope for this cluster: § 47 Abs. 1 (jurisdiction and the object of review), Abs. 2 Satz 2 (against whom the application is directed), Abs. 2 Satz 3 and 4 (hearing), Abs. 2a, Abs. 3 to Abs. 6 (including the interim order in Abs. 6).

## Tatbestand → elements

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `rechtsvorschrift_nach_abs1` | BOOL | "von Satzungen, die nach den Vorschriften des Baugesetzbuchs erlassen worden sind, sowie von Rechtsverordnungen auf Grund des § 246 Abs. 2 des Baugesetzbuchs" and "von anderen im Rang unter dem Landesgesetz stehenden Rechtsvorschriften, sofern das Landesrecht dies bestimmt." (Abs. 1 Nr. 1 and Nr. 2) | trigger (E1) |
| `innerhalb_eines_jahres` | BOOL | "innerhalb eines Jahres nach Bekanntmachung der Rechtsvorschrift" | condition (E2) |
| `behoerde` | BOOL | "sowie jede Behörde" | condition, alternative (E3) |
| `natuerliche_oder_juristische_person` | BOOL | "jede natürliche oder juristische Person" | condition, alternative with E5 (E4) |
| `rechtsverletzung_geltend` | BOOL | "die geltend macht, durch die Rechtsvorschrift oder deren Anwendung in ihren Rechten verletzt zu sein oder in absehbarer Zeit verletzt zu werden" | condition (E5) |

The period is a BOOL, not an integer, because it is stated in years ("eines Jahres"). The words "sowie" (Abs. 2 Satz 1) are read as separating two applicant alternatives: a Behörde, or a natural or legal person that asserts a rights violation.

## Verdict rule

- **Silent:** E1 fails. The provision is not within Abs. 1, so Abs. 2 is not engaged.
- **Holds:** E1 and E2 hold, and either E3 holds or both E4 and E5 hold.
- **Negated:** E1 holds but E2 fails, or neither E3 nor (E4 and E5) holds.

The manifest encodes this as `holds = all[E1, E2, any[E3, all[E4, E5]]]`. `export.lean` and `core.lean` restate the same formula.

## Verified witnesses

`core.lean`:
- `silent_witness`: provision outside Abs. 1 (Silent).
- `negated_witness`: natural or legal person without a claimed rights violation (Negated).
- `holds_witness`: natural or legal person with a claimed rights violation, filed in time (Holds).
- `authority_holds_witness`: authority applicant filed in time (Holds).
- `boundary_witness`: the same person with and without timely filing (Holds vs Negated); the two inputs differ only in E2.
- `holds_requires_trigger_and_timeliness` and `holds_requires_standing`: structural lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Mirror cases and isolated boundaries

`tests/mirror_cases.json` holds nine fixtures. Each element has one isolated boundary case, obtained by flipping only that element from a Holds vector where the flip changes the verdict:

| Element flipped | Base Holds case | Flipped case | Expected |
|---|---|---|---|
| `rechtsvorschrift_nach_abs1` (E1, trigger) | C1 | C8 | Silent |
| `innerhalb_eines_jahres` (E2) | C1 | C5 | Negated |
| `behoerde` (E3) | C2 | C6 | Negated |
| `natuerliche_oder_juristische_person` (E4) | C1 | C7 | Negated |
| `rechtsverletzung_geltend` (E5) | C1 | C4 | Negated |

C3 is a further Holds case (both alternatives present). C9 is the all-false Silent case. No two fixtures share an input vector.

## Opposing seats

- `seats/antragsteller.json`: the applicant side.
- `seats/antragsgegner.json`: the respondent side (the enacting body, institution or foundation).

Both map exactly the five element ids. The seat questions cover every statutory alternative of their element: all of Abs. 1 Nr. 1 and Nr. 2 for E1, both "in ihren Rechten verletzt zu sein" and "in absehbarer Zeit verletzt zu werden" plus the "Rechtsvorschrift oder deren Anwendung" alternative for E5, and both Behörde and natural or legal person for E3 and E4.

## Scope and context

This cluster decides only the Abs. 2 Satz 1 conditions as Booleans. It does not decide whether a provision is valid, whether the application is well founded, whether the one-year period is met in a specific case (that is a Boolean input), or how a court applies the "absehbare Zeit" standard. The `Silent` and `Negated` labels are the kernel's three-valued verdict for this formal model only.

## Contested doctrine (*Streitstand*)

The reading of "in absehbarer Zeit verletzt zu werden" (E5) and of the "sowie" alternatives between E3 and E4/E5 is taken here as the plain reading of the slice. No doctrinal split is recorded in this cluster; `registers/forks.json` is outside this cluster's target directory.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
