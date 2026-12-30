local M={loaded=false}
function M.load(vana)
 if M.loaded then return end;M.loaded=true
 local ui=vana.imgui
 if not (ui.AddFontFromFileTTF and ui.PushFont and ui.PopFont and vana.paths.addon) then return end
 for _,face in ipairs({'Regular','SemiBold','Bold'}) do
  local path=vana.paths.addon..'\\fonts\\Inter-'..face..'.ttf'
  local ok,font=pcall(ui.AddFontFromFileTTF,path,18)
  if ok and font then M[face]=font end
 end
end
function M.push(ui,face,size)
 local f=M[face] or M.Regular
 if not f then return false end
 local ok=pcall(ui.PushFont,f,size);return ok
end
function M.pop(ui,pushed) if pushed then ui.PopFont() end end
return M
