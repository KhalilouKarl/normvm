# BetrVG § 87 — Mitbestimmungsrechte

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(betrvg, § 87, 151289, 154493, 5fdf7c393c9a7b7dc2c1bd21580c760d18e795c2134b1b179d098c80f017e43a) -->
```xml-slice
<Content><P>(1) Der Betriebsrat hat, soweit eine gesetzliche oder tarifliche Regelung nicht besteht, in folgenden Angelegenheiten mitzubestimmen: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Fragen der Ordnung des Betriebs und des Verhaltens der Arbeitnehmer im Betrieb;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Beginn und Ende der täglichen Arbeitszeit einschließlich der Pausen sowie Verteilung der Arbeitszeit auf die einzelnen Wochentage;</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">vorübergehende Verkürzung oder Verlängerung der betriebsüblichen Arbeitszeit;</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">Zeit, Ort und Art der Auszahlung der Arbeitsentgelte;</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">Aufstellung allgemeiner Urlaubsgrundsätze und des Urlaubsplans sowie die Festsetzung der zeitlichen Lage des Urlaubs für einzelne Arbeitnehmer, wenn zwischen dem Arbeitgeber und den beteiligten Arbeitnehmern kein Einverständnis erzielt wird;</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">Einführung und Anwendung von technischen Einrichtungen, die dazu bestimmt sind, das Verhalten oder die Leistung der Arbeitnehmer zu überwachen;</LA></DD><DT>7.</DT><DD Font="normal"><LA Size="normal">Regelungen über die Verhütung von Arbeitsunfällen und Berufskrankheiten sowie über den Gesundheitsschutz im Rahmen der gesetzlichen Vorschriften oder der Unfallverhütungsvorschriften;</LA></DD><DT>8.</DT><DD Font="normal"><LA Size="normal">Form, Ausgestaltung und Verwaltung von Sozialeinrichtungen, deren Wirkungsbereich auf den Betrieb, das Unternehmen oder den Konzern beschränkt ist;</LA></DD><DT>9.</DT><DD Font="normal"><LA Size="normal">Zuweisung und Kündigung von Wohnräumen, die den Arbeitnehmern mit Rücksicht auf das Bestehen eines Arbeitsverhältnisses vermietet werden, sowie die allgemeine Festlegung der Nutzungsbedingungen;</LA></DD><DT>10.</DT><DD Font="normal"><LA Size="normal">Fragen der betrieblichen Lohngestaltung, insbesondere die Aufstellung von Entlohnungsgrundsätzen und die Einführung und Anwendung von neuen Entlohnungsmethoden sowie deren Änderung;</LA></DD><DT>11.</DT><DD Font="normal"><LA Size="normal">Festsetzung der Akkord- und Prämiensätze und vergleichbarer leistungsbezogener Entgelte, einschließlich der Geldfaktoren;</LA></DD><DT>12.</DT><DD Font="normal"><LA Size="normal">Grundsätze über das betriebliche Vorschlagswesen;</LA></DD><DT>13.</DT><DD Font="normal"><LA Size="normal">Grundsätze über die Durchführung von Gruppenarbeit; Gruppenarbeit im Sinne dieser Vorschrift liegt vor, wenn im Rahmen des betrieblichen Arbeitsablaufs eine Gruppe von Arbeitnehmern eine ihr übertragene Gesamtaufgabe im Wesentlichen eigenverantwortlich erledigt;</LA></DD><DT>14.</DT><DD Font="normal"><LA Size="normal">Ausgestaltung von mobiler Arbeit, die mittels Informations- und Kommunikationstechnik erbracht wird.</LA></DD></DL></P><P>(2) Kommt eine Einigung über eine Angelegenheit nach Absatz 1 nicht zustande, so entscheidet die Einigungsstelle. Der Spruch der Einigungsstelle ersetzt die Einigung zwischen Arbeitgeber und Betriebsrat.</P></Content>
```

## Tatbestand → elements

### Modelled subsection

Modelled: § 87 Abs. 1 Nr. 6 (the operative rule of Abs. 1 that concerns technical monitoring devices). The lead-in of Abs. 1 (`soweit eine gesetzliche oder tarifliche Regelung nicht besteht`) is modelled as element E4. The other numbered matters (Nr. 1 to 5 and Nr. 7 to 14) and Abs. 2 (Einigungsstelle) are out of scope and are not modelled here.

### Element mapping

| Element id | Statutory words in the slice | Kind |
|---|---|---|
| `technical_device` (E1, trigger) | `technischen Einrichtungen` | BOOL |
| `designed_to_monitor_conduct_or_performance` (E2) | `die dazu bestimmt sind, das Verhalten oder die Leistung der Arbeitnehmer zu überwachen` | BOOL |
| `introduced_or_applied` (E3) | `Einführung und Anwendung` | BOOL |
| `no_statute_or_collective_rule` (E4) | `soweit eine gesetzliche oder tarifliche Regelung nicht besteht` | BOOL |

No element is an integer. The slice states no amount, period or rate that would be a threshold.

### Verdict rule

- **`Silent`:** E1 fails. No technical device is present, so Nr. 6 is not engaged (trigger).
- **`Holds`:** E1 to E4 all hold. The co-determination matter of Nr. 6 applies.
- **`Negated`:** E1 holds but at least one of E2 to E4 fails. Example: a device that is already regulated by statute or collective agreement (E4 fails).

### Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: two situations differing only in E4, `Negated` (regulation exists) versus `Holds` (no regulation).
- `holds_requires_all_elements` and `silent_requires_no_device` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

### Opposing seats

`seats/arbeitgeber.json` (employer) and `seats/betriebsrat.json` (works council). Both map the four element ids. Each seat question covers every alternative named in its element: `Verhalten oder Leistung` (E2), `Einführung und Anwendung` (E3), and `gesetzliche oder tarifliche Regelung` (E4).

### Scope and limits

This cluster models only the conditions of § 87 Abs. 1 Nr. 6 as Boolean inputs. It does not decide who is the Betriebsrat, whether a device falls under a specific exception, or the effect of an Einigungsstelle decision under Abs. 2.

### Test cases

`tests/mirror_cases.json` holds seven cases: one `Holds`, four `Negated` (one isolated flip per non-trigger element plus one two-condition case), and two `Silent` (the trigger flipped, plus a case with all elements false).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
