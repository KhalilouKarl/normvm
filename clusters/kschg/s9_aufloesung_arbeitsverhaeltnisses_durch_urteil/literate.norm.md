# KSchG § 9 — Auflösung des Arbeitsverhältnisses durch Urteil des Gerichts, Abfindung des Arbeitnehmers

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(kschg, § 9, 14177, 15116, e4d9da79504ba8cda7ac849b01fd4e55232223ed2c5e40d982e670cfca3abdb5) -->
```xml-slice
<Content><P>(1) Stellt das Gericht fest, daß das Arbeitsverhältnis durch die Kündigung nicht aufgelöst ist, ist jedoch dem Arbeitnehmer die Fortsetzung des Arbeitsverhältnisses nicht zuzumuten, so hat das Gericht auf Antrag des Arbeitnehmers das Arbeitsverhältnis aufzulösen und den Arbeitgeber zur Zahlung einer angemessenen Abfindung zu verurteilen. Die gleiche Entscheidung hat das Gericht auf Antrag des Arbeitgebers zu treffen, wenn Gründe vorliegen, die eine den Betriebszwecken dienliche weitere Zusammenarbeit zwischen Arbeitgeber und Arbeitnehmer nicht erwarten lassen. Arbeitnehmer und Arbeitgeber können den Antrag auf Auflösung des Arbeitsverhältnisses bis zum Schluß der letzten mündlichen Verhandlung in der Berufungsinstanz stellen.</P><P>(2) Das Gericht hat für die Auflösung des Arbeitsverhältnisses den Zeitpunkt festzusetzen, an dem es bei sozial gerechtfertigter Kündigung geendet hätte.</P></Content>
```

## Tatbestand → elements

Modelled subsection: § 9 Abs. 1 Satz 1 (the employee-request branch). Out of scope: § 9 Abs. 1 Satz 2 (the employer-request branch), § 9 Abs. 1 Satz 3 (the deadline for the request), and § 9 Abs. 2 (the date fixed for dissolution). The other subsections are not part of this cluster's verdict.

| Element id | Kind | Statutory words (verbatim from the slice) |
|---|---|---|
| `kuendigung_nicht_aufgeloest` (E1, trigger) | BOOL | "Stellt das Gericht fest, daß das Arbeitsverhältnis durch die Kündigung nicht aufgelöst ist" |
| `fortsetzung_unzumutbar` (E2) | BOOL | "ist jedoch dem Arbeitnehmer die Fortsetzung des Arbeitsverhältnisses nicht zuzumuten" |
| `antrag_arbeitnehmer` (E3) | BOOL | "auf Antrag des Arbeitnehmers" |

No integer elements: the modelled subsection states no amounts, day counts or rates. The word "angemessene" in the consequence is not an input element.

## Verdict rule

- **`Silent`:** E1 fails. The court does not find that the employment was not dissolved by the termination, so the norm is not engaged.
- **`Holds`:** E1, E2 and E3 all hold.
- **`Negated`:** E1 holds but at least one of E2 or E3 fails.

The consequence words ("das Arbeitsverhältnis aufzulösen", "zur Zahlung ... zu verurteilen") are not elements. `Holds` means that the consequence applies.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the same facts with E3 flipped from `Holds` to `Negated`.
- `holds_requires_all_elements` and `silent_requires_no_finding` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats and mirror invariance

Two seats: `seats/arbeitnehmer.json` (employee, claimant) and `seats/arbeitgeber.json` (employer, respondent). Both map the same three core fields. `tests/mirror_cases.json` holds six fixtures, including one isolated flip of each element from the `Holds` vector.

## Scope limits

- Only § 9 Abs. 1 Satz 1 is modelled. The employer-request branch (Satz 2), the time limit for the request (Satz 3) and the date fixed under Abs. 2 are out of scope.
- The notion of *Unzumutbarkeit* in E2 and the content of the *Antrag* are not further defined here. They are taken as Boolean inputs.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
