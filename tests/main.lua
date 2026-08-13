local failures = 0
local checks = 0

local function check(value, message)
  checks = checks + 1
  if not value then
    failures = failures + 1
    io.stderr:write("FAIL: " .. message .. "\n")
  end
end

local function equal(actual, expected, message)
  check(actual == expected, message .. " (expected " .. tostring(expected)
    .. ", got " .. tostring(actual) .. ")")
end

local baseTalk = {}
local namedScripts = {}
local namedSources = {}

package.preload["src.script.MapScripts"] = function()
  return {
    baseTalk = function(_, text) return baseTalk[text] end,
    namedScript = function(_, name) return namedScripts[name] end,
    namedSource = function(_, name) return namedSources[name] end,
  }
end

local hidden = {}
package.preload["src.script.Commands"] = function()
  return {
    hide_object = function(_, map, object)
      hidden[#hidden + 1] = { map, object }
    end,
  }
end

package.preload["src.pokemon.Party"] = function()
  return { MAX = 6 }
end

local yellow = false
package.preload["src.core.GameVersion"] = function()
  return { isYellow = function() return yellow end }
end

local contribution
local mod
mod = {
  id = "oak_spare_starter",
  content = {
    map_scripts = {
      register = function(_, map, value)
        equal(map, "OAKS_LAB", "registers Oak's Lab contribution")
        contribution = value
        namedScripts = value.scripts
        for name in pairs(namedScripts) do
          namedSources[name] = { modId = mod.id, mapId = map, hook = name,
            strict = true }
        end
      end,
    },
  },
}

local entry = assert(loadfile("main.lua"))()
entry(mod)

check(type(contribution) == "table", "entry registers a contribution")
equal(contribution.priority, 200, "uses explicit script priority")

do
  yellow = true
  local registered = false
  entry({
    id = "oak_spare_starter",
    content = { map_scripts = { register = function() registered = true end } },
  })
  check(not registered, "runtime guard leaves Yellow's lab untouched")
  yellow = false
end

local specs = {
  {
    species = "CHARMANDER",
    text = "TEXT_OAKSLAB_CHARMANDER_POKE_BALL",
    object = "OAKSLAB_CHARMANDER_POKE_BALL",
    choice = "EVENT_CHOSE_SQUIRTLE",
    script = "oak_spare_starter_claim_charmander",
  },
  {
    species = "SQUIRTLE",
    text = "TEXT_OAKSLAB_SQUIRTLE_POKE_BALL",
    object = "OAKSLAB_SQUIRTLE_POKE_BALL",
    choice = "EVENT_CHOSE_BULBASAUR",
    script = "oak_spare_starter_claim_squirtle",
  },
  {
    species = "BULBASAUR",
    text = "TEXT_OAKSLAB_BULBASAUR_POKE_BALL",
    object = "OAKSLAB_BULBASAUR_POKE_BALL",
    choice = "EVENT_CHOSE_CHARMANDER",
    script = "oak_spare_starter_claim_bulbasaur",
  },
}

for _, spec in ipairs(specs) do
  baseTalk[spec.text] = { { "show_text", "BASE:" .. spec.species } }
  check(type(contribution.talk[spec.text]) == "function",
    "registers " .. spec.species .. " ball handler")
  check(type(contribution.scripts[spec.script]) == "table",
    "registers validated " .. spec.species .. " claim rows")
end

local function visibleToggles(visibleObject)
  local lab = {}
  for _, spec in ipairs(specs) do
    lab[spec.object] = spec.object == visibleObject and true or false
  end
  return { OAKS_LAB = lab }
end

local function invoke(spec, options)
  options = options or {}
  local runs = {}
  local doneCount = 0
  local save = {
    flags = options.flags or {},
    party = options.party or { { species = "PIKACHU" } },
    objectToggles = options.objectToggles or visibleToggles(spec.object),
    modData = options.modData or {},
  }
  local game = { save = save }
  local overworld = {
    runner = {
      run = function(_, rows, extra)
        runs[#runs + 1] = { rows = rows, extra = extra }
      end,
    },
  }
  contribution.talk[spec.text](game, overworld, { id = "ball" }, function()
    doneCount = doneCount + 1
  end)
  return runs, save, function() return doneCount end
end

local function findRow(rows, command)
  for _, row in ipairs(rows) do
    if row[1] == command then return row end
  end
end

-- Before the story sequence is complete, the exact vanilla row table is run.
do
  local runs = invoke(specs[1], { flags = {} })
  equal(#runs, 1, "pre-starter interaction runs one script")
  check(runs[1].rows == baseTalk[specs[1].text],
    "pre-starter interaction delegates to vanilla rows")
  check(runs[1].extra.source == nil,
    "vanilla delegation is not attributed to the mod")
end

do
  local runs = invoke(specs[1], {
    flags = { EVENT_GOT_STARTER = true, EVENT_CHOSE_SQUIRTLE = true },
  })
  check(runs[1].rows == baseTalk[specs[1].text],
    "ball stays vanilla until the lab rival battle ends")
end

-- Drive all three canonical choice-to-leftover mappings.
for _, spec in ipairs(specs) do
  local runs = invoke(spec, {
    flags = {
      EVENT_GOT_STARTER = true,
      EVENT_BATTLED_RIVAL_IN_OAKS_LAB = true,
      [spec.choice] = true,
    },
  })
  equal(#runs, 1, spec.species .. " starts one claim script")
  check(runs[1].rows == contribution.scripts[spec.script],
    spec.species .. " uses its registered named script")
  equal(runs[1].extra.source.modId, mod.id,
    spec.species .. " claim has private-save attribution")

  local give = findRow(runs[1].rows, "give_pokemon")
  equal(give and give[2], spec.species, spec.species .. " gift species")
  equal(give and give[3], 5, spec.species .. " gift level")
  local setField = findRow(runs[1].rows, "set_field")
  equal(setField and setField[2], "mod:claimed",
    spec.species .. " stores private one-shot state")
  local hide = findRow(runs[1].rows, "hide_object")
  equal(hide and hide[3], spec.object,
    spec.species .. " hides the interacted ball")
end

-- A different visible/configured ball cannot be awarded for a known choice.
do
  local runs = invoke(specs[2], {
    flags = {
      EVENT_GOT_STARTER = true,
      EVENT_BATTLED_RIVAL_IN_OAKS_LAB = true,
      EVENT_CHOSE_SQUIRTLE = true,
    },
  })
  check(runs[1].rows == baseTalk[specs[2].text],
    "known choice rejects a mismatched leftover ball")
end

-- Cartridge-import fallback: no recomp choice flag, but exactly one ball is visible.
do
  local runs = invoke(specs[3], {
    flags = {
      EVENT_GOT_STARTER = true,
      EVENT_BATTLED_RIVAL_IN_OAKS_LAB = true,
    },
  })
  check(runs[1].rows == contribution.scripts[specs[3].script],
    "object toggles identify an imported save's leftover ball")
end

-- Six party members must never enter give_pokemon (which would use the PC).
do
  local party = {}
  for i = 1, 6 do party[i] = { species = "MON" .. i } end
  local runs = invoke(specs[1], {
    party = party,
    flags = {
      EVENT_GOT_STARTER = true,
      EVENT_BATTLED_RIVAL_IN_OAKS_LAB = true,
      EVENT_CHOSE_SQUIRTLE = true,
    },
  })
  check(runs[1].rows == contribution.scripts.oak_spare_starter_party_full,
    "full party runs the make-room message")
  check(findRow(runs[1].rows, "give_pokemon") == nil,
    "full-party path cannot send the starter to a PC box")
end

-- Claimed private state blocks a duplicate and uses the harmless base text.
do
  local runs = invoke(specs[1], {
    modData = { oak_spare_starter = { claimed = true } },
    flags = {
      EVENT_GOT_STARTER = true,
      EVENT_BATTLED_RIVAL_IN_OAKS_LAB = true,
      EVENT_CHOSE_SQUIRTLE = true,
    },
  })
  check(runs[1].rows == baseTalk[specs[1].text],
    "claimed state cannot award a duplicate")
end

-- onEnter repairs a stale visible leftover when private claim state survived.
do
  hidden = {}
  local save = {
    flags = {
      EVENT_GOT_STARTER = true,
      EVENT_BATTLED_RIVAL_IN_OAKS_LAB = true,
      EVENT_CHOSE_CHARMANDER = true,
    },
    objectToggles = visibleToggles("OAKSLAB_BULBASAUR_POKE_BALL"),
    modData = { oak_spare_starter = { claimed = true } },
  }
  contribution.onEnter({ save = save }, {})
  equal(#hidden, 1, "onEnter repairs one stale ball")
  equal(hidden[1][1], "OAKS_LAB", "repair targets Oak's Lab")
  equal(hidden[1][2], "OAKSLAB_BULBASAUR_POKE_BALL",
    "repair hides the correct leftover")
end

if failures > 0 then
  io.stderr:write(string.format("%d/%d checks failed\n", failures, checks))
  os.exit(1)
end

print(string.format("ok - %d checks", checks))
