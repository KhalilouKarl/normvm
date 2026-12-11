# BeamtStG § 47 — Nichterfüllung von Pflichten

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(beamtstg, § 47, 75659, 76955, 56ceea477290b7661e34024ab4e9dc7a721782030864a4a365e74df2dfc07e8c) -->
```xml-slice
<Content><P>(1) Beamtinnen und Beamte begehen ein Dienstvergehen, wenn sie schuldhaft die ihnen obliegenden Pflichten verletzen. Ein Verhalten außerhalb des Dienstes ist nur dann ein Dienstvergehen, wenn es nach den Umständen des Einzelfalls in besonderem Maße geeignet ist, das Vertrauen in einer für ihr Amt bedeutsamen Weise zu beeinträchtigen.</P><P>(2) Bei Ruhestandsbeamtinnen und Ruhestandsbeamten oder früheren Beamtinnen mit Versorgungsbezügen und früheren Beamten mit Versorgungsbezügen gilt es als Dienstvergehen, wenn sie sich gegen die freiheitliche demokratische Grundordnung im Sinne des Grundgesetzes betätigen oder an Bestrebungen teilnehmen, die darauf abzielen, den Bestand oder die Sicherheit der Bundesrepublik Deutschland zu beeinträchtigen, oder wenn sie schuldhaft gegen die in den §§ 37, 41 und 42 bestimmten Pflichten verstoßen. Bei sonstigen früheren Beamtinnen und früheren Beamten gilt es als Dienstvergehen, wenn sie schuldhaft gegen die in den §§ 37, 41 und 42 bestimmten Pflichten verstoßen. Für Beamtinnen und Beamte nach den Sätzen 1 und 2 können durch Landesrecht weitere Handlungen festgelegt werden, die als Dienstvergehen gelten.</P><P>(3) Das Nähere über die Verfolgung von Dienstvergehen regeln die Disziplinargesetze.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 47 Abs. 1** (Satz 1 und Satz 2). Abs. 2 (Ruhestandsbeamte, frühere Beamte, Landesrecht) and Abs. 3 (Verweis auf die Disziplinargesetze) are out of scope and are not modelled.

The operative rule of Satz 1 is: Beamtinnen und Beamte begehen ein Dienstvergehen, wenn sie schuldhaft die ihnen obliegenden Pflichten verletzen. Satz 2 restricts conduct outside the service.

| Element id | Kind | Statutory words (verbatim substring of the slice) | Role |
|---|---|---|---|
| `is_civil_servant` | BOOL | „Beamtinnen und Beamte" | trigger (E1) |
| `duty_violated` | BOOL | „die ihnen obliegenden Pflichten verletzen" | condition (E2) |
| `culpable` | BOOL | „schuldhaft" | condition (E3) |
| `in_service_or_qualified` | BOOL | „Ein Verhalten außerhalb des Dienstes ist nur dann ein Dienstvergehen, wenn es nach den Umständen des Einzelfalls in besonderem Maße geeignet ist, das Vertrauen in einer für ihr Amt bedeutsamen Weise zu beeinträchtigen" | condition (E4) |

Element E4 merges two cases of Satz 2 into one Boolean: it is `true` for conduct in the service, and for conduct outside the service only when that conduct is in besonderem Maße geeignet, das Vertrauen in einer für ihr Amt bedeutsamen Weise zu beeinträchtigen. Conduct outside the service that does not meet this qualification makes E4 `false`.

No integer element is modelled: the modelled subsection states no number, period, or amount.

## Verdict rule

- **trigger:** `is_civil_servant`. If it is `false`, the verdict is `Silent`.
- **holds:** `all` of `is_civil_servant`, `duty_violated`, `culpable`, `in_service_or_qualified`. If the trigger is `true` and any of E2 to E4 is `false`, the verdict is `Negated`.
- The kernel (`eval_tatbestand_v1`) and `export.lean` (`evalVerdict`) implement this rule identically.

## Witnesses

`core.lean` (namespace `NormVM.Clusters.BeamtstgS47`):
- `silent_witness`: not a civil servant (`factsSilent`).
- `negated_witness`: civil servant, conduct outside the service that is not qualified (`factsNegated`).
- `holds_witness`: civil servant, culpable violation in the service (`factsHolds`).
- `boundary_witness`: `factsHolds` versus `factsNotCulpable`, which differ only in `culpable`; the verdict moves from `Holds` to `Negated`.
- `holds_requires_all_elements` and `silent_requires_no_civil_servant` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json` holds seven fixtures: C1 is the Holds vector; C2 to C5 flip one element of C1 (trigger, duty, culpability, E4) and give Silent or Negated. C6 and C7 are further distinct vectors.

## Opposing seats

- `seats/dienstherr.json` (Dienstherr) and `seats/beamter.json` (Beamtin oder Beamter) both map the four core fields. Each seat question covers both alternatives of E4: conduct in the service, and conduct outside the service that is in besonderem Maße geeignet.

## Scope limits

- Only § 47 Abs. 1 is modelled. Abs. 2 and Abs. 3 are out of scope.
- The elements are conditions only. The legal consequence (Dienstvergehen as such) is the verdict `Holds`, not an input.
- The test of E4 ("in besonderem Maße geeignet") is a Boolean input. The cluster does not decide how it is applied to a concrete case.
- The statutory words for "schuldhaft" and "Pflichten" are taken as Boolean inputs; no doctrinal content is added.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
