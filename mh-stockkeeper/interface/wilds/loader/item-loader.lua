local ItemDto = require("mh-stockkeeper.dto.item-dto")
local RecipeDto = require("mh-stockkeeper.dto.recipe-dto")
local VariousDataManager = require("mh-stockkeeper.interface.wilds.manager.various-data-manager")
local MessageUtil = require("mh-stockkeeper.interface.wilds.util.message-util")

---@class ItemLoader
---@field __various_data_manager VariousDataManager
---@field __message_util MessageUtil
local ItemLoader = {}

---@param various_data_manager VariousDataManager
---@param message_util MessageUtil
---@return ItemLoader
function ItemLoader:new(various_data_manager, message_util)
    self.__index = self
    return setmetatable({
        __various_data_manager = various_data_manager,
        __message_util = message_util
    }, self)
end

---@return ItemLoader
function ItemLoader:from_sdk()
    return ItemLoader:new(
        VariousDataManager:from_sdk(),
        MessageUtil:from_sdk()
    )
end

---@return table<integer, ItemDto>
function ItemLoader:load()
    local external_items = self.__various_data_manager:get_items()
    local external_recipes = self.__various_data_manager:get_recipes()

    local items --[[@type table<integer, ItemDto>]] = {}
    for _, external_item in ipairs(external_items) do
        local item = ItemDto:from_external_item(
            self.__message_util:localize_guid(external_item.raw_name),
            external_item
        )

        items[item.id] = item
    end

    for _, external_recipe in ipairs(external_recipes) do
        local recipe = RecipeDto:from_external_recipe(items, external_recipe)
        local result = items[recipe.result.id]
        table.insert(result.recipes, recipe)
    end

    return items
end

return ItemLoader
