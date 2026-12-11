# SGG § 144 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 144, 183656, 185209, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Die Berufung bedarf der Zulassung in dem Urteil des Sozialgerichts oder auf Beschwerde durch Beschluß des Landessozialgerichts, wenn der Wert des Beschwerdegegenstandes <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">bei einer Klage, die eine Geld-, Dienst- oder Sachleistung oder einen hierauf gerichteten Verwaltungsakt betrifft, 750 Euro oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">bei einer Erstattungsstreitigkeit zwischen juristischen Personen des öffentlichen Rechts oder Behörden 10.000 Euro</LA></DD></DL>nicht übersteigt. Das gilt nicht, wenn die Berufung wiederkehrende oder laufende Leistungen für mehr als ein Jahr betrifft.</P><P>(2) Die Berufung ist zuzulassen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Rechtssache grundsätzliche Bedeutung hat,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">das Urteil von einer Entscheidung des Landessozialgerichts, des Bundessozialgerichts, des Gemeinsamen Senats der obersten Gerichtshöfe des Bundes oder des Bundesverfassungsgerichts abweicht und auf dieser Abweichung beruht oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">ein der Beurteilung des Berufungsgerichts unterliegender Verfahrensmangel geltend gemacht wird und vorliegt, auf dem die Entscheidung beruhen kann.</LA></DD></DL></P><P>(3) Das Landessozialgericht ist an die Zulassung gebunden.</P><P>(4) Die Berufung ist ausgeschlossen, wenn es sich um die Kosten des Verfahrens handelt.</P></Content>
```

## Scope of this model

This cluster models **§ 144 Abs. 1 Satz 1** only: the Zulassungsbedürftigkeit of a Berufung against a Urteil des Sozialgerichts, depending on the Wert des Beschwerdegegenstandes (Nr. 1 and Nr. 2) and the exception sentence for recurring or ongoing benefits. Out of scope: Abs. 1 Halbsatz 2 for a Beschwerde against a Beschluss des Landessozialgerichts, Abs. 2 (grounds for leave), Abs. 3 (binding effect of the leave) and Abs. 4 (exclusion for costs of the proceedings). They are not encoded.

## Tatbestand → elements

| Element id | Statutory words (verbatim slice) | Kind |
|---|---|---|
| `sozialgericht_urteil` (trigger, E1) | „Die Berufung bedarf der Zulassung in dem Urteil des Sozialgerichts“ | BOOL |
| `geld_dienst_sach_klage` (E2, Nr. 1) | „bei einer Klage, die eine Geld-, Dienst- oder Sachleistung oder einen hierauf gerichteten Verwaltungsakt betrifft“ | BOOL |
| `erstattungsstreit_public` (E3, Nr. 2) | „bei einer Erstattungsstreitigkeit zwischen juristischen Personen des öffentlichen Rechts oder Behörden“ | BOOL |
| `beschwerde_cents` (E4) | „wenn der Wert des Beschwerdegegenstandes … 750 Euro … 10.000 Euro nicht übersteigt“ | EUR_CENTS, min 0, max 1000000000 |
| `wiederkehrend_ueber_ein_jahr` (E5, exception) | „Das gilt nicht, wenn die Berufung wiederkehrende oder laufende Leistungen für mehr als ein Jahr betrifft.“ | BOOL |

The statute's thresholds are encoded as integer literals in EUR cents: `750 Euro` as `{"int": 75000}` (Nr. 1) and `10.000 Euro` as `{"int": 1000000}` (Nr. 2). The comparison is `le` because the text says „nicht übersteigt“ (does not exceed). The `max` of 1000000000 cents is a technical domain bound of the input field, not a value from the statute.

## Verdict rule

- **Silent:** E1 fails. The appeal is not against a Urteil des Sozialgerichts, so § 144 Abs. 1 is not engaged.
- **Holds:** E1 holds, and either (E2 and E4 ≤ 75000 cents) or (E3 and E4 ≤ 1000000 cents), and E5 does not hold. The leave requirement applies.
- **Negated:** E1 holds but the Nr. 1 and Nr. 2 combinations are not met, or the exception E5 holds.

`holds` in the manifest: `all[sozialgericht_urteil, any[all[geld_dienst_sach_klage, le(beschwerde_cents, 75000)], all[erstattungsstreit_public, le(beschwerde_cents, 1000000)]], not(wiederkehrend_ueber_ein_jahr)]`.

## Verified witnesses

`core.lean`:
- `silent_witness`, `negated_witness`, `exception_negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: 75000 cents (Holds) versus 75001 cents (Negated), one cent apart, Nr. 1.
- `holds_requires_trigger_and_no_exception` as a general lemma.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

The Nr. 2 boundary (1000000 versus 1000001 cents) is covered in `tests/mirror_cases.json` (cases C4 and C5).

## Opposing seats

`seats/klaeger.json` (Klägerseite) and `seats/beklagter.json` (Beklagtenseite) map the same five core fields under different wording, so both seats cover exactly the elements declared in the manifest.

## Scope limits and open points

- The words „Klage“ and „Erstattungsstreitigkeit“ are taken as stated in the slice. The model does not decide how a particular claim is classified.
- Whether a benefit is „für mehr als ein Jahr“ is encoded as a Boolean, not as a day or month count, because the slice does not state a unit that maps to the integer kinds without adding a conversion.
- The Abs. 1 phrasing „auf Beschwerde durch Beschluß des Landessozialgerichts“ is out of scope (see above).

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
