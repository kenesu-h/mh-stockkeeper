---@class ItemUtil
---@field __definition RETypeDefinition
local ItemUtil = {}

---@param definition RETypeDefinition
---@return ItemUtil
function ItemUtil:new(definition)
    self.__index = self
    return setmetatable({ __definition = definition }, self)
end

---@return ItemUtil
function ItemUtil:from_sdk()
    return ItemUtil:new(sdk.find_type_definition("app.ItemUtil"))
end

---@param pre_function function?
---@param post_function function?
function ItemUtil:hook_change_item_num(pre_function, post_function)
    sdk.hook(
        self.__definition:get_method("changeItemNum(app.ItemDef.ID, System.Int16, app.ItemUtil.STOCK_TYPE)"),
        pre_function,
        post_function
    )
end

return ItemUtil
