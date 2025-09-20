---@class ChatManager
---@field __singleton REManagedObject
local ChatManager = {}

---@param singleton REManagedObject
---@return ChatManager
function ChatManager:new(singleton)
    self.__index = self
    return setmetatable({ __singleton = singleton }, self)
end

---@return ChatManager
function ChatManager:from_sdk()
    return ChatManager:new(
        sdk.get_managed_singleton("app.ChatManager")
    )
end

---@param message string
function ChatManager:send_system_log(message)
    self.__singleton:call("addSystemLog(System.String)", message)
end

return ChatManager
