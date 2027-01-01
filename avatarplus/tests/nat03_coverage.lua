-- NAT-03E: read-only API Explorer diagnostic, generated from SMNBar palettes.
-- No addon changes or gameplay conditions required. Paste the entire script.
local definitions = {
    { "aerial armor", 1 },
    { "aero", 4 },
    { "apogee", 1 },
    { "assault", 1 },
    { "astral conduit", 1 },
    { "astral flow", 1 },
    { "avatar's favor", 1 },
    { "axe kick", 1 },
    { "barracuda dive", 1 },
    { "bitter elegy", 1 },
    { "blindside", 1 },
    { "blizzard", 4 },
    { "burning strike", 1 },
    { "camisado", 1 },
    { "chaotic strike", 1 },
    { "chinook", 1 },
    { "claw", 1 },
    { "conflag strike", 1 },
    { "convert", 1 },
    { "crag throw", 1 },
    { "crescent fang", 1 },
    { "crimson howl", 1 },
    { "crystal blessing", 1 },
    { "diamond storm", 1 },
    { "double punch", 1 },
    { "double slap", 1 },
    { "dream shroud", 1 },
    { "earthen armor", 1 },
    { "earthen ward", 1 },
    { "eclipse bite", 1 },
    { "ecliptic growl", 1 },
    { "ecliptic howl", 1 },
    { "eerie eye", 1 },
    { "elemental siphon", 1 },
    { "fire", 4 },
    { "flaming crush", 1 },
    { "fleet wind", 1 },
    { "frost armor", 1 },
    { "geocrush", 1 },
    { "glittering ruby", 1 },
    { "grand fall", 1 },
    { "hastega", 2 },
    { "healing ruby", 2 },
    { "heavenly strike", 1 },
    { "heavenward howl", 1 },
    { "holy mist", 1 },
    { "hysteric assault", 1 },
    { "impact", 1 },
    { "inferno howl", 1 },
    { "katabatic blades", 1 },
    { "level ? holy", 1 },
    { "lightning armor", 1 },
    { "lunar bay", 1 },
    { "lunar cry", 1 },
    { "lunar roar", 1 },
    { "lunatic voice", 1 },
    { "mana cede", 1 },
    { "megalith throw", 1 },
    { "meteor strike", 1 },
    { "meteorite", 1 },
    { "mewing lullaby", 1 },
    { "moonlit charge", 1 },
    { "mountain buster", 1 },
    { "nether blast", 1 },
    { "night terror", 1 },
    { "nightmare", 1 },
    { "noctoshield", 1 },
    { "pacifying ruby", 1 },
    { "pavor nocturnus", 1 },
    { "poison nails", 1 },
    { "predator claws", 1 },
    { "punch", 1 },
    { "raise", 2 },
    { "regal gash", 1 },
    { "regal scratch", 1 },
    { "release", 1 },
    { "reraise", 2 },
    { "retreat", 1 },
    { "rock buster", 1 },
    { "rolling thunder", 1 },
    { "roundhouse", 1 },
    { "rush", 1 },
    { "shining ruby", 1 },
    { "shock squall", 1 },
    { "shock strike", 1 },
    { "sleepga", 1 },
    { "slowga", 1 },
    { "somnolence", 1 },
    { "sonic buffet", 1 },
    { "soothing current", 1 },
    { "soothing ruby", 1 },
    { "spinning dive", 1 },
    { "spring water", 1 },
    { "stone", 4 },
    { "tail whip", 1 },
    { "thunder", 4 },
    { "thunderspark", 1 },
    { "thunderstorm", 1 },
    { "tidal roar", 1 },
    { "tornado", 2 },
    { "ultimate terror", 1 },
    { "volt strike", 1 },
    { "water", 4 },
    { "welt", 1 },
    { "whispering wind", 1 },
    { "wind blade", 1 },
    { "wind's blessing", 1 },
}
local suffix = { '', ' ii', ' iii', ' iv', ' v', ' vi' }
local result = {
    diagnostic = 'NAT-03E',
    vanacore = vana.version,
    definitions = #definitions,
    unique_candidates = 0,
    found = 0,
    missing = 0,
    missing_ranks = {},
    unresolved_definitions = {},
    incomplete_metadata = {},
    name_mismatches = {},
}
local seen = {}
for _, definition in ipairs(definitions) do
    local base, ranks = definition[1], definition[2]
    local any = false
    for rank = 1, ranks do
        local name = base .. suffix[rank]
        local entry = seen[name]
        if not entry then
            local id = vana.gamedata.find('abilities', name)
            local r = id and vana.gamedata.abilities[id]
            entry = { found = r ~= nil and r ~= false }
            seen[name] = entry
            result.unique_candidates = result.unique_candidates + 1
            if entry.found then
                result.found = result.found + 1
                if type(r.name) ~= 'string' or r.name == ''
                    or type(r.description) ~= 'string'
                    or r.description == '' then
                    result.incomplete_metadata[name] = {
                        id = id, name = tostring(r.name),
                        description_type = type(r.description),
                    }
                end
                if type(r.name) == 'string' and r.name:lower() ~= name:lower() then
                    result.name_mismatches[name] = r.name
                end
            else
                result.missing = result.missing + 1
                result.missing_ranks[#result.missing_ranks + 1] = name
            end
        end
        any = any or entry.found
    end
    if not any then
        result.unresolved_definitions[#result.unresolved_definitions + 1] = base
    end
end
table.sort(result.missing_ranks)
table.sort(result.unresolved_definitions)
return result
