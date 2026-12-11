# SGG § 145 — Beschwerde gegen die Nichtzulassung der Berufung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 145, 185410, 186416, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Die Nichtzulassung der Berufung durch das Sozialgericht kann durch Beschwerde angefochten werden. Die Beschwerde ist bei dem Landessozialgericht innerhalb eines Monats nach Zustellung des vollständigen Urteils schriftlich oder zu Protokoll des Urkundsbeamten einzulegen.</P><P>(2) Die Beschwerde soll das angefochtene Urteil bezeichnen und die zur Begründung dienenden Tatsachen und Beweismittel angeben.</P><P>(3) Die Einlegung der Beschwerde hemmt die Rechtskraft des Urteils.</P><P>(4) Das Landessozialgericht entscheidet durch Beschluss. Die Zulassung der Berufung bedarf keiner Begründung. Der Ablehnung der Beschwerde soll eine kurze Begründung beigefügt werden. Mit der Ablehnung der Beschwerde wird das Urteil rechtskräftig.</P><P>(5) Läßt das Landessozialgericht die Berufung zu, wird das Beschwerdeverfahren als Berufungsverfahren fortgesetzt; der Einlegung einer Berufung durch den Beschwerdeführer bedarf es nicht. Darauf ist in dem Beschluß hinzuweisen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 145 Abs. 1** (Anfechtung der Nichtzulassung der Berufung durch das Sozialgericht mittels Beschwerde, Einlegung bei dem Landessozialgericht innerhalb eines Monats nach Zustellung des vollständigen Urteils). The other parts are out of scope: § 145 Abs. 2 (Inhalt der Beschwerdeschrift), Abs. 3 (Hemmung der Rechtskraft), Abs. 4 (Entscheidung des Landessozialgerichts durch Beschluss) and Abs. 5 (Fortsetzung als Berufungsverfahren). The legal consequence of Abs. 1 (die Nichtzulassung „kann … angefochten werden“) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 1) | Kind | Role |
|---|---|---|---|
| `nichtzulassung_berufung` | „Die Nichtzulassung der Berufung durch das Sozialgericht“ | BOOL | `trigger` |
| `beschwerde_bei_lsg` | „Die Beschwerde ist bei dem Landessozialgericht … einzulegen“ | BOOL | condition in `holds` |
| `beschwerde_form_zulaessig` | „schriftlich oder zu Protokoll des Urkundsbeamten“ | BOOL | condition in `holds` |
| `beschwerde_frist_eingehalten` | „innerhalb eines Monats nach Zustellung des vollständigen Urteils“ | BOOL | condition in `holds` |

The period of one month is not modelled as an integer (months are not an integer kind in this protocol); it is a single Boolean element, `beschwerde_frist_eingehalten`. The slice states no euro amount and no day count in Abs. 1, so no integer element is used.

## Verdict rule

- **`Silent`:** `nichtzulassung_berufung` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `beschwerde_bei_lsg`, `beschwerde_form_zulaessig` and `beschwerde_frist_eingehalten` are all true.
- **`Negated`:** the trigger is true, but at least one of the three conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds seven cases: the Holds vector, one isolated flip per element from the Holds vector (the trigger flip gives Silent, the three condition flips give Negated), one all-false Silent case and one trigger-only Negated case.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `beschwerde_frist_eingehalten` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/beschwerdefuehrer.json` (Beschwerdeführer, betroffene Partei des Urteils) and `seats/gegenpartei.json` (Gegenpartei im Verfahren) map the same four core fields. The trigger question on each seat names the Nichtzulassung of the Berufung by the Sozialgericht. The form question names both alternatives, „schriftlich“ and „zu Protokoll des Urkundsbeamten“.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
