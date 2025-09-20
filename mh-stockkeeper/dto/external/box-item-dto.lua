---@class ExternalBoxItemDto
---@field id integer
---@field quantity integer
local ExternalBoxItemDto = {}

---@param id integer
---@param quantity integer
---@return ExternalBoxItemDto
function ExternalBoxItemDto:new(id, quantity)
    self.__index = self
    return setmetatable({
        id = id,
        quantity = quantity
    }, self)
end

return ExternalBoxItemDto
