-- Read-only capability library and directional planner.
local db=require('trust_weaponskills')
local behavior=require('trust_behavior')
local observer=require('trust_observer')
local M={}
local theme=require("ui.theme")
local layout=require("ui.layout")
function M.new(h,store,recorder)
    local ui=h.ui
    local query,property,pair_query={''},{''},{''}
    local all,observed,pairing,party_view=false,false,false,false
    local sort_index,sort_desc=1,false
    local sort_names={"Trust","Job","Weapon skill","Properties","Behavior","Evidence"}
    local open_id,close_id=nil,nil
    local ark={[992]='AAHM (Ark Angel HM)',[993]='AAEV (Ark Angel EV)',[994]='AAMR (Ark Angel MR)',[995]='AATT (Ark Angel TT)',[996]='AAGK (Ark Angel GK)'}
    local function display_name(s) return ark[s.id] or s.name end
    local function has(s,q) return tostring(s):lower():find(tostring(q):lower(),1,true)~=nil end
    local function mode(id)
        local b=behavior[id]; if not b then return 'Unknown','Unknown' end
        local parts={}
        for _,v in ipairs(b.tp_settings) do parts[#parts+1]=( ({ASAP='Use ASAP',OPENER='Opener',CLOSER='Closer',CLOSER_UNTIL_TP='Closer until TP'})[v.trigger] or v.trigger)..' / '..(({RANDOM='Random',HIGHEST='Highest chain',SPECIAL_AYAME='Summoner WS opener'})[v.selection] or v.selection)..(v.threshold and (' / '..v.threshold..' TP') or '') end
        local t=#parts>0 and table.concat(parts,' | ') or 'Default ASAP / Random'
        local m=#b.movement_settings>0 and table.concat(b.movement_settings,' | ') or 'Default '..b.default_movement
        return t,m
    end
    local function evidence(r) return r.observed and (r.source_defined and 'Both' or 'Observed') or 'Source' end
    local function provenance(r)
        return 'Upstream source: '..(r.source_defined and 'Yes' or 'No')..'\nHistorical observation: '..(r.historical_observed and 'Yes' or 'No')..'\nBundled observation: '..(r.bundled_observed and 'Yes' or 'No')..'\nPersonal observation: '..(r.personal_observed and 'Yes' or 'No')
    end
    local function cell(s,w,tip,color) h.cell(tostring(s),w,color,tip) end
    local function tint(s,c) if h.tint then h.tint(s,c) else h.text(s) end end
    local function heading(s) if h.heading then h.heading(s) else h.text(s) end end
    local function role_color(s) return theme.roles[h.meta(s).role] or theme.colors.muted end
    local function ev_color(r) return theme.evidence[evidence(r)] end
    local function result_color(p) return theme.properties[p.result] or theme.colors.muted end
    local function pair_evidence(p) return evidence(p.open)==evidence(p.close) and ev_color(p.open) or theme.colors.muted end
    local function input(id,label,hint,value,max,w)
        tint(label,theme.colors.white)
        if h.input then h.input(id,hint,value,max,w) else
            if ui.SetNextItemWidth then ui.SetNextItemWidth(w) end
            ui.InputTextWithHint(id,hint,value,max)
        end
    end
    local function panels(id,w,height,left,right)
        local lw,rw=layout.summary_widths(w)
        if lw==0 then left(w);right(w);return end
        if ui.BeginChild('##'..id..'left',{lw,height},0,0) then left(lw-16) end
        ui.EndChild();ui.SameLine()
        if ui.BeginChild('##'..id..'right',{rw,height},0,0) then right(rw-16) end
        ui.EndChild()
    end
    local function draw(catalog,learned,owned)
        if h.button('WS Library##sc',not pairing and not party_view and h.colors.blue or h.colors.gray) then pairing=false; party_view=false end
        ui.SameLine(); if h.button('Trust Pairing##sc',pairing and not party_view and h.colors.blue or h.colors.gray) then pairing=true; party_view=false end
        ui.SameLine(); if h.button('Party Analysis##sc',party_view and h.colors.blue or h.colors.gray) then party_view=true end
        ui.SameLine(); if h.button((all and 'All Trusts' or 'Learned only')..'##scscope',h.colors.gray) then all=not all end
        ui.SameLine(); if h.button((observed and 'Observed only' or 'All evidence')..'##scevidence',h.colors.gray) then observed=not observed end
        tint(party_view and 'Analyze skillchain opportunities among your summoned Trusts.' or pairing and 'Choose two Trusts to explore directional weapon skill combinations.' or 'Browse known weapon skills, properties and evidence.',theme.colors.muted)
        if recorder.notice then h.text(recorder.notice) end
        local list={}
        for _,s in ipairs(catalog) do if db.trusts[s.id] and (all or learned[s.id]) then list[#list+1]=s end end
        local w=h.width()-24
        if party_view then
            local roster,unknown={},0
            for _,t in ipairs(owned or {}) do
                local id=observer.identify(require('trust_identity').normalize(t.name),t.model)
                if id and db.trusts[id] then
                    local name=db.trusts[id].name
                    for _,s in ipairs(catalog) do if s.id==id then name=s.name;break end end
                    roster[#roster+1]={id=id,name=name}
                else unknown=unknown+1 end
            end
            local results,roles={},{}
            for _,a in ipairs(roster) do
                local role=h.meta(a).role or 'Unknown';roles[role]=(roles[role] or 0)+1
                for _,c in ipairs(roster) do
                    if h.family(a)~=h.family(c) then
                        for _,p in ipairs(observer.pair(store,a.id,c.id,observed)) do p.a=a.name;p.b=c.name;results[#results+1]=p end
                    end
                end
            end
            table.sort(results,function(a,b) if a.tier~=b.tier then return a.tier>b.tier end return (a.a..a.b..a.open.name..a.close.name)<(b.a..b.b..b.open.name..b.close.name) end)
            panels('partyoverview',w,148,function(pw)
                heading('Party overview')
                tint(('Identified: %d | Unresolved: %d'):format(#roster,unknown),unknown>0 and theme.colors.tp or theme.colors.hp)
                for i,role in ipairs({'Tank','Healer','Melee DPS','Ranged DPS','Offensive caster','Support','Unknown'}) do
                    if i>1 and i~=3 and i~=5 and i~=7 then ui.SameLine() end
                    tint(role..': '..(roles[role] or 0),theme.roles[role] or theme.colors.muted)
                end
            end,function(pw)
                heading('Analysis summary')
                tint(#results..' theoretical combinations',theme.colors.accent)
                tint('Highest level: '..(results[1] and tostring(results[1].tier) or '-'),results[1] and result_color(results[1]) or theme.colors.muted)
                tint(observed and 'Observed evidence only' or 'All evidence',theme.colors.muted)
            end)
            if (roles.Tank or 0)==0 then tint('No dedicated tank Trust. Player roles are not included.',theme.colors.tp) end
            heading('Current Trust composition')
            local roster_widths=layout.columns(w,{125,135,210,100},{1,0,3,1})
            h.table('partyroster',{'Trust','Role','WS behavior','Position'},roster_widths,function(row)
                for _,a in ipairs(roster) do local b,m=mode(a.id);row(function(nextcol)
                    nextcol();cell(display_name(a),roster_widths[1],nil,role_color(a))
                    nextcol();cell(h.meta(a).role or 'Unknown',roster_widths[2],nil,role_color(a))
                    nextcol();cell(b,roster_widths[3]);nextcol();cell(m,roster_widths[4])
                end) end
            end,false)
            ui.Separator();heading('Skillchain opportunities')
            tint('Opener first, then closer. Trust AI and timing determine execution.',theme.colors.muted)
            if #results==0 then tint('No compatible known combinations under the current evidence filter.',theme.colors.muted) end
            local widths=layout.columns(w,{180,180,145,155},{3,3,1,0})
            if ui.BeginChild('##partyresults',{0,0},0,2048) then
                h.table('partyrows',{'Opener / WS','Closer / WS','Result','Evidence'},widths,function(row)
                    for _,p in ipairs(results) do row(function(nextcol)
                        nextcol();cell(p.a..' / '..p.open.name,widths[1]); nextcol();cell(p.b..' / '..p.close.name,widths[2]);nextcol();cell(p.result..' (Lv '..p.tier..')',widths[3],nil,result_color(p));nextcol();cell(evidence(p.open)..' / '..evidence(p.close),widths[4],provenance(p.open)..'\nCloser:\n'..provenance(p.close),pair_evidence(p))
                    end) end
                end,false)
            end
            ui.EndChild();return
        end
        if not pairing then
            local rows,unknown
            local function collect()
            rows={}
            unknown=0
            for _,s in ipairs(list) do
                local b,m=mode(s.id); local job=h.meta(s).jobs
                local inv=observer.inventory(store,s.id)
                if #inv==0 and not observed and property[1]=='' and has(display_name(s)..' '..job..' '..b..' '..m,query[1]) then unknown=unknown+1 end
                for _,r in ipairs(inv) do
                    local p=table.concat(r.properties,', ')
                    if (not observed or r.observed) and has(display_name(s)..' '..job..' '..r.name..' '..b..' '..m,query[1]) and has(p,property[1]) then rows[#rows+1]={spell=s,job=job,record=r,props=p,behavior=b,movement=m} end
                end
            end
            end
            panels('wsfilters',w,140,function(pw)
                input('##wsquery','Search weapon skills','Trust, job, weapon skill or behavior',query,100,pw)
                input('##wsproperty','Skillchain property','e.g. Fusion',property,48,pw)
                collect()
            end,function(pw)
                if not rows then collect() end
                local seen,count={},0
                for _,v in ipairs(rows) do if not seen[v.spell.id] then seen[v.spell.id]=true;count=count+1 end end
                heading('Library summary')
                tint(('%d matching rows'):format(#rows),theme.colors.accent)
                tint(('%d Trusts with matching WS'):format(count),theme.colors.white)
                tint(('%d Trusts with no known WS'):format(unknown),theme.colors.muted)
            end)
            if not rows then collect() end
            if h.button('Sort: '..sort_names[sort_index]..'##wssort',h.colors.gray) then sort_index=sort_index%#sort_names+1 end
            ui.SameLine();if h.button((sort_desc and 'Descending' or 'Ascending')..'##wsdesc',h.colors.gray) then sort_desc=not sort_desc end
            local function sortval(v) return ({v.spell.name,v.job,v.record.name,v.props,v.behavior,evidence(v.record)})[sort_index]:lower() end
            table.sort(rows,function(a,b) local x,y=sortval(a),sortval(b);if x~=y then if sort_desc then return x>y else return x<y end end;return (a.spell.id..a.record.name)<(b.spell.id..b.record.name) end)
            local widths=layout.columns(w,{120,85,145,150,150,95},{1,0,2,2,4,0})
            if ui.BeginChild('##wslibrary',{0,0},0,2048) then
                h.table('wsrows',{'Trust','Job','Weapon skill','Properties','Behavior','Evidence'},widths,function(row)
                    for _,v in ipairs(rows) do local r=v.record
                        row(function(nextcol)
                            nextcol(); cell(display_name(v.spell),widths[1],display_name(v.spell)..'\nMovement: '..v.movement,role_color(v.spell))
                            nextcol(); cell(v.job,widths[2],nil,role_color(v.spell))
                            nextcol(); cell(r.name,widths[3],r.name..(r.key and ('\nResource: '..r.key..(r.inferred and ' (inferred by unique name)' or '')) or '\nNo verified resource mapping'))
                            nextcol(); cell(v.props~='' and v.props or (r.definition and 'None' or 'Unknown'),widths[4],v.props..(r.definition and r.definition.property_conflict and '\nClient/server conflict; public server properties used.' or ''),theme.properties[r.properties[1]] or theme.colors.muted)
                            nextcol(); cell(v.behavior,widths[5],v.behavior..'\nPublic script/default; may be conditional.\nMovement: '..v.movement)
                            nextcol(); cell(r.unknown and 'Unknown' or evidence(r),widths[6],provenance(r),ev_color(r))
                        end)
                    end
                end,false)
            end
            ui.EndChild()
        else
            local allowed={}; for _,s in ipairs(list) do allowed[s.id]=s end
            if not allowed[open_id] then open_id=list[1] and list[1].id end
            if not allowed[close_id] then close_id=list[2] and list[2].id end
            local pairs,valid
            local function calculate()
                valid=open_id and close_id and h.family(allowed[open_id])~=h.family(allowed[close_id])
                pairs=valid and observer.pair(store,open_id,close_id,observed) or {}
            end
            panels('pairselection',w,250,function(pw)
                input('##pairquery','Find a Trust','Filter Trust names',pair_query,100,pw)
                local choice_count=0;for _,s in ipairs(list) do if has(display_name(s),pair_query[1]) then choice_count=choice_count+1 end end
                if ui.BeginChild('##pairchoices',{0,math.min(170,math.max(40,choice_count*34+10))},0,2048) then
                    for _,s in ipairs(list) do if has(display_name(s),pair_query[1]) then
                        if h.button('Opener##op'..s.id,open_id==s.id and h.colors.blue or h.colors.gray,64) then open_id=s.id end
                        ui.SameLine(); if h.button('Closer##cl'..s.id,close_id==s.id and h.colors.blue or h.colors.gray,64) then close_id=s.id end
                        ui.SameLine(); cell(display_name(s),math.max(80,pw-156),nil,role_color(s))
                    end end
                end
                ui.EndChild();calculate()
            end,function(pw)
                if h.button('Reverse order##pair',h.colors.gray) then open_id,close_id=close_id,open_id;calculate() end
                if not pairs then calculate() end
                heading('Selected pairing')
                local ws=layout.columns(pw,{95,95},{1,1})
                h.table('pairsummary',{'Opener','Closer'},ws,function(row)
                    row(function(nextcol)
                        for i,id in ipairs({open_id or false,close_id or false}) do nextcol();local sp=allowed[id];cell(sp and display_name(sp) or '-',ws[i],nil,sp and role_color(sp)) end
                    end)
                    row(function(nextcol)
                        for i,id in ipairs({open_id or false,close_id or false}) do nextcol();local sp=allowed[id];cell(sp and (h.meta(sp).role or 'Unknown') or '-',ws[i],nil,sp and role_color(sp)) end
                    end)
                    row(function(nextcol)
                        for i,id in ipairs({open_id or false,close_id or false}) do
                            nextcol();local count=0;if id then for _,r in ipairs(observer.inventory(store,id)) do if not observed or r.observed then count=count+1 end end end
                            cell(count..' known WS',ws[i])
                        end
                    end)
                end,false)
                tint(#pairs..' theoretical combinations',theme.colors.accent)
                local highest=0;for _,p in ipairs(pairs) do highest=math.max(highest,p.tier) end
                tint('Highest level: '..(highest>0 and tostring(highest) or '-'),theme.colors.white)
            end)
            if not pairs then calculate() end
            if not open_id or not close_id then h.text('Select two Trusts.'); return end
            if not valid then h.text('Select distinct, non-conflicting Trust families.'); return end
            local widths=layout.columns(w,{160,160,145,155},{3,3,1,0})
            if ui.BeginChild('##pairresults',{0,0},0,2048) then
                h.table('pairrows',{'Opening WS','Closing WS','Result','Evidence'},widths,function(row)
                    for _,p in ipairs(pairs) do row(function(nextcol)
                        nextcol(); cell(p.open.name,widths[1],p.opening_property)
                        nextcol(); cell(p.close.name,widths[2],p.closing_property)
                        nextcol(); cell(p.result..' (Lv '..p.tier..')',widths[3],p.opening_property..' -> '..p.closing_property..( (p.open.definition.property_conflict or p.close.definition.property_conflict) and '\nResource conflict' or ''),result_color(p))
                        nextcol(); cell(evidence(p.open)..' / '..evidence(p.close),widths[4],provenance(p.open)..'\nCloser:\n'..provenance(p.close),pair_evidence(p))
                    end) end
                end,false)
            end
            ui.EndChild()
        end
    end
    return draw
end
return M
