# Differences from unmodified Pokemon Red and Blue

Oak's Spare Starter is a deliberate gameplay addition. It does not attempt to
reproduce an inaccessible original feature.

## The remaining starter can be claimed

After the normal starter choice and Oak's Lab rival battle are complete, the
one remaining table ball can be interacted with again. It offers the starter
that neither the player nor the rival selected:

- choosing Charmander leaves Bulbasaur;
- choosing Squirtle leaves Charmander;
- choosing Bulbasaur leaves Squirtle.

Accepting gives the species at level 5 through Gen1Recomp's normal gift flow,
including OT, Pokedex, and nickname handling. The unmodified game never lets
the player take this remaining starter.

## A full party leaves the gift unclaimed

Gen1Recomp's general gift command may place a Pokemon in a PC box when the
party is full. This mod intentionally uses a stricter rule: with six party
members, it shows a make-room message and leaves the ball available. The gift
can be claimed later after a party slot is opened.

## The claim is persistent and one-time

Successful collection records a private `claimed` value and hides the
physical ball through persistent object state. Disabling or removing the mod
does not remove a received Pokemon or roll back Pokedex progress. Reinstalling
on the same save does not create a second claim.

## Compatibility boundaries

- Pokemon Yellow is intentionally excluded because its Pikachu/Eevee lab
  sequence does not use the same three-ball flow.
- `random_starters` is a declared conflict because it changes the species
  represented by the same physical balls.
- Another mod that replaces the same three Oak's Lab talk interactions may
  win or lose according to mod priority; no universal merge is promised.
- No movement, camera, battle rule, species definition, move definition, or
  link-play registry is changed.

## Verification boundary

Automated ROM-free checks cover all three starter mappings, pre-battle
delegation, full-party refusal, duplicate prevention, persistent repair, and
the real API-2 gift transaction. Manual Red/Blue play, uninstall/reinstall,
cross-mod, platform, and two-player link smoke tests remain release gates and
must not be inferred from the automated results.
