-- Avatar+ | SPDX-License-Identifier: Apache-2.0
-- Optional, bounded draw-list decorations. Never create input items or own channels.
local E={}
local function pack(c,a)
  local function b(x) return math.floor(math.max(0,math.min(1,x))*255+.5) end
  return b(c[1])+256*b(c[2])+65536*b(c[3])+16777216*b(c[4]*(a or 1))
end
function E.Paint(dl,p,x,y,r,b,alpha,trim)
  if not dl or r-x<8 or b-y<8 or alpha<=0 then return end
  -- Keep gradient inside rounded corners; no overlapping base fills.
  local inset=math.max(2,p.round or 0)
  if p.gradient and r-x>2*inset and b-y>2*inset and type(dl.AddRectFilledMultiColor)=='function' then
    local top=pack(p.gradient_color,alpha); local clear=pack(p.gradient_clear)
    pcall(function() dl:AddRectFilledMultiColor({x+inset,y+inset},{r-inset,b-inset},top,top,clear,clear) end)
  end
  if trim==false or p.decoration=='none' then return end
  local col=pack(p.trim_color,alpha)
  if type(dl.AddRect)=='function' then
    pcall(function()
      dl:AddRect({x+1,y+1},{r-1,b-1},col,math.max(0,p.round-1),0,1)
      if p.decoration=='double' and r-x>12 and b-y>12 then
        dl:AddRect({x+3,y+3},{r-3,b-3},pack(p.trim_color,alpha*.5),math.max(0,p.round-3),0,1)
      end
    end)
  end
  if (p.decoration=='corners' or p.decoration=='double') and type(dl.AddLine)=='function' then
    local n=math.min(9,(r-x)/4,(b-y)/4)
    pcall(function()
      for _,c in ipairs({{x+2,y+2,1,1},{r-2,y+2,-1,1},{x+2,b-2,1,-1},{r-2,b-2,-1,-1}}) do
        dl:AddLine({c[1],c[2]},{c[1]+n*c[3],c[2]},col,1.5)
        dl:AddLine({c[1],c[2]},{c[1],c[2]+n*c[4]},col,1.5)
      end
    end)
  end
end
function E.Window(imgui,p,alpha,trim)
  if (not p.gradient and p.decoration=='none') or alpha<=0 then return end
  pcall(function()
    local x,y=imgui.GetWindowPos(); local w,h=imgui.GetWindowSize()
    E.Paint(imgui.GetWindowDrawList(),p,x,y,x+w,y+h,alpha,trim)
  end)
end
function E.Selection(imgui,p,r)
  if not p.glow or not r then return end
  pcall(function()
    imgui.GetWindowDrawList():AddRect({r[1]+1,r[2]+1},{r[3]-1,r[4]-1},pack(p.glow_color),math.min(4,p.round),0,4)
  end)
end
return E
