# Oak's Spare Starter

Oak's Spare Starter lets you return to the last Poké Ball on Professor
Oak's table and take the starter that neither you nor your rival chose.

## What it does

- Finishes the normal starter selection and Oak's Lab rival battle first.
- Makes the one remaining Poké Ball claimable exactly once.
- Gives the Pokémon at level 5 through Gen1Recomp's normal gift flow, so it
  receives the correct OT, updates the Pokédex, and can be nicknamed.
- Requires an open party slot. If your party has six Pokémon, the ball stays
  on the table until you make room; it will not silently send the starter to
  a PC box.
- Supports Pokémon Red and Blue. Yellow uses a different Pikachu/Eevee lab
  sequence and is intentionally excluded.

The remaining starter follows the original game:

| You chose | Your rival took | You can return for |
| --- | --- | --- |
| Charmander | Squirtle | Bulbasaur |
| Squirtle | Bulbasaur | Charmander |
| Bulbasaur | Charmander | Squirtle |

## Install

1. Download `oak_spare_starter-0.1.1.zip`.
2. Open Gen1Recomp's mod manager.
3. Import the ZIP and enable **Oak's Spare Starter**.
4. Load Pokémon Red or Blue.

After the first rival battle in Oak's Lab, interact with the only Poké Ball
left on the table. Choose **YES** and, if your party has room, the Pokémon is
added immediately.

Version 0.1.1 is the one-time updater bootstrap release. After it is installed,
Gen1Recomp can check the public GitHub Releases feed and offer future updates
from inside the mod manager.

## Compatibility

This mod changes only the three starter-ball interactions in Oak's Lab. It
does not alter movement, cameras, battles, or the Voxel mods, so it can be
used alongside Voxel Run Bridge and the Dramatic Shape family.

It conflicts with `random_starters`, which changes which species the three
physical balls contain. Other mods that replace the same Oak's Lab starter
interactions may also take precedence according to mod priority.

Requires a Gen1Recomp build with Mod API 2 (`0.1.75` or newer; development
builds are also accepted).

## Save behavior

The claim is stored in this mod's private save data and the claimed ball is
also hidden through the game's persistent object state. Disabling the mod
does not remove a Pokémon already received.

## License

MIT. See [LICENSE](LICENSE).

## Remove

1. Open Gen1Recomp's **MODS** panel.
2. Select **Oak's Spare Starter**, use the **Delete** control, and confirm the
   removal.
3. Restart Gen1Recomp if requested.

Removing the mod stops its Oak's Lab interaction from loading. It does not
remove a Pokemon already received, roll back Pokedex progress, or erase the
mod's one-time claim marker from an existing save. Reinstalling the mod on
that save therefore does not grant a second spare starter.

## Platform and link play

The mod contains platform-neutral Lua and no native binaries, network code,
or filesystem access. Automated verification was performed on Windows with
the ROM-free Gen1Recomp `0.1.79` fixture and real API-2 loader. Manual smoke
testing has not yet been completed on Windows or any other platform, so this
repository does not claim a manually verified platform matrix.

This is a `content` profile mod and does not write to Pokemon, move, type,
status, move-effect, or link-field registries. It grants an otherwise normal
starter through the game's gift flow, so its expected `affects_link` value is
the profile default of `false`. A live two-player link session has not been
manually tested.

## Provenance and independence

`LICENSE` identifies Scott as the copyright holder. The package is an
independent Lua implementation built against Gen1Recomp's API-2 loader and
symbolic runtime identifiers. It bundles no source or assets from another
mod, no extracted game data, and no art, audio, or binary files. The current
workspace has no public repository or signed release history; those records
must exist before publication.

Independent mod-development studio. Not affiliated with or endorsed by
Nintendo, Creatures Inc., GAME FREAK inc., The Pokémon Company, BOIS CLUB
GAMES, or the Gen1Recomp project. “Gen1Recomp” and game titles are used only
to identify compatibility. All trademarks belong to their respective owners.

We never provide, host, sell, link to, request, accept, or process ROMs, BIOS
files, extracted caches, or game assets. Do not upload them. Customers obtain
Gen1Recomp only from its official GitHub and use their own lawfully obtained
supported game copy locally.

## Verification status

The current source passed 43 ROM-free unit checks and 24 real-loader
integration checks against Gen1Recomp `0.1.79`, plus the official strict
validator and no-ROM-content lint. See [TEST-REPORT.md](TEST-REPORT.md) for
the environment, commands, limitations, and open manual release gates. These
automated results are not a claim of manual in-game testing or public-release
approval.
