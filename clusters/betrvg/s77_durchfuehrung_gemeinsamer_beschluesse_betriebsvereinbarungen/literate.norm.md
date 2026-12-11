# BetrVG § 77 — Durchführung gemeinsamer Beschlüsse, Betriebsvereinbarungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(betrvg, § 77, 130255, 132316, 5fdf7c393c9a7b7dc2c1bd21580c760d18e795c2134b1b179d098c80f017e43a) -->
```xml-slice
<Content><P>(1) Vereinbarungen zwischen Betriebsrat und Arbeitgeber, auch soweit sie auf einem Spruch der Einigungsstelle beruhen, führt der Arbeitgeber durch, es sei denn, dass im Einzelfall etwas anderes vereinbart ist. Der Betriebsrat darf nicht durch einseitige Handlungen in die Leitung des Betriebs eingreifen.</P><P>(2) Betriebsvereinbarungen sind von Betriebsrat und Arbeitgeber gemeinsam zu beschließen und schriftlich niederzulegen. Sie sind von beiden Seiten zu unterzeichnen; dies gilt nicht, soweit Betriebsvereinbarungen auf einem Spruch der Einigungsstelle beruhen. Werden Betriebsvereinbarungen in elektronischer Form geschlossen, haben Arbeitgeber und Betriebsrat abweichend von § 126a Absatz 2 des Bürgerlichen Gesetzbuchs dasselbe Dokument elektronisch zu signieren. Der Arbeitgeber hat die Betriebsvereinbarungen an geeigneter Stelle im Betrieb auszulegen.</P><P>(3) Arbeitsentgelte und sonstige Arbeitsbedingungen, die durch Tarifvertrag geregelt sind oder üblicherweise geregelt werden, können nicht Gegenstand einer Betriebsvereinbarung sein. Dies gilt nicht, wenn ein Tarifvertrag den Abschluss ergänzender Betriebsvereinbarungen ausdrücklich zulässt.</P><P>(4) Betriebsvereinbarungen gelten unmittelbar und zwingend. Werden Arbeitnehmern durch die Betriebsvereinbarung Rechte eingeräumt, so ist ein Verzicht auf sie nur mit Zustimmung des Betriebsrats zulässig. Die Verwirkung dieser Rechte ist ausgeschlossen. Ausschlussfristen für ihre Geltendmachung sind nur insoweit zulässig, als sie in einem Tarifvertrag oder einer Betriebsvereinbarung vereinbart werden; dasselbe gilt für die Abkürzung der Verjährungsfristen.</P><P>(5) Betriebsvereinbarungen können, soweit nichts anderes vereinbart ist, mit einer Frist von drei Monaten gekündigt werden.</P><P>(6) Nach Ablauf einer Betriebsvereinbarung gelten ihre Regelungen in Angelegenheiten, in denen ein Spruch der Einigungsstelle die Einigung zwischen Arbeitgeber und Betriebsrat ersetzen kann, weiter, bis sie durch eine andere Abmachung ersetzt werden.</P></Content>
```

## Modelled subsection

This cluster models **§ 77 Abs. 2 Satz 1** only: Betriebsvereinbarungen sind von Betriebsrat und Arbeitgeber gemeinsam zu beschließen und schriftlich niederzulegen. All other subsections of § 77 are out of scope, namely Abs. 1 (Durchführung), Abs. 2 Satz 2 to 5 (Unterzeichnung, elektronische Form, Auslegung), Abs. 3 (Tarifvorbehalt), Abs. 4 (unmittelbare und zwingende Wirkung), Abs. 5 (Kündigungsfrist) and Abs. 6 (Nachwirkung).

## Tatbestand → elements

| Element id | Statutory words (Abs. 2 Satz 1) | Kind | Role |
|---|---|---|---|
| `betriebsvereinbarung` | „Betriebsvereinbarungen sind“ | BOOL | trigger (E1) |
| `gemeinsam_beschlossen` | „von Betriebsrat und Arbeitgeber gemeinsam zu beschließen“ | BOOL | holds (E2) |
| `schriftlich_niedergelegt` | „schriftlich niederzulegen“ | BOOL | holds (E3) |

No element is an integer. The slice of Abs. 2 Satz 1 states no number, so no threshold is modelled.

Not modelled as elements: the signature requirement of Abs. 2 Satz 2 („Sie sind von beiden Seiten zu unterzeichnen; dies gilt nicht, soweit … auf einem Spruch der Einigungsstelle beruhen“). Its exception is disjunctive (signed or Einigungsstelle ruling), which a single-element flip cannot isolate from one Holds vector, so it is left out of this version.

## Verdict rule

- **Silent:** `betriebsvereinbarung` is false. § 77 Abs. 2 Satz 1 is not engaged.
- **Holds:** `betriebsvereinbarung`, `gemeinsam_beschlossen` and `schriftlich_niedergelegt` are all true.
- **Negated:** `betriebsvereinbarung` is true but `gemeinsam_beschlossen` or `schriftlich_niedergelegt` is false.

## Witnesses

`core.lean` proves non-empty `silent_witness`, `negated_witness` and `holds_witness`, a `boundary_witness` (flipping only `gemeinsam_beschlossen` from Holds to Negated), and the structural lemmas `holds_requires_all_elements` and `silent_requires_no_instrument`. `export.lean` restates the verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/betriebsrat.json` and `seats/arbeitgeber.json` map the same three core fields under their own terminology.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
