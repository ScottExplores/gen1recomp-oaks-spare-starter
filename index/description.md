# Oak's Spare Starter

Return to the final table ball after the normal starter choice and Oak's Lab
rival battle, then claim the level-5 starter that neither side selected. The
gift can be taken once and only when the party has an open slot.

> **Draft notice:** this listing has no public repository or release URL and
> has not completed manual in-game testing. It must not be submitted to the
> official index or presented as a released product in its current state.

## What it changes

- Adds one post-rival-battle interaction to each of the three starter balls.
- Uses Gen1Recomp's normal gift flow for OT, Pokedex, and nickname handling.
- Leaves the ball available when the party is full instead of sending the
  gift to a PC box.
- Stores a private one-time claim and persistently hides the collected ball.
- Supports Pokemon Red and Blue; Pokemon Yellow is intentionally excluded.

## Install and use

After a reviewed release exists:

1. Download `oak_spare_starter-0.1.1.zip` from that release's real repository.
2. In Gen1Recomp, open **MODS**, choose **Import mod .zip**, and select it.
3. Enable **Oak's Spare Starter** and load Pokemon Red or Blue.
4. After the Oak's Lab rival battle, interact with the one remaining table
   ball and choose **YES** with an open party slot.

## Remove

In Gen1Recomp's **MODS** panel, select the mod, use **Delete**, and confirm.
Removal does not revoke a Pokemon already received or clear the one-time claim
from an existing save.

## Compatibility

- Mod API 2; Gen1Recomp `0.0.0-dev || >=0.1.75 <2.0.0`.
- Red and Blue only.
- Declared conflict: `random_starters`.
- Other mods replacing the same Oak's Lab interactions may be priority-order
  dependent.
- `content` profile with expected `affects_link: false`: it grants an ordinary
  existing species and does not change link-relevant registries or battle
  rules. A live link session has not yet been manually tested.
- Platform-neutral Lua with automated Windows verification; no manually
  verified platform matrix yet.

## Verification and provenance

The source passed the official Gen1Recomp `0.1.79` strict validator and
no-ROM-content lint, 43 focused unit checks, and 24 real-loader gift-flow
integration checks against ROM-free fixtures. These results are not a claim
of manual in-game testing. See `TEST-REPORT.md` in the source package.

`LICENSE` identifies Scott as the copyright holder. The independently branded
package contains Lua and documentation only: no ROM, extracted cache, patch,
game asset, third-party mod source, art, audio, or native binary.

Independent mod-development studio. Not affiliated with or endorsed by
Nintendo, Creatures Inc., GAME FREAK inc., The Pokémon Company, BOIS CLUB
GAMES, or the Gen1Recomp project. “Gen1Recomp” and game titles are used only
to identify compatibility. All trademarks belong to their respective owners.

We never provide, host, sell, link to, request, accept, or process ROMs, BIOS
files, extracted caches, or game assets. Do not upload them. Customers obtain
Gen1Recomp only from its official GitHub and use their own lawfully obtained
supported game copy locally.

## Credits

- Original implementation and tests: Scott.
- Engine compatibility: Gen1Recomp Mod API 2.
- License: MIT.
