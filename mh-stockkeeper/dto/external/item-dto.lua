---@class ExternalItemDto
---@field id integer
---@field raw_name string
---@field is_infinite boolean
local ExternalItemDto = {}

---@param id integer
---@param raw_name string
---@param is_infinite boolean
---@return ExternalItemDto
function ExternalItemDto:new(id, raw_name, is_infinite)
    self.__index = self
    return setmetatable({
        id = id,
        raw_name = raw_name,
        is_infinite = is_infinite
    }, self)
end

return ExternalItemDto
