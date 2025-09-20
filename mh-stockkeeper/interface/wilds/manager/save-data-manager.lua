local ExternalBoxItemDto = require("mh-stockkeeper.dto.external.box-item-dto")

---@class SaveDataManager
---@field __singleton REManagedObject
local SaveDataManager = {}

---@param singleton REManagedObject
---@return SaveDataManager
function SaveDataManager:new(singleton)
    self.__index = self
    return setmetatable({ __singleton = singleton }, self)
end

---@return SaveDataManager
function SaveDataManager:from_sdk()
    return SaveDataManager:new(
        sdk.get_managed_singleton("app.SaveDataManager")
    )
end

---@return ExternalBoxItemDto[]
function SaveDataManager:get_box_items()
    local box_items = self.__singleton
        :call("getCurrentUserSaveData()")
        :get_field("_Item")
        :get_field("_BoxItem")

    local box_item_dtos --[=[@type ExternalBoxItemDto[]]=] = {}
    for _, box_item in pairs(box_items) do
        table.insert(
            box_item_dtos,
            ExternalBoxItemDto:new(box_item.integerFixed, box_item.Num)
        )
    end

    return box_item_dtos
end

return SaveDataManager
