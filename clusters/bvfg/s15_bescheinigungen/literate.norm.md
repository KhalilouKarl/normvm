# BVFG § 15 — Bescheinigungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bvfg, § 15, 32541, 35321, a85b27087d32cd86f2551399430405dc1247cb2441c0d5c0eac1187d9652f238) -->
```xml-slice
<Content><P>(1) Das Bundesverwaltungsamt stellt Spätaussiedlern zum Nachweis ihrer Spätaussiedlereigenschaft eine Bescheinigung aus. Eine Wiederholung des Gesprächs im Sinne von § 6 Absatz 2 Satz 5 findet hierbei nicht statt. Bei Personen, die das 16. Lebensjahr vollendet haben, beteiligt das Bundesverwaltungsamt vor Erteilung der Bescheinigung den Bundesnachrichtendienst, das Bundesamt für Verfassungsschutz, den Militärischen Abschirmdienst, die Bundespolizei, das Bundeskriminalamt und das Zollkriminalamt, wenn dies zur Feststellung von Ausschlussgründen nach § 5 Nr. 1 Buchstabe d und e geboten ist. Die Entscheidung über die Ausstellung der Bescheinigung ist für Staatsangehörigkeitsbehörden und alle Behörden und Stellen verbindlich, die für die Gewährung von Rechten oder Vergünstigungen als Spätaussiedler nach diesem oder einem anderen Gesetz zuständig sind. Hält eine Behörde oder Stelle die Entscheidung des Bundesverwaltungsamtes über die Ausstellung der Bescheinigung nicht für gerechtfertigt, so kann sie nur ihre Änderung oder Aufhebung durch das Bundesverwaltungsamt beantragen.</P><P>(2) Das Bundesverwaltungsamt stellt dem in den Aufnahmebescheid des Spätaussiedlers einbezogenen Ehegatten oder Abkömmling eine Bescheinigung zum Nachweis des Status nach Artikel 116 Abs. 1 des Grundgesetzes sowie seiner Leistungsberechtigung nach § 7 Abs. 2 Satz 1 aus. Eine Bescheinigung nach Absatz 1 kann nur ausgestellt werden, wenn die Erteilung eines Aufnahmebescheides beantragt und nicht bestands- oder rechtskräftig abgelehnt worden ist. Im Übrigen gilt Absatz 1 entsprechend.</P><P>(3) Über die Rücknahme und die Ausstellung einer Zweitschrift einer Bescheinigung entscheidet die Ausstellungsbehörde.</P><P>(4) Eine Bescheinigung kann mit Wirkung für die Vergangenheit nur zurückgenommen werden, wenn sie durch arglistige Täuschung, Drohung oder Bestechung oder durch vorsätzlich unrichtige oder unvollständige Angaben, die wesentlich für ihre Ausstellung gewesen sind, erwirkt worden ist. Die Rücknahme mit Wirkung für die Vergangenheit darf nur bis zum Ablauf von fünf Jahren nach Ausstellung der Bescheinigung erfolgen. Hat die Rücknahme einer Bescheinigung nach Absatz 1 auch Auswirkungen auf die Rechtmäßigkeit von Bescheinigungen nach Absatz 2, so ist für jeden Betroffenen eine selbständige Ermessensentscheidung zu treffen. Dabei ist das Maß der Beteiligung des Ehegatten oder Abkömmlings an einer arglistigen Täuschung, Drohung oder Bestechung oder an unrichtigen oder unvollständigen Angaben des Spätaussiedlers gegen die schutzwürdigen Belange des Ehegatten oder Abkömmlings, insbesondere unter Beachtung des Kindeswohls, abzuwägen. Der Widerruf einer Bescheinigung ist nicht zulässig.</P></Content>
```

## Modelled subsection

Modelled: **§ 15 Abs. 4 Satz 1 und Satz 2** (Rücknahme einer Bescheinigung mit Wirkung für die Vergangenheit). Chosen because it has the clearest conditions in the slice. Abs. 1 and Abs. 2 are mainly procedural (Beteiligung von Sicherheitsbehörden, Bindungswirkung, Aufnahmebescheid) and state no conditions of the same kind.

Out of scope: Abs. 1 to Abs. 3 in full; Abs. 4 Satz 3 (selbständige Ermessensentscheidung for Abs. 2 certificates); Abs. 4 Satz 4 (Abwägung nach Kindeswohl); Abs. 4 Satz 5 (Widerruf nicht zulässig). Holds does not state that any withdrawal is decided or ordered.

## Tatbestand → elements

| Element id | Kind | Statutory words (slice) |
|---|---|---|
| `bescheinigung_vorliegt` (trigger) | BOOL | "eine Bescheinigung" (Abs. 1 and Abs. 2, "Bescheinigung nach Absatz 1") |
| `erwirkt_durch_tauschung_oder_angaben` | BOOL | "durch arglistige Täuschung, Drohung oder Bestechung oder durch vorsätzlich unrichtige oder unvollständige Angaben, die wesentlich für ihre Ausstellung gewesen sind, erwirkt worden ist" (Abs. 4 Satz 1) |
| `innerhalb_fuenf_jahre_frist` | BOOL | "bis zum Ablauf von fünf Jahren nach Ausstellung der Bescheinigung" (Abs. 4 Satz 2) |

The period of five years is a BOOL element ("innerhalb der Frist"), not an integer, because it is a period in years.

The three elements are conditions only. The legal consequence of Abs. 4 Satz 1 (withdrawal with effect for the past being available) is not an input. `Holds` means that the three conditions of the modelled subsection are met together.

## Verdict rule

- **`Silent`:** `bescheinigung_vorliegt` is false. The rule is not engaged.
- **`Holds`:** `bescheinigung_vorliegt`, `erwirkt_durch_tauschung_oder_angaben` and `innerhalb_fuenf_jahre_frist` all hold.
- **`Negated`:** `bescheinigung_vorliegt` holds, but at least one of the other two elements fails.

Manifest form: `holds = all[bescheinigung_vorliegt, erwirkt_durch_tauschung_oder_angaben, innerhalb_fuenf_jahre_frist]`, trigger `bescheinigung_vorliegt`.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by `decide`).
- `boundary_witness`: the same certificate with `innerhalb_fuenf_jahre_frist` true (Holds) and false (Negated).
- `holds_requires_all_elements` and `silent_requires_no_certificate` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats and test vectors

Seats: `seats/behoerde.json` (Bundesverwaltungsamt, withdrawing body) and `seats/spaetaussiedler.json` (certificate holder). Both map the same three core fields. The question for `erwirkt_durch_tauschung_oder_angaben` names all three alternatives (Täuschung, Drohung, Bestechung) and both alternatives of Angaben (vorsätzlich unrichtig, vorsätzlich unvollständig, wesentlich).

`tests/mirror_cases.json` holds six cases: Holds (all true), Silent (trigger flipped), Negated (procured-element flipped), Negated (frist flipped), Silent (all false), Negated (procured and frist both false). Each element is flipped once from the Holds vector.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
