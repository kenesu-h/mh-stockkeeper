local BoxItemDto = require("mh-stockkeeper.dto.box-item-dto")
local SaveDataManager = require("mh-stockkeeper.interface.mhws.manager.save-data-manager")

---@class BoxItemLoader
---@field __save_data_manager SaveDataManager
local BoxItemLoader = {
    __save_data_manager --[[@type SaveDataManager]] = nil
}

---@param save_data_manager SaveDataManager
---@return BoxItemLoader
function BoxItemLoader:new(save_data_manager)
    self.__index = self
    return setmetatable({ __save_data_manager = save_data_manager }, self)
end

---@return BoxItemLoader
function BoxItemLoader:from_sdk()
    return BoxItemLoader:new(SaveDataManager:from_sdk())
end

---@param items table<integer, ItemDto>
---@return table<integer, BoxItemDto>
function BoxItemLoader:load(items)
    local external_box_items --[=[@type ExternalBoxItemDto[]]=] = self.__save_data_manager:get_box_items()

    local box_items --[[@type table<integer, BoxItemDto>]] = {}
    for _, external_box_item in ipairs(external_box_items) do
        if items[external_box_item.id] == nil then
            goto continue
        end

        local box_item = BoxItemDto:from_external_box_item(items, external_box_item)
        box_items[box_item.item.id] = box_item
        ::continue::
    end

    return box_items
end

return BoxItemLoader
