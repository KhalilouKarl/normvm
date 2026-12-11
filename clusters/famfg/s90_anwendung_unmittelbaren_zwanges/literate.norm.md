# FamFG § 90 — Anwendung unmittelbaren Zwanges

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(famfg, § 90, 226997, 227856, 8a2a16710fb9b6344017f3c522dc2177fee6ab81c762812dbd72342ace9136ac) -->
```xml-slice
<Content><P>(1) Das Gericht kann durch ausdrücklichen Beschluss zur Vollstreckung unmittelbaren Zwang anordnen, wenn <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>die Festsetzung von Ordnungsmitteln erfolglos geblieben ist;</LA></DD><DT>2.</DT><DD Font="normal"><LA>die Festsetzung von Ordnungsmitteln keinen Erfolg verspricht;</LA></DD><DT>3.</DT><DD Font="normal"><LA>eine alsbaldige Vollstreckung der Entscheidung unbedingt geboten ist.</LA></DD></DL></P><P>(2) Anwendung unmittelbaren Zwanges gegen ein Kind darf nicht zugelassen werden, wenn das Kind herausgegeben werden soll, um das Umgangsrecht auszuüben. Im Übrigen darf unmittelbarer Zwang gegen ein Kind nur zugelassen werden, wenn dies unter Berücksichtigung des Kindeswohls gerechtfertigt ist und eine Durchsetzung der Verpflichtung mit milderen Mitteln nicht möglich ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 90 Abs. 2 Satz 2** (`Im Übrigen darf unmittelbarer Zwang gegen ein Kind nur zugelassen werden, wenn dies unter Berücksichtigung des Kindeswohls gerechtfertigt ist und eine Durchsetzung der Verpflichtung mit milderen Mitteln nicht möglich ist.`). The Satz 1 prohibition of Abs. 2 (`Anwendung unmittelbaren Zwanges gegen ein Kind darf nicht zugelassen werden, wenn das Kind herausgegeben werden soll, um das Umgangsrecht auszuüben.`) enters only as the exclusion that `Im Übrigen` refers to (element `umgangsrecht_herausgabe`).

Out of scope: Abs. 1 (the Ordnungsmittel alternatives of `Festsetzung von Ordnungsmitteln erfolglos`, `keinen Erfolg verspricht` and `alsbaldige Vollstreckung ... unbedingt geboten`), the form requirement `durch ausdrücklichen Beschluss`, and the content of the Umgangsrecht itself.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `child_coercion` (trigger) | BOOL | `unmittelbarer Zwang gegen ein Kind` (Abs. 2 Satz 2, the scope of the rule) | `childCoercion` |
| `umgangsrecht_herausgabe` | BOOL | `wenn das Kind herausgegeben werden soll, um das Umgangsrecht auszuüben` (Abs. 2 Satz 1, excluded by `Im Übrigen`) | `umgangsrechtHerausgabe` |
| `kindeswohl_gerechtfertigt` | BOOL | `wenn dies unter Berücksichtigung des Kindeswohls gerechtfertigt ist` | `kindeswohlGerechtfertigt` |
| `milder_mittel_unmoeglich` | BOOL | `eine Durchsetzung der Verpflichtung mit milderen Mitteln nicht möglich ist` | `milderMittelUnmoeglich` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (`zugelassen werden`) is not an input element. `Holds` means that the conditions of Abs. 2 Satz 2 are met and the Satz 1 exclusion does not apply.

## Verdict rule

- **`Holds`:** `child_coercion` holds, `umgangsrecht_herausgabe` does not hold, and `kindeswohl_gerechtfertigt` and `milder_mittel_unmoeglich` both hold (`holds` = `all` of the trigger, `not` of the Satz 1 exclusion, and the two Satz 2 conditions).
- **`Negated`:** the trigger holds but the Satz 1 exclusion applies or at least one Satz 2 condition fails.
- **`Silent`:** the trigger fails. No coercion is applied against a child, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.FamfgS90`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same coercion against a child with both Satz 2 conditions met, `Holds`, versus the same case where the child is to be handed over to exercise the Umgangsrecht, `Negated`. Only `umgangsrecht_herausgabe` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the absence of the Satz 1 exclusion and both Satz 2 conditions.
- `silent_requires_no_child`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/antragsteller.json` (Antragsteller) and `seats/antragsgegner.json` (Antragsgegner). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (both Satz 2 conditions failing), `Silent` (no child, all false), a trigger flip from the `Holds` vector (`Silent`), and one isolated flip for each of the remaining three elements from the `Holds` vector (`Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 Satz 2 are met in the input facts, with the Satz 1 exclusion taken into account. It does not model Abs. 1, how the facts are established, the reasons for a decision, or the procedural consequences of an order under this section.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
