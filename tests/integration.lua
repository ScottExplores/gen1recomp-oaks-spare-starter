-- Run from a Gen1Recomp checkout:
--   luajit <mod>/tests/integration.lua <directory-containing-the-mod>
package.path = "./?.lua;./?/init.lua;" .. package.path
if not _G.love then _G.love = require("tests.love_stub") end

local parent = assert(arg[1], "pass the directory containing oak_spare_starter")
local T = require("tests.modkit")
local fixture = require("tests.modkit.fixtures").fresh()
local Data = require("src.core.Data")
for key, value in pairs(fixture) do Data[key] = value end

local function copy(value)
  if type(value) ~= "table" then return value end
  local out = {}
  for key, child in pairs(value) do out[key] = copy(child) end
  return out
end

local function addSpecies(id, fixtureId, name)
  local def = copy(Data.pokemon[fixtureId])
  def.id, def.name = id, name
  Data.pokemon[id] = def
end

-- Add just the public ids this transaction touches to the ROM-free fixture.
-- Their stats/moves are irrelevant to the assertions; Pokemon.new still
-- executes the real creation path against complete fixture definitions.
addSpecies("CHARMANDER", "FIXMON_B", "CHARMANDER")
addSpecies("SQUIRTLE", "FIXMON_C", "SQUIRTLE")
addSpecies("RATTATA", "FIXMON_A", "RATTATA")
Data.maps.OAKS_LAB = copy(Data.maps.FIX_TOWN)
Data.maps.OAKS_LAB.id = "OAKS_LAB"
Data.maps.OAKS_LAB.label = "OaksLab"
Data.maps.OAKS_LAB.objects = {}
Data.text._OaksLabReceivedMonText = "You received\n{RAM}!"

local Font = require("src.render.Font")
local MapScripts = require("src.script.MapScripts")
require("data.scripts.init")
Font.load(Data)

local run = T.sdk.loadMod("oak_spare_starter", {
  data = Data,
  root = parent,
  generation = 1,
})
T.eq(#run.errors, 0, "loads through the real API-2 loader")
T.check(run.mod ~= nil, "the loader selected Oak's Spare Starter")

local Game = require("src.core.Game")
local Input = require("src.core.Input")
local StateStack = require("src.core.StateStack")
local SaveData = require("src.core.SaveData")
local ScriptRunner = require("src.script.ScriptRunner")
local Pokemon = require("src.pokemon.Pokemon")

Game.data = Data
Game.input = Input
Input:init()
Game.stack = StateStack

local function resetSave()
  StateStack:init()
  Game.save = SaveData.newGame({ version = "red" })
  Game.save.flags.EVENT_GOT_STARTER = true
  Game.save.flags.EVENT_BATTLED_RIVAL_IN_OAKS_LAB = true
  Game.save.flags.EVENT_CHOSE_SQUIRTLE = true
  Game.save.party[1] = Pokemon.new(Data, "SQUIRTLE", 5)
  Game.save.objectToggles = {
    OAKS_LAB = {
      OAKSLAB_CHARMANDER_POKE_BALL = true,
      OAKSLAB_SQUIRTLE_POKE_BALL = false,
      OAKSLAB_BULBASAUR_POKE_BALL = false,
    },
  }
end

local function newOverworld()
  local oak = { facing = "up" }
  local ow = {
    map = { id = "OAKS_LAB", def = Data.maps.OAKS_LAB },
    player = { facing = "up" },
    npcs = {},
    entities = {},
    npcPool = {},
  }
  function ow:npcByIndex(index)
    if index == 5 then return oak end
  end
  ow.runner = ScriptRunner.new(Game, ow)
  return ow, oak
end

local function drive(runner)
  local guard = 0
  while runner:isRunning() and guard < 5000 do
    guard = guard + 1
    Input.pressed = { a = true }
    StateStack:update(1 / 60)
    runner:update()
  end
  Input.pressed = {}
  T.check(guard < 5000, "script/UI transaction completed")
end

local function interact()
  local handler = MapScripts.talkScript(
    "OAKS_LAB", "TEXT_OAKSLAB_CHARMANDER_POKE_BALL")
  T.check(type(handler) == "function", "mod talk handler wins the ball key")
  local ow, oak = newOverworld()
  local done = 0
  handler(Game, ow, { facing = "left" }, function() done = done + 1 end)
  drive(ow.runner)
  T.eq(done, 1, "talk completion callback fires exactly once")
  return oak
end

-- Full end-to-end gift: YES is selected and the nickname screen is driven.
resetSave()
local oak = interact()
T.eq(#Game.save.party, 2, "spare starter joins the party")
local gift = Game.save.party[2]
T.eq(gift.species, "CHARMANDER", "the physical leftover ball gives Charmander")
T.eq(gift.level, 5, "spare starter is level 5")
T.eq(gift.ot, Game.save.player.name, "normal gift flow stamps the player OT")
T.check(Game.save.pokedex.seen.CHARMANDER, "normal gift flow marks Pokédex seen")
T.check(Game.save.pokedex.owned.CHARMANDER, "normal gift flow marks Pokédex owned")
T.check(Game.save.modData.oak_spare_starter.claimed,
  "private one-shot state is persisted")
T.eq(Game.save.objectToggles.OAKS_LAB.OAKSLAB_CHARMANDER_POKE_BALL, false,
  "claimed physical ball is persistently hidden")
T.eq(oak.facing, "down", "Oak faces the table interaction")

-- Calling the handler again manually cannot duplicate the gift.
interact()
T.eq(#Game.save.party, 2, "claimed state blocks a duplicate gift")

-- With six members, the handler only displays the make-room message.
resetSave()
for i = 2, 6 do
  Game.save.party[i] = Pokemon.new(Data, "RATTATA", 3)
end
interact()
T.eq(#Game.save.party, 6, "full party remains unchanged")
T.check(not (Game.save.modData.oak_spare_starter
  and Game.save.modData.oak_spare_starter.claimed),
  "full party does not consume the one-shot claim")
T.eq(Game.save.objectToggles.OAKS_LAB.OAKSLAB_CHARMANDER_POKE_BALL, true,
  "full party leaves the ball available")

run.release()
T.finish("oak_spare_starter integration")
