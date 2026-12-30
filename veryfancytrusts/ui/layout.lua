-- Width budgets are outer column widths; native cell padding is deducted once.
local M={}
function M.columns(available,minimum,weights)
 local total,weight=0,0;local out={}
 for i,v in ipairs(minimum) do total=total+v;weight=weight+(weights[i] or 0);out[i]=v end
 local extra=math.max(0,math.floor(available)-total)
 if weight>0 then for i,v in ipairs(out) do out[i]=v+math.floor(extra*(weights[i] or 0)/weight) end end
 return out
end
function M.height(count,compact,minimum,maximum)
 return math.min(maximum,math.max(minimum, count)*(compact and 31 or 39)+36)
end
function M.split(w) return w>=1050 end
function M.preset_actions(w) return w>=620 end
function M.summary_widths(w) if w<600 then return 0,0 end; local left=math.floor((w-16)*.60);return left,math.floor(w-16-left) end
return M
