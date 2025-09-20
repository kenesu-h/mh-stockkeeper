---@class CraftingUtil
local CraftingUtil = {}

---@param current_quantity integer
---@param target_quantity integer
---@return integer
function CraftingUtil.get_quantity_to_craft(current_quantity, target_quantity)
    return math.max(0, target_quantity - current_quantity)
end

return CraftingUtil
