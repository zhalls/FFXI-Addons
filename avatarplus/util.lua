-- Avatar+
-- Original author: Yarbles - Asura (ddumont), 2020.
-- Modified by Lunez (zhalls) for SMNBar v4.x and Avatar+ v5.x, 2026.
-- This file has been modified from the original source.
-- SPDX-License-Identifier: Apache-2.0

local actions = require 'actions'
local util, lastPet = {}, nil
function util:HasPet() local s = actions:State(); return s and s.pet ~= nil end
function util:PetEntity() local s = actions:State(); return s and s.pet end
function util:PetName()
  local p = self:PetEntity(); local name = p and p.name
  local old = lastPet; lastPet = name; return name, old
end
return util
