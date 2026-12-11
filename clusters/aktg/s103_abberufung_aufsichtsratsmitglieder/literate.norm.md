# AktG § 103 — Abberufung der Aufsichtsratsmitglieder

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 103, 212700, 214748, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Aufsichtsratsmitglieder, die von der Hauptversammlung ohne Bindung an einen Wahlvorschlag gewählt worden sind, können von ihr vor Ablauf der Amtszeit abberufen werden. Der Beschluß bedarf einer Mehrheit, die mindestens drei Viertel der abgegebenen Stimmen umfaßt. Die Satzung kann eine andere Mehrheit und weitere Erfordernisse bestimmen.</P><P>(2) Ein Aufsichtsratsmitglied, das auf Grund der Satzung in den Aufsichtsrat entsandt ist, kann von dem Entsendungsberechtigten jederzeit abberufen und durch ein anderes ersetzt werden. Sind die in der Satzung bestimmten Voraussetzungen des Entsendungsrechts weggefallen, so kann die Hauptversammlung das entsandte Mitglied mit einfacher Stimmenmehrheit abberufen.</P><P>(3) Das Gericht hat auf Antrag des Aufsichtsrats ein Aufsichtsratsmitglied abzuberufen, wenn in dessen Person ein wichtiger Grund vorliegt. Der Aufsichtsrat beschließt über die Antragstellung mit einfacher Mehrheit. Ist das Aufsichtsratsmitglied auf Grund der Satzung in den Aufsichtsrat entsandt worden, so können auch Aktionäre, deren Anteile zusammen den zehnten Teil des Grundkapitals oder den anteiligen Betrag von einer Million Euro erreichen, den Antrag stellen. Gegen die Entscheidung ist die Beschwerde zulässig.</P><P>(4) Für die Abberufung der Aufsichtsratsmitglieder, die weder von der Hauptversammlung ohne Bindung an einen Wahlvorschlag gewählt worden sind noch auf Grund der Satzung in den Aufsichtsrat entsandt sind, gelten außer Absatz 3 das Mitbestimmungsgesetz, das Montan-Mitbestimmungsgesetz, das Mitbestimmungsergänzungsgesetz, das Drittelbeteiligungsgesetz, das SE-Beteiligungsgesetz, das Gesetz über die Mitbestimmung der Arbeitnehmer bei einer grenzüberschreitenden Verschmelzung und das Gesetz über die Mitbestimmung der Arbeitnehmer bei grenzüberschreitendem Formwechsel und grenzüberschreitender Spaltung.</P><P>(5) Für die Abberufung eines Ersatzmitglieds gelten die Vorschriften über die Abberufung des Aufsichtsratsmitglieds, für das es bestellt ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 103 Abs. 1** (Abberufung von Aufsichtsratsmitgliedern, die von der Hauptversammlung ohne Bindung an einen Wahlvorschlag gewählt worden sind). Satz 1 carries the conditions `vor Ablauf der Amtszeit` and the removal power. Satz 2 carries the majority `mindestens drei Viertel der abgegebenen Stimmen`. The consequence (`können … abberufen werden`) is not an input element.

Out of scope: Abs. 2 (Entsendungsrecht), Abs. 3 (gerichtliche Abberufung aus wichtigem Grund), Abs. 4 (Mitbestimmungsgesetze), Abs. 5 (Ersatzmitglied). The sentence `Die Satzung kann eine andere Mehrheit und weitere Erfordernisse bestimmen.` in Abs. 1 Satz 3 is also out of scope: the model applies the statutory majority of Satz 2 and does not model a deviating articles provision.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `elected_by_hv_unbound` (trigger) | BOOL | `Aufsichtsratsmitglieder, die von der Hauptversammlung ohne Bindung an einen Wahlvorschlag gewählt worden sind` | `electedByHvUnbound` |
| `removal_before_term_end` | BOOL | `vor Ablauf der Amtszeit` | `removalBeforeTermEnd` |
| `three_quarters_votes` | BOOL | `Der Beschluß bedarf einer Mehrheit, die mindestens drei Viertel der abgegebenen Stimmen umfaßt.` | `threeQuartersVotes` |

No element is an integer: the majority is stated as a qualitative fraction (`drei Viertel`) and is modelled as a BOOL. The verdict therefore records whether the resolution reaches that majority, not a vote count.

## Verdict rule

- **`Holds`:** `elected_by_hv_unbound`, `removal_before_term_end` and `three_quarters_votes` all hold.
- **`Negated`:** `elected_by_hv_unbound` holds but `removal_before_term_end` or `three_quarters_votes` fails.
- **`Silent`:** `elected_by_hv_unbound` fails. The member was not elected by the Hauptversammlung without binding nomination, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS103`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same removal with the majority reached, `Holds`, versus the same removal with the majority missed, `Negated`. Only `three_quarters_votes` differs.
- `holds_requires_all_elements`: `Holds` forces all three conditions.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/party_a.json` (Antragsteller auf Abberufung, Hauptversammlung) and `seats/party_b.json` (betroffenes Aufsichtsratsmitglied). Each seat question for `elected_by_hv_unbound` names the alternatives of the statute that lie outside Abs. 1 (Satzungsentsendung and Abs. 4 election), so that a `false` answer covers them. `tests/mirror_cases.json` holds six cases: `Holds`, `Silent` (trigger flipped, and all false), and `Negated` (timing flipped, majority flipped, and both flipped), which covers one isolated flip per element from the `Holds` vector.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model a deviating majority or further requirements in the articles of association, the other removal bases in Abs. 2 to Abs. 5, the judicial removal procedure, or the effect of a removal on the member's term.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
