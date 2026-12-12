# TzBfG § 9 — Verlängerung der Arbeitszeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tzbfg, § 9, 13802, 14806, 3bea4321d31330fba7a0dea7ee4d70c85c7ce8b70d881c22fa0def8461b35800) -->
```xml-slice
<Content><P>Der Arbeitgeber hat einen teilzeitbeschäftigten Arbeitnehmer, der ihm in Textform den Wunsch nach einer Verlängerung seiner vertraglich vereinbarten Arbeitszeit angezeigt hat, bei der Besetzung eines Arbeitsplatzes bevorzugt zu berücksichtigen, es sei denn, dass <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>es sich dabei nicht um einen entsprechenden freien Arbeitsplatz handelt oder</LA></DD><DT>2.</DT><DD Font="normal"><LA>der teilzeitbeschäftigte Arbeitnehmer nicht mindestens gleich geeignet ist wie ein anderer vom Arbeitgeber bevorzugter Bewerber oder</LA></DD><DT>3.</DT><DD Font="normal"><LA>Arbeitszeitwünsche anderer teilzeitbeschäftigter Arbeitnehmer oder</LA></DD><DT>4.</DT><DD Font="normal"><LA>dringende betriebliche Gründe entgegenstehen.</LA></DD></DL></P><P>Ein freier zu besetzender Arbeitsplatz liegt vor, wenn der Arbeitgeber die Organisationsentscheidung getroffen hat, diesen zu schaffen oder einen unbesetzten Arbeitsplatz neu zu besetzen.</P></Content>
```

## Tatbestand → elements

Modelled provision: **§ 9 Satz 1** of the slice (the Arbeitgeber preference duty for a teilzeitbeschäftigter Arbeitnehmer, with its four exceptions Nr. 1 to 4 introduced by „es sei denn, dass“). The slice carries no Absatz number, so the modelled unit is called Satz 1 here. Satz 2 of the slice (the definition „Ein freier zu besetzender Arbeitsplatz liegt vor, …“) is out of scope and is not an element. The legal consequence of Satz 1 (der Arbeitgeber hat … bevorzugt zu berücksichtigen) is not an element; `Holds` means that the consequence applies.

The four exceptions are stated in the element list in positive form: `true` means that the exception is absent. `Holds` therefore requires that no exception applies.

| Element id | Words of the slice | Kind | Role |
|---|---|---|---|
| `verlaengerungswunsch_textform` | „ein teilzeitbeschäftigten Arbeitnehmer, der ihm in Textform den Wunsch nach einer Verlängerung seiner vertraglich vereinbarten Arbeitszeit angezeigt hat“ | BOOL | `trigger` |
| `arbeitsplatz_wird_besetzt` | „bei der Besetzung eines Arbeitsplatzes“ | BOOL | condition in `holds` |
| `entsprechender_freier_arbeitsplatz` | Ausnahme Nr. 1 „es sich dabei nicht um einen entsprechenden freien Arbeitsplatz handelt“ (element is `true` when the exception is absent) | BOOL | condition in `holds` |
| `mindestens_gleich_geeignet` | Ausnahme Nr. 2 „der teilzeitbeschäftigte Arbeitnehmer nicht mindestens gleich geeignet ist wie ein anderer vom Arbeitgeber bevorzugter Bewerber“ (`true` when absent) | BOOL | condition in `holds` |
| `keine_arbeitszeitwuensche_anderer` | Ausnahme Nr. 3 „Arbeitszeitwünsche anderer teilzeitbeschäftigter Arbeitnehmer entgegenstehen“ (`true` when absent) | BOOL | condition in `holds` |
| `keine_dringenden_betrieblichen_gruende` | Ausnahme Nr. 4 „dringende betriebliche Gründe entgegenstehen“ (`true` when absent) | BOOL | condition in `holds` |

The slice states no number, so no integer element is used. The period and the „Textform“ requirement are modelled as Boolean facts; no threshold is invented.

## Verdict rule

- **`Silent`:** `verlaengerungswunsch_textform` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `arbeitsplatz_wird_besetzt` is true, and all four exception elements are true (no exception applies).
- **`Negated`:** the trigger is true, but at least one of the other five elements is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds ten cases: one Holds (C1), one Silent (C2), two further Negated base cases (C3, C4), and one isolated flip per element from the Holds vector (C5 to C10; C5 is the trigger flip and gives Silent).

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.TzbfgS9`, imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `keineDringendenBetrieblichenGruende` set to false, which gives Negated.
- `holds_requires_all_elements`: Holds forces every element to be true.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/arbeitnehmer.json` (teilzeitbeschäftigte Person) and `seats/arbeitgeber.json` (Arbeitgeber) map the same six core fields. Each exception field is asked in both directions: the employee is asked whether the exception is absent, and the employer whether it stands against the employee.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
