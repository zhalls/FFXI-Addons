-- Avatar+ v5.x | SPDX-License-Identifier: Apache-2.0
-- Static, genuine font variants; optional assets are supplied by the user.
local C={profiles={'System','Inter','Rajdhani','Liberation Serif','Liberation Sans','Libre Baskerville','Roboto Condensed','Open Sans','IBM Plex Sans','IBM Plex Mono','Cinzel'},names={},fallback={},system={},rajdhani={}}
local families={}
local function add(label,base,regular,bold,italic,bolditalic)
  local f={regular=base..'r',bold=base..'b'}
  C.names[f.regular]=regular; C.names[f.bold]=bold
  if italic then f.italic=base..'i'; f.bolditalic=base..'bi'; C.names[f.italic]=italic; C.names[f.bolditalic]=bolditalic end
  families[label]=f
end
add('System','s','segoeui.ttf','segoeuib.ttf','segoeuii.ttf','segoeuiz.ttf')
add('Inter','i','Inter-Regular.ttf','Inter-Bold.ttf','Inter-Italic.ttf','Inter-BoldItalic.ttf')
add('Rajdhani','r','Rajdhani-Regular.ttf','Rajdhani-Bold.ttf')
local function standard(label,base,file,has_italic)
  add(label,base,file..'-Regular.ttf',file..'-Bold.ttf',has_italic and file..'-Italic.ttf' or nil,has_italic and file..'-BoldItalic.ttf' or nil)
end
standard('Liberation Serif','f1','LiberationSerif',true)
standard('Liberation Sans','f2','LiberationSans',true)
standard('Libre Baskerville','f3','LibreBaskerville',true)
standard('Roboto Condensed','f4','RobotoCondensed',true)
standard('Open Sans','f5','OpenSans',true)
standard('IBM Plex Sans','f6','IBMPlexSans',true)
standard('IBM Plex Mono','f7','IBMPlexMono',true)
standard('Cinzel','f8','Cinzel',false)
for _,key in pairs(families.System) do C.system[key]=true end
for label,f in pairs(families) do
  for style,key in pairs(f) do
    if label=='System' then
      if style~='regular' then C.fallback[key]={families.System.regular} end
    else
      C.fallback[key]={families.System[style] or families.System.regular}
    end
  end
end
-- Keep compatibility with the previously supported Rajdhani local files.
C.names.rm='Rajdhani-Medium.ttf'; C.names.rs='Rajdhani-SemiBold.ttf'
C.fallback.rr={'rm','rs','sr'}; C.fallback.rm={'rs','sr'}; C.fallback.rs={'sr'}
for _,k in ipairs({'rr','rm','rs','rb'}) do C.rajdhani[k]=true end
function C.Valid(label) return families[label]~=nil end
function C.SupportsItalic(label) return families[label]~=nil and families[label].italic~=nil end
function C.Key(label,bold,italic)
  local f=families[label] or families.System
  return (italic and (bold and f.bolditalic or f.italic)) or (bold and f.bold or f.regular)
end
return C
