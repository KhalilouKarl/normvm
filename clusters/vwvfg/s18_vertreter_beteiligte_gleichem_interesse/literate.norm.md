# VwVfG § 18 — Vertreter für Beteiligte bei gleichem Interesse

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 18, 66866, 67777, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Sind an einem Verwaltungsverfahren mehr als 50 Personen im gleichen Interesse beteiligt, ohne vertreten zu sein, so kann die Behörde sie auffordern, innerhalb einer angemessenen Frist einen gemeinsamen Vertreter zu bestellen, wenn sonst die ordnungsmäßige Durchführung des Verwaltungsverfahrens beeinträchtigt wäre. Kommen sie der Aufforderung nicht fristgemäß nach, so kann die Behörde von Amts wegen einen gemeinsamen Vertreter bestellen. Vertreter kann nur eine natürliche Person sein.</P><P>(2) Die Vertretungsmacht erlischt, sobald der Vertreter oder der Vertretene dies der Behörde schriftlich erklärt; der Vertreter kann eine solche Erklärung nur hinsichtlich aller Vertretenen abgeben. Gibt der Vertretene eine solche Erklärung ab, so soll er der Behörde zugleich mitteilen, ob er seine Eingabe aufrechterhält und ob er einen Bevollmächtigten bestellt hat.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 18 Abs. 1 Satz 1** (Aufforderung zur Bestellung eines gemeinsamen Vertreters bei mehr als 50 Beteiligten im gleichen Interesse). The condition words are the phrases of the slice quoted above (`mehr als 50 Personen im gleichen Interesse beteiligt`, `ohne vertreten zu sein`, `wenn sonst die ordnungsmäßige Durchführung des Verwaltungsverfahrens beeinträchtigt wäre`). The consequence (`kann die Behörde sie auffordern`) is not an input element.

Out of scope: Abs. 1 Satz 2 (Bestellung von Amts wegen), Abs. 1 Satz 3 (natürliche Person als Vertreter) and Abs. 2 (Erlöschen der Vertretungsmacht). They are not modelled in this cluster.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `persons_in_same_interest` (trigger) | ENUM (integer count, bounds 0 to 1000000) | `mehr als 50 Personen im gleichen Interesse beteiligt` | `personsInSameInterest` |
| `unrepresented` | BOOL | `ohne vertreten zu sein` | `unrepresented` |
| `impaired_without_representative` | BOOL | `wenn sonst die ordnungsmäßige Durchführung des Verwaltungsverfahrens beeinträchtigt wäre` | `impairedWithoutRepresentative` |

The count is a numeric statement of the slice (`mehr als 50`). The threshold 50 is taken from the slice, and the upper bound 1000000 is only a technical domain bound of the integer element, not a statutory value. The trigger is the comparison `persons_in_same_interest > 50`.

## Verdict rule

- **`Holds`:** more than 50 persons participate in the same interest, `unrepresented` holds and `impaired_without_representative` holds (`holds` = `all` of the trigger comparison and the two BOOL elements).
- **`Negated`:** the trigger holds but `unrepresented` or `impaired_without_representative` fails.
- **`Silent`:** 50 or fewer persons participate in the same interest. § 18 Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwvfgS18`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same procedure with all other conditions met gives `Holds` at 51 persons and `Silent` at 50 persons. Only `persons_in_same_interest` differs.
- `holds_requires_all_elements`: `Holds` forces more than 50 persons, `unrepresented` and `impaired_without_representative`.
- `silent_requires_threshold`: `Silent` is reached only when the count is 50 or fewer.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/behoerde.json` (Behörde) and `seats/beteiligte.json` (Beteiligte im gleichen Interesse). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (one failure and both failing), `Silent` at the threshold (50), `Silent` with no persons, and `Silent` below the threshold (49). The isolated flips from the `Holds` vector are the threshold case (trigger flip, Silent), the impairment flip and the representation flip (both Negated).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met by the input facts. It does not model how the number of persons or the representation status is established, whether the authority exercises its discretion to request a joint representative, or the procedural consequences of an appointment under Abs. 1 Satz 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
