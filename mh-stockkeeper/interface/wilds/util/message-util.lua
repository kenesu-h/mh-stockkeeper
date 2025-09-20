---@class MessageUtil
---@field __definition RETypeDefinition
local MessageUtil = {}

---@param definition RETypeDefinition
---@return MessageUtil
function MessageUtil:new(definition)
    self.__index = self
    return setmetatable({ __definition = definition }, self)
end

function MessageUtil:from_sdk()
    return MessageUtil:new(
        sdk.find_type_definition("via.gui.message")
    )
end

---@param guid string
---@return string
function MessageUtil:localize_guid(guid)
    return self.__definition
        :get_method("get(System.Guid)")
        :call(nil, guid)
end

return MessageUtil
