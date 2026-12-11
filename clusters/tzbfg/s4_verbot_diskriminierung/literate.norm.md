# TzBfG § 4 — Verbot der Diskriminierung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tzbfg, § 4, 5458, 6953, 3bea4321d31330fba7a0dea7ee4d70c85c7ce8b70d881c22fa0def8461b35800) -->
```xml-slice
<Content><P>(1) Ein teilzeitbeschäftigter Arbeitnehmer darf wegen der Teilzeitarbeit nicht schlechter behandelt werden als ein vergleichbarer vollzeitbeschäftigter Arbeitnehmer, es sei denn, dass sachliche Gründe eine unterschiedliche Behandlung rechtfertigen. Einem teilzeitbeschäftigten Arbeitnehmer ist Arbeitsentgelt oder eine andere teilbare geldwerte Leistung mindestens in dem Umfang zu gewähren, der dem Anteil seiner Arbeitszeit an der Arbeitszeit eines vergleichbaren vollzeitbeschäftigten Arbeitnehmers entspricht.</P><P>(2) Ein befristet beschäftigter Arbeitnehmer darf wegen der Befristung des Arbeitsvertrages nicht schlechter behandelt werden, als ein vergleichbarer unbefristet beschäftigter Arbeitnehmer, es sei denn, dass sachliche Gründe eine unterschiedliche Behandlung rechtfertigen. Einem befristet beschäftigten Arbeitnehmer ist Arbeitsentgelt oder eine andere teilbare geldwerte Leistung, die für einen bestimmten Bemessungszeitraum gewährt wird, mindestens in dem Umfang zu gewähren, der dem Anteil seiner Beschäftigungsdauer am Bemessungszeitraum entspricht. Sind bestimmte Beschäftigungsbedingungen von der Dauer des Bestehens des Arbeitsverhältnisses in demselben Betrieb oder Unternehmen abhängig, so sind für befristet beschäftigte Arbeitnehmer dieselben Zeiten zu berücksichtigen wie für unbefristet beschäftigte Arbeitnehmer, es sei denn, dass eine unterschiedliche Berücksichtigung aus sachlichen Gründen gerechtfertigt ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 4 Abs. 1 Satz 1** (Verbot der Schlechterbehandlung teilzeitbeschäftigter Arbeitnehmer gegenüber vergleichbaren vollzeitbeschäftigten Arbeitnehmern, sofern keine sachlichen Gründe die unterschiedliche Behandlung rechtfertigen). Out of scope: § 4 Abs. 1 Satz 2 (anteiliges Arbeitsentgelt), § 4 Abs. 2 (befristet Beschäftigte) and all other sections.

| Element id | Kind | Statute words (verbatim slice) | Meaning |
|---|---|---|---|
| `part_time_employee` (trigger) | BOOL | „Ein teilzeitbeschäftigter Arbeitnehmer" | E1: the person is a part-time employee. |
| `comparable_full_time_employee` | BOOL | „ein vergleichbarer vollzeitbeschäftigter Arbeitnehmer" | E2: a comparable full-time employee exists. |
| `less_favourable_because_part_time` | BOOL | „wegen der Teilzeitarbeit nicht schlechter behandelt werden" | E3: the part-time employee is treated worse because of part-time work. |
| `objective_reasons_justify` | BOOL | „es sei denn, dass sachliche Gründe eine unterschiedliche Behandlung rechtfertigen" | E4: objective reasons justify the different treatment. |

The statutory prohibition itself is not an element. `Holds` means that the prohibition in Abs. 1 Satz 1 applies to the situation.

### Verdict rule

- **Silent:** `part_time_employee` is false. § 4 Abs. 1 Satz 1 is not engaged.
- **Holds:** `part_time_employee`, `comparable_full_time_employee` and `less_favourable_because_part_time` all hold, and `objective_reasons_justify` does not hold.
- **Negated:** `part_time_employee` holds, but at least one of E2 and E3 fails, or E4 holds.

The statute has no numeric threshold in Abs. 1 Satz 1, so all four elements are BOOL.

### Witnesses (`core.lean`)

- `silent_witness`: not a part-time employee.
- `holds_witness`: unjustified worse treatment of a comparable part-time employee.
- `negated_witness`: the same situation with objective reasons that justify the different treatment.
- `boundary_witness`: the two situations differ only in `objective_reasons_justify`, and the verdict flips from Holds to Negated.
- `holds_requires_all_elements`: a Holds verdict forces E1, E2 and E3 and the absence of E4.

`export.lean` restates the verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

### Mirror seats

`seats/arbeitgeber.json` and `seats/arbeitnehmer.json` map the same four core fields. `tests/mirror_cases.json` holds seven fixtures: the Holds vector, one isolated flip of each element from it (E1 gives Silent, E2 to E4 give Negated), and two further vectors.

### Scope and limits

- Only Abs. 1 Satz 1 is modelled. The comparison is reduced to a single Boolean "vergleichbar". The content of "sachliche Gründe" is taken as a Boolean input and is not evaluated.
- The verdict describes whether the prohibition is breached under the stated Boolean facts. It makes no statement about damages, claims or procedure.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
