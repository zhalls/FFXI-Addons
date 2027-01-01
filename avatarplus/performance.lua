-- Avatar+ v5.x - opt-in callback timing; no persistent settings or samples.
-- SPDX-License-Identifier: Apache-2.0
local P = { active = false }
local names = {'present','context_state','preferences','typography','settings','target_sync','ipc_duo','theme','main_bar','pet_bar','ja_bar','remote_bar','actions_update'}
local stats = {}
local started, elapsed, clock = nil, 0, nil
local function clear()
  stats = {}
  for _, name in ipairs(names) do stats[name] = {n=0,sum=0,max=0} end
  elapsed = 0
end
clear()
local function read_clock()
  local ok, t = pcall(clock)
  if ok and type(t)=='number' and t==t and t>=0 and t<math.huge then return t end
  P.active = false
  print('[Avatar+] Perf stopped: clock unavailable or invalid.')
end
function P:Begin()
  if self.active then return read_clock() end
end
function P:Finish(name, before)
  if not self.active or before==nil then return end
  local after = read_clock()
  if not after then return end
  if after < before then self.active=false; print('[Avatar+] Perf stopped: clock moved backwards.'); return end
  local s=stats[name]
  if not s then return end
  local ms=(after-before)*1000
  s.n=s.n+1; s.sum=s.sum+ms; if ms>s.max then s.max=ms end
end
function P:Command(cmd)
  if cmd=='start' then
    if self.active then print('[Avatar+] Perf already running.'); return end
    clock=vana and vana.time and vana.time.clock
    if type(clock)~='function' then print('[Avatar+] Perf unavailable: no native clock.'); return end
    local t=read_clock(); if not t then return end
    clear(); started=t; self.active=true
    print('[Avatar+] Perf started (new session; local client only).')
  elseif cmd=='stop' then
    if self.active then local t=read_clock(); if t then elapsed=math.max(0,t-started) end end
    self.active=false; print('[Avatar+] Perf stopped; use /avatar perf report.')
  elseif cmd=='reset' then
    self.active=false; started=nil; clear(); print('[Avatar+] Perf reset and stopped.')
  elseif cmd=='report' then
    local duration=elapsed
    if self.active then local t=read_clock(); if t then duration=math.max(0,t-started) end end
    print(string.format('[Avatar+] Perf %s | %.2fs | %d completed present callbacks',self.active and 'running' or 'stopped',duration,stats.present.n))
    print('[Avatar+] Region: calls | mean ms | max ms | total ms')
    for _,name in ipairs(names) do
      local s=stats[name]
      if s.n>0 then print(string.format('[Avatar+] %s: %d | %.4f | %.4f | %.3f',name,s.n,s.sum/s.n,s.max,s.sum)) end
    end
  else print('[Avatar+] /avatar perf start | stop | report | reset') end
end
return P
