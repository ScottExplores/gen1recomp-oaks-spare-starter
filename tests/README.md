# Tests

Run `tests/main.lua` with LuaJIT from the mod directory. The test uses small
fakes for the Mod API and map-script dispatcher, then drives every Red/Blue
starter mapping plus vanilla delegation, party-full behavior, persistence,
and on-enter object repair.

`tests/integration.lua` runs from a Gen1Recomp checkout and accepts the parent
directory containing this mod as its first argument. It loads the mod through
the real API-2 loader, drives the actual ScriptRunner/UI gift transaction, and
checks party, Pokédex, OT, private save state, and the persistent object toggle.
