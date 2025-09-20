---@class StockingRuleDto
---@field item_id integer
---@field target_quantity integer
local StockingRuleDto = {}

---@param item_id integer
---@param target_quantity integer
---@return StockingRuleDto
function StockingRuleDto:new(item_id, target_quantity)
    self.__index = self
    return setmetatable({
        item_id = item_id,
        target_quantity = target_quantity
    }, self)
end

return StockingRuleDto
