# Oak's Spare Starter 0.1.1 test report

**Automated review date:** 2026-08-13  
**Status:** automated gates passed; manual release approval remains open  
**Test content:** public engine source and ROM-free fixtures only

No ROM, BIOS, extracted cache, save, patch, or game asset was requested,
opened, copied, or used during this review.

## Reviewed environment

- Host: Windows.
- Gen1Recomp: official `v0.1.80` tag at commit
  `5fea0b05a4e9f892738fb8baebff218db551dbf1`.
- Modkit: `tools/modkit.py` version `1.0.0`, SHA-256
  `d4e4058efcd5cefcafaabce9001af3424a7f13b94191270e50aa264d3d427ad0`.
- Python: `3.12.10` embeddable runtime.
- Lua runtime: standalone LuaJIT `2.1.0-beta3`.
- Dataset: Gen1Recomp's ROM-free `fixture` base.

## Automated results

| Gate | Result | Evidence |
| --- | --- | --- |
| Strict loader validation | Pass | `ok oak_spare_starter valid` |
| ROM-content lint | Pass | `ok oak_spare_starter: no ROM-derived content` |
| Focused unit suite | Pass | 43/43 checks |
| Real API-2 loader and gift-flow integration | Pass | 24/24 checks |
| Archive structure | Pass | Manifest at ZIP root; six source/documentation files plus Modkit metadata |

The integration run emitted missing-glyph warnings from the intentionally
minimal ROM-free font fixture. The loader selected the mod, every assertion
passed, and no mod load error was reported.

The v0.1.1 package intentionally excludes tests, audit notes, and index drafts;
those remain available in the source repository.

## Behaviors covered

- The mod loads through the real API-2 loader with its declared permission.
- Yellow exits before registering Oak's Lab handlers.
- The normal interaction remains in control until both the starter choice and
  lab rival battle are complete.
- Charmander, Squirtle, and Bulbasaur choice-to-leftover mappings are correct.
- A mismatched visible ball cannot be awarded for a known choice.
- The imported-save fallback accepts only the single visible remaining ball.
- A six-member party cannot divert the gift to a PC box.
- A successful gift has the expected species, level, OT, Pokedex state,
  private claim marker, hidden object, nickname flow, and completion callback.
- A second interaction cannot duplicate the gift.
- Map entry repairs a stale visible ball when the private claim survives.

## Commands represented by this review

Run from the pinned Gen1Recomp checkout with an approved LuaJIT runtime:

```text
python tools/modkit.py validate <oak_spare_starter> --strict --base fixture
python tools/modkit.py lint <oak_spare_starter>
luajit <oak_spare_starter>/tests/main.lua
luajit <oak_spare_starter>/tests/integration.lua <directory-containing-the-mod>
SOURCE_DATE_EPOCH=<approved-epoch> python tools/modkit.py pack <oak_spare_starter> -o <candidate.zip> --base fixture
```

The portable LuaJIT and Python runtimes were temporary review tools, not
distributed dependencies of the mod.

## Open manual gates

These items were **not** performed and remain required before a public-release
or compatibility claim:

- launch and play on legally obtained Pokemon Red and Blue copies;
- fresh import, enable, disable, delete, reinstall, and restart behavior;
- claim, decline, full-party, nickname, save/reload, and duplicate-interaction
  paths in the rendered game;
- coexistence with agreed popular mods and an explicit `random_starters`
  conflict check;
- a live two-player link session;
- a platform matrix beyond the automated Windows host;
- legal/branding review, repository provenance, index submission, and final
  exact-hash human approval.

Passing automation does not waive any of these gates and is not evidence of a
manual in-game smoke test.
