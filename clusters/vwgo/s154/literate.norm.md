# VwGO § 154 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 154, 208330, 209050, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Der unterliegende Teil trägt die Kosten des Verfahrens.</P><P>(2) Die Kosten eines ohne Erfolg eingelegten Rechtsmittels fallen demjenigen zur Last, der das Rechtsmittel eingelegt hat.</P><P>(3) Dem Beigeladenen können Kosten nur auferlegt werden, wenn er Anträge gestellt oder Rechtsmittel eingelegt hat; § 155 Abs. 4 bleibt unberührt.</P><P>(4) Die Kosten des erfolgreichen Wiederaufnahmeverfahrens können der Staatskasse auferlegt werden, soweit sie nicht durch das Verschulden eines Beteiligten entstanden sind.</P><P>(5) Soweit der Antragsteller allein auf Grund von § 80c Absatz 2 unterliegt, fallen die Gerichtskosten dem obsiegenden Teil zur Last. Absatz 3 bleibt unberührt.</P></Content>
```

## Modelled Subsection

Modelled: **§ 154 Abs. 2 Satz 1** (Kosten eines ohne Erfolg eingelegten Rechtsmittels fallen demjenigen zur Last, der das Rechtsmittel eingelegt hat). Out of scope: Abs. 1 (Kostentragung des unterliegenden Teils), Abs. 3 (Beigeladene), Abs. 4 (Wiederaufnahmeverfahren, Staatskasse) and Abs. 5 (Antragsteller nach § 80c Abs. 2). The cross-reference to § 155 Abs. 4 in Abs. 3 is not modelled.

## Tatbestand → elements

| Element | Statutory words (Abs. 2) | Lean field | Role |
|---|---|---|---|
| `rechtsmittel_eingelegt` | "eingelegten Rechtsmittels" (a filed appeal) | `rechtsmittelEingelegt` | trigger |
| `ohne_erfolg` | "ohne Erfolg eingelegten" (filed without success) | `ohneErfolg` | required |

Element kinds: both are BOOL. The text states no numeric threshold, so no integer element is declared.

The cost allocation in Abs. 2 ("fallen demjenigen zur Last, der das Rechtsmittel eingelegt hat", the costs fall on the one who filed the appeal) is the legal consequence of the rule and not a condition that is checked. It is therefore not an element. Holds means that this consequence applies: the appeal was filed and it was unsuccessful, so the costs fall on its filer.

## Verdict Rule

- **`Silent`:** `rechtsmittel_eingelegt` is false. No appeal is filed, so § 154 Abs. 2 is not engaged.
- **`Holds`:** `rechtsmittel_eingelegt` and `ohne_erfolg` both hold. In plain words, the cost consequence of Abs. 2 applies: the costs of the unsuccessful appeal fall on the party that filed it.
- **`Negated`:** the trigger holds, but `ohne_erfolg` fails, so the cost consequence does not apply.

The kernel (`eval_tatbestand_v1`) and `export.lean` `evalVerdict` implement this rule with the same argument order as `elements`.

## Verified Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no appeal filed.
- `negated_witness`: a successful appeal (`ohne_erfolg` false).
- `holds_witness`: an unsuccessful appeal, so the costs fall on its filer.
- `boundary_witness`: the two inputs differ only in `ohne_erfolg`; the verdict moves from Negated to Holds.
- `holds_requires_all_elements` and `silent_requires_no_appeal` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing Seats and Mirror Cases

Two seats project onto the same two core fields: `seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter). Both use the same element ids under party-specific wording. `tests/mirror_cases.json` holds six fixtures covering all four input combinations of the two elements, with the boundary pairs of `ohne_erfolg` for Holds and Negated, and Silent when the trigger is absent.

## Scope Limits

- Only the three Abs. 2 elements are inputs. Whether an appeal counts as "ohne Erfolg" (for example in partial success) is taken as a Boolean input and not decided by this cluster.
- The cluster does not compute any cost amount, fee or Streitwert.
- The verdict describes only whether the Abs. 2 allocation condition is met on the given inputs.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
