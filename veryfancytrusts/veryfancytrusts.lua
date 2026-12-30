-- VeryFancyTrusts: native VanaCore successor. Original FancyTrusts concept: Arielfy.
addon.name = 'veryfancytrusts'
addon.author = 'Lunez (original concept: Arielfy)'
addon.version = '0.4.8.0'
addon.desc = 'Native VanaCore Trust management and intelligence'
local ui = vana.imgui
local theme = require('ui.theme')
local fonts = require('ui.fonts')
local layout = require('ui.layout')
-- Copy legacy settings before VanaCore registers and creates default files.
local migrated, migration_error = require('settings_migration').run(vana)
if not migrated then error('VeryFancyTrusts settings migration: '..tostring(migration_error)) end
local config = vana.settings.register({defaults = {shown = true, max_trusts = 3, library_layout = 'Grid', presets = {}, library_sort = 'Trust', library_desc = false, preset_sort = 'Trust', preset_desc = false, opacity = 0.9, compact_ui = false, compact_mode = true, compact_preset = ""}})
local open = {config.data.shown ~= false}
local search = {''}
local ok_metadata, metadata = pcall(require, 'trust_metadata')
if not ok_metadata or type(metadata) ~= 'table' then metadata = {} end
local ok_identity, identity = pcall(require, 'trust_identity')
if not ok_identity or type(identity) ~= 'table' then error('VeryFancyTrusts: trust_identity.lua missing or invalid') end
local all_catalog = nil
local learned_ids = {}
local function meta(spell)
    local m=metadata[spell.name] or {jobs='?',role='Unknown',abilities={}}
    local fp=identity.fingerprints[spell.id]
    local source_fp=require('trust_source_identity')[spell.id]
    if fp then return {jobs=identity.jobs(fp.main,fp.sub),role=m.role,abilities=m.abilities,reference_jobs=m.jobs} end
    if source_fp then return {jobs=identity.jobs(source_fp.main,source_fp.sub),role=m.role,abilities=m.abilities,reference_jobs=m.jobs} end
    return m
end
local function title(spell)
    return spell.name..' ('..meta(spell).jobs..')'
