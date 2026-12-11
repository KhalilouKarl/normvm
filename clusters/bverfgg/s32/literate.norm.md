# BVerfGG § 32 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bverfgg, § 32, 49150, 51041, 0cbb366d1d53f56d566ad5551b56d6acad2baea32d5a73996bece29b7667ec49) -->
```xml-slice
<Content><P>(1) Das Bundesverfassungsgericht kann im Streitfall einen Zustand durch einstweilige Anordnung vorläufig regeln, wenn dies zur Abwehr schwerer Nachteile, zur Verhinderung drohender Gewalt oder aus einem anderen wichtigen Grund zum gemeinen Wohl dringend geboten ist.</P><P>(2) Die einstweilige Anordnung kann ohne mündliche Verhandlung ergehen. Bei besonderer Dringlichkeit kann das Bundesverfassungsgericht davon absehen, den am Verfahren zur Hauptsache Beteiligten, zum Beitritt Berechtigten oder Äußerungsberechtigten Gelegenheit zur Stellungnahme zu geben.</P><P>(3) Wird die einstweilige Anordnung durch Beschluß erlassen oder abgelehnt, so kann Widerspruch erhoben werden. Das gilt nicht für den Beschwerdeführer im Verfahren der Verfassungsbeschwerde. Über den Widerspruch entscheidet das Bundesverfassungsgericht nach mündlicher Verhandlung. Diese muß binnen zwei Wochen nach dem Eingang der Begründung des Widerspruchs stattfinden.</P><P>(4) Der Widerspruch gegen die einstweilige Anordnung hat keine aufschiebende Wirkung. Das Bundesverfassungsgericht kann die Vollziehung der einstweiligen Anordnung aussetzen.</P><P>(5) Das Bundesverfassungsgericht kann die Entscheidung über die einstweilige Anordnung oder über den Widerspruch ohne Begründung bekanntgeben. In diesem Fall ist die Begründung den Beteiligten gesondert zu übermitteln.</P><P>(6) Die einstweilige Anordnung tritt nach sechs Monaten außer Kraft. Sie kann mit einer Mehrheit von zwei Dritteln der Stimmen wiederholt werden.</P><P>(7) Ist ein Senat nicht beschlußfähig, so kann die einstweilige Anordnung bei besonderer Dringlichkeit erlassen werden, wenn mindestens drei Richter anwesend sind und der Beschluß einstimmig gefaßt wird. Sie tritt nach einem Monat außer Kraft. Wird sie durch den Senat bestätigt, so tritt sie sechs Monate nach ihrem Erlaß außer Kraft.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 32 Abs. 1** only. Out of scope for this cluster: Abs. 2 (Verfahren ohne mündliche Verhandlung), Abs. 3 (Widerspruch), Abs. 4 (aufschiebende Wirkung), Abs. 5 (Bekanntgabe ohne Begründung), Abs. 6 (Geltungsdauer, Zwei-Drittel-Mehrheit) and Abs. 7 (Erlass ohne beschlussfähigen Senat).

The consequence of Abs. 1 ("einen Zustand … vorläufig regeln") is not an input. `Holds` means that the conditions below are all met.

| Element | Statutory words (Abs. 1, verbatim) | Kind | Lean field |
|---|---|---|---|
| `streitfall` (trigger, E1) | "im Streitfall" | BOOL | `streitfall` |
| `gefahrenlage` (E2) | "zur Abwehr schwerer Nachteile", "zur Verhinderung drohender Gewalt" or "aus einem anderen wichtigen Grund zum gemeinen Wohl" | BOOL | `gefahrenlage` |
| `dringend_geboten` (E3) | "dringend geboten ist" | BOOL | `dringendGeboten` |

The three alternatives of E2 are one BOOL element. Each alternative is listed in the seat questions, so that no statutory alternative is dropped.

No numeric threshold is stated in Abs. 1, so no integer element is used.

## Verdict rule

- **`Silent`:** `streitfall` is false. § 32 Abs. 1 is not engaged.
- **`Holds`:** `streitfall` is true, `gefahrenlage` is true and `dringend_geboten` is true.
- **`Negated`:** `streitfall` is true, and `gefahrenlage` or `dringend_geboten` is false.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `holds_witness`: Streitfall, Gefahrenlage and Dringlichkeit all present.
- `negated_witness`: Streitfall and Dringlichkeit present, no Gefahrenlage.
- `silent_witness`: no Streitfall.
- `boundary_witness`: flipping only E2 from true to false moves the verdict from Holds to Negated. Flipping only E1 moves it to Silent.
- `holds_requires_all_elements` and `silent_requires_no_streitfall` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats and test vectors

Two seats map the same three core fields: `seats/antragsteller.json` and `seats/antragsgegner.json`. `tests/mirror_cases.json` holds six fixtures: Holds (C1), Negated by missing E2 (C2), Negated by missing E3 (C3), Silent by missing E1 (C4), Negated with E2 and E3 both missing (C5), and Silent with all elements missing (C6).

## Scope limits

- Only the three conditions of Abs. 1 are modelled. The procedural rules of Abs. 2 to 7 are not.
- The verdict says nothing about whether a particular Anordnung is granted, rejected or sustained. Those decisions are made by the Bundesverfassungsgericht.
- Terms such as "schwere Nachteile", "drohende Gewalt" and "dringend geboten" are taken as Boolean inputs. The cluster does not decide how they are to be read in a given case.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
