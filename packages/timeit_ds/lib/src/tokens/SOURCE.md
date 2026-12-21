# Foundations token source

| | |
| --- | --- |
| Figma | [TimeIt - Design System - Foundations](https://www.figma.com/design/jr4P6fM9lFaP3hBpxiA2sL) |
| File key | `jr4P6fM9lFaP3hBpxiA2sL` |
| Config | `tokens.config.json` (package root) |
| DTCG dump (canonical) | `figma/foundations.tokens.json` |
| Monitor discovery copy | `../../../src/tokens/foundations.tokens.json` (Console Monitor only indexes `src/tokens/*.tokens.json`) |

## Figma-only Semantic colors (not coded)

These live in Foundations `2 · Semantic / Color` so Product can share one Light/Dark switcher. They are **library chrome for Figma files only** — never add them to Dart (`color_semantic.dart` / primitives). Descriptions in Figma start with `[figma-only]`. Listed in `ds.profile.json` → `tokens.figmaOnly`.

| Token | Light | Dark | Use |
| --- | --- | --- | --- |
| `color/stage-canvas` | `#C7C3BB` | `#1E1E1E` | Product page scaffold (optional) |
| `color/stage-section` | `#E0DED7` | `#383839` | Product section fills |

Keep them in the DTCG dump (so Monitor does not report `untracked-variable`). Do **not** mirror them into Flutter token modules, and do not treat “no Dart binding” as drift.

## Keep dumps current (required)

After **any** Foundations variable change or library publish:

1. Desktop Bridge open on Foundations.
2. `figma_export_tokens` with `strategy: "replace"` → `lib/src/tokens/figma/foundations.tokens.json` (or zero-arg if config resolves).
3. `npm run sync:tokens` from `packages/timeit_ds` — mirrors canonical → Monitor path and sanity-checks link tokens.
4. Diff Dart modules (`color_primitive.dart` / `color_semantic.dart`) against resolved values when colors moved — **skip** names in `tokens.figmaOnly`.

**Check!** must do steps 2–3 before finishing Figma lanes. Skipping this is what produced Monitor `untracked-variable` for `color/accent/link` and `color/link`.

```bash
cd packages/timeit_ds
npm run sync:tokens
```
