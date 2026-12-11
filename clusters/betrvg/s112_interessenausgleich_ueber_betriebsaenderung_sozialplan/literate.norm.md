# BetrVG § 112 — Interessenausgleich über die Betriebsänderung, Sozialplan

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(betrvg, § 112, 198538, 202321, 5fdf7c393c9a7b7dc2c1bd21580c760d18e795c2134b1b179d098c80f017e43a) -->
```xml-slice
<Content><P>(1) Kommt zwischen Unternehmer und Betriebsrat ein Interessenausgleich über die geplante Betriebsänderung zustande, so ist dieser schriftlich niederzulegen und vom Unternehmer und Betriebsrat zu unterschreiben; § 77 Absatz 2 Satz 3 gilt entsprechend. Das Gleiche gilt für eine Einigung über den Ausgleich oder die Milderung der wirtschaftlichen Nachteile, die den Arbeitnehmern infolge der geplanten Betriebsänderung entstehen (Sozialplan). Der Sozialplan hat die Wirkung einer Betriebsvereinbarung. § 77 Abs. 3 ist auf den Sozialplan nicht anzuwenden.</P><P>(2) Kommt ein Interessenausgleich über die geplante Betriebsänderung oder eine Einigung über den Sozialplan nicht zustande, so können der Unternehmer oder der Betriebsrat den Vorstand der Bundesagentur für Arbeit um Vermittlung ersuchen, der Vorstand kann die Aufgabe auf andere Bedienstete der Bundesagentur für Arbeit übertragen. Erfolgt kein Vermittlungsersuchen oder bleibt der Vermittlungsversuch ergebnislos, so können der Unternehmer oder der Betriebsrat die Einigungsstelle anrufen. Auf Ersuchen des Vorsitzenden der Einigungsstelle nimmt ein Mitglied des Vorstands der Bundesagentur für Arbeit oder ein vom Vorstand der Bundesagentur für Arbeit benannter Bediensteter der Bundesagentur für Arbeit an der Verhandlung teil.</P><P>(3) Unternehmer und Betriebsrat sollen der Einigungsstelle Vorschläge zur Beilegung der Meinungsverschiedenheiten über den Interessenausgleich und den Sozialplan machen. Die Einigungsstelle hat eine Einigung der Parteien zu versuchen. Kommt eine Einigung zustande, so ist sie schriftlich niederzulegen und von den Parteien und vom Vorsitzenden zu unterschreiben.</P><P>(4) Kommt eine Einigung über den Sozialplan nicht zustande, so entscheidet die Einigungsstelle über die Aufstellung eines Sozialplans. Der Spruch der Einigungsstelle ersetzt die Einigung zwischen Arbeitgeber und Betriebsrat.</P><P>(5) Die Einigungsstelle hat bei ihrer Entscheidung nach Absatz 4 sowohl die sozialen Belange der betroffenen Arbeitnehmer zu berücksichtigen als auch auf die wirtschaftliche Vertretbarkeit ihrer Entscheidung für das Unternehmen zu achten. Dabei hat die Einigungsstelle sich im Rahmen billigen Ermessens insbesondere von folgenden Grundsätzen leiten zu lassen: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Sie soll beim Ausgleich oder bei der Milderung wirtschaftlicher Nachteile, insbesondere durch Einkommensminderung, Wegfall von Sonderleistungen oder Verlust von Anwartschaften auf betriebliche Altersversorgung, Umzugskosten oder erhöhte Fahrtkosten, Leistungen vorsehen, die in der Regel den Gegebenheiten des Einzelfalles Rechnung tragen.</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Sie hat die Aussichten der betroffenen Arbeitnehmer auf dem Arbeitsmarkt zu berücksichtigen. Sie soll Arbeitnehmer von Leistungen ausschließen, die in einem zumutbaren Arbeitsverhältnis im selben Betrieb oder in einem anderen Betrieb des Unternehmens oder eines zum Konzern gehörenden Unternehmens weiterbeschäftigt werden können und die Weiterbeschäftigung ablehnen; die mögliche Weiterbeschäftigung an einem anderen Ort begründet für sich allein nicht die Unzumutbarkeit.</LA></DD><DT>2a.</DT><DD Font="normal"><LA Size="normal">Sie soll insbesondere die im Dritten Buch des Sozialgesetzbuches vorgesehenen Förderungsmöglichkeiten zur Vermeidung von Arbeitslosigkeit berücksichtigen.</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Sie hat bei der Bemessung des Gesamtbetrages der Sozialplanleistungen darauf zu achten, dass der Fortbestand des Unternehmens oder die nach Durchführung der Betriebsänderung verbleibenden Arbeitsplätze nicht gefährdet werden.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

This cluster models **§ 112 Abs. 2 Satz 2** only (the Einigungsstelle may be called once mediation has failed or was not requested). The other subsections (§ 112 Abs. 1 on written form and the Sozialplan effect, Abs. 2 Satz 1 on the Vermittlungsersuchen as an operative rule and Satz 3 on Bundesagentur participation in the hearing, Abs. 3 to Abs. 5 on the Einigungsstelle's proceedings, decision and criteria) are **out of scope** for this cluster.

### Element mapping (Abs. 2 Satz 2)

| Element id | Statutory words (slice, Abs. 2) | Role |
|---|---|---|
| `einigung_nicht_zustande` | "Kommt ein Interessenausgleich über die geplante Betriebsänderung oder eine Einigung über den Sozialplan nicht zustande" (Satz 1) | trigger |
| `vermittlung_gescheitert_oder_unterblieben` | "Erfolgt kein Vermittlungsersuchen oder bleibt der Vermittlungsversuch ergebnislos" (Satz 2) | holds |
| `anrufer_unternehmer_oder_betriebsrat` | "so können der Unternehmer oder der Betriebsrat die Einigungsstelle anrufen" (Satz 2) | holds |

The first element is the trigger: when no Interessenausgleich or Sozialplan agreement is reached, the condition set of Satz 2 is evaluated; otherwise the verdict is Silent. The second element combines the two alternatives of Satz 2 ("kein Vermittlungsersuchen" and "ergebnislos") into one condition, so that each alternative is tested as part of the same element. The third element records that the caller is one of the two named parties.

### Verdict rule

- **`Silent`:** `einigung_nicht_zustande` is false. Abs. 2 Satz 2 is not engaged.
- **`Holds`:** all three elements are true.
- **`Negated`:** the trigger is true, but `vermittlung_gescheitert_oder_unterblieben` or `anrufer_unternehmer_oder_betriebsrat` is false.

The statute states no number, so no integer element is used and no integer boundary applies. The boundary is shown by a single Boolean flip (`anrufer_unternehmer_oder_betriebsrat`).

### Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`): `silent_witness`, `negated_witness`, `holds_witness`, and `boundary_witness` (2 of 3 conditions versus 3 of 3, verdict Negated versus Holds). Structural theorems: `holds_requires_all_elements` and `silent_requires_no_trigger`.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

### Opposing seats

`seats/unternehmer.json` and `seats/betriebsrat.json` map the same three core fields. The Vermittlungs element question names both alternatives of Satz 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
