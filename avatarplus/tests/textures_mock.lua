-- Synthetic FFI/COM lifecycle test: no real device or native pointers.
local checks, creates, releases, device_calls = 0,0,0,0
local function check(ok,label) assert(ok,label); checks=checks+1; print('PASS '..label) end
local paths, live = {},{}
local fail=false
local serial=0
local ffi={C={},cdef=function() end,new=function() return {} end}
ffi.C.D3DXCreateTextureFromFileA=function(device,path,holder)
  assert(device==99); creates=creates+1; paths[path]=(paths[path] or 0)+1
  if path:find('missing',1,true) then return -1 end
  serial=serial+1; holder[0]=serial; live[serial]=true; return 0
end
ffi.cast=function(kind,v)
  if kind=='void***' then return {[0]={[2]='release'}} end
  if kind=='unsigned long (__stdcall *)(void*)' then
    assert(v=='release'); return function(ptr) assert(live[ptr]); live[ptr]=nil; releases=releases+1; return 0 end
  end
  return v
end
local buttons={{name='Garuda',commands={{command='Claw'},{command='missing'}}},{name='Shiva',commands={{command='Claw'}}}}
local spirits={{name='Light Spirit',commands={{command='missing'}}}}
local ja={{command='Claw'}}
local modules={ffi=ffi,buttons=buttons,spirit_buttons=spirits,ja_buttons=ja,actions={Get=function() return function() end,{} end,GetJaAction=function() return function() end,{},{} end}}
local env=setmetatable({addon={path='addon'},vana={ashita={object=function(name) assert(name=='device'); device_calls=device_calls+1; return 99 end}},require=function(name) assert(modules[name],name); return modules[name] end,print=function() end},{__index=_G})
local t=assert(loadfile('textures.lua','t',env))()
t:Load(); check(device_calls==1,'device acquired once via VanaCore')
check(creates==5,'unique paths loaded once including failed path')
check(buttons[1].commands[1].ptr==buttons[2].commands[1].ptr and ja[1].ptr==buttons[1].commands[1].ptr,'duplicate icons share pointer')
check(buttons[1].commands[2].ptr==nil and spirits[1].commands[1].ptr==nil,'failed texture has no pointer')
check(buttons[1].ptr~=nil and spirits[1].ptr~=nil,'successful textures have numeric pointers')
t:Load(); check(creates==5,'duplicate Load does not recreate textures')
t:Unload(); check(releases==4 and not next(live),'each successful texture released once')
check(buttons[1].ptr==nil and buttons[1].commands[1].ptr==nil and ja[1].ptr==nil,'borrowed pointers cleared')
t:Unload(); check(releases==4,'duplicate Unload does not release twice')
t:Load(); check(creates==10 and device_calls==2,'reload reacquires device and reloads textures')
t:Unload(); check(releases==8 and not next(live),'reload cleanup releases new resources')
print('TOTAL '..checks..' texture lifecycle checks passed')
