# SGG § 172 — Ausschluss der Beschwerde (Abs. 3 Nr. 4)

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 172, 208986, 210619, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Gegen die Entscheidungen der Sozialgerichte mit Ausnahme der Urteile und gegen Entscheidungen der Vorsitzenden dieser Gerichte findet die Beschwerde an das Landessozialgericht statt, soweit nicht in diesem Gesetz anderes bestimmt ist.</P><P>(2) Prozeßleitende Verfügungen, Aufklärungsanordnungen, Vertagungsbeschlüsse, Fristbestimmungen, Beweisbeschlüsse, Beschlüsse über Ablehnung von Beweisanträgen, über Verbindung und Trennung von Verfahren und Ansprüchen und über die Ablehnung von Gerichtspersonen und Sachverständigen können nicht mit der Beschwerde angefochten werden.</P><P>(3) Die Beschwerde ist ausgeschlossen <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>in Verfahren des einstweiligen Rechtsschutzes, wenn in der Hauptsache die Berufung der Zulassung bedürfte,</LA></DD><DT>2.</DT><DD Font="normal"><LA>gegen die Ablehnung von Prozesskostenhilfe, wenn <DL Type="alpha"><DT>a)</DT><DD Font="normal"><LA>das Gericht die persönlichen oder wirtschaftlichen Voraussetzungen für die Prozesskostenhilfe verneint,</LA></DD><DT>b)</DT><DD Font="normal"><LA>in der Hauptsache die Berufung der Zulassung bedürfte oder</LA></DD><DT>c)</DT><DD Font="normal"><LA>das Gericht in der Sache durch Beschluss entscheidet, gegen den die Beschwerde ausgeschlossen ist,</LA></DD></DL></LA></DD><DT>3.</DT><DD Font="normal"><LA>gegen Kostengrundentscheidungen nach § 193,</LA></DD><DT>4.</DT><DD Font="normal"><LA>gegen Entscheidungen nach § 192 Abs. 4, wenn in der Hauptsache kein Rechtsmittel gegeben ist und der Wert des Beschwerdegegenstandes 200 Euro nicht übersteigt.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 172 Abs. 3 Nr. 4** (Ausschluss der Beschwerde gegen Entscheidungen nach § 192 Abs. 4, wenn in der Hauptsache kein Rechtsmittel gegeben ist und der Wert des Beschwerdegegenstandes 200 Euro nicht übersteigt). Out of scope: § 172 Abs. 1 (Grundsatz der Beschwerde an das Landessozialgericht), Abs. 2 (nicht anfechtbare prozessleitende Verfügungen und Beschlüsse), and Abs. 3 Nr. 1 to 3 (einstweiliger Rechtsschutz, Prozesskostenhilfe, Kostengrundentscheidungen).

The consequence „ist ... ausgeschlossen“ is not an element. `Holds` means that the exclusion applies.

| Element id | Words of the slice (Abs. 3 Nr. 4) | Kind | Role |
|---|---|---|---|
| `entscheidung_nach_192_abs4` | „gegen Entscheidungen nach § 192 Abs. 4“ | BOOL | `trigger` |
| `kein_rechtsmittel_in_hauptsache` | „wenn in der Hauptsache kein Rechtsmittel gegeben ist“ | BOOL | condition in `holds` |
| `beschwerdegegenstand_cents` | „der Wert des Beschwerdegegenstandes 200 Euro nicht übersteigt“ | EUR_CENTS | condition in `holds`, `le 20000` |

The slice states the limit as 200 Euro. It is encoded as 20000 euro cents (`EUR_CENTS`), with `holds` requiring `beschwerdegegenstand_cents <= 20000`.

## Verdict rule

- **`Silent`:** `entscheidung_nach_192_abs4` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, `kein_rechtsmittel_in_hauptsache` is true, and `beschwerdegegenstand_cents` is at most 20000.
- **`Negated`:** the trigger is true, but the remedy condition is false or the value exceeds 20000.

`export.lean` implements `evalVerdict` with the same logic in element order. `tests/mirror_cases.json` holds nine cases: base cases for Holds, Negated and Silent, and one isolated flip per element from the Holds vector (trigger flip to Silent, remedy flip to Negated, and the value one cent above the limit to Negated).

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds case at 20000 cents, and the same case at 20001 cents, which gives Negated.
- `holds_requires_all_elements`: Holds implies the trigger, the remedy condition and the value limit.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/beschwerdefuehrer.json` (Beschwerdeführer) and `seats/beschwerdegegner.json` (Beschwerdegegner) map the same three core fields. The trigger question names the single statutory alternative „Entscheidung nach § 192 Abs. 4“. The remedy question covers „kein Rechtsmittel in der Hauptsache“. The value question covers „nicht übersteigt“ against the 200 Euro limit.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
