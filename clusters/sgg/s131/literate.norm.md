# SGG § 131 — Rückgängigmachung der Vollziehung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 131, 168793, 171260, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Wird ein Verwaltungsakt oder ein Widerspruchsbescheid, der bereits vollzogen ist, aufgehoben, so kann das Gericht aussprechen, daß und in welcher Weise die Vollziehung des Verwaltungsakts rückgängig zu machen ist. Dies ist nur zulässig, wenn die Verwaltungsstelle rechtlich dazu in der Lage und diese Frage ohne weiteres in jeder Beziehung spruchreif ist. Hat sich der Verwaltungsakt vorher durch Zurücknahme oder anders erledigt, so spricht das Gericht auf Antrag durch Urteil aus, daß der Verwaltungsakt rechtswidrig ist, wenn der Kläger ein berechtigtes Interesse an dieser Feststellung hat.</P><P>(2) Hält das Gericht die Verurteilung zum Erlaß eines abgelehnten Verwaltungsakts für begründet und diese Frage in jeder Beziehung für spruchreif, so ist im Urteil die Verpflichtung auszusprechen, den beantragten Verwaltungsakt zu erlassen. Im Übrigen gilt Absatz 3 entsprechend.</P><P>(3) Hält das Gericht die Unterlassung eines Verwaltungsakts für rechtswidrig, so ist im Urteil die Verpflichtung auszusprechen, den Kläger unter Beachtung der Rechtsauffassung des Gerichts zu bescheiden.</P><P>(4) Hält das Gericht eine Wahl im Sinne des § 57b oder eine Wahl zu den Selbstverwaltungsorganen der Kassenärztlichen Vereinigungen oder der Kassenärztlichen Bundesvereinigungen ganz oder teilweise oder eine Ergänzung der Selbstverwaltungsorgane für ungültig, so spricht es dies im Urteil aus und bestimmt die Folgerungen, die sich aus der Ungültigkeit ergeben.</P><P>(5) Hält das Gericht eine weitere Sachaufklärung für erforderlich, kann es, ohne in der Sache selbst zu entscheiden, den Verwaltungsakt und den Widerspruchsbescheid aufheben, soweit nach Art oder Umfang die noch erforderlichen Ermittlungen erheblich sind und die Aufhebung auch unter Berücksichtigung der Belange der Beteiligten sachdienlich ist. Satz 1 gilt auch bei Klagen auf Verurteilung zum Erlass eines Verwaltungsakts und bei Klagen nach § 54 Abs. 4; Absatz 3 ist entsprechend anzuwenden. Auf Antrag kann das Gericht bis zum Erlass des neuen Verwaltungsakts eine einstweilige Regelung treffen, insbesondere bestimmen, dass Sicherheiten geleistet werden oder ganz oder zum Teil bestehen bleiben und Leistungen zunächst nicht zurückgewährt werden müssen. Der Beschluss kann jederzeit geändert oder aufgehoben werden. Eine Entscheidung nach Satz 1 kann nur binnen sechs Monaten seit Eingang der Akten der Behörde bei Gericht ergehen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 131 Abs. 1 Satz 1 und 2** (Rückgängigmachung der Vollziehung eines aufgehobenen, bereits vollzogenen Verwaltungsakts oder Widerspruchsbescheids). The other subsections are out of scope: Abs. 2 (Verpflichtung zum Erlass eines abgelehnten Verwaltungsakts), Abs. 3 (Bescheidungsverpflichtung), Abs. 4 (Ungültigkeit von Wahlen), Abs. 5 (Aufhebung zur weiteren Sachaufklärung, einstweilige Regelung, Sechs-Monats-Frist) and the Erledigungsfall in Abs. 1 Satz 3. The legal consequence (das Gericht kann aussprechen, daß und in welcher Weise die Vollziehung rückgängig zu machen ist) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `aufhebung_vollzogener_va` | „Wird ein Verwaltungsakt oder ein Widerspruchsbescheid, der bereits vollzogen ist, aufgehoben“ | BOOL | `trigger` |
| `behoerde_rechtlich_in_der_lage` | „Dies ist nur zulässig, wenn die Verwaltungsstelle rechtlich dazu in der Lage“ | BOOL | condition in `holds` |
| `spruchreif_in_jeder_beziehung` | „und diese Frage ohne weiteres in jeder Beziehung spruchreif ist“ | BOOL | condition in `holds` |

The slice states no number in Abs. 1, so no integer element is used. The six-month period in Abs. 5 is out of scope.

## Verdict rule

- **`Silent`:** `aufhebung_vollzogener_va` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `behoerde_rechtlich_in_der_lage` and `spruchreif_in_jeder_beziehung` are both true.
- **`Negated`:** the trigger is true, but at least one of the two conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds six cases: one Holds, two Negated base cases, one Silent base case, and one isolated flip per element from the Holds vector.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `spruchreif_in_jeder_beziehung` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/klaeger.json` (Klägerseite) and `seats/beklagte_behoerde.json` (beklagte Behörde) map the same three core fields. The trigger question on each seat names both alternatives of the trigger (Verwaltungsakt und Widerspruchsbescheid) and the „bereits vollzogen“ and „aufgehoben“ condition. The authority question names „rechtlich dazu in der Lage“, and the ripeness question names „ohne weiteres in jeder Beziehung spruchreif“.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
