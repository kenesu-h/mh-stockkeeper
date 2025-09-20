---@class TimeHistory
---@field __definition RETypeDefinition
local TimeHistory = {}

---@param definition RETypeDefinition
---@return TimeHistory
function TimeHistory:new(definition)
    self.__index = self
    return setmetatable({ __definition = definition }, self)
end

---@return TimeHistory
function TimeHistory:from_sdk()
    return TimeHistory:new(
        sdk.find_type_definition("app.TimeHistory")
    )
end

---@param pre_function function?
---@param post_function function?
function TimeHistory:hook_update(pre_function, post_function)
    sdk.hook(
        self.__definition:get_method("update"),
        pre_function,
        post_function
    )
end

return TimeHistory