end
local function details(spell)
    local m=meta(spell)
    return m.role..' | '..(#m.abilities>0 and table.concat(m.abilities, ', ') or 'Abilities unknown')
end
local function browse_catalog()
    if all_catalog then return all_catalog end
    -- Restrict catalog to public Trust spell IDs, not arbitrary client resource type tags.
    local list={}
    for id,t in pairs(require('trust_weaponskills').trusts) do
        local r=vana.gamedata.spells[id]
        local name=r and r.type=='trust' and type(r.name)=='string' and r.name or t.name
        list[#list+1]={id=id,name=name}
    end
    table.sort(list,function(a,b) return a.name<b.name end)
    if #list>0 then all_catalog=list end
    return list
end
local catalog, bits_cache = {}, nil
local state, pending, context = nil, nil, nil
local message = 'Waiting for game data.'
local next_poll = 0
local sequence, last_result
local function stop_sequence(reason)
    sequence = nil; message = reason
end
-- Persistent fingerprints and transient summon provenance are independent.
local provenance = {}
local function save() pcall(config.save, config) end
local observed_cap, observed_character
local function configured_cap() return math.max(3, math.min(5, math.floor(tonumber(config.data.max_trusts) or 3))) end
local function cap() return math.min(configured_cap(), observed_cap or 5) end
local family=identity.family
local matches_entity=identity.matches_entity
local function candidates(name)
    local list = {}
    for _, spell in ipairs(browse_catalog()) do
        if matches_entity(spell,name) then list[#list+1]=spell end
    end
    return list
end
local function resolve(t)
    identity.resolve(t, learned_ids, provenance[t.id])
end
local function active_reason(s, spell)
    for _, t in ipairs(s.owned) do
        if t.resolved and t.resolved.id == spell.id then
            return t.confidence == 'request' and 'Active (unverified)' or 'Active'
        end
        if matches_entity(spell,t.name) or (t.resolved and family(t.resolved)==family(spell)) then
            if t.resolved then return 'Conflicting variant' end
            return 'Possible conflict'
        end
    end
end
local function refresh_catalog(bits)
    if type(bits) ~= 'string' or #bits == 0 then return false end
    if bits == bits_cache then return true end
    local list = {}
    for id = 0, #bits * 8 - 1 do
        local byte = bits:byte(math.floor(id / 8) + 1)
        if bit.band(byte, bit.lshift(1, id % 8)) ~= 0 then
            local s = vana.gamedata.spells[id]
            if s and s.type == 'trust' and type(s.name) == 'string' and require('trust_weaponskills').trusts[id] then
                list[#list+1] = {id=id, name=s.name}
            end
        end
    end
    table.sort(list, function(a,b) return a.name < b.name end)
    catalog, bits_cache = list, bits
    learned_ids={}; for _,r in ipairs(list) do learned_ids[r.id]=true end
    return true
end
local function snapshot()
    if vana.game.zoning() then return nil end
    local id, zone, _, _, _, _, status = vana.game.self()
    if not id or id == 0 then return nil end
    local party, recasts = vana.game.party(), vana.game.recasts()
    if not party or not party.members or not recasts or not recasts.spells then return nil end
    local me = vana.game.entity_by_id(id)
    if not me or me.id ~= id or not refresh_catalog(vana.game.spells()) then return nil end
    local local_member=false
    for _,m in pairs(party.members) do
        if m.active and m.id==id and m.target_index==me.index and m.slot>=0 and m.slot<6 then local_member=true end
    end
    if not local_member then return nil end
    local s = {id=id, zone=zone, status=status, count=0, owned={}, by_id={}, names={}, recasts=recasts.spells, uncertain=false}
    for _, m in ipairs(party.members) do
        if m.active and m.slot >= 0 and m.slot < 6 then
            s.count = s.count + 1
            if m.id ~= id then
                local e = vana.game.entity(m.target_index)
                if not e or e.id ~= m.id or e.trust_owner_index == nil then
                    s.uncertain = true
                elseif e.trust_owner_index == me.index then
                    local t = {id=e.id,index=e.index,name=e.name,slot=m.slot,hpp=m.hpp,mpp=m.mpp,tp=m.tp,model=e.models and e.models[1],main_job=m.main_job,sub_job=m.sub_job}
                    t.candidates = candidates(t.name)
                    s.owned[#s.owned+1] = t
                    s.by_id[t.id] = t
                    s.names[t.name] = true
                end
            end
        end
    end
    return s
end
local function clear(reason)
    state, pending, context, bits_cache = nil, nil, nil, nil
    catalog = {}; learned_ids={}; provenance = {}; sequence = nil; last_result = nil; message = reason
end
local function poll(now)
    local s = snapshot()
    if not s then clear('Game state unavailable; actions disabled.'); return end
    if observed_character~=s.id then observed_cap=nil; observed_character=s.id end
    local key = tostring(s.id)..':'..tostring(s.zone)
    if context ~= key then
        pending = nil; provenance = {}; sequence = nil; last_result = nil; context = key; message = 'Ready.'
    end
    for id, prior in pairs(provenance) do
        local t = s.by_id[id]
        if not t or t.index ~= prior.index or t.name ~= prior.name or t.model ~= prior.model then provenance[id] = nil end
    end
    for _, t in ipairs(s.owned) do resolve(t) end
    state = s
    if not pending then return end
    local p = pending
    if p.kind == 'target' then
        local t = s.by_id[p.id]
        local target = vana.game.target()
        if not t or t.index ~= p.index or s.uncertain or s.status ~= 0 then
            pending = nil; message = 'Release cancelled: state changed.'
        elseif target and target.active and target.id == p.id and target.index == p.index then
            vana.chat.run('/retr'); p.kind = 'release'; p.deadline = now + 8
            message = 'Release requested for '..t.name
        elseif now >= p.deadline then pending = nil; message = 'Could not confirm release target.' end
    elseif not s.uncertain then
        local success = false
        if p.kind == 'summon' then
            local matches = {}
            for _, t in ipairs(s.owned) do
                if not p.before[t.id] and matches_entity(p.spell, t.name) then
                    matches[#matches+1] = t
                end
            end
            if #matches == 1 then
                local t = matches[1]
                if t.resolved and t.resolved.id ~= p.spell.id then
                    pending = nil; last_result = 'failed'; message = 'Variant mismatch: '..p.label; return
                end
                success = true
                if not t.resolved then
                    -- Correlation only: a new matching owned entity appeared during our request.
                    -- Do not override a known fingerprint or claim cast-event proof.
                    provenance[t.id] = {index=t.index,name=t.name,model=t.model,spell_id=p.spell.id}
                    resolve(t)
                end
                p.variant_uncertain = not t.resolved or t.confidence == 'request'
            end
        elseif p.kind == 'release' then success = not s.by_id[p.id]
        elseif p.kind == 'all' then success = #s.owned == 0 end
        if success then pending = nil; last_result = p.variant_uncertain and 'uncertain' or 'success'; message = (p.variant_uncertain and 'Observed (variant unverified): ' or 'Confirmed: ')..p.label
        elseif now >= p.deadline then pending = nil; last_result = 'failed'; message = 'Not confirmed: '..p.label..'. Check game chat.' end
    elseif now >= p.deadline then pending = nil; last_result = 'failed'; message = 'Request not confirmed: party data incomplete.' end
end
local function fresh()
    poll(vana.time.clock())
    return state
end
local function can_act(s)
    return s and not pending and not sequence and not s.uncertain and s.status == 0
end
local function summon_reason(s, spell, internal)
    if not s then return 'Offline' end
    local active = active_reason(s, spell)
    if active then return active end
    local ticks = s.recasts[spell.id] or 0
    if ticks > 0 then return ('Cooldown %ds'):format(math.ceil(ticks/60)) end
    if pending or (sequence and not internal) then return 'Request pending' end
    if s.uncertain then return 'Party data incomplete' end
    if s.status ~= 0 then return 'Not idle' end
    if s.count >= 6 then return 'Party Full' end
    if #s.owned >= cap() then return 'Max Trusts' end
    -- Unknown entity names may be aliases. Do not guess their spell identity.
    for _, t in ipairs(s.owned) do
        if #t.candidates == 0 then return 'Unknown identity: '..t.name end
    end
    return nil
end
local function summon(id, internal)
    local s = internal and state or fresh()
    local spell
    for _, entry in ipairs(catalog) do if entry.id == id then spell = entry; break end end
    if not spell then message = 'Spell unavailable.'; return end
    local reason = summon_reason(s, spell, internal)
    if reason then message = reason; return false end
    local before = {}; for _, t in ipairs(s.owned) do before[t.id] = true end
    pending = {kind='summon',spell=spell,before=before,owned_count=#s.owned,context=context,label='Summon '..spell.name,deadline=vana.time.clock()+10}
    vana.chat.run('/ma "'..spell.name..'" <me>')
    message = 'Summon requested: '..spell.name
    last_result = nil; return true
end
local function release(id)
    local s = fresh()
    if not can_act(s) or not s.by_id[id] then message = 'Release unavailable.'; return end
    local t = s.by_id[id]
    if not vana.game.set_target(t.index) then message = 'Could not target '..t.name; return end
    pending = {kind='target',id=id,index=t.index,label='Release '..t.name,deadline=vana.time.clock()+2}
    message = 'Verifying release target: '..t.name
end
local function release_all()
    local s = fresh()
    if not can_act(s) or #s.owned == 0 then message = 'Release all unavailable.'; return end
    pending = {kind='all',label='Release all',deadline=vana.time.clock()+8}
    vana.chat.run('/retr all'); message = 'Release all requested.'
end
-- Preset storage uses ordered spell IDs, never live entity IDs.
local function presets()
    if type(config.data.presets) ~= 'table' then config.data.presets = {} end
    return config.data.presets
end
local function spell_by_id(id)
    for _, spell in ipairs(catalog) do if spell.id == id then return spell end end
end
local function exact_active(s, id)
    for _, t in ipairs(s.owned) do
        if t.resolved and t.resolved.id == id and t.confidence ~= 'request' then return true end
    end
    return false
end
local function preflight(s, ids)
    if not s then return 'Game state unavailable' end
    if s.uncertain then return 'Party data incomplete' end
    if s.status ~= 0 then return 'Not idle' end
    if pending or sequence then return 'Request pending' end
    if #ids == 0 then return 'Empty preset' end
    if #ids > cap() then return 'Max Trusts: preset exceeds current capacity' end
    local seen, families, needed = {}, {}, 0
    for _, id in ipairs(ids) do
        local spell = spell_by_id(id)
        if not spell then return 'Unlearned or missing spell: '..tostring(id) end
        local f = family(spell)
        if seen[id] or families[f] then return 'Duplicate or conflicting variants' end
        seen[id], families[f] = true, true
        if not exact_active(s,id) then
            local reason = summon_reason(s,spell,true)
            if reason then return spell.name..': '..reason end
            needed = needed + 1
        end
    end
    if needed + s.count > 6 or needed + #s.owned > cap() then return 'Insufficient party or configured capacity' end
end
local function start_preset(p)
    local s = fresh()
    local reason = preflight(s,p.ids)
    if reason then message = 'Preset blocked: '..reason; return end
    local ids = {}; for i,id in ipairs(p.ids) do ids[i]=id end
    sequence = {name=p.name,ids=ids,index=1,next_at=vana.time.clock(),waiting=false,key=context}
    last_result = nil; message = 'Preset started: '..p.name
end
local function tick_sequence(now)
    local q = sequence
    if not q then return end
    if not state or context ~= q.key or state.uncertain or state.status ~= 0 then
        stop_sequence('Preset stopped: game state changed.'); return
    end
    if q.waiting then
        if pending then return end
        if last_result ~= 'success' then stop_sequence('Preset stopped: '..message); return end
        q.waiting=false; q.index=q.index+1
    end
    if now < q.next_at then return end
    while q.index <= #q.ids and exact_active(state,q.ids[q.index]) do q.index=q.index+1 end
    if q.index > #q.ids then stop_sequence('Preset complete: '..q.name); return end
    if pending then return end
    if not summon(q.ids[q.index],true) then stop_sequence('Preset stopped: '..message); return end
    q.waiting=true; q.next_at=now+5.6
end
-- Presentation; identity resolution above revised for v0.2.1.
local tab = 'Trusts'
local filter = 'All'
local function text(s) ui.TextUnformatted(s) end
local colors = theme.colors
-- ImGui 1.92 indices (API Explorer documents this native binding).
local COL = {Text=0, Border=5, FrameBg=7, FrameBgHovered=8, FrameBgActive=9, Button=21, ButtonHovered=22, ButtonActive=23, PlotHistogram=45}
local VAR = {FrameBorderSize=12}
local styled = type(ui.PushStyleColor)=='function' and type(ui.PopStyleColor)=='function'
local function tint(s,c)
    if styled then ui.PushStyleColor(COL.Text,c) end
    text(s)
    if styled then ui.PopStyleColor(1) end
end
local function button(label,color,w,h,enabled,border)
    local pushed_colors,pushed_vars=0,0
    if styled then
        ui.PushStyleColor(COL.Button,color); pushed_colors=pushed_colors+1
        ui.PushStyleColor(COL.ButtonHovered,enabled==false and color or {math.min(1,color[1]+0.08),math.min(1,color[2]+0.08),math.min(1,color[3]+0.08),1}); pushed_colors=pushed_colors+1
        ui.PushStyleColor(COL.ButtonActive,color); pushed_colors=pushed_colors+1
        if border then
            ui.PushStyleColor(COL.Border,border); pushed_colors=pushed_colors+1
            if ui.PushStyleVar then ui.PushStyleVar(VAR.FrameBorderSize,1); pushed_vars=1 end
        end
    end
    local disabled = enabled==false and type(ui.BeginDisabled)=='function' and type(ui.EndDisabled)=='function'
    if disabled then ui.BeginDisabled() end
    local clicked = ui.Button(label,{w or 0,h or 0})
    if disabled then ui.EndDisabled() end
    if styled then if pushed_vars>0 then ui.PopStyleVar(pushed_vars) end; ui.PopStyleColor(pushed_colors) end
    return enabled ~= false and clicked
end
local function outlined_button(label,color,border,w,h,enabled)
    return button(label,color,w,h,enabled,border)
end
local function heading(label,size)
    local pushed=fonts.push(ui,size==24 and 'Bold' or 'SemiBold',size or 19)
    text(label);fonts.pop(ui,pushed)
end
local function width()
    if type(ui.GetContentRegionAvail)=='function' then
        local w = ui.GetContentRegionAvail()
        if type(w)=='number' then return math.max(1,w) end
        if type(w)=='table' and tonumber(w[1] or w.x) then return math.max(1,w[1] or w.x) end
    end
    return 400
end
local native_tables=true
local in_native_table=false
local function fit_cell(w)
    if in_native_table and ui.GetContentRegionAvail then local a=ui.GetContentRegionAvail(); if type(a)=='number' and a>0 then return math.min(w,a) end end
    return w
end
local function bar(label,value,max,color,suffix,w)
    w=fit_cell(w)
    local n=tonumber(value)
    local caption=label..' '..(n and (tostring(n)..suffix) or '?')
    if type(ui.ProgressBar)=='function' then
        local fraction=n and math.max(0,math.min(1,n/max)) or 0
        local center=in_native_table and ui.GetCursorPosX and ui.GetCursorPosY and ui.SetCursorPosX and ui.SetCursorPosY and ui.CalcTextSize
        local x,y,tw,th
        if center then
            x,y=ui.GetCursorPosX(),ui.GetCursorPosY()
            tw,th=ui.CalcTextSize(caption)
            center=type(x)=='number' and type(y)=='number' and type(tw)=='number' and type(th)=='number'
        end
        if styled then ui.PushStyleColor(COL.PlotHistogram,color) end
        ui.ProgressBar(fraction,{w,22},center and ' ' or caption)
        if styled then ui.PopStyleColor(1) end
        if center then
            local after=ui.GetCursorPosY()
            ui.SetCursorPosX(x+math.max(0,(w-tw)/2)); ui.SetCursorPosY(y+math.max(0,(22-th)/2))
            text(caption); ui.SetCursorPosY(after); ui.SetCursorPosX(x)
        end
    else tint(caption,color) end
end
local function search_input(id,hint,value,max,w)
    if ui.SetNextItemWidth then ui.SetNextItemWidth(math.max(1,w or width())) end
    local nc,nv=theme.push_input(ui)
    ui.InputTextWithHint(id,hint,value,max)
    theme.pop(ui,nc,nv)
end
local function new_filters() return {advanced=false,job={''},role={''},ability={''},all=false,query={''}} end
local library_filters,preset_filters=new_filters(),new_filters()
local function filter_controls(f,key)
    if button((f.advanced and 'Hide filters' or 'Advanced filters')..'##'..key,colors.gray) then f.advanced=not f.advanced end
    ui.SameLine(); if button((f.all and 'All catalog' or 'Learned only')..'##scope'..key,f.all and colors.gray or colors.selected) then f.all=not f.all end
    if f.advanced then
        if type(ui.SetNextItemWidth)=='function' then ui.SetNextItemWidth(width()) end
        ui.InputTextWithHint('##job'..key,'Job (e.g. WAR)',f.job,32)
        if type(ui.SetNextItemWidth)=='function' then ui.SetNextItemWidth(width()) end
        ui.InputTextWithHint('##role'..key,'Role (e.g. Tank)',f.role,32)
        if type(ui.SetNextItemWidth)=='function' then ui.SetNextItemWidth(width()) end
        ui.InputTextWithHint('##ability'..key,'Ability (e.g. Provoke)',f.ability,64)
        if button('Clear filters##'..key,colors.gray) then f.job={''}; f.role={''}; f.ability={''} end
        tint('Reference capabilities; not a complete ability list.',colors.muted)
    end
end
local function contains(hay,needle) return hay:lower():find((needle or ''):lower(),1,true)~=nil end
local function matches_filters(spell,f,query)
    local m=meta(spell)
    return contains(title(spell)..' '..details(spell),query) and contains(m.jobs,f.job[1]) and contains(m.role,f.role[1]) and contains(table.concat(m.abilities,' '),f.ability[1])
end
local function pool(f) return f.all and browse_catalog() or catalog end
-- Table API signatures follow the bundled API Explorer conventions. A binding
-- error disables native tables for this session; manual rows remain available.
local function tooltip(str)
    if ui.IsItemHovered and ui.IsItemHovered() then
        if ui.BeginTooltip and ui.EndTooltip then
            local visible=ui.BeginTooltip(); if visible~=false then text(type(str)=='function' and str() or str); ui.EndTooltip() end
        end
    end
end
local function measure(str)
    local w=ui.CalcTextSize and ui.CalcTextSize(str)
    return type(w)=='number' and w or #str*8
end
local function clipped(str,w)
    if measure(str)<=w then return str end
    local short=str
    while #short>0 and measure(short..'...')>w do short=short:sub(1,-2) end
    return short..'...'
end
local function cell_text(str,w,color,tip)
    local available=in_native_table and ui.GetContentRegionAvail and ui.GetContentRegionAvail()
    if type(available)=='number' and available>0 then w=available end
    local shown=clipped(str,math.max(8,w-(in_native_table and 2 or 12)))
    if color then tint(shown,color) else text(shown) end
    tooltip(tip or str)
end
local function name_text(str,w,color,tip,size)
    local available=in_native_table and ui.GetContentRegionAvail and ui.GetContentRegionAvail()
    if type(available)=='number' and available>0 then w=available end
    local pushed=fonts.push(ui,'SemiBold',size or (config.data.compact_ui and 15 or 17))
    local shown=clipped(str,math.max(8,w-(in_native_table and 2 or 12)))
    tint(shown,color or colors.white)
    fonts.pop(ui,pushed)
    tooltip(tip or str)
end
local function sort_state(key)
    local prefix=key=='presetadd' and 'preset' or 'library'
    local col=config.data[prefix..'_sort']
    if col~='Job' and col~='Role' then col='Trust' end
    return col,config.data[prefix..'_desc']==true,prefix
end
local function sort_rows(key,rows)
    local col,desc=sort_state(key)
    local function value(r)
        if col=='Job' then return meta(r.spell).jobs:lower() end
        if col=='Role' then return meta(r.spell).role:lower() end
        return r.spell.name:lower()
    end
    table.sort(rows,function(a,b)
        local av,bv=value(a),value(b)
        if av~=bv then if desc then return av>bv else return av<bv end end
        local an,bn=a.spell.name:lower(),b.spell.name:lower()
        if an~=bn then return an<bn end
        return a.spell.id<b.spell.id
    end)
end
local function table_rows(key, headings, widths, render, sortable)
    local padding=config.data.compact_ui and 10 or 14
    local total=0; for _,v in ipairs(widths) do total=total+v end
    local sticky=key=='trustlibrary'
    local function header(h,i)
        if sortable and (h=='Trust' or h=='Job' or h=='Role') then
            local col,desc,prefix=sort_state(key)
            local label=h..(col==h and (desc and ' v' or ' ^') or '')
            if button(label..'##sort'..key..h,colors.gray,math.max(25,widths[i]-12)) then
                config.data[prefix..'_sort']=h
                config.data[prefix..'_desc']=col==h and not desc or false
                save()
            end
        else cell_text(h,widths[i],colors.muted) end
    end
    local function fallback()
        local function row(fn)
            local x=12; local i=0
            fn(function() i=i+1; if i>1 then ui.SameLine(x) end; x=x+widths[i] end)
        end
        row(function(nextcol) for i,h in ipairs(headings) do nextcol(); header(h,i) end end)
        ui.Separator(); render(row)
    end
    if not native_tables or not (ui.BeginTable and ui.EndTable and ui.TableSetupColumn and ui.TableNextRow and ui.TableNextColumn) then fallback(); return end
    local flags=64+8192+16
    local outer_h=0 -- native scrolling table consumes remaining child height
    if sticky then flags=flags+33554432 end
    local table_id=key..'##v047'
    local ok, opened=pcall(ui.BeginTable,table_id,#headings,flags,{total,outer_h})
    if not ok then ok,opened=pcall(ui.BeginTable,table_id,#headings,flags) end
    if not ok then native_tables=false; fallback(); return end
    if not opened then return end
    in_native_table=true
    local good,err=pcall(function()
        for i,h in ipairs(headings) do ui.TableSetupColumn(h,16,math.max(1,widths[i]-padding)) end
        if sticky and ui.TableSetupScrollFreeze then ui.TableSetupScrollFreeze(0,1) end
        if sortable then
            ui.TableNextRow()
            for i,h in ipairs(headings) do ui.TableNextColumn(); header(h,i) end
        elseif ui.TableHeadersRow then ui.TableHeadersRow() end
        render(function(fn) ui.TableNextRow(); fn(function() ui.TableNextColumn() end) end)
    end)
    in_native_table=false
    ui.EndTable()
    if not good then native_tables=false; message='Native table unavailable; using compact fallback.'; if vana.log then pcall(vana.log,tostring(err)) end end
end
local function metadata_tip(spell)
    local m=meta(spell)
    local out=title(spell)..'\n'..details(spell)
    if m.reference_jobs and m.reference_jobs~=m.jobs then out=out..'\nReference jobs: '..m.reference_jobs..' | Runtime jobs: '..m.jobs end
    return out
end
local function ability_text(spell)
    local a=meta(spell).abilities
    return #a>0 and table.concat(a,', ') or 'Unknown'
end
local ws_store, ws_observer
local function library_table(key, rows, action, compact)
    local w=width()-24
    local widths=compact and layout.columns(w,{125,90,130,125},{2,0,0,0}) or layout.columns(w,{150,90,145,150,150},{2,0,0,4,0})
    local headings=compact and {'Trust','Job','Role','Action'} or {'Trust','Job','Role','Key abilities','Action'}
    table_rows(key,headings,widths,function(row)
        sort_rows(key,rows)
        for _,r in ipairs(rows) do
            local clicked=false
            row(function(nextcol)
                nextcol();
                local tip=metadata_tip(r.spell)..'\n'..(r.tip or r.label)
                if key=='trustlibrary' then
                    local base=tip
                    tip=function()
                        local names={}; for _,v in ipairs(require('trust_observer').inventory(ws_store or {data={}},r.spell.id)) do names[#names+1]=v.name end
                        return base..'\nKnown weapon skills: '..(#names>0 and table.concat(names,', ') or 'Unknown')
                    end
                end
                name_text(r.spell.name,widths[1],colors.white,tip,config.data.compact_ui and 15 or 17)
                nextcol(); cell_text(meta(r.spell).jobs,widths[2],colors.muted)
                nextcol(); cell_text(meta(r.spell).role,widths[3],theme.roles[meta(r.spell).role] or colors.muted)
                if not compact then nextcol(); cell_text(ability_text(r.spell),widths[4],colors.muted) end
                nextcol(); clicked=button(clipped(r.label,widths[#widths]-18)..'##'..key..r.spell.id,r.color,fit_cell(math.max(35,widths[#widths]-18)),0,r.enabled)
                tooltip(r.tip or r.label)
            end)
            if clicked then action(r.spell.id); break end
        end
    end,true)
end
local function settings()
    heading('Party configuration')
    text('Maximum personally summoned Trusts: '..cap())
    for n=3,5 do
        if n>3 then ui.SameLine() end
        if button(tostring(n)..'##cap',n==configured_cap() and colors.blue or colors.gray,48) then
            config.data.max_trusts=n; observed_cap=nil; save()
        end
    end
    tint('Manual ceiling: '..configured_cap()..' | Effective: '..cap(),colors.muted)
    if observed_cap then
        tint('Session limit inferred from server rejection: '..observed_cap,colors.tp)
        if button('Reset observed limit',colors.gray) then observed_cap=nil end
    else tint('Unlocked capacity is not directly verified.',colors.muted) end
    heading('Appearance')
    text('Row density')
    if button((config.data.compact_ui and 'Dense' or 'Comfortable')..'##density',colors.selected) then config.data.compact_ui=not config.data.compact_ui;save() end
    text('Background opacity')
    for _,v in ipairs({0.6,0.8,0.9,1.0}) do
        if v~=0.6 then ui.SameLine() end
        if button(tostring(math.floor(v*100))..'%##opacity',v==(config.data.opacity or 0.9) and colors.blue or colors.gray) then config.data.opacity=v; save() end
    end
    ui.Separator()
    text('Trust library: '..(native_tables and 'compact table' or 'compact manual fallback'))
    tint('Trust library headers stay pinned while scrolling.',colors.muted)
    ui.Separator()
    heading('Skillchain discovery')
    local enabled=ws_store.data.enabled~=false
    if outlined_button((enabled and 'Discovery ON' or 'Discovery OFF')..'##wsdiscoverysettings',enabled and colors.selected or colors.gray,colors.panel_border,160) then
        ws_store.data.enabled=not enabled
        ws_observer.reset(); pcall(ws_store.save,ws_store)
    end
    tooltip('Discovery listens for observed Trust weapon skills during combat and records them as evidence. Leave this enabled unless you intentionally want to stop collecting observations for the current character.')
    tint(enabled and 'Observed weapon skill discovery is enabled.' or 'Observed weapon skill discovery is disabled.',enabled and colors.hp or colors.tp)
    ui.Separator()
    text('Window scale')
    tint('Use VanaCore HUD Manager to scale this window.',colors.muted)
    tint('Native scale units have not been verified.',colors.muted)
end
local selected, draft, draft_name = 1, nil, {''}
local function copy_ids(ids) local out={} for i,id in ipairs(ids) do out[i]=id end return out end
local function edit(p, index)
    draft={index=index,ids=copy_ids(p.ids)}; draft_name={p.name}
end
local function presets_ui()
    local list=presets()
    if sequence then
        text(('Running %s: %d / %d'):format(sequence.name,math.min(sequence.index,#sequence.ids),#sequence.ids))
        if button('Cancel sequence',colors.red,width()) then stop_sequence('Preset cancelled; issued summon may still finish.') end
        return
    end
    if draft and draft.deleting then
        text('Delete '..draft_name[1]..'?')
        if button('Confirm delete',colors.red) then table.remove(list,draft.index); draft=nil; save(); message='Preset deleted.'; return end
        ui.SameLine(); if button('Cancel delete',colors.gray) then draft=nil end
        return
    end
    if draft then
        text('Preset name'); ui.InputTextWithHint('##presetname','Preset name',draft_name,64)
        if button('Save preset',colors.blue,0,0,#draft.ids>0 and (draft_name[1] or ''):match('%S')~=nil) then
            local name=draft_name[1]:match('^%s*(.-)%s*$')
            local duplicate=false; for i,p in ipairs(list) do if i~=draft.index and p.name:lower()==name:lower() then duplicate=true end end
            if duplicate then message='Preset name already exists.' else
                local p={name=name,ids=copy_ids(draft.ids)}
                if draft.index then list[draft.index]=p; selected=draft.index else list[#list+1]=p; selected=#list end
                draft=nil; save(); message='Preset saved.'; return
            end
        end
        ui.SameLine(); if button('Cancel edit',colors.gray) then draft=nil; return end
        ui.Separator()
        search_input('##presetquery','Search Trusts',preset_filters.query,64,width())
        filter_controls(preset_filters,'preset')
        local w=width(); local split=w>=1050
        local left=split and math.floor(w*0.53)-8 or 0
        local right=split and math.floor(w*0.47)-8 or 0
        local h=split and 0 or 200
        if ui.BeginChild('##presetadd',{left,h},0,2048) then
            text('Available Trusts | Current max: '..cap())
            local rows={}
            for _,spell in ipairs(pool(preset_filters)) do
                if matches_filters(spell,preset_filters,preset_filters.query[1]) then
                    local added,conflict=false,false
                    for _,id in ipairs(draft.ids) do local other=spell_by_id(id); if id==spell.id then added=true elseif other and family(other)==family(spell) then conflict=true end end
                    local allowed=#draft.ids<cap() and learned_ids[spell.id]==true and not added and not conflict
                    local label=added and 'Added' or not learned_ids[spell.id] and 'Not learned' or conflict and 'Conflict' or #draft.ids>=cap() and 'Max Trusts' or 'Add'
                    rows[#rows+1]={spell=spell,label=label,color=added and colors.green or allowed and colors.blue or colors.gray,enabled=allowed}
                end
            end
            library_table('presetadd',rows,function(id) draft.ids[#draft.ids+1]=id end,true)
        end
        ui.EndChild()
        if split then ui.SameLine() end
        if ui.BeginChild('##presetorder',{right,0},0,2048) then
            text(('Summoning order (%d/%d)'):format(#draft.ids,cap()))
            if #draft.ids>cap() then tint('Over current capacity; saved order retained.',colors.tp) end
            local w=math.max(440,width()-18)
            local namew=math.max(150,w-268)
            table_rows('presetorder',{'Trust','Job','Order controls'},{namew,90,178},function(row)
                for i,id in ipairs(draft.ids) do
                    local spell=spell_by_id(id)
                    local changed=false
                    row(function(nextcol)
                        local label=i..'. '..(spell and spell.name or ('Spell '..id))
                        nextcol(); name_text(label,namew,colors.white,spell and metadata_tip(spell) or label,config.data.compact_ui and 15 or 17)
                        nextcol(); cell_text(spell and meta(spell).jobs or '?',90,colors.muted)
                        nextcol()
                        if button('Up##p'..i,colors.gray,36,0,i>1) then draft.ids[i],draft.ids[i-1]=draft.ids[i-1],draft.ids[i]; changed=true end
                        ui.SameLine(); if button('Down##p'..i,colors.gray,50,0,not changed and i<#draft.ids) then draft.ids[i],draft.ids[i+1]=draft.ids[i+1],draft.ids[i]; changed=true end
                        ui.SameLine(); if button('Remove##p'..i,colors.red,68,0,not changed) then table.remove(draft.ids,i); changed=true end
                    end)
                    if changed then break end
                end
            end)
        end
        ui.EndChild(); return
    end
    if button('New preset',colors.blue) then edit({name='',ids={}},nil); return end
    ui.SameLine()
    if button('Save active party',colors.gray,0,0,state and not state.uncertain and #state.owned>0) then
        local ids={}; for _,t in ipairs(state.owned) do
            if not t.resolved or t.confidence=='request' then message='Cannot save: uncertain active identity.'; return end
            ids[#ids+1]=t.resolved.id
        end
        edit({name='',ids=ids},nil); return
    end
    if #list==0 then text('No saved presets.'); return end
    selected=math.max(1,math.min(selected,#list))
    local function actions(vertical)
        local p=list[selected]; local reason=preflight(state,p.ids)
        heading('Preset actions')
        cell_text(p.name,width(),colors.accent,p.name)
        if outlined_button('Summon preset',reason and colors.gray or colors.blue,colors.panel_border,math.max(1,width()-4),0,not reason) then start_preset(p); return true end
        if reason then cell_text(reason,width(),colors.tp,reason) end
        local bw=vertical and math.max(1,width()-4) or 0
        local horizontal=not vertical and width()>=345
        if outlined_button('Edit preset',colors.panel,colors.panel_border,bw) then edit(p,selected); return true end
        if horizontal then ui.SameLine() end
        if outlined_button('Duplicate preset',colors.panel,colors.panel_border,bw) then edit({name=p.name..' Copy',ids=p.ids},nil); return true end
        if horizontal then ui.SameLine() end
        if outlined_button('Delete preset',colors.danger,colors.danger_border,bw) then message='Confirm deletion in editor.'; draft={index=selected,ids=copy_ids(p.ids),deleting=true}; draft_name={p.name}; return true end
        return false
    end
    local pw=width(); local split=layout.split(pw)
    local top_actions=not split and layout.preset_actions(pw)
    local left=split and math.max(320,math.floor(pw*.31)-10) or top_actions and math.floor(pw*.62)-8 or 0
    local top_height=math.max(layout.height(#list,config.data.compact_ui,4,280)+24,top_actions and 250 or 0)
    if ui.BeginChild('##presetlist',{left,split and 0 or top_height},0,2048) then
        heading('Saved presets')
        local ws=layout.columns(width()-24,{115,50,125},{2,0,2})
        table_rows('savedpresets',{'Preset','Size','Status'},ws,function(row)
            for i,p in ipairs(list) do
                local reason=preflight(state,p.ids)
                row(function(nextcol)
                    nextcol(); if button(clipped(p.name,ws[1]-20)..'##selectpreset'..i,selected==i and colors.blue or colors.gray,ws[1]-12) then selected=i end
                    tooltip(p.name)
                    nextcol(); cell_text(('%d/%d'):format(#p.ids,cap()),ws[2],#p.ids>cap() and colors.tp or nil)
                    nextcol(); cell_text(reason or 'Ready',ws[3],reason and colors.tp or colors.hp)
                end)
            end
        end)
    end
    ui.EndChild()
    if top_actions then
        ui.SameLine()
        local changed=false
        if ui.BeginChild('##presetactions',{0,top_height},0,0) then changed=actions(true) end
        ui.EndChild(); if changed then return end
    end
    if split then ui.SameLine() end
    local visible=ui.BeginChild('##presetdetailpane',{0,0},0,2048)
    if not visible then ui.EndChild(); return end
    local function draw_detail()
    local p=list[selected]
    local reason=preflight(state,p.ids)
    if not top_actions and actions(false) then return end
    text(('PRESET DETAILS | %s | %d/%d Trusts'):format(p.name,#p.ids,cap()))
    if reason then tint(reason,colors.tp) else tint('Ready to summon',colors.hp) end
    local ws=layout.columns(width()-24,{36,120,85,130,135,105},{0,2,0,0,4,0})
    table_rows('presetdetails',{'#','Trust','Job','Role','Key abilities','Status'},ws,function(row)
        for i,id in ipairs(p.ids) do
            local spell=spell_by_id(id); local why=spell and summon_reason(state,spell) or nil
            if not spell then why='Not Learned' end
            row(function(nextcol)
                nextcol(); cell_text(tostring(i),ws[1])
                nextcol(); name_text(spell and spell.name or ('Spell '..id),ws[2],colors.white,spell and metadata_tip(spell) or nil,config.data.compact_ui and 15 or 17)
                nextcol(); cell_text(spell and meta(spell).jobs or '?',ws[3],colors.muted)
                nextcol(); cell_text(spell and meta(spell).role or 'Unknown',ws[4],theme.roles[spell and meta(spell).role or 'Unknown'] or colors.muted)
                nextcol(); cell_text(spell and ability_text(spell) or 'Unknown',ws[5],colors.muted)
                nextcol(); cell_text(why or 'Ready',ws[6],why and colors.tp or colors.hp)
            end)
        end
    end)
    local roles={}; for _,id in ipairs(p.ids) do local spell=spell_by_id(id); local role=spell and meta(spell).role or 'Unknown'; roles[role]=(roles[role] or 0)+1 end
    local summary={}; for role in pairs(roles) do summary[#summary+1]=role end; table.sort(summary)
    heading('Composition')
    for i,role in ipairs(summary) do if i>1 and width()>650 then ui.SameLine() end; tint(role..': '..roles[role],theme.roles[role] or colors.muted) end
    end
    draw_detail(); ui.EndChild()
end
ws_store = vana.settings.register({name='weapon_observations',scope='character',defaults={observations={},enabled=true}})
ws_observer = require('trust_observer').new(ws_store,vana.game,vana.time.clock)
local skillchain_draw = require('skillchain_ui').new({ui=ui,button=button,colors=colors,text=text,width=width,cell=cell_text,table=table_rows,meta=meta,family=family,tint=tint,heading=heading,tooltip=tooltip,input=search_input},ws_store,ws_observer)
vana.on('text_in',function(e)
    if ws_store.data.enabled~=false then
        local ok,err=pcall(ws_observer.receive,e)
        if not ok then ws_observer.notice='Observation skipped: '..tostring(err) end
    end
end,'vft_weapon_observer')
vana.on('zone_out',ws_observer.reset,'vft_ws_zone')
vana.on('logout',ws_observer.reset,'vft_ws_logout')
local last_notice,notice_at=nil,0
local compact_rows=require('ui.compact')
local function draw_compact()
    local avail=width()
    local x=ui.GetCursorPosX and ui.GetCursorPosX()
    local mode_width=math.max(132,measure('Expanded Mode')+24)
    local brand='VeryFancyTrusts'
    local version='v'..addon.version
    local f=fonts.push(ui,'SemiBold',14)
    local brand_width=measure(brand)
    fonts.pop(ui,f)
    f=fonts.push(ui,'Regular',12)
    local version_width=measure(version)
    fonts.pop(ui,f)
    heading(brand,14)
    if avail>=brand_width+version_width+8 then ui.SameLine(0,4) end
    f=fonts.push(ui,'Regular',12);tint(version,colors.accent);fonts.pop(ui,f)
    if avail>=brand_width+version_width+mode_width+16 then
        if type(x)=='number' then ui.SameLine(x+avail-mode_width) else ui.SameLine() end
    end
    if outlined_button('Expanded Mode',colors.selected,colors.panel_border,mode_width,30) then
        config.data.compact_mode=false;tab='Trusts';save();return
    end
    tint('Compact Trust management',colors.muted)
    local list=presets()
    local choices={'All learned Trusts'};local pick=0
    for i,p in ipairs(list) do choices[i+1]=p.name;if p.name==config.data.compact_preset then pick=i end end
    if pick==0 and config.data.compact_preset~='' and config.data.compact_preset~=nil then config.data.compact_preset='';save() end
    local index={pick}
    if type(ui.Combo)=='function' then
        if styled then
            ui.PushStyleColor(COL.FrameBg,colors.panel)
            ui.PushStyleColor(COL.FrameBgHovered,colors.gray)
            ui.PushStyleColor(COL.FrameBgActive,colors.gray)
            ui.PushStyleColor(COL.Border,colors.panel_border)
            if ui.PushStyleVar then ui.PushStyleVar(VAR.FrameBorderSize,1) end
        end
        if ui.SetNextItemWidth then ui.SetNextItemWidth(width()) end
        local changed=ui.Combo('##compactpreset',index,choices,#choices)
        if styled then if ui.PushStyleVar then ui.PopStyleVar(1) end; ui.PopStyleColor(4) end
        if changed and choices[index[1]+1] then
            pick=index[1];config.data.compact_preset=pick==0 and '' or choices[pick+1];save()
        end
    elseif outlined_button(choices[pick+1]..'  v##compactpresetcycle',colors.panel,colors.panel_border,width(),0,true) then
        pick=(pick+1)%#choices;config.data.compact_preset=pick==0 and '' or choices[pick+1];save()
    end
    local s=state
    if not s then tint('Waiting for game data.',colors.muted);return end
    local chosen=list[pick]
    if chosen then
        local bw=math.max(80,(width()-6)/2)
        local reason=preflight(s,chosen.ids)
        if outlined_button('Summon All##compactpreset',reason and colors.gray or colors.blue,colors.panel_border,bw,0,not reason) then start_preset(chosen);return end
        ui.SameLine()
        if outlined_button('Release All Trusts##compact',colors.danger,colors.danger_border,bw,0,can_act(s) and #s.owned>0) then release_all();return end
        tooltip(reason or ('Summon preset: '..chosen.name))
    else
        if outlined_button('Release All Trusts##compact',colors.danger,colors.danger_border,width(),0,can_act(s) and #s.owned>0) then release_all();return end
    end
    if pending or sequence or s.uncertain or s.status~=0 then tint(message,colors.muted) end
    local rows=compact_rows.rows(catalog,chosen and chosen.ids,s.owned)
    local ws=layout.columns(width()-12,{122,110,86},{1,0,0})
    if ui.BeginChild('##compactrows',{0,0},0,2048) then
        table_rows('compactroster',{'Trust','Summon','Release'},ws,function(row)
            for i,r in ipairs(rows) do
                local acted=false
                row(function(nextcol)
                    nextcol();name_text(r.name,ws[1],colors.white,r.name)
                    nextcol();local reason
                    if r.spell then reason=summon_reason(s,r.spell) else reason='Not learned / unidentified' end
                    local summon_label,style=compact_rows.summon_state(reason,r.entity~=nil)
                    local enabled=not reason and not r.entity
                    -- Keep status colors legible even when the action is unavailable.
                    local fg=style=='amber' and colors.tp or style=='green' and colors.hp or style=='gray' and colors.muted or colors.white
                    if styled then ui.PushStyleColor(COL.Text,fg) end
                    -- Render non-actionable states with normal opacity; ignore clicks explicitly.
                    local clicked=button(summon_label..'##compact'..i,colors[style],fit_cell(ws[2]-12),0,true)
                    if styled then ui.PopStyleColor(1) end
                    if clicked and enabled then summon(r.spell.id);acted=true end
                    tooltip(r.entity and 'Currently summoned: '..r.name or reason or 'Summon '..r.name)
                    nextcol();if outlined_button('Release##compact'..i,r.entity and colors.danger or colors.gray,r.entity and colors.danger_border or colors.panel_border,fit_cell(ws[3]-12),0,not acted and r.entity~=nil and can_act(s)) then release(r.entity.id);acted=true end
                end)
                if acted then break end
            end
        end,false)
    end
    ui.EndChild()
end
local function draw()
    heading('VeryFancyTrusts',24)
    ui.SameLine();tint('v0.4.8.0',colors.accent)
    tint('Party management & combat intelligence',colors.muted)
    local w=width()
    local tabs={'Trusts','Presets','Skillchains','Settings'}
    for i,name in ipairs(tabs) do
        if i>1 then ui.SameLine() end
        if button(name..'##tab',tab==name and colors.selected or colors.gray,math.max(1,(w-30)/4)) then tab=name end
    end
    local now=vana.time.clock()
    if last_notice~=message then last_notice=message;notice_at=now end
    local transient=message=='Ready.' or message=='Preset saved.' or message=='Preset deleted.' or message:find('Confirmed: ',1,true)==1
    if not transient or now-notice_at<5 then tint(message,transient and colors.hp or colors.muted) end
    ui.Separator()
    if tab=='Settings' then settings(); return end
    if tab=='Presets' then presets_ui(); return end
    if tab=='Skillchains' then
        skillchain_draw(browse_catalog(),learned_ids,state and state.owned or {}); return
    end
    local s=state
    if not s then text('Waiting for complete game data.'); return end
    if ui.GetCursorPosX and ui.GetCursorPosY and ui.SetCursorPosX and ui.SetCursorPosY and type((ui.GetCursorPosX()))=='number' and type((ui.GetCursorPosY()))=='number' then
        local x,y=ui.GetCursorPosX(),ui.GetCursorPosY()
        ui.SetCursorPosX(math.max(x,width()-194))
        if outlined_button('Compact Mode',colors.selected,colors.panel_border,182,32,true) then config.data.compact_mode=true;save();return end
        ui.SetCursorPosY(y)
        ui.SetCursorPosX(x)
    else
        if outlined_button('Compact Mode',colors.selected,colors.panel_border,182,32,true) then config.data.compact_mode=true;save();return end
    end
    heading('Active party')
    if #s.owned>0 then ui.SameLine(); if outlined_button('Release all Trusts',colors.danger,colors.danger_border,0,0,can_act(s)) then release_all(); return end end
    tint(('ACTIVE TRUSTS  %d / %d   |   PARTY %d / 6'):format(#s.owned,cap(),s.count),colors.white)
    local gauge_width=math.max(100,(width()-20)*0.5)
    bar('Trusts',#s.owned,cap(),colors.accent,' / '..cap(),gauge_width)
    ui.SameLine();bar('Party',s.count,6,colors.mp,' / 6',gauge_width)
    if s.uncertain then tint('Party data incomplete; requests disabled.',colors.tp) end
    if s.status~=0 then tint('Actions available when idle only.',colors.tp) end
    for _,t in ipairs(s.owned) do
        if #t.candidates==0 then tint('Unknown Trust identity: '..t.name..'; summons paused.',colors.tp); break end
    end
    -- Bound the active roster height so five Trusts cannot hide the library.
    local active_height=#s.owned==0 and 25 or (#s.owned*(config.data.compact_ui and 32 or 38)+34)
    if ui.BeginChild('##active',{0,active_height},0,2048) then
        if #s.owned==0 then tint('No owned Trusts detected.',colors.muted) else
            local ws=layout.columns(width()-24,{130,90,95,95,85,100},{3,0,2,2,1,0})
            local nw,jw=ws[1],ws[2]
            table_rows('active_roster',{'Trust','Job','HP','MP','TP','Action'},ws,function(row)
                for _,t in ipairs(s.owned) do
                    local clicked=false
                    row(function(nextcol)
                        local display=t.resolved and t.resolved.name or t.name
                        if not t.resolved or t.confidence=='request' then display=display..' *' end
                        nextcol(); name_text(display,nw,colors.white,display..'\nIdentity: '..(t.confidence or 'unverified')..'\nEntity: '..t.name..' | Model: '..tostring(t.model),config.data.compact_ui and 15 or 17)
                        nextcol(); cell_text(identity.jobs(t.main_job,t.sub_job),jw,colors.hp)
                        nextcol(); bar('HP',t.hpp,100,colors.hp,'%',ws[3]-18)
                        nextcol(); bar('MP',t.mpp,100,colors.mp,'%',ws[4]-18)
                        nextcol(); bar('TP',t.tp,3000,colors.tp,'',ws[5]-18)
                        nextcol(); clicked=outlined_button('Release##'..t.id,colors.danger,colors.danger_border,fit_cell(ws[6]-18),0,can_act(s))
                    end)
                    if clicked then release(t.id); break end
                end
            end)
        end
    end
    ui.EndChild()
    ui.Separator()
    heading('Trust library'); ui.SameLine()
    tint(('Learned Trusts: %d'):format(#catalog),colors.muted)
    if not ok_metadata then tint('Reference metadata unavailable.',colors.tp) end
    if type(ui.SetNextItemWidth)=='function' then ui.SetNextItemWidth(width()) end
    search_input('##search','Search Trusts',search,64,width())
    for i,name in ipairs({'All','Available','Active','Cooldown'}) do
        if i>1 then ui.SameLine() end
        if button(name..'##filter',filter==name and colors.selected or colors.gray) then filter=name end
    end
    if width()>620 then ui.SameLine() end
    filter_controls(library_filters,'library')
    if ui.BeginChild('##library',{0,0},0,2048) then
        local rows={}
        for _,spell in ipairs(pool(library_filters)) do
            local reason=not learned_ids[spell.id] and 'Not learned' or summon_reason(s,spell)
            local ar=learned_ids[spell.id] and active_reason(s,spell) or nil
            local active=ar=='Active' or ar=='Active (unverified)'
            local cooling=(s.recasts[spell.id] or 0)>0
            local matches=filter=='All' or (filter=='Available' and not reason) or (filter=='Active' and active) or (filter=='Cooldown' and cooling and not active)
            if matches and matches_filters(spell,library_filters,search[1]) then
                local color=active and colors.green or ar and colors.gray or cooling and colors.amber or reason and colors.gray or colors.blue
                local label=active and (ar=='Active (unverified)' and 'Active *' or 'Active') or reason or 'Summon'
                if ar=='Possible conflict' then label='Possible conflict' elseif ar=='Conflicting variant' then label='Conflict' end
                if reason and reason:find('Unknown identity:',1,true)==1 then label='Unmapped' end
                if reason=='Request pending' then label='Pending' elseif reason=='Not idle' then label='Not Idle' elseif reason=='Not learned' then label='Not Learned' end
                rows[#rows+1]={spell=spell,label=label,tip=reason or 'Summon',color=color,enabled=not reason,active=active}
            end
        end
        if #rows==0 then tint('No matching Trusts.',colors.muted) else library_table('trustlibrary',rows,summon,false) end
    end
    ui.EndChild()
end
vana.on('command',function(e)
    local cmd = (e.command or ''):lower()
    local word = cmd:match('^/veryfancytrusts%s*(%a*)%s*$') or cmd:match('^/vft%s*(%a*)%s*$') or cmd:match('^/ftn%s*(%a*)%s*$')
    if word == nil or (word ~= '' and word ~= 'show' and word ~= 'hide') then return end
    local was_open=open[1]
    if word == '' then open[1] = not open[1] else open[1] = word == 'show' end
    if open[1] and not was_open then config.data.compact_mode=true;tab='Trusts' end
    config.data.shown = open[1]; save(); return true
end)
vana.on('load',function() open[1] = config.data.shown ~= false;config.data.compact_mode=true;tab='Trusts' end)
vana.on('zone_out',function() clear('Zoning.') end)
vana.on('logout',function() observed_cap=nil; observed_character=nil; clear('Logged out.') end)
-- Read-only chat observation. Only correlate an exact server rejection to an outstanding summon.
vana.on('text_in',function(e)
    if not pending or pending.kind~='summon' or not state or state.uncertain or e.injected or type(e.message)~='string' then return end
    if not e.message:find('You have called forth your maximum number of alter egos.',1,true) then return end
    local n=#state.owned
    if pending.context~=context or pending.owned_count~=n then return end
    if n>=3 and n<cap() then observed_cap=n; observed_character=state.id end
    pending=nil; last_result='failed'; message='Max Trusts: server rejected summon.'
    if sequence then stop_sequence('Preset stopped: '..message) end
end)
vana.on('present',function()
    local now = vana.time.clock()
    if (open[1] or pending or sequence) and now >= next_poll then next_poll=now+0.25; poll(now); tick_sequence(now) end
    if not open[1] then return end
    fonts.load(vana)
    local nc,nv=theme.push(ui,config.data.compact_ui)
    local font=fonts.push(ui,'Regular',config.data.compact_ui and 14 or 16)
    local compact=config.data.compact_mode==true
    ui.SetNextWindowSize(compact and {380,320} or {980,700},4)
    if ui.SetNextWindowBgAlpha then ui.SetNextWindowBgAlpha(math.max(0.6,math.min(1,tonumber(config.data.opacity) or 0.9))) end
    if ui.Begin(compact and 'VeryFancyTrusts - Compact' or 'VeryFancyTrusts',open,0) then if compact then draw_compact() else draw() end end
    ui.End()
    fonts.pop(ui,font);theme.pop(ui,nc,nv)
    if not open[1] then config.data.shown=false; save() end
end)
