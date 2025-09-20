---@class BoxItemDto
---@field item ItemDto
---@field quantity integer
local BoxItemDto = {}

---@param item ItemDto
---@param quantity integer
---@return BoxItemDto
function BoxItemDto:new(item, quantity)
    self.__index = self
    return setmetatable({
        item = item,
        quantity = quantity
    }, self)
end

---@param items table<integer, ItemDto>
---@param external_item ExternalBoxItemDto
---@return BoxItemDto
function BoxItemDto:from_external_box_item(items, external_item)
    return BoxItemDto:new(
        items[external_item.id],
        external_item.quantity
    )
end

return BoxItemDto
