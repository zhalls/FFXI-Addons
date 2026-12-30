-- One-way, non-destructive migration of settings for the renamed addon.
-- Run before registering stores, so defaults cannot hide a legacy file.
-- Existing destination files always win. Original files are never changed.
local M = {}
function M.run(v, reader)
    local fs = v.fs
    local base = v.paths.install .. '\\settings\\addons\\'
    local old, new = base .. 'fancytrusts_native', base .. 'veryfancytrusts'
    if not fs.exists(old) then return true, 0 end
    local function read(path)
        local f, why = io.open(path, 'rb')
        if not f then return nil, why end
        local data = f:read('*a'); f:close(); return data
    end
    reader = reader or read
    local copied = 0
    local function copy(rel, folder)
        local src, dst = old .. '\\' .. rel, new .. '\\' .. rel
        if not fs.exists(src) or fs.exists(dst) then return true end
        local text, why = reader(src)
        if not text then return nil, 'cannot read legacy ' .. rel .. ': ' .. tostring(why) end
        local data, decode_error = v.json.decode(text)
        if type(data) ~= 'table' then return nil, 'invalid legacy JSON ' .. rel .. ': ' .. tostring(decode_error) end
        if not fs.create_dir(folder) then return nil, 'cannot create destination folder for ' .. rel end
        -- Recheck after reading: never deliberately replace an existing destination.
        if fs.exists(dst) then return true end
        local ok, write_error = fs.write(dst, text)
        if not ok then return nil, 'cannot copy ' .. rel .. ': ' .. tostring(write_error) end
        copied = copied + 1
        return true
    end
    local ok, why = copy('settings.json', new)
    if not ok then return nil, why end
    local folders, list_error = fs.list(old, '', 'folders')
    if type(folders) ~= 'table' then return nil, 'cannot list legacy settings: ' .. tostring(list_error) end
    for _, name in ipairs(folders) do
        -- Same restricted character folder alphabet used by VanaCore settings.
        if type(name) == 'string' and name:match('^[%w_%-]+$') then
            local dir = new .. '\\' .. name
            for _, file in ipairs({'weapon_observations.json', 'settings.json'}) do
                ok, why = copy(name .. '\\' .. file, dir)
                if not ok then return nil, why end
            end
        end
    end
    return true, copied
end
return M
